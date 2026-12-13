--- @class jj.cmd.squash_module
local M = {}

local utils = require("jj.utils")
local runner = require("jj.core.runner")
local terminal = require("jj.ui.terminal")

--- Last unknown description_mode warned about, so the warning isn't repeated on every squash
local warned_description_mode = nil

--- Resolve what happens to descriptions for one squash invocation.
--- @param alt boolean|nil When true, use the behaviour opposite to the configured one
--- @return jj.cmd.squash.description_mode
function M.description_mode(alt)
	local configured = (require("jj.cmd").config.squash or {}).description_mode or "destination"
	if configured ~= "destination" and configured ~= "combine" then
		if warned_description_mode ~= configured then
			warned_description_mode = configured
			utils.notify(
				string.format(
					'Unknown cmd.squash.description_mode "%s" (expected "destination" or "combine"), using "destination".',
					tostring(configured)
				),
				vim.log.levels.WARN
			)
		end
		configured = "destination"
	end
	if alt then
		return configured == "combine" and "destination" or "combine"
	end
	return configured
end

--- Human readable label of the description behaviour, for keymap descriptions.
--- @param alt boolean|nil
--- @return string
function M.description_label(alt)
	return M.description_mode(alt) == "combine" and "combine descriptions" or "keep destination description"
end

--- @class jj.cmd.squash.descriptions
--- @field destination jj.utils.change_description
--- @field sources jj.utils.change_description[] Only the squashed revisions that have a description
--- @field count integer How many of the destination and sources have a description
--- @field copies table<string, integer> How many revisions each source's change id had before the squash (more than 1 when divergent)
--- @field destination_siblings string[] Commit ids of the other visible revisions sharing the destination's change id (divergent destination), so it can be told apart after the squash

--- Collect the descriptions a combining squash may have to merge.
--- Like jj, only ask when more than one of the involved revisions has a description:
--- otherwise the single existing one is kept without prompting.
--- @param sources string Revset of the squashed revisions
--- @param destination string Revset of the destination
--- @return jj.cmd.squash.descriptions|nil descriptions nil when they could not be read
--- @return string|nil reason Why they could not be read
local function get_squash_descriptions(sources, destination)
	local dest_entries = utils.get_descriptions(destination)
	if not dest_entries then
		return nil, string.format("could not read the destination `%s` (is it divergent or invalid?)", destination)
	end
	if #dest_entries == 0 then
		return nil, string.format("the destination `%s` does not exist (a parent that is the root?)", destination)
	end
	if dest_entries[1].change_id:match("^z+$") then
		return nil, string.format("the destination `%s` is the root commit (nothing to squash into)", destination)
	end
	if #dest_entries > 1 then
		return nil, string.format("the destination `%s` is more than one revision", destination)
	end
	local source_entries = utils.get_descriptions(sources)
	if not source_entries then
		return nil, string.format("could not read the revisions to squash `%s` (are they divergent?)", sources)
	end

	local described_sources = vim.tbl_filter(function(entry)
		return entry.description ~= ""
	end, source_entries)
	local count = #described_sources + (dest_entries[1].description ~= "" and 1 or 0)
	local copies = utils.change_id_counts(vim.tbl_map(function(entry)
		return entry.change_id
	end, described_sources))
	if not copies then
		return nil, string.format("could not read the revisions to squash `%s` (are they divergent?)", sources)
	end
	-- A divergent destination can't be targeted by its change id once squashed into: remember its other
	-- copies, they are not rewritten by the squash
	local siblings_output, siblings_ok = runner.execute({
		"jj",
		"log",
		"--no-graph",
		"-r",
		string.format("change_id(%s) ~ (%s)", dest_entries[1].change_id, destination),
		"-T",
		'commit_id ++ "\\n"',
		"--quiet",
	}, "Error reading the destination's other copies", nil, true)
	if not siblings_ok or not siblings_output then
		return nil, string.format("could not read the other copies of the destination `%s`", destination)
	end
	local siblings = vim.split(siblings_output, "\n", { plain = true, trimempty = true })
	return {
		destination = dest_entries[1],
		sources = described_sources,
		count = count,
		copies = copies,
		destination_siblings = siblings,
	}
end

--- Combining with at most one description: no editor needed, but tell jj which description to keep
--- instead of letting it decide.
--- - destination empty, one source described: give the source's (--message=)
--- - otherwise: keep the destination's, even if empty (-u)
--- Letting jj decide is not safe: it counts a whitespace-only description as one, so it can see two
--- descriptions where we see one and try to open its own editor, without a terminal to show it.
--- @param descriptions jj.cmd.squash.descriptions With at most one description (count <= 1)
--- @return string[]
local function squash_single_description_flags(descriptions)
	if descriptions.destination.description == "" and descriptions.sources[1] then
		return { "--message=" .. descriptions.sources[1].description }
	end
	return { "-u" }
end

--- Open the plugin's description editor (the one `describe` uses), pre-filled with the
--- descriptions to combine like jj does. When `refresh` is given the log terminal is closed while the
--- editor is open and `refresh` reopens it afterwards (with the cursor where it was); without it the
--- log is left alone.
--- @param destination string Description of the destination, "" when it has none
--- @param sources string[] Descriptions of the squashed revisions
--- @param footer string Last `JJ:` line, telling what writing and closing do
--- @param on_message fun(message: string): boolean Applies the edited message, returns whether it worked
--- @param on_close fun(applied: boolean) Called when the editor closes
--- @param refresh fun()|nil Reopens the log once the editor closes
local function open_combine_description_editor(destination, sources, footer, on_message, on_close, refresh)
	local lines = { "JJ: Enter a description for the combined commit." }
	local function add_block(header, description)
		table.insert(lines, header)
		vim.list_extend(lines, vim.split(description, "\n", { plain = true }))
		table.insert(lines, "")
	end
	if destination ~= "" then
		add_block("JJ: Description from the destination commit:", destination)
	end
	for _, description in ipairs(sources) do
		add_block("JJ: Description from source commit:", description)
	end
	table.insert(lines, 'JJ: Lines starting with "JJ:" (like this one) will be removed.')
	table.insert(lines, footer)

	if refresh then
		terminal.store_cursor_position()
		terminal.close_terminal_buffer()
	end

	local applied = false
	require("jj.ui.editor").open_editor(lines, function(buf_lines)
		-- on_write runs on every :w, only apply once
		if applied then
			utils.notify("Already applied, close the editor.", vim.log.levels.WARN)
			return
		end
		applied = on_message(utils.extract_description_from_describe(buf_lines) or "")
	end, function()
		on_close(applied)
		if refresh then
			vim.schedule(function()
				refresh()
				terminal.restore_cursor_position()
			end)
		end
	end, require("jj.cmd.describe").editor_keymaps())
end

--- Squash after letting the user combine the descriptions in the description editor.
--- Writing the buffer runs the squash with the edited message, closing it without writing
--- cancels the squash.
--- @param cmd string[] The squash command, without `-u` nor a message
--- @param descriptions jj.cmd.squash.descriptions
--- @param what string What is squashed, for notifications (e.g. "`a` into `b`")
--- @param refresh fun()|nil Reopens the log once the editor closes
local function squash_in_description_editor(cmd, descriptions, what, refresh)
	open_combine_description_editor(
		descriptions.destination.description,
		vim.tbl_map(function(entry)
			return entry.description
		end, descriptions.sources),
		"JJ: Write to squash, close without writing to cancel.",
		function(message)
			local _, ok = runner.execute(
				vim.list_extend(vim.deepcopy(cmd), { "--message=" .. message }),
				"Error during squashing."
			)
			if ok then
				utils.notify(string.format("Squashed %s successfully", what), vim.log.levels.INFO)
			end
			return ok
		end,
		function(applied)
			if not applied then
				utils.notify(string.format("Cancelled squashing %s", what), vim.log.levels.WARN)
			end
		end,
		refresh
	)
end

--- After an interactive squash run with `-u`, combine the descriptions jj would have combined:
--- the ones of the sources the squash emptied (and so abandoned) with the destination's.
--- Sources that still exist keep their own description, like jj does.
--- @param descriptions jj.cmd.squash.descriptions Read before the squash
--- @param ignore_immut boolean Pass --ignore-immutable when describing the destination
--- @param op_before string|nil Operation before the squash
--- @param op_squash string|nil The squash's own operation, reverted when the editor is closed without writing
--- @param refresh fun()|nil Reopens the log once the editor closes
--- @return boolean opened Whether the editor opened (it reopens the log itself when closed)
local function combine_after_interactive_squash(descriptions, ignore_immut, op_before, op_squash, refresh)
	-- A squash never loses a description silently: when what it abandoned can't be told, undo it
	local function fail(reason, headline)
		local message = headline or ("Could not tell which squashed revisions were abandoned (" .. reason .. ")")
		if op_squash then
			local _, ok = runner.execute({ "jj", "op", "revert", op_squash }, "Failed to revert the squash")
			message = message .. (ok and ": the squash was reverted." or ": the squash could NOT be reverted.")
		else
			message = message .. ": the squash was kept without combining the descriptions."
		end
		utils.notify(message, vim.log.levels.ERROR)
		return false
	end

	-- Commit ids can't tell, a partial squash rewrites a source and so changes its commit id. A source's
	-- change id loses one revision exactly when a revision of it is abandoned, divergent or not
	local change_ids, entries_by_change = {}, {}
	for _, entry in ipairs(descriptions.sources) do
		if not entries_by_change[entry.change_id] then
			entries_by_change[entry.change_id] = {}
			table.insert(change_ids, entry.change_id)
		end
		table.insert(entries_by_change[entry.change_id], entry)
	end
	local after = utils.change_id_counts(change_ids)
	if not after then
		return fail("jj failed to read them")
	end

	local abandoned = {}
	for _, change_id in ipairs(change_ids) do
		local entries = entries_by_change[change_id]
		local lost = (descriptions.copies[change_id] or 1) - after[change_id]
		if lost >= #entries then
			for _, entry in ipairs(entries) do
				table.insert(abandoned, entry.description)
			end
		elseif lost > 0 then
			return fail(
				string.format("several divergent copies of %s were squashed but only some abandoned", change_id)
			)
		end
	end
	if #abandoned == 0 then
		-- Partial squash: every source kept its own description
		return false
	end

	local function describe_destination(message)
		-- The destination's change id can be divergent (jj describe refuses it): the rewritten destination is
		-- the one revision of that change that wasn't a copy before the squash
		local revset = string.format("change_id(%s)", descriptions.destination.change_id)
		if #descriptions.destination_siblings > 0 then
			revset = revset .. " ~ (" .. table.concat(descriptions.destination_siblings, " | ") .. ")"
		end
		local target_output, target_ok = runner.execute(
			{ "jj", "log", "--ignore-working-copy", "--no-graph", "-r", revset, "-T", 'commit_id ++ "\\n"', "--quiet" },
			"Failed to find the destination",
			nil,
			true
		)
		local targets = target_ok
				and target_output
				and vim.split(target_output, "\n", { plain = true, trimempty = true })
			or {}
		if #targets ~= 1 then
			utils.notify("Could not tell which revision is the destination after the squash.", vim.log.levels.ERROR)
			return false
		end
		local cmd = { "jj", "describe", "-r", targets[1], "--stdin" }
		if ignore_immut then
			table.insert(cmd, "--ignore-immutable")
		end
		local _, ok = runner.execute(cmd, "Failed to describe the destination", message)
		if ok and op_before and op_squash then
			if utils.current_operation_id(true) == op_squash then
				-- Fold the squash into this describe operation, so a single `jj undo` reverts both:
				-- abandoning the operations between op_before and the describe keeps the repo as is
				local _, folded = runner.execute(
					{ "jj", "op", "abandon", op_before .. "..@-" },
					"Failed to merge the squash and describe operations",
					nil,
					true
				)
				if not folded then
					utils.notify(
						"Could not merge the squash and describe operations: undo takes two steps.",
						vim.log.levels.WARN
					)
				end
			else
				-- Something else (a snapshot of file edits, a fetch...) happened in between: folding would
				-- swallow it, so keep the operations apart
				utils.notify(
					"Other operations ran meanwhile, so the squash and the description stay separate: undo takes two steps.",
					vim.log.levels.WARN
				)
			end
		end
		return ok
	end

	local destination = descriptions.destination.description
	if destination == "" and #abandoned == 1 then
		-- Only one description left, jj would have kept it without asking
		if not describe_destination(abandoned[1]) then
			-- The only description would be lost with the abandoned source: undo the squash
			fail(nil, "Could not set the destination's description")
		end
		return false
	end

	open_combine_description_editor(
		destination,
		abandoned,
		op_squash and "JJ: Write to set this description, close without writing to cancel the squash."
			or "JJ: Write to set this description, close without writing to keep the destination's.",
		function(message)
			local ok = describe_destination(message)
			if ok then
				utils.notify("Combined description set.", vim.log.levels.INFO)
			end
			return ok
		end,
		function(applied)
			if applied then
				return
			end
			-- The squash already happened: closing means "never mind", so undo all of it
			-- Revert only the squash's operation: unrelated ones that ran while the editor was open
			-- (file edits snapshotted, a fetch...) are kept
			if op_squash then
				local _, ok = runner.execute({ "jj", "op", "revert", op_squash }, "Failed to revert the squash")
				if ok then
					utils.notify("Squash cancelled and reverted.", vim.log.levels.INFO)
					return
				end
			end
			utils.notify("Kept the destination's description.", vim.log.levels.INFO)
		end,
		refresh
	)
	return true
end

--- The squash can only be undone when its editor is closed if the operation log could be read
--- @param needed boolean Whether an operation id was needed
--- @param op_id string|nil
local function warn_no_operation_id(needed, op_id)
	if needed and not op_id then
		utils.notify(
			"Could not read the operation log: closing the description editor will keep the squash.",
			vim.log.levels.WARN
		)
	end
end

--- @class jj.cmd.squash.run_opts
--- @field revision? string Revset squashed into its parent (`-r`, then `(revision)-` is the destination). Exclusive with `from`
--- @field from? string Revset of the sources (`-f`)
--- @field into? string Revset of the destination (`-t`), required with `from`
--- @field mode jj.cmd.squash.description_mode What happens to the descriptions, already resolved (ignored with `message`)
--- @field message? string Explicit description of the squashed revision, passed as `--message=`: nothing is read nor asked
--- @field interactive? boolean Pick the changes in a floating terminal (`--interactive`)
--- @field ignore_immutable? boolean Pass `--ignore-immutable`
--- @field what string What is squashed, for notifications and errors (e.g. "`a` into `b`")
--- @field messages jj.cmd.squash.messages
--- @field title? string Title of the interactive floating terminal
--- @field refresh? fun() Reopens the log. Without it the log is left alone (no terminal closed around the editor, nothing reloaded)
--- @field on_abort? fun() The squash could not even start (its descriptions can't be read)
--- @field on_editor? fun() Called right before the description editor of a non-interactive squash opens
--- @field on_success? fun(interactive: boolean) The squash command succeeded, before `refresh`
--- @field on_cancel? fun() The interactive squash was cancelled or failed

--- @class jj.cmd.squash.messages
--- @field start? string Notified when a non-interactive squash starts
--- @field success string Notified when the squash command succeeded
--- @field cancelled string Notified when the interactive squash was cancelled
--- @field error string Error title of a failed non-interactive squash

--- Squash revisions, deciding what happens to the descriptions without ever letting jj open its own
--- editor: reads the descriptions, picks `-u` or `--message=`, or asks in the plugin's description
--- editor. Interactive squashes run in a floating terminal and combine the descriptions afterwards.
--- @param opts jj.cmd.squash.run_opts
function M.run(opts)
	local description_mode = not opts.message and opts.mode or nil
	local interactive = opts.interactive
	local refresh = opts.refresh
	local messages = opts.messages
	local destination_revset = opts.revision and string.format("(%s)-", opts.revision) or opts.into
	local sources_revset = opts.revision or opts.from

	local cmd = { "jj", "squash" }
	if opts.revision then
		vim.list_extend(cmd, { "-r", opts.revision })
	else
		vim.list_extend(cmd, { "-f", opts.from })
	end
	if opts.ignore_immutable and opts.revision then
		table.insert(cmd, "--ignore-immutable")
	end
	if opts.message then
		table.insert(cmd, "--message=" .. opts.message)
	elseif description_mode == "destination" then
		-- Keep the destination's description, drop the squashed ones
		table.insert(cmd, "-u")
	end
	if opts.into then
		vim.list_extend(cmd, { "-t", opts.into })
	end
	if opts.ignore_immutable and not opts.revision then
		table.insert(cmd, "--ignore-immutable")
	end

	-- More than one description to combine: we ask for the result ourselves, in the
	-- description editor, so jj never opens its own
	local descriptions = nil
	if description_mode == "combine" then
		local reason
		-- Invariant: callers give either `revision` or both `from` and `into`, so both revsets are set
		descriptions, reason =
			get_squash_descriptions(sources_revset --[[@as string]], destination_revset --[[@as string]])
		if not descriptions then
			utils.notify(string.format("Cannot squash %s: %s", opts.what, reason), vim.log.levels.ERROR)
			if opts.on_abort then
				opts.on_abort()
			end
			return
		end
	end
	local combine_needed = descriptions ~= nil and descriptions.count > 1
	-- Interactive: we only know what got squashed afterwards, so jj is told to keep the destination's
	-- description (never its own editor) and the sources' ones are combined once it exits
	local combine_after = descriptions ~= nil and #descriptions.sources > 0
	if descriptions and not combine_needed and not interactive then
		vim.list_extend(cmd, squash_single_description_flags(descriptions))
	end

	if combine_needed and not interactive then
		if opts.on_editor then
			opts.on_editor()
		end
		-- combine_needed implies descriptions was read above
		squash_in_description_editor(cmd, descriptions --[[@as jj.cmd.squash.descriptions]], opts.what, refresh)
		return
	end

	if not interactive then
		-- Nothing to prompt for, run the command asynchronously
		if messages.start then
			utils.notify(messages.start, vim.log.levels.INFO)
		end
		runner.execute_async(cmd, function()
			utils.notify(messages.success, vim.log.levels.INFO)
			if opts.on_success then
				opts.on_success(false)
			end
			if refresh then
				refresh()
			end
		end, messages.error)
		return
	end

	-- jj prompts with its diff editor, so it needs a real terminal instead of an async job
	table.insert(cmd, "--interactive")
	-- Operation before the squash, to undo it if the combined description is cancelled
	local op_before, op_squash = nil, nil
	if descriptions then
		-- Keep jj quiet, the descriptions are combined once we know what was squashed
		table.insert(cmd, "-u")
		op_before = combine_after and utils.current_operation_id() or nil
		warn_no_operation_id(combine_after, op_before)
	end
	terminal.run_floating(cmd, nil, {
		title = opts.title,
		modifiable = true,
		keep_modifiable = true,
		interactive = true,
		on_exit = function(exit_code)
			if exit_code == 0 then
				utils.notify(messages.success, vim.log.levels.INFO)
				if opts.on_success then
					opts.on_success(true)
				end
				-- Read right away, before anything else can add an operation
				op_squash = combine_after and op_before and utils.current_operation_id() or nil
				-- Scheduled so the editor opens after the squash terminal is closed
				vim.schedule(function()
					if
						not (
							combine_after
							-- combine_after implies descriptions was read above
							and combine_after_interactive_squash(
								descriptions --[[@as jj.cmd.squash.descriptions]],
								opts.ignore_immutable,
								op_before,
								op_squash,
								refresh
							)
						) and refresh
					then
						refresh()
					end
				end)
			else
				utils.notify(messages.cancelled, vim.log.levels.WARN)
				if opts.on_cancel then
					opts.on_cancel()
				end
				-- Since we previously replaced the floating with the squash we actually want to re run the log cmd
				if refresh and require("jj").config.terminal.window.type == "floating" then
					vim.schedule(refresh)
				end
			end
		end,
	})
end

return M
