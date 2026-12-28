#!/usr/bin/env -S nvim -l

-- Simple test runner using Neovim's built-in features
-- Run with: nvim -l tests/run_tests.lua

-- Add lua directory to package path
package.path = package.path .. ";lua/?.lua;lua/?/init.lua"

-- Load the parser module
local parser = require("jj.core.parser")

local utils = require("jj.utils")
local jj_args = require("jj.core.args")

local tests_passed = 0
local tests_failed = 0
local failures = {}

local function assert_equals(expected, actual, msg)
	if expected ~= actual then
		error(
			string.format("%s\nExpected: %s\nGot: %s", msg or "Assertion failed", tostring(expected), tostring(actual))
		)
	end
end

local function assert_is_nil(value, msg)
	if value ~= nil then
		error(string.format("%s\nExpected: nil\nGot: %s", msg or "Assertion failed", tostring(value)))
	end
end

local function assert_table_equals(expected, actual, msg)
	if type(expected) ~= "table" or type(actual) ~= "table" then
		error(
			string.format("%s\nExpected table, got: %s and %s", msg or "Assertion failed", type(expected), type(actual))
		)
	end
	if not vim.deep_equal(expected, actual) then
		error(
			string.format(
				"%s\nExpected: %s\nGot: %s",
				msg or "Assertion failed",
				vim.inspect(expected),
				vim.inspect(actual)
			)
		)
	end
end

local function run_test(name, test_fn)
	local status, err = pcall(test_fn)
	if status then
		tests_passed = tests_passed + 1
		print(string.format("✓ %s", name))
	else
		tests_failed = tests_failed + 1
		print(string.format("✗ %s", name))
		table.insert(failures, { name = name, error = err })
	end
end

print("\n=== Running parser tests ===\n")

-- Test cases
run_test("args.split keeps quoted arguments together", function()
	assert_table_equals({ "split", "--message", "two words", "abc" }, jj_args.split('split --message "two words" abc'))
	assert_table_equals({ "split", "--message", "a b" }, jj_args.split("split --message 'a b'"))
	assert_table_equals({ "describe", "" }, jj_args.split('describe ""'))
	assert_table_equals({ "a", 'say "hi"' }, jj_args.split([[a "say \"hi\""]]))
	assert_table_equals({}, jj_args.split("   "))
end)

run_test("parses simple diamond symbol", function()
	local line = "◆ abc123 my commit message"
	assert_equals("abc123", parser.get_revset(line))
end)

run_test("parses simple circle symbol", function()
	local line = "○ def456 another commit"
	assert_equals("def456", parser.get_revset(line))
end)

run_test("parses simple @ symbol", function()
	local line = "@ def456 another commit"
	assert_equals("def456", parser.get_revset(line))
end)

run_test("parses conflict symbol", function()
	local line = "× ghi789 conflicted commit"
	assert_equals("ghi789", parser.get_revset(line))
end)

run_test("parses with leading whitespace", function()
	local line = "  ◆ jkl012 indented commit"
	assert_equals("jkl012", parser.get_revset(line))
end)

run_test("parses single branch with box drawing", function()
	local line = "│ ○ mno345 commit on branch"
	assert_equals("mno345", parser.get_revset(line))
end)

run_test("parses multiple branches", function()
	local line = "│ │ ◆ pqr678 commit with multiple branches"
	assert_equals("pqr678", parser.get_revset(line))
end)

run_test("parses complex graph with connectors", function()
	local line = "├─○ stu901 commit after merge"
	assert_equals("stu901", parser.get_revset(line))
end)

run_test("parses graph with multiple box chars", function()
	local line = "│ ├─◆ vwx234 complex branch"
	assert_equals("vwx234", parser.get_revset(line))
end)

run_test("parses ASCII @ symbol", function()
	local line = "@ yza567 current working copy"
	assert_equals("yza567", parser.get_revset(line))
end)

run_test("parses ASCII * symbol (git-style)", function()
	local line = "* bcd890 git style commit"
	assert_is_nil(parser.get_revset(line))
end)

run_test("parses ASCII graph with pipe", function()
	local line = "| * efg123 ascii branch"
	assert_is_nil(parser.get_revset(line))
end)

run_test("parses mixed ASCII graph", function()
	local line = "|\\  @ hij456 merge commit"
	assert_equals("hij456", parser.get_revset(line))
end)

run_test("parses @ not at top", function()
	local line = "│ @ klm789 current change in middle"
	assert_equals("klm789", parser.get_revset(line))
end)

run_test("parses @ with multiple branches", function()
	local line = "│ │ @ nop012 working copy on branch"
	assert_equals("nop012", parser.get_revset(line))
end)

run_test("parses @ after merge connector", function()
	local line = "├─@ qrs345 working copy after merge"
	assert_equals("qrs345", parser.get_revset(line))
end)

run_test("parses with various box drawing characters", function()
	local line = "╭─╮ ○ tuv678 fancy box"
	assert_equals("tuv678", parser.get_revset(line))
end)

run_test("parses deeply nested branches", function()
	local line = "│ │ │ │ ◆ wxy901 deeply nested"
	assert_equals("wxy901", parser.get_revset(line))
end)

run_test("parses revision with numbers and letters", function()
	local line = "◆ abc123def456 mixed alphanumeric"
	assert_equals("abc123def456", parser.get_revset(line))
end)

run_test("stops at first non-alphanumeric after revision", function()
	local line = "○ xyz789 this is the message"
	assert_equals("xyz789", parser.get_revset(line))
end)

run_test("parses with different line connector styles", function()
	local line = "┼─┤ ◆ zab234 cross connector"
	assert_equals("zab234", parser.get_revset(line))
end)

run_test("parses with curve connectors", function()
	local line = "╰─○ cde567 curve connector"
	assert_equals("cde567", parser.get_revset(line))
end)

run_test("parses with double line vertical ┃", function()
	local line = "┃ ◆ fgh890 double line vertical"
	assert_equals("fgh890", parser.get_revset(line))
end)

run_test("parses with light triple dash vertical ┆", function()
	local line = "┆ ○ ijk123 light triple dash"
	assert_equals("ijk123", parser.get_revset(line))
end)

run_test("parses with heavy triple dash vertical ┇", function()
	local line = "┇ ◆ lmn456 heavy triple dash"
	assert_equals("lmn456", parser.get_revset(line))
end)

run_test("parses with light quadruple dash vertical ┊", function()
	local line = "┊ ○ opq789 light quadruple dash"
	assert_equals("opq789", parser.get_revset(line))
end)

run_test("parses with heavy quadruple dash vertical ┋", function()
	local line = "┋ ◆ rst012 heavy quadruple dash"
	assert_equals("rst012", parser.get_revset(line))
end)

run_test("parses with top-left corner ┌", function()
	local line = "┌─○ uvw345 top left corner"
	assert_equals("uvw345", parser.get_revset(line))
end)

run_test("parses with top-right corner ┐", function()
	local line = "┐ ◆ xyz678 top right corner"
	assert_equals("xyz678", parser.get_revset(line))
end)

run_test("parses with bottom-left corner └", function()
	local line = "└─○ abc901 bottom left corner"
	assert_equals("abc901", parser.get_revset(line))
end)

run_test("parses with bottom-right corner ┘", function()
	local line = "┘ ◆ def234 bottom right corner"
	assert_equals("def234", parser.get_revset(line))
end)

run_test("parses with left tee ├", function()
	local line = "├ ○ ghi567 left tee"
	assert_equals("ghi567", parser.get_revset(line))
end)

run_test("parses with right tee ┤", function()
	local line = "┤ ◆ jkl890 right tee"
	assert_equals("jkl890", parser.get_revset(line))
end)

run_test("parses with top tee ┬", function()
	local line = "┬─○ mno123 top tee"
	assert_equals("mno123", parser.get_revset(line))
end)

run_test("parses with bottom tee ┴", function()
	local line = "┴─◆ pqr456 bottom tee"
	assert_equals("pqr456", parser.get_revset(line))
end)

run_test("parses with cross ┼", function()
	local line = "┼ ○ stu789 cross"
	assert_equals("stu789", parser.get_revset(line))
end)

run_test("parses with mixed special box chars", function()
	local line = "┃ ┆ ┇ ○ vwx012 mixed special"
	assert_equals("vwx012", parser.get_revset(line))
end)

run_test("parses with rounded corners", function()
	local line = "╭─╮ ╰─╯ ◆ yza345 rounded corners"
	assert_equals("yza345", parser.get_revset(line))
end)

run_test("returns nil for lines without revision", function()
	local line = "This is just a description line"
	assert_is_nil(parser.get_revset(line))
end)

run_test("returns nil for empty line", function()
	local line = ""
	assert_is_nil(parser.get_revset(line))
end)

run_test("returns nil for only graph characters", function()
	local line = "│ │ ├─"
	assert_is_nil(parser.get_revset(line))
end)

-- Regression tests for false positives with description lines
run_test("returns nil for description line 'go' (false positive)", function()
	local line = "│ │  go mod tidy"
	assert_is_nil(parser.get_revset(line))
end)

run_test("returns nil for description line 'Improve' (false positive)", function()
	local line = "│ │ │  Improve input validation and UX for repository"
	assert_is_nil(parser.get_revset(line))
end)

run_test("returns nil for description line 'Add' (false positive)", function()
	local line = "│ │ │  Add Makefile and performance docs"
	assert_is_nil(parser.get_revset(line))
end)

run_test("returns nil for description line starting with word (graph only)", function()
	local line = "├───  description text here"
	assert_is_nil(parser.get_revset(line))
end)

run_test("returns nil for line with only graph chars and text", function()
	local line = "│ │ │  commit message without symbol"
	assert_is_nil(parser.get_revset(line))
end)

run_test("still parses correctly when symbol is present", function()
	local line = "│ │ ◆  s some description"
	assert_equals("s", parser.get_revset(line))
end)

run_test("still parses correctly with box chars and symbol", function()
	local line = "├─○ go some description"
	assert_equals("go", parser.get_revset(line))
end)

run_test("still parses correctly with divergent change suffix /0", function()
	local line = "├─○ go/0 some description"
	assert_equals("go/0", parser.get_revset(line))
end)

-- Divergent changes tests
run_test("parses divergent change with /0", function()
	local line = "◆ abc123/0 first divergent copy"
	assert_equals("abc123/0", parser.get_revset(line))
end)

run_test("parses divergent change with /1", function()
	local line = "○  rs/1 lam@lamtrung.com 9 hours ago pr-83-1 6a7 (divergent)"
	assert_equals("rs/1", parser.get_revset(line))
end)

run_test("parses divergent change with /2", function()
	local line = "◆ ghi789/2 third divergent copy"
	assert_equals("ghi789/2", parser.get_revset(line))
end)

run_test("parses divergent change with higher number /10", function()
	local line = "○ jkl012/10 tenth divergent copy"
	assert_equals("jkl012/10", parser.get_revset(line))
end)

run_test("parses divergent change with graph chars", function()
	local line = "│ │ ◆ mno345/0 divergent on branch"
	assert_equals("mno345/0", parser.get_revset(line))
end)

run_test("parses divergent change with @ symbol", function()
	local line = "@ pqr678/1 working copy divergent"
	assert_equals("pqr678/1", parser.get_revset(line))
end)

run_test("parses divergent change with conflict symbol", function()
	local line = "× stu901/0 conflicted divergent"
	assert_equals("stu901/0", parser.get_revset(line))
end)

run_test("parses divergent change with merge connector", function()
	local line = "├─○ vwx234/2 divergent after merge"
	assert_equals("vwx234/2", parser.get_revset(line))
end)

run_test("parses divergent change deeply nested", function()
	local line = "│ │ │ │ ◆ yza567/0 deeply nested divergent"
	assert_equals("yza567/0", parser.get_revset(line))
end)

run_test("parses short revset with divergent suffix", function()
	local line = "○ a/0 single char divergent"
	assert_equals("a/0", parser.get_revset(line))
end)

run_test("parses divergent change at end of line", function()
	local line = "◆ bcd890/1"
	assert_equals("bcd890/1", parser.get_revset(line))
end)

print("\n=== Running parse_conflicted_files tests ===\n")

run_test("parse_conflicted_files: single file", function()
	assert_table_equals(
		{ { rel_path = "src/foo.rs", abs_path = "/repo/src/foo.rs" } },
		parser.parse_conflicted_files("src/foo.rs\0/repo/src/foo.rs\0")
	)
end)

run_test("parse_conflicted_files: multiple files", function()
	assert_table_equals({
		{ rel_path = "a.txt", abs_path = "/repo/a.txt" },
		{ rel_path = "b.txt", abs_path = "/repo/b.txt" },
	}, parser.parse_conflicted_files("a.txt\0/repo/a.txt\0b.txt\0/repo/b.txt\0"))
end)

run_test("parse_conflicted_files: paths with tabs and newlines", function()
	assert_table_equals(
		{ { rel_path = "weird\tname\n.txt", abs_path = "/repo/weird\tname\n.txt" } },
		parser.parse_conflicted_files("weird\tname\n.txt\0/repo/weird\tname\n.txt\0")
	)
end)

run_test("parse_conflicted_files: empty output yields empty list", function()
	assert_table_equals({}, parser.parse_conflicted_files(""))
end)

run_test("parse_conflicted_files: nil output yields empty list", function()
	assert_table_equals({}, parser.parse_conflicted_files(nil))
end)

print("\n=== Running scan_conflict_sections tests ===\n")

run_test("scan_conflict_sections: one entry per opening marker", function()
	local lines = {
		"line 1",
		"<<<<<<< Conflict 1 of 2",
		"%%%%%%%",
		">>>>>>>",
		"between",
		"<<<<<<< Conflict 2 of 2",
		">>>>>>>",
	}
	assert_table_equals({
		{
			file = "/abs/a.txt",
			rel_path = "a.txt",
			pos = { 2, 0 },
			text = "a.txt:2",
		},
		{
			file = "/abs/a.txt",
			rel_path = "a.txt",
			pos = { 6, 0 },
			text = "a.txt:6",
		},
	}, parser.scan_conflict_sections("a.txt", "/abs/a.txt", lines))
end)

run_test("scan_conflict_sections: no markers yields empty list", function()
	assert_table_equals({}, parser.scan_conflict_sections("a.txt", "/abs/a.txt", { "no", "markers", "here" }))
end)

run_test("scan_conflict_sections: empty file yields empty list", function()
	assert_table_equals({}, parser.scan_conflict_sections("a.txt", "/abs/a.txt", {}))
end)

print("\n=== Running parse_file_info_from_status_line tests ===\n")

run_test("status line: parses regular modified file", function()
	assert_table_equals(
		{ old_path = "src/main.rs", new_path = "src/main.rs", is_rename = false },
		parser.parse_file_info_from_status_line("M src/main.rs")
	)
end)

run_test("status line: parses top-level brace rename", function()
	assert_table_equals(
		{ old_path = "old.txt", new_path = "new.txt", is_rename = true },
		parser.parse_file_info_from_status_line("R {old.txt => new.txt}")
	)
end)

run_test("status line: parses rename with brace group at end", function()
	assert_table_equals(
		{ old_path = "dir/old.txt", new_path = "dir/new.txt", is_rename = true },
		parser.parse_file_info_from_status_line("R dir/{old.txt => new.txt}")
	)
end)

run_test("status line: parses rename with brace group mid-path", function()
	assert_table_equals(
		{
			old_path = "Business/OAuth/Exceptions/OAuth2RefreshTokenExpiredException.php",
			new_path = "Business/OAuth2/Exceptions/OAuth2RefreshTokenExpiredException.php",
			is_rename = true,
		},
		parser.parse_file_info_from_status_line(
			"R Business/{OAuth => OAuth2}/Exceptions/OAuth2RefreshTokenExpiredException.php"
		)
	)
end)

run_test("status line: parses rename with empty old side mid-path", function()
	assert_table_equals({
		old_path = "Business/Exceptions/Error.php",
		new_path = "Business/OAuth2/Sub/Exceptions/Error.php",
		is_rename = true,
	}, parser.parse_file_info_from_status_line("R Business/{ => OAuth2/Sub}/Exceptions/Error.php"))
end)

run_test("status line: parses rename with empty new side mid-path", function()
	assert_table_equals({
		old_path = "Business/OAuth/Exceptions/Error.php",
		new_path = "Business/Exceptions/Error.php",
		is_rename = true,
	}, parser.parse_file_info_from_status_line("R Business/{OAuth => }/Exceptions/Error.php"))
end)

run_test("status line: parses rename with empty side at top level", function()
	assert_table_equals(
		{ old_path = "a.txt", new_path = "dir/a.txt", is_rename = true },
		parser.parse_file_info_from_status_line("R { => dir}/a.txt")
	)
end)

run_test("status line: parses copied file with brace group", function()
	assert_table_equals(
		{ old_path = "dir/old.txt", new_path = "dir/new.txt", is_rename = true },
		parser.parse_file_info_from_status_line("C dir/{old.txt => new.txt}")
	)
end)

print("\n=== Running parse_default_cmd tests ===\n")

run_test("parse_default_cmd: parses config list array output", function()
	local output = '["log", "--no-pager", "--limit", "18"]'
	assert_table_equals({ "log", "--no-pager", "--limit", "18" }, parser.parse_json_command(output))
end)

run_test("parse_default_cmd: parses bare array (config get format)", function()
	local output = '["log", "--limit", "10"]'
	assert_table_equals({ "log", "--limit", "10" }, parser.parse_json_command(output))
end)

run_test("parse_default_cmd: parses bare string (config get format)", function()
	local output = '"log"'
	assert_table_equals({ "log" }, parser.parse_json_command(output))
end)

run_test("parse_default_cmd: parses unquoted string", function()
	local output = "log"
	assert_is_nil(parser.parse_json_command(output))
end)

run_test("parse_default_cmd: returns nil for empty string", function()
	assert_is_nil(parser.parse_json_command(""))
end)

run_test("parse_default_cmd: returns nil for nil", function()
	assert_is_nil(parser.parse_json_command(nil))
end)

print("\n=== Running parse_push_args tests ===\n")

local cmd = require("jj.cmd")

run_test("parse_push_args: parses bookmark and remote", function()
	local opts, err = cmd.parse_push_args({ "my-bookmark", "--remote", "origin" })
	assert_is_nil(err)
	assert_table_equals({ bookmark = "my-bookmark", remote = "origin" }, opts)
end)

run_test("parse_push_args: parses deleted flag", function()
	local opts, err = cmd.parse_push_args({ "--deleted" })
	assert_is_nil(err)
	assert_table_equals({ deleted = true }, opts)
end)

run_test("parse_push_args: allows remote before bookmark", function()
	local opts, err = cmd.parse_push_args({ "--remote", "origin", "my-bookmark" })
	assert_is_nil(err)
	assert_table_equals({ bookmark = "my-bookmark", remote = "origin" }, opts)
end)

run_test("parse_push_args: errors on missing remote value", function()
	local opts, err = cmd.parse_push_args({ "--remote" })
	assert_is_nil(opts)
	assert_equals("Missing remote name after --remote", err)
end)

run_test("parse_push_args: errors when remote value is another option", function()
	local opts, err = cmd.parse_push_args({ "--remote", "--deleted" })
	assert_is_nil(opts)
	assert_equals("Missing remote name after --remote", err)
end)

run_test("parse_push_args: errors on duplicate remotes", function()
	local opts, err = cmd.parse_push_args({ "--remote", "origin", "--remote", "upstream" })
	assert_is_nil(opts)
	assert_equals("Remote already set. Cannot specify multiple remotes.", err)
end)

run_test("parse_push_args: errors on multiple bookmarks", function()
	local opts, err = cmd.parse_push_args({ "bookmark-1", "bookmark-2" })
	assert_is_nil(opts)
	assert_equals("Only one bookmark can be provided", err)
end)

run_test("parse_push_args: errors on unknown option", function()
	local opts, err = cmd.parse_push_args({ "--foo" })
	assert_is_nil(opts)
	assert_equals("Unknown option: --foo", err)
end)

run_test("parse_push_args: errors on deleted with bookmark", function()
	local opts, err = cmd.parse_push_args({ "--deleted", "my-bookmark" })
	assert_is_nil(opts)
	assert_equals("Cannot specify both --deleted and a bookmark", err)
end)

print("\n=== Running build_log_cmd tests ===\n")

local log = require("jj.cmd.log")

run_test("build_log_cmd: raw_flags with --no-pager does not duplicate it", function()
	local cmd = log.build_log_cmd({ raw_flags = { "--no-pager", "--limit", "18" } })
	assert_table_equals({ "jj", "log", "--no-pager", "--limit", "18" }, cmd)
end)

run_test("build_log_cmd: raw_flags without --no-pager works normally", function()
	local cmd = log.build_log_cmd({ raw_flags = { "--limit", "18" } })
	assert_table_equals({ "jj", "log", "--no-pager", "--limit", "18" }, cmd)
end)

run_test("build_log_cmd: raw_flags that is only --no-pager", function()
	local cmd = log.build_log_cmd({ raw_flags = { "--no-pager" } })
	assert_table_equals({ "jj", "log", "--no-pager" }, cmd)
end)

run_test("build_log_cmd: structured opts with limit", function()
	local cmd = log.build_log_cmd({ limit = 10 })
	assert_table_equals({ "jj", "log", "--no-pager", "--limit", "10" }, cmd)
end)

run_test("build_log_cmd: structured opts with revisions", function()
	local cmd = log.build_log_cmd({ revisions = "main" })
	assert_table_equals({ "jj", "log", "--no-pager", "--revisions", "main" }, cmd)
end)

run_test("build_log_cmd: default opts produces valid command", function()
	local cmd = log.build_log_cmd({})
	assert_table_equals({ "jj", "log", "--no-pager" }, cmd)
end)

run_test("special mode keymaps: gj/gk stay mapped in rebase, squash and duplicate modes", function()
	local jj_cmd = require("jj.cmd")
	local orig_config = jj_cmd.config
	jj_cmd.config = vim.tbl_deep_extend("force", {}, jj_cmd.config or {}, {
		keymaps = { log = { select_next_revision = "gj", select_prev_revision = "gk" } },
	})
	local modes = { "rebase", "squash", "squash_interactive", "duplicate" }
	for _, mode in ipairs(modes) do
		local lhs = {}
		for _, km in ipairs(log.get_keymaps_for_mode(mode)) do
			lhs[km.lhs] = true
		end
		assert_equals(true, lhs["gj"] == true, mode .. " maps gj")
		assert_equals(true, lhs["gk"] == true, mode .. " maps gk")
	end
	jj_cmd.config = orig_config
end)

print("\n=== Running resolve arg parsing tests ===\n")

local cmd = require("jj.cmd")

run_test("parse_resolve_args: defaults to @", function()
	local opts, err = cmd.parse_resolve_args({})
	assert_is_nil(err)
	assert_table_equals({ rev = "@" }, opts)
end)

run_test("parse_resolve_args: parses revision, tool, external and filesets", function()
	local opts, err = cmd.parse_resolve_args({
		"-r",
		"abc123",
		"--tool",
		"mergiraf",
		"--external",
		"src/",
		"README.md",
	})
	assert_is_nil(err)
	assert_table_equals({
		rev = "abc123",
		external = true,
		args = { "--tool", "mergiraf" },
		filesets = { "src/", "README.md" },
	}, opts)
end)

run_test("parse_resolve_args: errors on unknown long option", function()
	local opts, err = cmd.parse_resolve_args({ "--summary", "src/" })
	assert_is_nil(opts)
	assert_equals("Unknown option: --summary", err)
end)

run_test("parse_resolve_args: errors on duplicate --tool", function()
	local opts, err = cmd.parse_resolve_args({ "--tool", "meld", "--tool", "mergiraf" })
	assert_is_nil(opts)
	assert_equals("Tool already set. Cannot specify multiple tools.", err)
end)

run_test("parse_resolve_args: errors on duplicate revision", function()
	local opts, err = cmd.parse_resolve_args({ "-r", "a", "--revision", "b" })
	assert_is_nil(opts)
	assert_equals("Revision already set. Cannot specify multiple revisions.", err)
end)

run_test("parse_resolve_args: errors on missing --tool value", function()
	local opts, err = cmd.parse_resolve_args({ "--tool" })
	assert_is_nil(opts)
	assert_equals("Missing value for --tool", err)
end)

run_test("resolve_with_strategies: applies strategies and keeps rev, filesets and flags", function()
	local resolve_mod = require("jj.cmd.resolve")
	local orig_resolve, orig_select = resolve_mod.resolve, vim.ui.select
	local orig_strategies = cmd.config.resolve_strategies
	local calls = {}
	resolve_mod.resolve = function(o)
		table.insert(calls, o)
	end
	vim.ui.select = function(items, _, on_choice)
		on_choice(items[2])
	end

	local base = { rev = "abc", filesets = { "src/" } }
	cmd.config.resolve_strategies = {}
	resolve_mod.resolve_with_strategies(vim.deepcopy(base))
	cmd.config.resolve_strategies = { { name = "a", args = { "--tool", "x" }, external = true } }
	resolve_mod.resolve_with_strategies(vim.deepcopy(base))
	cmd.config.resolve_strategies = { { name = "a" }, { name = "b", args = { "--tool", "y" } } }
	resolve_mod.resolve_with_strategies(vim.deepcopy(base))

	resolve_mod.resolve, vim.ui.select = orig_resolve, orig_select
	cmd.config.resolve_strategies = orig_strategies

	assert_equals(3, #calls)
	assert_equals("abc", calls[1].rev)
	assert_table_equals({ "src/" }, calls[1].filesets)
	assert_table_equals({ "--tool", "x" }, calls[2].args)
	assert_equals(true, calls[2].external)
	assert_equals("abc", calls[3].rev)
	assert_table_equals({ "--tool", "y" }, calls[3].args)
	assert_table_equals({ "src/" }, calls[3].filesets)
end)

run_test("parse_resolve_args: errors on missing -r/--revision value", function()
	local opts, err = cmd.parse_resolve_args({ "-r" })
	assert_is_nil(opts)
	assert_equals("Missing value for --revision/-r", err)
end)

run_test("extract_description_from_describe: nil lines yield nil", function()
	assert_is_nil(utils.extract_description_from_describe(nil))
	assert_is_nil(utils.extract_description_from_describe({ "JJ: comment", "" }))
	assert_equals("hello", utils.extract_description_from_describe({ "hello", "JJ: comment" }))
end)

local resolve = require("jj.cmd.resolve")

run_test("resolve: passes jj-quoted argv for external execution", function()
	local runner = require("jj.core.runner")
	local original_execute_argv_async = runner.execute_async
	local original_notify = utils.notify
	local original_ensure_jj = utils.ensure_jj

	local captured_cmd = nil
	runner.execute_async = function(cmd)
		captured_cmd = cmd
	end
	utils.notify = function() end
	utils.ensure_jj = function()
		return true
	end

	local ok, err = pcall(function()
		resolve.resolve({
			rev = "abc 123",
			args = { "--tool", "my tool" },
			filesets = { "dir with spaces/", "glob:*" },
			external = true,
		})
		assert_table_equals({
			"jj",
			"resolve",
			"--revision",
			"abc 123",
			"--tool",
			"my tool",
			jj_args.fileset("dir with spaces/"),
			jj_args.fileset("glob:*"),
		}, captured_cmd)
	end)

	runner.execute_async = original_execute_argv_async
	utils.notify = original_notify
	utils.ensure_jj = original_ensure_jj
	if not ok then
		error(err)
	end
end)

run_test("resolve: passes jj-quoted filesets for floating execution", function()
	local terminal = require("jj.ui.terminal")
	local original_run_floating = terminal.run_floating
	local original_notify = utils.notify
	local original_ensure_jj = utils.ensure_jj

	local captured_cmd = nil
	terminal.run_floating = function(cmd)
		captured_cmd = cmd
	end
	utils.notify = function() end
	utils.ensure_jj = function()
		return true
	end

	local ok, err = pcall(function()
		resolve.resolve({
			rev = "abc 123",
			args = { "--tool", "my tool" },
			filesets = { "dir with spaces/", "glob:*" },
		})
		assert_table_equals({
			"jj",
			"resolve",
			"--revision",
			"abc 123",
			"--tool",
			"my tool",
			jj_args.fileset("dir with spaces/"),
			jj_args.fileset("glob:*"),
		}, captured_cmd)
	end)

	terminal.run_floating = original_run_floating
	utils.notify = original_notify
	utils.ensure_jj = original_ensure_jj
	if not ok then
		error(err)
	end
end)

print("\n=== Running utils helper tests ===\n")

run_test("is_change_conflicted: returns true when jj reports conflict", function()
	local runner = require("jj.core.runner")
	local original_execute_argv = runner.execute

	runner.execute = function(argv, error_prefix, input, silent)
		assert_table_equals({ "jj", "log", "--no-graph", "-r", "abc123", "-T", "conflict", "--quiet" }, argv)
		assert_equals("Error checking if revset has conflicts", error_prefix)
		assert_is_nil(input)
		assert_equals(true, silent)
		return "true\n", true
	end

	local ok, err = pcall(function()
		assert_equals(true, utils.is_change_conflicted("abc123"))
	end)
	runner.execute = original_execute_argv
	if not ok then
		error(err)
	end
end)

run_test("is_change_conflicted: returns false when jj reports no conflict", function()
	local runner = require("jj.core.runner")
	local original_execute_argv = runner.execute

	runner.execute = function()
		return "false\n", true
	end

	local ok, err = pcall(function()
		assert_equals(false, utils.is_change_conflicted("abc123"))
	end)
	runner.execute = original_execute_argv
	if not ok then
		error(err)
	end
end)

run_test("is_change_conflicted: returns false when jj command fails", function()
	local runner = require("jj.core.runner")
	local original_execute_argv = runner.execute

	runner.execute = function()
		return nil, false
	end

	local ok, err = pcall(function()
		assert_equals(false, utils.is_change_conflicted("abc123"))
	end)
	runner.execute = original_execute_argv
	if not ok then
		error(err)
	end
end)

print("\n=== Running utils.parse_bookmark_names tests ===\n")

run_test("parse_bookmark_names: parses simple bookmark", function()
	local input = "main::true"
	assert_table_equals({ { name = "main", is_deleted = false } }, utils.parse_bookmark_names(input))
end)

run_test("parse_bookmark_names: parses multiple bookmarks", function()
	local input = "main::true feature-1::true feature-2::false"
	assert_table_equals({
		{ name = "main", is_deleted = false },
		{ name = "feature-1", is_deleted = false },
		{ name = "feature-2", is_deleted = true },
	}, utils.parse_bookmark_names(input))
end)

run_test("parse_bookmark_names: strips asterisks", function()
	local input = "main*::true feature-1*::true"
	assert_table_equals(
		{ { name = "main", is_deleted = false }, { name = "feature-1", is_deleted = false } },
		utils.parse_bookmark_names(input)
	)
end)

run_test("parse_bookmark_names: strips remote suffixes", function()
	local input = "main@origin::true feature-1@remote::false"
	assert_table_equals(
		{ { name = "main", is_deleted = false }, { name = "feature-1", is_deleted = true } },
		utils.parse_bookmark_names(input)
	)
end)

run_test("parse_bookmark_names: deduplicates bookmarks", function()
	local input = "main::true main@origin::true main*::true"
	assert_table_equals({ { name = "main", is_deleted = false } }, utils.parse_bookmark_names(input))
end)

run_test("parse_bookmark_names: handles mixed input", function()
	local input = "main*::true feature-1::true feature-1@origin::true feature-2*::false"
	assert_table_equals({
		{ name = "main", is_deleted = false },
		{ name = "feature-1", is_deleted = false },
		{ name = "feature-2", is_deleted = true },
	}, utils.parse_bookmark_names(input))
end)

run_test("parse_bookmark_names: handles empty input", function()
	assert_table_equals({}, utils.parse_bookmark_names(""))
end)

run_test("parse_bookmark_names: handles whitespace only", function()
	assert_table_equals({}, utils.parse_bookmark_names("   "))
end)

print("\n=== Running file encoding tests ===\n")

local jj_file = require("jj.file")

--- Hex-dump a string so assertion failures on binary data are readable.
local function hex(s)
	return (s:gsub(".", function(c)
		return string.format("%02x ", string.byte(c))
	end))
end

run_test("decode: utf-16le with BOM and dos endings", function()
	-- "a\r\nü\r\n" in utf-16le with BOM
	local raw = "\255\254a\0\r\0\n\0\252\0\r\0\n\0"
	local lines, had_eol, enc = jj_file._decode(raw)
	assert_table_equals({ "a", "\195\188" }, lines) -- "ü" in utf-8
	assert_equals(true, had_eol)
	assert_equals("utf-16le", enc.fenc)
	assert_equals(true, enc.bomb)
	assert_equals("dos", enc.ff)
	for _, line in ipairs(lines) do
		assert_is_nil(line:find("%z"), "line contains a NUL byte")
		assert_is_nil(line:find("\1"), "line contains a SOH byte")
	end
end)

run_test("decode: honors explicit enc for BOM-less utf-16le", function()
	local lines = jj_file._decode("h\0i\0", { fenc = "utf-16le", bomb = false, ff = "unix" })
	assert_table_equals({ "hi" }, lines)
end)

run_test("decode: roundtrip reproduces the bytes exactly", function()
	local fixtures = {
		["utf-16le bom"] = "\255\254h\0i\0\n\0\252\0",
		["utf-16be bom"] = "\254\255\0h\0i\0\n\0\252",
		["utf-16le bom + dos"] = "\255\254a\0\r\0\n\0b\0\r\0\n\0",
		["utf-8 bom"] = "\239\187\191hello\nworld\n",
		["plain dos"] = "a\r\nb\r\n",
		["mac"] = "a\rb\r",
		["no trailing newline"] = "a\nb",
		["empty file"] = "",
	}
	for name, raw in pairs(fixtures) do
		local lines, had_eol, enc = jj_file._decode(raw)
		if lines == nil then
			error(string.format("%s: decode failed: %s", name, tostring(had_eol)))
		end
		local encoded, err = jj_file._encode(lines, had_eol, enc)
		if encoded == nil then
			error(string.format("%s: encode failed: %s", name, tostring(err)))
		end
		assert_equals(hex(raw), hex(encoded), name)
	end
end)

print("\n=== Running get_file_content tests ===\n")

run_test("get_file_content: reads existing file content", function()
	local runner = require("jj.core.runner")
	local original = runner.execute_raw
	runner.execute_raw = function(cmd)
		assert_table_equals({ "jj", "file", "show", "-r", "abc123", jj_args.fileset("src/file.py") }, cmd)
		return "a\nb\n", true, ""
	end
	local ok_test, err = pcall(function()
		local lines, had_eol, ok, _, absent = jj_file.get_file_content("abc123", "src/file.py")
		assert_table_equals({ "a", "b" }, lines)
		assert_equals(true, had_eol)
		assert_equals(true, ok)
		assert_equals(false, absent)
	end)
	runner.execute_raw = original
	if not ok_test then
		error(err)
	end
end)

run_test("get_file_content: absent path in revision reports absent (not a read error)", function()
	local runner = require("jj.core.runner")
	local original = runner.execute_raw
	runner.execute_raw = function(cmd)
		assert_table_equals({ "jj", "file", "show", "-r", "abc123", jj_args.fileset("src/new_file.py") }, cmd)
		return nil, false, "Error: No such path: src/new_file.py\n"
	end
	local ok_test, err = pcall(function()
		local lines, had_eol, ok, _, absent = jj_file.get_file_content("abc123", "src/new_file.py")
		assert_table_equals({}, lines)
		assert_equals(false, had_eol)
		assert_equals(false, ok)
		assert_equals(true, absent)
	end)
	runner.execute_raw = original
	if not ok_test then
		error(err)
	end
end)

run_test("get_file_content: genuine read error returns failure without absent", function()
	local runner = require("jj.core.runner")
	local original = runner.execute_raw
	runner.execute_raw = function(cmd)
		assert_table_equals({ "jj", "file", "show", "-r", "nope", jj_args.fileset("src/file.py") }, cmd)
		return nil, false, "Error: Revision `nope` doesn't exist\n"
	end
	local ok_test, err = pcall(function()
		local _, _, ok, _, absent = jj_file.get_file_content("nope", "src/file.py")
		assert_equals(false, ok)
		assert_equals(false, absent)
	end)
	runner.execute_raw = original
	if not ok_test then
		error(err)
	end
end)

print("\n=== Running resolve_revision_id tests ===\n")

local function with_execute(fake, fn)
	local runner = require("jj.core.runner")
	local original = runner.execute
	local original_notify = utils.notify
	runner.execute = fake
	utils.notify = function() end
	local ok_test, err = pcall(fn)
	runner.execute = original
	utils.notify = original_notify
	if not ok_test then
		error(err)
	end
end

run_test("resolve_revision_id: uses a divergence-aware template", function()
	with_execute(function(cmd)
		assert_table_equals({
			"jj",
			"log",
			"--no-graph",
			"-r",
			"@--",
			"-T",
			'if(divergent, commit_id, change_id) ++ "\n"',
			"--quiet",
		}, cmd)
		return "428616b9c0ffee\n", true
	end, function()
		assert_equals("428616b9c0ffee", utils.resolve_revision_id("@--"))
	end)
end)

run_test("resolve_revision_id: returns nil for a multi-revision revset", function()
	with_execute(function()
		return "kopmqmqk\nvnwtpplv\n", true
	end, function()
		assert_is_nil(utils.resolve_revision_id("@ | @-"))
	end)
end)

run_test("resolve_revision_id: returns nil when jj fails", function()
	with_execute(function()
		return nil, false
	end, function()
		assert_is_nil(utils.resolve_revision_id("nope"))
	end)
end)

run_test("write_revision_file: refuses to write to a hidden commit", function()
	local jj_file = require("jj.file")
	local calls = {}
	with_execute(function(cmd)
		table.insert(calls, cmd)
		return "true\n", true
	end, function()
		jj_file.write_revision_file(0, "428616b9c0ffee", "src/file.py", false)
		assert_equals(1, #calls, "only the hidden check runs")
		assert_equals(true, vim.tbl_contains(calls[1], "hidden"), "the check asks for the hidden keyword")
	end)
end)

-- Window routing uses real Neovim windows rather than navigation history.
local window = require("jj.core.window")
local function window_test(name, fn)
	run_test("window routing: " .. name, function()
		vim.cmd("tabnew")
		local tab = vim.api.nvim_get_current_tabpage()
		local ok, err = pcall(fn)
		if vim.api.nvim_tabpage_is_valid(tab) then
			vim.api.nvim_set_current_tabpage(tab)
			vim.cmd("tabclose!")
		end
		if not ok then
			error(err)
		end
	end)
end

window_test("origin accessors read, store and clear without changing focus", function()
	local editor = vim.api.nvim_get_current_win()
	assert_equals(editor, window.get_origin())
	local _, view = require("jj.core.buffer").create_float({ enter = true })
	assert_equals(editor, window.get_origin())
	window.set_origin(view, nil)
	assert_is_nil(window.get_origin())
	window.set_origin(view, editor)
	assert_equals(editor, window.get_origin())
	assert_equals(view, vim.api.nvim_get_current_win())
	window.set_origin(view, -1)
	assert_equals(-1, window.get_origin(), "reader must not validate stored IDs")
end)

local function pinned_view(origin)
	vim.cmd("vnew")
	local win = vim.api.nvim_get_current_win()
	vim.wo.winfixbuf = true
	window.set_origin(vim.api.nvim_get_current_win(), origin)
	return win
end

window_test("prefers an existing file window over the origin", function()
	local origin = vim.api.nvim_get_current_win()
	vim.cmd("vnew")
	local target = vim.api.nvim_get_current_win()
	local path = vim.fn.tempname()
	vim.api.nvim_buf_set_name(0, path)
	pinned_view(origin)
	local count = #vim.api.nvim_tabpage_list_wins(0)
	assert_equals(target, window.enter(path))
	assert_equals(count, #vim.api.nvim_tabpage_list_wins(0))
end)

window_test("uses the origin even when another window was visited last", function()
	local origin = vim.api.nvim_get_current_win()
	vim.cmd("vnew")
	local other = vim.api.nvim_get_current_win()
	local view = pinned_view(origin)
	vim.api.nvim_set_current_win(other)
	vim.api.nvim_set_current_win(view)
	assert_equals(origin, window.enter())
end)

window_test("falls back to another editor when origin was closed", function()
	local origin = vim.api.nvim_get_current_win()
	vim.cmd("vnew")
	local other = vim.api.nvim_get_current_win()
	pinned_view(origin)
	vim.api.nvim_win_close(origin, true)
	assert_equals(other, window.enter())
end)

window_test("skips pinned, diff, help and floating windows", function()
	local editor = vim.api.nvim_get_current_win()
	local pinned = pinned_view(editor)
	vim.cmd("vnew")
	local diff_win = vim.api.nvim_get_current_win()
	vim.wo.diff = true
	vim.cmd("vnew")
	vim.bo.buftype = "help"
	local float = vim.api.nvim_open_win(vim.api.nvim_create_buf(false, true), true, {
		relative = "editor",
		width = 10,
		height = 3,
		row = 0,
		col = 0,
	})
	assert_equals(false, window.is_editor(pinned))
	assert_equals(false, window.is_editor(diff_win))
	assert_equals(false, window.is_editor(float))
	assert_equals(editor, window.enter())
end)

window_test("creates exactly one split when no editor is usable", function()
	vim.wo.winfixbuf = true
	local count = #vim.api.nvim_tabpage_list_wins(0)
	local target = window.enter()
	assert_equals(count + 1, #vim.api.nvim_tabpage_list_wins(0))
	assert_equals(true, window.is_editor(target))
	assert_equals(target, window.enter())
	assert_equals(count + 1, #vim.api.nvim_tabpage_list_wins(0))
end)

window_test("fallback from status creates a usable editor, not a status copy", function()
	local origin = vim.api.nvim_get_current_win()
	vim.cmd("vnew")
	local status_win = vim.api.nvim_get_current_win()
	local status_buf = vim.api.nvim_get_current_buf()
	vim.api.nvim_open_term(status_buf, {})
	vim.wo.winfixbuf = true
	window.set_origin(vim.api.nvim_get_current_win(), origin)
	vim.api.nvim_win_close(origin, true)

	local count = #vim.api.nvim_tabpage_list_wins(0)
	local target = window.enter("lua/jj/diff/native.lua")
	assert_equals(true, window.is_editor(target), "fallback must be ready for another routing pass")
	assert_equals(count + 1, #vim.api.nvim_tabpage_list_wins(0))
	assert_equals(target, window.enter("lua/jj/diff/native.lua"))
	assert_equals(count + 1, #vim.api.nvim_tabpage_list_wins(0), "native diff must not split again")
	local status_copies = 0
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if vim.api.nvim_win_get_buf(win) == status_buf then
			status_copies = status_copies + 1
		end
	end
	assert_equals(1, status_copies, "only the original status window should remain")
	assert_equals(status_buf, vim.api.nvim_win_get_buf(status_win))
end)

window_test("nested views inherit the originating editor", function()
	local origin = vim.api.nvim_get_current_win()
	local buffer = require("jj.core.buffer")
	local _, first = buffer.create({ split = "vertical", win_options = { winfixbuf = true } })
	assert_equals(origin, vim.w[first].jj_origin_win)
	local _, float = buffer.create_float({ enter = true, win_options = { winfixbuf = true } })
	assert_equals(origin, vim.w[float].jj_origin_win)
	local captured = window.get_origin()
	vim.api.nvim_win_close(float, true)
	assert_equals(origin, window.enter(nil, captured))
end)

window_test("tab views return to their originating editor tab", function()
	local origin = vim.api.nvim_get_current_win()
	local _, view = require("jj.core.buffer").create({
		split = "tab",
		win_options = { winfixbuf = true },
	})
	local view_tab = vim.api.nvim_get_current_tabpage()
	local ok, err = pcall(function()
		assert_equals(origin, vim.w[view].jj_origin_win)
		assert_equals(origin, window.enter())
	end)
	if vim.api.nvim_tabpage_is_valid(view_tab) then
		vim.api.nvim_set_current_tabpage(view_tab)
		vim.cmd("tabclose!")
	end
	if not ok then
		error(err)
	end
end)

window_test("current-buffer creation reuses origin rather than splitting", function()
	local origin = vim.api.nvim_get_current_win()
	pinned_view(origin)
	local count = #vim.api.nvim_tabpage_list_wins(0)
	local _, target = require("jj.core.buffer").create({ split = "current" })
	assert_equals(origin, target)
	assert_equals(count, #vim.api.nvim_tabpage_list_wins(0))
end)

-- Delay jj edit completion to exercise window changes while the command runs.
local function summary_edit_test(name, scenario)
	window_test("log summary edit " .. name, function()
		local runner = require("jj.core.runner")
		local terminal = require("jj.ui.terminal")
		local originals = {
			execute_async = runner.execute_async,
			is_change_immutable = utils.is_change_immutable,
			reload_changed_file_buffers = utils.reload_changed_file_buffers,
			notify = utils.notify,
			close_tooltip = terminal.close_tooltip,
			close_terminal_buffer = terminal.close_terminal_buffer,
			tooltip_buf = terminal.state.tooltip_buf,
		}
		local ok, err = pcall(function()
			local origin = vim.api.nvim_get_current_win()
			vim.cmd("vnew")
			local other = vim.api.nvim_get_current_win()
			local _, log_win = require("jj.core.buffer").create({
				split = "horizontal",
				win_options = { winfixbuf = true },
			})
			window.set_origin(log_win, origin)
			local tooltip_buf, tooltip_win = require("jj.core.buffer").create_float({
				enter = true,
				win_options = { winfixbuf = true },
			})
			terminal.state.tooltip_buf = tooltip_buf
			local path = vim.fn.tempname() .. " summary file.txt"
			vim.api.nvim_buf_set_lines(tooltip_buf, 0, -1, false, { "M " .. path })
			local callback
			local cmd
			runner.execute_async = function(args, on_success)
				cmd = args
				callback = on_success
			end
			utils.is_change_immutable = function()
				return false
			end
			utils.reload_changed_file_buffers = function() end
			utils.notify = function() end
			terminal.close_tooltip = function()
				vim.api.nvim_win_close(tooltip_win, true)
			end
			terminal.close_terminal_buffer = function()
				vim.api.nvim_win_close(log_win, true)
			end
			require("jj.cmd.log").handle_summary_edit("test-rev", false)
			assert_table_equals({ "jj", "edit", "test-rev" }, cmd)
			assert_equals("function", type(callback))
			scenario(origin, other, path, callback)
		end)
		runner.execute_async = originals.execute_async
		utils.is_change_immutable = originals.is_change_immutable
		utils.reload_changed_file_buffers = originals.reload_changed_file_buffers
		utils.notify = originals.notify
		terminal.close_tooltip = originals.close_tooltip
		terminal.close_terminal_buffer = originals.close_terminal_buffer
		terminal.state.tooltip_buf = originals.tooltip_buf
		if not ok then
			error(err)
		end
	end)
end

summary_edit_test("returns to captured origin after switching windows", function(origin, other, path, complete)
	vim.api.nvim_set_current_win(other)
	local other_buf = vim.api.nvim_win_get_buf(other)
	local count = #vim.api.nvim_tabpage_list_wins(0)
	complete()
	assert_equals(origin, vim.api.nvim_get_current_win())
	assert_equals(path, vim.api.nvim_buf_get_name(0))
	assert_equals(other_buf, vim.api.nvim_win_get_buf(other))
	assert_equals(count, #vim.api.nvim_tabpage_list_wins(0))
end)

summary_edit_test("falls back safely when origin closes during jj edit", function(origin, other, path, complete)
	vim.api.nvim_win_close(origin, true)
	vim.api.nvim_set_current_win(other)
	complete()
	assert_equals(other, vim.api.nvim_get_current_win())
	assert_equals(path, vim.api.nvim_buf_get_name(0))
	assert_equals(1, #vim.api.nvim_tabpage_list_wins(0))
end)

summary_edit_test("prefers a window already displaying the target", function(origin, other, path, complete)
	vim.api.nvim_set_current_win(other)
	vim.cmd("edit " .. vim.fn.fnameescape(path))
	vim.api.nvim_set_current_win(origin)
	local origin_buf = vim.api.nvim_win_get_buf(origin)
	complete()
	assert_equals(other, vim.api.nvim_get_current_win())
	assert_equals(origin_buf, vim.api.nvim_win_get_buf(origin))
end)

local function with_hidden(hidden, fn)
	local saved = vim.o.hidden
	vim.o.hidden = hidden
	local ok, err = pcall(fn)
	vim.o.hidden = saved
	if not ok then
		error(err)
	end
end

window_test("current-buffer creation preserves a modified origin with nohidden", function()
	with_hidden(false, function()
		local origin = vim.api.nvim_get_current_win()
		local source = vim.api.nvim_get_current_buf()
		vim.api.nvim_buf_set_lines(source, 0, -1, false, { "unsaved changes" })
		pinned_view(origin)
		local count = #vim.api.nvim_tabpage_list_wins(0)
		local _, target = require("jj.core.buffer").create({ split = "current" })
		assert_equals(count + 1, #vim.api.nvim_tabpage_list_wins(0))
		assert_equals(false, target == origin)
		assert_equals(source, vim.api.nvim_win_get_buf(origin))
		assert_equals(true, vim.bo[source].modified)
		assert_table_equals({ "unsaved changes" }, vim.api.nvim_buf_get_lines(source, 0, -1, false))
	end)
end)

window_test("current-buffer creation protects a modified current editor too", function()
	with_hidden(false, function()
		local origin = vim.api.nvim_get_current_win()
		local source = vim.api.nvim_get_current_buf()
		vim.api.nvim_buf_set_lines(source, 0, -1, false, { "unsaved" })
		local _, target = require("jj.core.buffer").create({ split = "current" })
		assert_equals(false, target == origin)
		assert_equals(source, vim.api.nvim_win_get_buf(origin))
		assert_equals(true, vim.bo[source].modified)
	end)
end)

window_test("modified origin can be reused when hidden is enabled", function()
	with_hidden(true, function()
		local origin = vim.api.nvim_get_current_win()
		local source = vim.api.nvim_get_current_buf()
		vim.api.nvim_buf_set_lines(source, 0, -1, false, { "unsaved" })
		pinned_view(origin)
		local count = #vim.api.nvim_tabpage_list_wins(0)
		local _, target = require("jj.core.buffer").create({ split = "current" })
		assert_equals(origin, target)
		assert_equals(count, #vim.api.nvim_tabpage_list_wins(0))
		assert_equals(true, vim.bo[source].modified)
	end)
end)

window_test("reuses a modified matching file even with nohidden", function()
	with_hidden(false, function()
		local origin = vim.api.nvim_get_current_win()
		local path = vim.fn.tempname()
		vim.api.nvim_buf_set_name(0, path)
		vim.api.nvim_buf_set_lines(0, 0, -1, false, { "unsaved" })
		pinned_view(origin)
		local count = #vim.api.nvim_tabpage_list_wins(0)
		assert_equals(origin, window.enter(path))
		assert_equals(count, #vim.api.nvim_tabpage_list_wins(0))
		assert_equals(true, vim.bo.modified)
	end)
end)

window_test("uses another safe editor before splitting for a modified origin", function()
	with_hidden(false, function()
		local origin = vim.api.nvim_get_current_win()
		vim.api.nvim_buf_set_lines(0, 0, -1, false, { "unsaved" })
		vim.cmd("vnew")
		local other = vim.api.nvim_get_current_win()
		pinned_view(origin)
		local count = #vim.api.nvim_tabpage_list_wins(0)
		assert_equals(other, window.enter())
		assert_equals(count, #vim.api.nvim_tabpage_list_wins(0))
	end)
end)

-- Exercise real external backend adapters; stub only their dependencies and UI commands.
for _, backend in ipairs({ "codediff", "diffview" }) do
	window_test("status leaves no editor split when launching " .. backend, function()
		local saved_jj = package.loaded.jj
		local saved_dependency = utils.has_dependency
		local saved_commit = utils.get_commit_id
		local saved_normalize = utils.normalize_relative_path
		local commands = backend == "codediff" and { "CodeDiff" } or { "DiffviewOpen", "DiffviewToggleFiles" }
		local ok, err = pcall(function()
			package.loaded.jj = {
				config = { terminal = { window = { type = "hsplit" } }, diff = { backend = backend } },
			}
			utils.has_dependency = function()
				return true
			end
			utils.get_commit_id = function()
				return "abc123"
			end
			utils.normalize_relative_path = function(path)
				return path
			end
			local launches = 0
			vim.api.nvim_create_user_command(commands[1], function()
				launches = launches + 1
				vim.cmd("tabnew")
			end, { nargs = "*" })
			if commands[2] then
				vim.api.nvim_create_user_command(commands[2], function() end, {})
			end
			require("jj.diff." .. backend)
			local status_tab = vim.api.nvim_get_current_tabpage()
			local status_win = vim.api.nvim_get_current_win()
			vim.api.nvim_buf_set_lines(0, 0, -1, false, { "M lua/jj/core/window.lua" })
			vim.wo.winfixbuf = true
			require("jj.cmd.status").handle_diff_file()
			assert_equals(1, launches)
			-- CodeDiff runs through nvim_win_call(), which may restore the
			-- caller's current tab after the command creates the diff tab.
			local tabs = vim.api.nvim_list_tabpages()
			local diff_tab = tabs[#tabs]
			assert_equals(false, diff_tab == status_tab)
			vim.api.nvim_set_current_tabpage(diff_tab)
			vim.cmd("tabclose!")
			assert_equals(false, vim.api.nvim_tabpage_is_valid(diff_tab))
			assert_table_equals({ status_win }, vim.api.nvim_tabpage_list_wins(status_tab))
		end)
		for _, command in ipairs(commands) do
			pcall(vim.api.nvim_del_user_command, command)
		end
		package.loaded.jj = saved_jj
		utils.has_dependency = saved_dependency
		utils.get_commit_id = saved_commit
		utils.normalize_relative_path = saved_normalize
		if not ok then
			error(err)
		end
	end)
end

-- Diffview's adapters read a history range from different flags.
for _, case in ipairs({
	{
		name = "the Jujutsu adapter",
		vcs = {
			get_adapter = function()
				return nil, { config_key = "jj" }
			end,
		},
		flag = "--revisions",
	},
	{
		name = "the Git adapter",
		vcs = {
			get_adapter = function()
				return nil, { config_key = "git" }
			end,
		},
		flag = "--range",
	},
	{ name = "no adapter", vcs = {
		get_adapter = function()
			return "not a repo", nil
		end,
	}, flag = "--range" },
	{
		name = "a failing adapter lookup",
		vcs = {
			get_adapter = function()
				error("lookup failed")
			end,
		},
		flag = "--range",
	},
	{ name = "a Diffview without get_adapter", vcs = {}, flag = "--range" },
}) do
	run_test("diffview: history passes the range in " .. case.flag .. " with " .. case.name, function()
		local saved_vcs = package.loaded["diffview.vcs"]
		local saved_dependency = utils.has_dependency
		local saved_commit = utils.get_commit_id
		local history_args
		local ok, err = pcall(function()
			package.loaded["diffview.vcs"] = case.vcs
			utils.has_dependency = function()
				return true
			end
			utils.get_commit_id = function(rev)
				return rev
			end
			vim.api.nvim_create_user_command("DiffviewFileHistory", function(command)
				history_args = command.args
			end, { nargs = "*" })
			require("jj.diff.diffview")
			require("jj.diff").diff_history_revisions({ left = "a", right = "b", backend = "diffview" })
			assert_equals(case.flag, history_args:match("^(%-%-%a+)="))
		end)
		pcall(vim.api.nvim_del_user_command, "DiffviewFileHistory")
		package.loaded["diffview.vcs"] = saved_vcs
		utils.has_dependency = saved_dependency
		utils.get_commit_id = saved_commit
		if not ok then
			error(err)
		end
	end)
end

window_test("native diff uses the captured origin after floating status closes", function()
	local terminal = require("jj.ui.terminal")
	local file = require("jj.file")
	local saved_jj = package.loaded.jj
	local saved_close = terminal.close_floating_buffer
	local saved_ensure = utils.ensure_jj
	local saved_resolve = utils.resolve_revision_id
	local saved_normalize = utils.normalize_relative_path
	local saved_content = file.get_file_content
	local ok, err = pcall(function()
		package.loaded.jj = {
			config = { terminal = { window = { type = "floating" } }, diff = { backend = "native" } },
		}
		utils.ensure_jj = function()
			return true
		end
		utils.resolve_revision_id = function()
			return "native-routing-test"
		end
		utils.normalize_relative_path = function(path)
			return path
		end
		file.get_file_content = function(_, _, enc)
			return { "old content" }, true, true, enc, false
		end
		require("jj.diff.native")
		local origin = vim.api.nvim_get_current_win()
		vim.cmd("vnew")
		local other = vim.api.nvim_get_current_win()
		local other_buf = vim.api.nvim_get_current_buf()
		vim.api.nvim_set_current_win(origin)
		local status_buf, status_win = require("jj.core.buffer").create_float({
			enter = true,
			win_options = { winfixbuf = true },
		})
		vim.api.nvim_buf_set_lines(status_buf, 0, -1, false, { "M lua/jj/core/window.lua" })
		terminal.close_floating_buffer = function()
			vim.api.nvim_win_close(status_win, true)
			vim.api.nvim_set_current_win(other)
		end
		require("jj.cmd.status").handle_diff_file()
		assert_equals(true, vim.wo[origin].diff)
		assert_equals(
			vim.fn.fnamemodify("lua/jj/core/window.lua", ":p"),
			vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(origin))
		)
		assert_equals(other_buf, vim.api.nvim_win_get_buf(other))
		assert_equals(false, vim.wo[other].diff)
		assert_equals(3, #vim.api.nvim_tabpage_list_wins(0), "two editor windows plus the revision side")
		vim.api.nvim_win_close(vim.api.nvim_get_current_win(), true)
		vim.wait(20)
		assert_equals(false, vim.wo[origin].diff)
	end)
	package.loaded.jj = saved_jj
	terminal.close_floating_buffer = saved_close
	utils.ensure_jj = saved_ensure
	utils.resolve_revision_id = saved_resolve
	utils.normalize_relative_path = saved_normalize
	file.get_file_content = saved_content
	if not ok then
		error(err)
	end
end)

run_test(":J diff with a range opens the diff without a notification", function()
	local terminal = require("jj.ui.terminal")
	local saved_jj = package.loaded.jj
	local saved_ensure = utils.ensure_jj
	local saved_notify = utils.notify
	local saved_floating = terminal.run_floating
	local commands, notifications = {}, {}
	local ok, err = pcall(function()
		package.loaded.jj = { config = { diff = { backend = "native" } } }
		utils.ensure_jj = function()
			return true
		end
		utils.notify = function(message)
			table.insert(notifications, message)
		end
		terminal.run_floating = function(cmd)
			table.insert(commands, cmd)
		end
		require("jj.diff.native")
		require("jj.cmd").j({ "diff", "base..target" })
		assert_table_equals({ { "jj", "diff", "-f", "base", "-t", "target", "--quiet", "--no-pager" } }, commands)
		assert_table_equals({}, notifications)
	end)
	package.loaded.jj = saved_jj
	utils.ensure_jj = saved_ensure
	utils.notify = saved_notify
	terminal.run_floating = saved_floating
	if not ok then
		error(err)
	end
end)

-- `left` is the base and `right` is the target in every backend and for every caller.
-- Run the real backends; capture only the commands that they would hand to jj or a plugin.
do
	local terminal = require("jj.ui.terminal")
	local diff = require("jj.diff")
	local ui_commands = { "DiffviewOpen", "DiffviewFileHistory", "CodeDiff" }

	local function with_backend(backend, callback)
		local saved_jj = package.loaded.jj
		local saved_dependency = utils.has_dependency
		local saved_commit = utils.get_commit_id
		local saved_current = utils.get_current_commit_id
		local saved_ensure = utils.ensure_jj
		local saved_notify = utils.notify
		local saved_floating = terminal.run_floating
		local commands = {}
		package.loaded.jj = { config = { diff = { backend = backend } } }
		utils.has_dependency = function()
			return true
		end
		utils.ensure_jj = function()
			return true
		end
		utils.get_commit_id = function(rev)
			return rev
		end
		utils.get_current_commit_id = function()
			return "working-copy"
		end
		utils.notify = function() end
		terminal.run_floating = function(cmd)
			table.insert(commands, table.concat(cmd, " "))
		end
		for _, name in ipairs(ui_commands) do
			vim.api.nvim_create_user_command(name, function(command)
				table.insert(commands, name .. " " .. command.args)
			end, { nargs = "*" })
		end
		require("jj.diff." .. backend)
		local ok, err = pcall(callback, commands)
		for _, name in ipairs(ui_commands) do
			vim.api.nvim_del_user_command(name)
		end
		package.loaded.jj = saved_jj
		utils.has_dependency = saved_dependency
		utils.get_commit_id = saved_commit
		utils.get_current_commit_id = saved_current
		utils.ensure_jj = saved_ensure
		utils.notify = saved_notify
		terminal.run_floating = saved_floating
		if not ok then
			error(err)
		end
	end

	-- Diffview and CodeDiff find the repository from Neovim's directory: point them at the
	-- scope when jj runs elsewhere, and leave their commands alone otherwise.
	for _, case in ipairs({
		{
			backend = "diffview",
			diff = "DiffviewOpen -C/other\\ repo base..target",
			history = "DiffviewFileHistory -C/other\\ repo --range=base..target",
		},
		{
			backend = "codediff",
			diff = "CodeDiff --repo /other\\ repo base target",
			history = "CodeDiff --repo /other\\ repo history base..target",
		},
	}) do
		run_test(case.backend .. ": opens the repository of the scope", function()
			local context = require("jj.core.context")
			with_backend(case.backend, function(commands)
				context.with("/other repo", diff.diff_revisions, { left = "base", right = "target" })
				context.with("/other repo", diff.diff_history_revisions, { left = "base", right = "target" })
				assert_table_equals({ case.diff, case.history }, commands)
			end)
		end)
	end

	-- Show a log of three revisions and select all of its lines.
	local function with_selected_log(log_opts, reversed, callback)
		local log = require("jj.cmd.log")
		local saved_buf = terminal.state.buf
		local saved_run = terminal.run
		local saved_open = terminal.is_log_buffer_open
		local saved_mode = vim.fn.mode
		local saved_line = vim.fn.line
		local buf = vim.api.nvim_create_buf(false, true)
		local lines = { "@ target newest", "○ middle", "○ base oldest" }
		if reversed then
			lines = { "○ base oldest", "○ middle", "@ target newest" }
		end
		terminal.run = function()
			vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
			terminal.state.buf = buf
			return buf
		end
		terminal.is_log_buffer_open = function()
			return false
		end
		vim.fn.mode = function()
			return "V"
		end
		vim.fn.line = function(mark)
			return mark == "v" and 1 or #lines
		end
		local ok, err = pcall(function()
			log.log(log_opts)
			callback(log)
		end)
		terminal.state.buf = saved_buf
		terminal.run = saved_run
		terminal.is_log_buffer_open = saved_open
		vim.fn.mode = saved_mode
		vim.fn.line = saved_line
		vim.api.nvim_buf_delete(buf, { force = true })
		if not ok then
			error(err)
		end
	end

	local expected = {
		native = {
			diff = "jj diff -f base -t target --quiet --no-pager",
			show = "jj show -r target --quiet --no-pager",
		},
		diffview = {
			diff = "DiffviewOpen base..target",
			show = "DiffviewOpen target-..target",
			history = "DiffviewFileHistory --range=base..target",
		},
		codediff = {
			diff = "CodeDiff base target",
			show = "CodeDiff target- target",
			history = "CodeDiff history base..target",
		},
	}
	local logs = {
		{ name = "a newest-first log", opts = {}, reversed = false },
		{ name = "a log with the reversed option", opts = { reversed = true }, reversed = true },
		{ name = "a log with a raw --reversed flag", opts = { raw_flags = { "--reversed" } }, reversed = true },
		{
			name = "a log of a fileset named --reversed",
			opts = { raw_flags = { "--", "--reversed" } },
			reversed = false,
		},
	}

	for _, backend in ipairs({ "native", "diffview", "codediff" }) do
		run_test(backend .. ": diff_revisions diffs from left to right", function()
			with_backend(backend, function(commands)
				diff.diff_revisions({ left = "base", right = "target" })
				assert_table_equals({ expected[backend].diff }, commands)
			end)
		end)

		run_test(backend .. ": :J diff base..target diffs from base to target", function()
			with_backend(backend, function(commands)
				require("jj.cmd").j({ "diff", "base..target" })
				assert_table_equals({ expected[backend].diff }, commands)
			end)
		end)

		run_test(backend .. ": show_revision still diffs a revision against its parent", function()
			with_backend(backend, function(commands)
				diff.show_revision({ rev = "target" })
				assert_table_equals({ expected[backend].show }, commands)
			end)
		end)

		for _, case in ipairs(logs) do
			run_test(backend .. ": a selection in " .. case.name .. " diffs from oldest to newest", function()
				with_backend(backend, function(commands)
					with_selected_log(case.opts, case.reversed, function(log)
						log.handle_log_diff()
						assert_table_equals({ expected[backend].diff }, commands)
					end)
				end)
			end)
		end
	end

	for _, backend in ipairs({ "diffview", "codediff" }) do
		run_test(backend .. ": diff_history_revisions shows the history from left to right", function()
			with_backend(backend, function(commands)
				diff.diff_history_revisions({ left = "base", right = "target" })
				assert_table_equals({ expected[backend].history }, commands)
			end)
		end)

		run_test(backend .. ": :J diff_history base..target shows the history from base to target", function()
			with_backend(backend, function(commands)
				require("jj.cmd").j({ "diff_history", "base..target" })
				assert_table_equals({ expected[backend].history }, commands)
			end)
		end)

		for _, case in ipairs(logs) do
			run_test(
				backend .. ": a selection in " .. case.name .. " shows the history from oldest to newest",
				function()
					with_backend(backend, function(commands)
						with_selected_log(case.opts, case.reversed, function(log)
							log.handle_log_history()
							assert_table_equals({ expected[backend].history }, commands)
						end)
					end)
				end
			)
		end
	end

	run_test("codediff: a target that is the working copy diffs against the files on disk", function()
		with_backend("codediff", function(commands)
			utils.get_current_commit_id = function()
				return "target"
			end
			diff.diff_revisions({ left = "base", right = "target" })
			assert_table_equals({ "CodeDiff base" }, commands)
		end)
	end)

	run_test(
		"a newest-first log that replaces a reversed log in the same buffer diffs from oldest to newest",
		function()
			with_backend("native", function(commands)
				with_selected_log({ reversed = true }, true, function(log)
					log.log({})
					vim.api.nvim_buf_set_lines(
						terminal.state.buf,
						0,
						-1,
						false,
						{ "@ target newest", "○ middle", "○ base oldest" }
					)
					log.handle_log_diff()
					assert_table_equals({ expected.native.diff }, commands)
				end)
			end)
		end
	)
end

-- Run in a separate Neovim: this failure requires the jj view to be the
-- last window in the entire editor, not just the last window in a test tab.
for _, cleanup in ipairs({ "close", "delete", "wipe" }) do
	run_test("pin cleanup: last status window is reusable after " .. cleanup, function()
		local script = vim.fn.tempname() .. ".lua"
		local source = [[
package.path = package.path .. ";lua/?.lua;lua/?/init.lua"
local buffer = require("jj.core.buffer")
local terminal = require("jj.ui.terminal")
local origin = vim.api.nvim_get_current_win()
local first = vim.api.nvim_get_current_buf()
vim.api.nvim_buf_set_name(first, vim.fn.tempname())
local second = vim.api.nvim_create_buf(true, false)
vim.api.nvim_buf_set_name(second, vim.fn.tempname())
local status, win = buffer.create({
	split = "horizontal",
	win_options = { winfixbuf = true },
})
vim.api.nvim_open_term(status, {})
assert(vim.wo[win].winfixbuf, "status should remain pinned while displayed")
vim.api.nvim_win_close(origin, true)
assert(#vim.api.nvim_list_wins() == 1)
local cleanup = ]] .. string.format("%q", cleanup) .. [[
if cleanup == "close" then
	terminal.state.buf = status
	terminal.close_terminal_buffer()
elseif cleanup == "delete" then
	vim.api.nvim_buf_delete(status, { force = true })
else
	vim.cmd("bwipeout! " .. status)
end
assert(#vim.api.nvim_list_wins() == 1)
assert(not vim.wo.winfixbuf, "jj pin leaked onto the replacement buffer")
local target = vim.api.nvim_get_current_buf() == first and second or first
vim.api.nvim_set_current_buf(target)
assert(vim.api.nvim_get_current_buf() == target, "normal buffer switching should work")
vim.cmd("qa!")
]]
		vim.fn.writefile(vim.split(source, "\n", { plain = true }), script)
		local result = vim.system({ vim.v.progpath, "--headless", "-u", "NONE", "-l", script }, { text = true }):wait()
		vim.fn.delete(script)
		assert_equals(0, result.code, result.stderr)
	end)
end

window_test("status opens cwd-relative path despite destination local cwd", function()
	local root = vim.fn.tempname()
	vim.fn.mkdir(root .. "/sub", "p")
	vim.fn.writefile({ "workspace file" }, root .. "/file.txt")
	vim.fn.writefile({ "wrong file" }, root .. "/sub/file.txt")
	local saved_root = utils.get_jj_root
	local saved_jj = package.loaded.jj
	local ok, err = pcall(function()
		utils.get_jj_root = function()
			return root
		end
		package.loaded.jj = { config = { terminal = { window = { type = "hsplit" } } } }
		local origin = vim.api.nvim_get_current_win()
		vim.cmd("lcd " .. vim.fn.fnameescape(root .. "/sub"))
		local _, status = require("jj.core.buffer").create({
			split = "horizontal",
			win_options = { winfixbuf = true },
		})
		vim.cmd("lcd " .. vim.fn.fnameescape(root))
		-- jj status ran in root: its buffer belongs to that scope
		require("jj.core.context").stamp(0, root)
		vim.api.nvim_buf_set_lines(0, 0, -1, false, { "M file.txt" })
		require("jj.cmd.status").handle_status_enter()
		assert_equals(origin, vim.api.nvim_get_current_win())
		assert_equals(root .. "/file.txt", vim.api.nvim_buf_get_name(0))
		assert_equals("workspace file", vim.api.nvim_buf_get_lines(0, 0, 1, false)[1])
		assert_equals(true, vim.api.nvim_win_is_valid(status))
	end)
	utils.get_jj_root = saved_root
	package.loaded.jj = saved_jj
	vim.fn.delete(root, "rf")
	if not ok then
		error(err)
	end
end)

-- jj renders paths relative to its invocation directory, including when that
-- directory is below the workspace root. Resolve before switching to the origin.
for _, action in ipairs({ "open", "diff" }) do
	for _, path in ipairs({ "lua/plugins/new file.lua", "../shared.lua" }) do
		window_test("status " .. action .. " resolves subdirectory path " .. path, function()
			local root = vim.fn.tempname()
			vim.fn.mkdir(root .. "/nvim/lua/plugins", "p")
			root = vim.uv.fs_realpath(root)
			local expected = vim.fs.normalize(root .. "/nvim/" .. path)
			vim.fn.writefile({ "correct file" }, expected)
			local saved_root = utils.get_jj_root
			local saved_jj = package.loaded.jj
			local diff = require("jj.diff")
			local saved_diff = diff.diff_current
			local ok, err = pcall(function()
				utils.get_jj_root = function()
					return root
				end
				package.loaded.jj = { config = { terminal = { window = { type = "hsplit" } } } }
				local origin = vim.api.nvim_get_current_win()
				vim.cmd("lcd " .. vim.fn.fnameescape(root))
				require("jj.core.buffer").create({
					split = "horizontal",
					win_options = { winfixbuf = true },
				})
				vim.cmd("lcd " .. vim.fn.fnameescape(root .. "/nvim"))
				-- jj status ran in nvim/: its buffer belongs to that scope
				require("jj.core.context").stamp(0, root .. "/nvim")
				vim.api.nvim_buf_set_lines(0, 0, -1, false, { "A " .. path })
				if action == "open" then
					require("jj.cmd.status").handle_status_enter()
					assert_equals(origin, vim.api.nvim_get_current_win())
					assert_equals(expected, vim.api.nvim_buf_get_name(0))
					assert_equals("correct file", vim.api.nvim_buf_get_lines(0, 0, 1, false)[1])
				else
					local captured
					diff.diff_current = function(opts)
						captured = opts
					end
					require("jj.cmd.status").handle_diff_file()
					assert_equals(expected, captured.path)
					assert_equals(origin, captured.origin_win)
				end
			end)
			utils.get_jj_root = saved_root
			package.loaded.jj = saved_jj
			diff.diff_current = saved_diff
			vim.fn.delete(root, "rf")
			if not ok then
				error(err)
			end
		end)
	end
end

-- Exercise both fetch entry points without contacting real remotes.
for _, entry in ipairs({
	{ module = "jj.cmd", method = "fetch" },
	{ module = "jj.cmd.log", method = "handle_log_fetch" },
}) do
	for _, scenario in ipairs({ "all", "remote", "cancel", "single", "empty", "closed" }) do
		run_test(entry.module .. " fetch " .. scenario, function()
			local cmd_module = require(entry.module)
			local runner = require("jj.core.runner")
			local terminal = require("jj.ui.terminal")
			local saved = {
				ensure_jj = utils.ensure_jj,
				get_remotes = utils.get_remotes,
				notify = utils.notify,
				select = vim.ui.select,
				execute_async = runner.execute_async,
				is_log_buffer_open = terminal.is_log_buffer_open,
				-- Both modules refresh the log through jj.cmd.log
				refresh = require("jj.cmd.log").refresh,
			}
			local ok, err = pcall(function()
				local remotes = {
					{ name = "origin", url = "https://example.com/origin" },
					{ name = "upstream", url = "https://example.com/upstream" },
				}
				if scenario == "single" then
					remotes = { remotes[1] }
				elseif scenario == "empty" then
					remotes = {}
				end
				local executed, refreshed, selected = nil, false, false
				local notifications = {}
				utils.ensure_jj = function()
					return true
				end
				utils.get_remotes = function()
					return remotes
				end
				utils.notify = function(message)
					table.insert(notifications, message)
				end
				terminal.is_log_buffer_open = function()
					return scenario ~= "closed"
				end
				require("jj.cmd.log").refresh = function()
					refreshed = true
				end
				runner.execute_async = function(cmd, callback)
					executed = cmd
					callback()
				end
				vim.ui.select = function(items, opts, callback)
					selected = true
					assert_equals(3, #items)
					assert_equals("origin (https://example.com/origin)", opts.format_item(items[1]))
					assert_equals("[All]", opts.format_item(items[3]))
					if scenario == "cancel" then
						callback(nil)
					elseif scenario == "remote" then
						callback(items[2])
					else
						callback(items[3])
					end
				end
				cmd_module[entry.method]()
				if scenario == "empty" or scenario == "cancel" then
					assert_is_nil(executed)
					assert_equals(false, refreshed)
					assert_equals(scenario == "cancel", selected)
				else
					local expected = { "jj", "git", "fetch" }
					if scenario == "remote" then
						vim.list_extend(expected, { "--remote", "upstream" })
					elseif scenario ~= "single" then
						table.insert(expected, "--all-remotes")
					end
					assert_table_equals(expected, executed)
					assert_equals(entry.module == "jj.cmd.log" or scenario ~= "closed", refreshed)
					if scenario ~= "single" then
						local target = scenario == "remote" and "upstream" or "all remotes"
						assert_equals("Successfully fetched from " .. target, notifications[#notifications])
					end
				end
			end)
			utils.ensure_jj = saved.ensure_jj
			utils.get_remotes = saved.get_remotes
			utils.notify = saved.notify
			vim.ui.select = saved.select
			runner.execute_async = saved.execute_async
			terminal.is_log_buffer_open = saved.is_log_buffer_open
			require("jj.cmd.log").refresh = saved.refresh
			if not ok then
				error(err)
			end
		end)
	end
end

print("\n=== Running terminal pager detection tests ===\n")

do
	local terminal = require("jj.ui.terminal")
	-- Inputs are the forms `jj config get ui.pager` prints, trailing newline included.
	local cases = {
		{ nil, true, "nil (unset)" },
		{ "", true, "empty string" },
		{ ":builtin\n", true, ":builtin" },
		{ "less -FRX\n", true, "less with args" },
		{ "/usr/bin/less\n", true, "absolute path to less" },
		{ "LESS.EXE\n", true, "Windows less.exe, upper case" },
		{ "more\n", true, "more" },
		{ "most\n", true, "most" },
		{ "cat\n", true, "cat" },
		{ '["less","-FRX"]\n', true, "array form with less" },
		{ '{command=["less","-R"],env={A="1"}}\n', true, "table form with less" },
		{ "delta\n", false, "delta" },
		{ "delta --paging=always\n", false, "delta with args" },
		{ '["delta","--paging=never"]\n', false, "array form with delta" },
		{ '{command=["bat","-p"],env={}}\n', false, "table form with bat" },
		{ "diff-so-fancy | less\n", false, "pipeline starting with a formatter" },
	}
	for _, case in ipairs(cases) do
		local input, expected, label = case[1], case[2], case[3]
		run_test("is_plain_pager: " .. label, function()
			assert_equals(expected, terminal.is_plain_pager(input), vim.inspect(input))
		end)
	end

	local window = { split_size = 0.5, floating_width = 0.8, floating_height = 0.8 }

	local function setup_with(value)
		local saved_notify = utils.notify
		local warnings = {}
		utils.notify = function(msg, level)
			table.insert(warnings, { msg = msg, level = level })
		end
		local ok, err = pcall(terminal.setup, { pager_override = value, window = vim.deepcopy(window) })
		utils.notify = saved_notify
		if not ok then
			error(err)
		end
		return warnings
	end

	run_test("terminal.setup: warns on an unknown pager_override value", function()
		local warnings = setup_with("always")
		assert_equals(1, #warnings)
		assert_equals(vim.log.levels.WARN, warnings[1].level)
		assert_equals(true, warnings[1].msg:find("terminal.pager_override", 1, true) ~= nil, warnings[1].msg)
	end)

	for _, value in ipairs({ "auto", true, false }) do
		run_test("terminal.setup: accepts pager_override = " .. vim.inspect(value), function()
			assert_equals(0, #setup_with(value))
		end)
	end
	setup_with("auto")
end

do
	local picker = require("jj.picker")

	run_test("picker.use_snacks: false when snacks = false", function()
		local saved = picker.config
		picker.config = { snacks = false }
		package.loaded["snacks"] = {}
		local result = picker.use_snacks()
		package.loaded["snacks"] = nil
		picker.config = saved
		assert_equals(false, result)
	end)

	run_test("picker.use_snacks: true when snacks.nvim is available", function()
		local saved = picker.config
		picker.config = { snacks = {} }
		package.loaded["snacks"] = {}
		local result = picker.use_snacks()
		package.loaded["snacks"] = nil
		picker.config = saved
		assert_equals(true, result)
	end)
end

-- Print summary
print("\n=== Running squash arg parsing tests ===\n")

run_test("parse_squash_args: no args gives empty options", function()
	local opts, err = cmd.parse_squash_args({})
	assert_is_nil(err)
	assert_table_equals({}, opts)
end)

run_test("parse_squash_args: combine and use-destination-message", function()
	local opts = cmd.parse_squash_args({ "--combine" })
	assert_table_equals({ combine = true }, opts)
	opts = cmd.parse_squash_args({ "-u" })
	assert_table_equals({ combine = false }, opts)
	opts = cmd.parse_squash_args({ "--use-destination-message" })
	assert_table_equals({ combine = false }, opts)
end)

run_test("parse_squash_args: message forms, allowing a leading dash", function()
	assert_table_equals({ message = "- bullet" }, cmd.parse_squash_args({ "-m", "- bullet" }))
	assert_table_equals({ message = "a b" }, cmd.parse_squash_args({ "--message", "a b" }))
	assert_table_equals({ message = "x=y" }, cmd.parse_squash_args({ "--message=x=y" }))
end)

run_test("parse_squash_args: message with interactive, like jj", function()
	assert_table_equals({ message = "- msg", interactive = true }, cmd.parse_squash_args({ "-i", "-m", "- msg" }))
end)

run_test("parse_squash_args: revisions, from (repeatable), into and flags", function()
	assert_table_equals({ revision = "abc" }, cmd.parse_squash_args({ "-r", "abc" }))
	assert_table_equals({ revision = "abc" }, cmd.parse_squash_args({ "--revision=abc" }))
	assert_table_equals(
		{ from = "a | b", into = "c", interactive = true, ignore_immutable = true, combine = true },
		cmd.parse_squash_args({ "-f", "a", "--from=b", "--to", "c", "-i", "--ignore-immutable", "--combine" })
	)
	assert_table_equals({ into = "c" }, cmd.parse_squash_args({ "--into=c" }))
end)

run_test("parse_squash_args: errors on conflicting flags", function()
	local cases = {
		{ "-r", "a", "-f", "b" },
		{ "-r", "a", "-t", "b" },
		{ "-m", "x", "--combine" },
		{ "-m", "x", "-u" },
		{ "--combine", "-u" },
		{ "-t", "a", "-t", "b" },
	}
	for _, args in ipairs(cases) do
		local opts, err = cmd.parse_squash_args(args)
		assert_is_nil(opts, table.concat(args, " "))
		assert_equals("string", type(err), table.concat(args, " "))
	end
end)

run_test("parse_squash_args: errors on unknown options, positionals and missing values", function()
	local opts, err = cmd.parse_squash_args({ "--bogus" })
	assert_is_nil(opts)
	assert_equals("Unknown option: --bogus", err)
	opts, err = cmd.parse_squash_args({ "-k" })
	assert_is_nil(opts)
	assert_equals("Unknown option: -k", err)
	opts, err = cmd.parse_squash_args({ "src/file" })
	assert_is_nil(opts)
	assert_equals("Unexpected argument: src/file (filesets are not supported)", err)
	opts, err = cmd.parse_squash_args({ "-f" })
	assert_is_nil(opts)
	assert_equals("Missing value for -f", err)
	opts, err = cmd.parse_squash_args({ "-t", "--combine" })
	assert_is_nil(opts)
	assert_equals("Missing value for -t", err)
end)

run_test("parse_squash_args: empty revset values are errors, empty message is allowed", function()
	for _, args in ipairs({
		{ "--from=" },
		{ "--into=" },
		{ "--to=" },
		{ "--revision=" },
		{ "-f", "a", "--from=" },
		{ "-t", "" },
	}) do
		local opts, err = cmd.parse_squash_args(args)
		assert_is_nil(opts)
		assert_equals("Missing value for " .. (args[#args - (args[#args] == "" and 1 or 0)]:match("^[^=]+")), err)
	end
	assert_table_equals({ message = "" }, cmd.parse_squash_args({ "--message=" }))
	assert_table_equals({ message = "" }, cmd.parse_squash_args({ "-m", "" }))
end)

run_test("log: a refresh keeps the options the open log was shown with", function()
	local log = require("jj.cmd.log")
	local terminal = require("jj.ui.terminal")
	local saved_run = terminal.run
	local saved_open = terminal.is_log_buffer_open
	local saved_store = terminal.store_cursor_position
	local saved_ensure = utils.ensure_jj
	local commands = {}
	local open = false
	terminal.run = function(cmd)
		table.insert(commands, table.concat(cmd, " "))
	end
	terminal.is_log_buffer_open = function()
		return open
	end
	terminal.store_cursor_position = function() end
	utils.ensure_jj = function()
		return true
	end
	local saved_buf = terminal.state.buf
	terminal.state.buf = vim.api.nvim_create_buf(false, true)
	local ok, err = pcall(function()
		log.log({ revisions = "all()" })
		open = true
		-- A refresh of the open log keeps its revset.
		log.refresh()
		-- Explicit options replace the remembered ones.
		log.log({ limit = 3 })
		log.refresh()
		-- Without options, the user asks for the default log, even with a log open.
		log.log({ revisions = "all()" })
		log.log()
		log.refresh()
		-- Without an open log, a refresh shows the default log.
		log.log({ revisions = "all()" })
		open = false
		log.refresh()
	end)
	terminal.run = saved_run
	terminal.is_log_buffer_open = saved_open
	terminal.store_cursor_position = saved_store
	utils.ensure_jj = saved_ensure
	vim.api.nvim_buf_delete(terminal.state.buf, { force = true })
	terminal.state.buf = saved_buf
	if not ok then
		error(err)
	end
	assert_table_equals({
		"jj log --no-pager --revisions all()",
		"jj log --no-pager --revisions all()",
		"jj log --no-pager --limit 3",
		"jj log --no-pager --limit 3",
		"jj log --no-pager --revisions all()",
		"jj log --no-pager",
		"jj log --no-pager",
		"jj log --no-pager --revisions all()",
		"jj log --no-pager",
	}, commands)
end)

run_test("terminal: a floating view keeps the log aside only when asked, and shows it again", function()
	local terminal = require("jj.ui.terminal")
	local state = terminal.state
	terminal.setup({ window = { type = "floating", floating_width = 0.8, floating_height = 0.8 } })

	local function show_log()
		terminal.run_floating({ "echo", "log" }, nil, { title = " JJ Log " })
		state.buf = state.floating_buf
		assert_equals(true, vim.wait(2000, function()
			return state.floating_buf_cmd == "log"
		end), "log rendered")
		return state.floating_buf
	end
	local function show_view(on_close)
		terminal.run_floating({ "echo", "show" }, nil, { on_close = on_close })
		assert_equals(true, vim.wait(2000, function()
			return state.floating_buf_cmd == "show"
		end), "view rendered")
	end

	-- Without a request, the view wipes the log as before.
	local log_buf = show_log()
	show_view()
	assert_equals(false, vim.api.nvim_buf_is_valid(log_buf), "log wiped without a request")
	terminal.close_floating_buffer()

	-- A request expires with the event loop iteration it was made in.
	log_buf = show_log()
	terminal.keep_log_on_replace()
	vim.wait(20)
	show_view()
	assert_equals(false, vim.api.nvim_buf_is_valid(log_buf), "log wiped after the request expired")
	terminal.close_floating_buffer()

	-- Asked right before, the view keeps the log aside and shows it again once closed.
	log_buf = show_log()
	terminal.keep_log_on_replace()
	local closed = false
	show_view(function()
		closed = true
		terminal.restore_parked_log()
	end)
	assert_equals(true, vim.api.nvim_buf_is_valid(log_buf), "log kept aside")
	assert_equals(0, #vim.fn.win_findbuf(log_buf), "log hidden while the view shows")
	assert_equals(true, terminal.has_parked_log(), "log parked")
	terminal.close_floating_buffer()
	assert_equals(true, vim.wait(1000, function()
		return closed
	end), "on_close ran")
	assert_equals(log_buf, state.floating_buf, "log is the floating view again")
	assert_equals(log_buf, state.buf, "log is the terminal buffer again")
	assert_equals("log", state.floating_buf_cmd, "log command restored")
	assert_equals(1, #vim.fn.win_findbuf(log_buf), "log shown in a window")
	assert_equals(false, terminal.has_parked_log(), "nothing parked anymore")

	-- Wiping a parked log leaves the view that replaced it alone.
	terminal.keep_log_on_replace()
	show_view()
	local view_buf = state.floating_buf
	terminal.discard_parked_log()
	assert_equals(false, vim.api.nvim_buf_is_valid(log_buf), "parked log wiped")
	assert_equals(view_buf, state.floating_buf, "view still the floating buffer")
	assert_equals("show", state.floating_buf_cmd, "view command kept")
	terminal.close_floating_buffer()
end)

run_test("log: leave_log comes back to the log as it was, or runs it again after a jj operation", function()
	local log = require("jj.cmd.log")
	local terminal = require("jj.ui.terminal")
	local runner = require("jj.core.runner")
	local saved = {
		is_log_buffer_open = terminal.is_log_buffer_open,
		keep_log_on_replace = terminal.keep_log_on_replace,
		restore_parked_log = terminal.restore_parked_log,
		discard_parked_log = terminal.discard_parked_log,
		has_floating_view = terminal.has_floating_view,
		store_cursor_position = terminal.store_cursor_position,
		run = terminal.run,
		execute = runner.execute,
		ensure_jj = utils.ensure_jj,
		buf = terminal.state.buf,
		cursor = terminal.state.cursor_restore_pos,
	}
	local operation = "op1"
	local open, restorable, floating = true, false, false
	local calls = {}
	terminal.is_log_buffer_open = function()
		return open
	end
	terminal.keep_log_on_replace = function()
		table.insert(calls, "keep")
	end
	terminal.restore_parked_log = function()
		table.insert(calls, "restore")
		return restorable
	end
	terminal.discard_parked_log = function() end
	terminal.has_floating_view = function()
		return floating
	end
	terminal.store_cursor_position = function() end
	terminal.run = function(cmd)
		table.insert(calls, table.concat(cmd, " "))
	end
	runner.execute = function()
		return operation .. "\n", true
	end
	utils.ensure_jj = function()
		return true
	end
	local buf = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "a", "b", "c" })
	vim.api.nvim_win_set_buf(0, buf)
	vim.api.nvim_win_set_cursor(0, { 2, 0 })
	terminal.state.buf = buf

	local ok, err = pcall(function()
		log.log({ revisions = "all()" })
		calls = {}

		-- No jj operation, the parked log shows again: nothing runs.
		restorable = true
		local back = log.leave_log()
		open = false
		back()
		back()
		assert_table_equals({ "keep", "restore" }, calls, "restored once")

		-- No jj operation and the log still shows: nothing runs.
		open, restorable, calls = true, false, {}
		log.leave_log()()
		assert_table_equals({ "keep", "restore" }, calls, "left alone")

		-- No jj operation, but another view took the place: nothing runs.
		back = log.leave_log()
		open, floating, calls = false, true, {}
		back()
		assert_table_equals({ "restore" }, calls, "other view left alone")

		-- No jj operation and the log was closed (an editor): the same log runs again.
		open, floating = true, false
		back = log.leave_log()
		open, calls = false, {}
		back()
		assert_table_equals({ "restore", "jj log --no-pager --revisions all()" }, calls, "log closed")
		assert_table_equals({ 2, 0 }, terminal.state.cursor_restore_pos, "cursor restored")

		-- A jj operation happened: the same log runs again, without trying to show the old one.
		open = true
		back = log.leave_log()
		operation, calls = "op2", {}
		back()
		assert_table_equals({ "jj log --no-pager --revisions all()" }, calls, "outdated log runs again")

		-- Without an open log, coming back does nothing.
		open, calls = false, {}
		log.leave_log()()
		assert_table_equals({}, calls, "no log")
	end)
	for k, v in pairs(saved) do
		if k == "execute" then
			runner.execute = v
		elseif k == "ensure_jj" then
			utils.ensure_jj = v
		elseif k == "buf" then
			terminal.state.buf = v
		elseif k == "cursor" then
			terminal.state.cursor_restore_pos = v
		else
			terminal[k] = v
		end
	end
	vim.api.nvim_buf_delete(buf, { force = true })
	if not ok then
		error(err)
	end
end)

run_test("diff native: show and diff views call on_close back", function()
	local terminal = require("jj.ui.terminal")
	local saved_floating = terminal.run_floating
	local saved_jj = package.loaded.jj
	local received = {}
	package.loaded.jj = { config = { diff = { backend = "native" } } }
	terminal.run_floating = function(cmd, _, float_opts)
		table.insert(received, { cmd = cmd[2], on_close = float_opts and float_opts.on_close })
	end
	local ok, err = pcall(function()
		require("jj.diff.native")
		local diff = require("jj.diff")
		local back = function() end
		diff.show_revision({ rev = "abc", on_close = back })
		diff.diff_revisions({ left = "a", right = "b", on_close = back })
		diff.show_revision({ rev = "abc" })
		assert_equals("show", received[1].cmd)
		assert_equals(back, received[1].on_close)
		assert_equals("diff", received[2].cmd)
		assert_equals(back, received[2].on_close)
		assert_is_nil(received[3].on_close)
	end)
	terminal.run_floating = saved_floating
	package.loaded.jj = saved_jj
	if not ok then
		error(err)
	end
end)

print("\n=== Running context tests ===\n")

run_test("context: resolve makes directories absolute and rejects the rest", function()
	local context = require("jj.core.context")
	local dir = vim.fn.tempname()
	vim.fn.mkdir(dir .. "/with space", "p")
	local abs = vim.fs.normalize(dir)
	assert_equals(abs .. "/with space", context.resolve("with space", dir))
	assert_equals(abs, context.resolve(dir .. "/with space/.."))
	local missing, err = context.resolve("missing", dir)
	assert_is_nil(missing)
	assert_equals(true, err:find("does not exist", 1, true) ~= nil)
	vim.fn.writefile({}, dir .. "/file")
	local file, file_err = context.resolve("file", dir)
	assert_is_nil(file)
	assert_equals(true, file_err:find("Not a directory", 1, true) ~= nil)
end)

run_test("context: with sets the scope while its function runs, even when it fails", function()
	local context = require("jj.core.context")
	local outside = context.cwd()
	local inner, sum = context.with("/scope", function(a, b)
		return context.cwd(), a + b
	end, 1, 2)
	assert_equals("/scope", inner)
	assert_equals(3, sum)
	assert_equals(outside, context.cwd())
	local ok = pcall(context.with, "/scope", function()
		error("boom")
	end)
	assert_equals(false, ok)
	assert_equals(outside, context.cwd())
end)

run_test("context: bind keeps the scope of when it was called", function()
	local context = require("jj.core.context")
	local later = context.with("/scope", function()
		return context.bind(function()
			return context.cwd()
		end)
	end)
	assert_equals("/scope", later())
	-- Without a scope, it keeps Neovim's directory of when it was called
	local unscoped = context.bind(function()
		return context.cwd()
	end)
	local saved = vim.uv.cwd()
	local other = vim.fn.tempname()
	vim.fn.mkdir(other, "p")
	vim.cmd.cd(other)
	local got = unscoped()
	vim.cmd.cd(saved)
	assert_equals(vim.fs.normalize(saved), got)
end)

run_test("context: buffers keep the scope they were stamped with", function()
	local context = require("jj.core.context")
	local buf = vim.api.nvim_create_buf(false, true)
	context.with("/scope", context.stamp, buf)
	assert_equals("/scope", context.of_buffer(buf))
	vim.api.nvim_buf_call(buf, function()
		assert_equals("/scope", context.cwd())
		-- An explicit scope wins over the buffer's
		assert_equals("/other", context.with("/other", context.cwd))
	end)
	vim.api.nvim_buf_delete(buf, { force = true })
	assert_is_nil(context.of_buffer(buf))
end)

run_test("context: the runner starts commands in the scope, and its callbacks keep it", function()
	local context = require("jj.core.context")
	local runner = require("jj.core.runner")
	local dir = context.resolve(vim.fn.tempname() .. "/..") --[[@as string]]
	local real = vim.uv.fs_realpath(dir)
	local out = context.with(dir, runner.execute, { "pwd", "-P" })
	assert_equals(real, vim.trim(out))
	local raw = context.with(dir, runner.execute_raw, { "pwd", "-P" })
	assert_equals(real, vim.trim(raw))
	local seen
	context.with(dir, runner.execute_async, { "pwd" }, function()
		seen = context.cwd()
	end)
	vim.wait(2000, function()
		return seen ~= nil
	end)
	assert_equals(dir, seen)
end)

run_test("context: keymaps of a plugin buffer run in its scope", function()
	local context = require("jj.core.context")
	local buffer = require("jj.core.buffer")
	local buf = vim.api.nvim_create_buf(false, true)
	context.stamp(buf, "/scope")
	local seen
	buffer.set_keymaps(buf, {
		{
			lhs = "<F9>",
			rhs = function()
				-- Leave the buffer first: the handler keeps the scope it was pressed in
				vim.cmd("enew")
				seen = context.cwd()
			end,
		},
	})
	vim.api.nvim_set_current_buf(buf)
	vim.fn.maparg("<F9>", "n", false, true).callback()
	assert_equals("/scope", seen)
	vim.api.nvim_buf_delete(buf, { force = true })
end)

run_test("context: prompt answers run in the scope the prompt was opened in", function()
	local context = require("jj.core.context")
	local saved_select = vim.ui.select
	local pending
	vim.ui.select = function(_, _, on_choice)
		pending = on_choice
	end
	local seen
	local ok, err = pcall(function()
		context.with("/scope", utils.with_confirmation, true, "do it", function()
			seen = context.cwd()
		end)
		-- The answer comes once the scope that opened the prompt is gone
		pending("Yes")
	end)
	vim.ui.select = saved_select
	if not ok then
		error(err)
	end
	assert_equals("/scope", seen)
end)

run_test("context: the snacks status picker opens files of the scope", function()
	local context = require("jj.core.context")
	local runner = require("jj.core.runner")
	local picker = require("jj.picker")
	local saved_execute, saved_config, saved_snacks = runner.execute, picker.config, package.loaded["snacks"]
	local items
	runner.execute = function()
		return "M sub/a.txt\n", true
	end
	picker.config = { snacks = {} }
	package.loaded["snacks"] = {
		picker = {
			pick = function(opts)
				items = opts.items
			end,
		},
	}
	local ok, err = pcall(context.with, "/scope", picker.status)
	runner.execute, picker.config, package.loaded["snacks"] = saved_execute, saved_config, saved_snacks
	assert(ok, err)
	assert_equals("sub/a.txt", items[1].file)
	assert_equals("/scope", items[1].cwd)
end)

run_test("context: paths jj prints resolve against the scope", function()
	local context = require("jj.core.context")
	local dir = vim.fs.normalize(vim.fn.tempname())
	vim.fn.mkdir(dir .. "/sub", "p")
	assert_equals(dir .. "/sub/a.txt", context.with(dir, utils.resolve_cwd_path, "sub/a.txt"))
	assert_equals(dir .. "/a.txt", context.with(dir .. "/sub", utils.resolve_cwd_path, "../a.txt"))
	assert_equals("sub/a.txt", context.with(dir, utils.normalize_relative_path, dir .. "/sub/a.txt"))
	-- The scope spelled through a symlink still matches
	local real = vim.uv.fs_realpath(dir)
	assert_equals("sub/a.txt", context.with(dir, utils.normalize_relative_path, real .. "/sub/a.txt"))
	local outside, err = context.with(dir .. "/sub", utils.normalize_relative_path, dir .. "/a.txt")
	assert_is_nil(outside)
	assert_equals(true, err:find("outside", 1, true) ~= nil)
end)

--- Run `fn` with Neovim in `repo-a`, next to `repo-b`, both holding `sub/x.txt`. Only their
--- `.jj` directories exist, unless `real` creates them with jj.
local function with_two_repos(real, fn)
	local saved = vim.uv.cwd() --[[@as string]]
	local dir = vim.fn.tempname()
	for _, name in ipairs({ "repo-a", "repo-b" }) do
		vim.fn.mkdir(dir .. "/" .. name .. "/sub", "p")
		vim.fn.writefile({ name }, dir .. "/" .. name .. "/sub/x.txt")
	end
	-- Neovim reports its directory as a real path (/private/var on macOS)
	dir = vim.fs.normalize(vim.uv.fs_realpath(dir) --[[@as string]])
	for _, name in ipairs({ "repo-a", "repo-b" }) do
		local repo = dir .. "/" .. name
		if real then
			vim.system({ "jj", "git", "init", repo }):wait()
			vim.system({ "jj", "commit", "-m", "commit of " .. name }, { cwd = repo }):wait()
		else
			vim.fn.mkdir(repo .. "/.jj")
		end
	end
	vim.cmd.cd(dir .. "/repo-a")
	local ok, err = pcall(fn, dir)
	vim.cmd("silent! only!")
	vim.cmd("enew!")
	vim.cmd.cd(saved)
	vim.fn.delete(dir, "rf")
	if not ok then
		error(err)
	end
end

run_test("context: an action starts in the repository of the current file", function()
	local context = require("jj.core.context")
	with_two_repos(false, function(dir)
		local a, b = dir .. "/repo-a", dir .. "/repo-b"
		vim.cmd.edit(b .. "/sub/x.txt")
		assert_equals(b, context.start())
		-- Only when it starts: the scope itself does not follow the file
		assert_equals(a, context.cwd())
		-- A file not written yet, also in a directory to create
		vim.cmd.edit(b .. "/sub/new/file.txt")
		assert_equals(b, context.start())
		vim.cmd.edit(b .. "/sub/$id.txt")
		assert_equals(b, context.start())
		-- The nearest workspace, even inside Neovim's. A `.jj` file is not one.
		vim.fn.mkdir(a .. "/vendor/lib/.jj", "p")
		vim.fn.writefile({}, a .. "/vendor/.jj")
		vim.cmd.edit(a .. "/vendor/lib/y.txt")
		assert_equals(a .. "/vendor/lib", context.start())
		vim.cmd.edit(a .. "/vendor/y.txt")
		assert_equals(a, context.start())
		-- Neovim outside of any repository
		vim.cmd.cd(dir)
		vim.cmd.edit(b .. "/sub/x.txt")
		assert_equals(b, context.start())
	end)
end)

run_test("context: an action starts at the root of the workspace, also from a subdirectory", function()
	local context = require("jj.core.context")
	with_two_repos(false, function(dir)
		local a = dir .. "/repo-a"
		vim.cmd.cd(a .. "/sub")
		vim.cmd.edit(a .. "/sub/x.txt")
		assert_equals(a, context.start())
		-- Without a file, the workspace of Neovim's directory
		vim.cmd("enew")
		assert_equals(a, context.start())
		-- An explicit directory too
		assert_equals(a, utils.resolve_scope(a .. "/sub"))
		-- Through a symlink, the root jj prints: the real one
		vim.uv.fs_symlink(a, dir .. "/link")
		vim.cmd.cd(dir .. "/repo-b")
		vim.cmd.edit(dir .. "/link/sub/x.txt")
		assert_equals(a, context.start())
		-- Files opened through it are still found from there
		assert_equals("sub/x.txt", context.with(a, utils.normalize_relative_path, "%"))
	end)
end)

run_test("context: an action starts in Neovim's directory without a file in a workspace", function()
	local context = require("jj.core.context")
	with_two_repos(false, function(dir)
		local a, b = dir .. "/repo-a", dir .. "/repo-b"
		vim.fn.writefile({}, dir .. "/plain.txt")
		vim.cmd.edit(dir .. "/plain.txt")
		assert_equals(a, context.start())
		vim.cmd("enew")
		assert_equals(a, context.start())
		for _, name in ipairs({ "jj://abc/sub/x.txt", "oil://" .. b .. "/sub/", b .. "/sub" }) do
			local buf = vim.api.nvim_create_buf(true, false)
			vim.api.nvim_buf_set_name(buf, name)
			vim.api.nvim_set_current_buf(buf)
			assert_equals(a, context.start(), name)
			vim.api.nvim_buf_delete(buf, { force = true })
		end
		vim.cmd.edit(b .. "/sub/x.txt")
		vim.bo.buftype = "nofile"
		assert_equals(a, context.start())
	end)
end)

run_test("context: the active scope and the stamp of the buffer win over its file", function()
	local context = require("jj.core.context")
	with_two_repos(false, function(dir)
		vim.cmd.edit(dir .. "/repo-b/sub/x.txt")
		assert_equals("/scope", context.with("/scope", context.start))
		context.stamp(0, "/stamp")
		assert_equals("/stamp", context.start())
		assert_equals("/scope", context.with("/scope", context.start))
	end)
end)

run_test("context: entry points look at the file once, when the action starts", function()
	local context = require("jj.core.context")
	with_two_repos(false, function(dir)
		local a, b = dir .. "/repo-a", dir .. "/repo-b"
		local seen, later = {}, nil
		local module = {}
		function module.inner()
			table.insert(seen, context.cwd())
		end
		function module.outer(arg)
			vim.cmd.edit(a .. "/sub/x.txt")
			module.inner()
			later = context.bind(module.inner)
			return arg, nil, "last"
		end
		context.entry_points(module, { "inner", "outer" })
		vim.cmd.edit(b .. "/sub/x.txt")
		assert_table_equals({ "first", nil, "last" }, { module.outer("first") })
		-- A callback that runs later, from a file of the other repository
		later()
		assert_table_equals({ b, b }, seen)
		module.inner()
		assert_equals(a, seen[3])
		-- And the other way around: started in Neovim's directory, it stays there
		module.outer()
		vim.cmd.edit(b .. "/sub/x.txt")
		later()
		assert_table_equals({ a, a }, { seen[4], seen[5] })
	end)
end)

run_test("context: a relative cwd or -R does not depend on the current file", function()
	local cmd = require("jj.cmd")
	local context = require("jj.core.context")
	local saved_j = cmd.j
	local ok, err = pcall(with_two_repos, true, function(dir)
		-- Both repositories have the directory: only the one of Neovim's is right
		vim.fn.mkdir(dir .. "/repo-b/repo-c")
		vim.system({ "jj", "git", "init", dir .. "/repo-a/repo-c" }):wait()
		vim.cmd.edit(dir .. "/repo-b/sub/x.txt")
		assert_equals(dir .. "/repo-a/repo-c", utils.resolve_scope("repo-c"))
		-- Without a directory, `log` and `status` start like the other actions
		assert_equals(dir .. "/repo-b", utils.resolve_scope())
		local seen
		cmd.j = function()
			seen = context.cwd()
		end
		cmd.register_command()
		vim.cmd("J -R repo-c st")
		assert_equals(dir .. "/repo-a/repo-c", seen)
	end)
	cmd.j = saved_j
	assert(ok, err)
end)

run_test("context: every entry point starts in the repository of the current file", function()
	local context = require("jj.core.context")
	local saved_ensure, saved_name = utils.ensure_jj, utils.normalize_relative_path
	local seen
	-- The first thing every entry point does: enough to know where it runs, without running it
	local function spy()
		seen = context.cwd()
		return false
	end
	utils.ensure_jj, utils.normalize_relative_path = spy, spy
	local saved_notify = utils.notify
	utils.notify = function() end
	local cmd_names = "j describe split resolve new edit squash diff diff_history rebase bookmark_create"
		.. " bookmark_move bookmark_delete bookmark_track bookmark_forget undo redo abandon fetch push"
		.. " open_pr commit tag_set tag_delete tag_push fetch_pr"
	-- Loaded before Neovim changes directory: `package.path` is relative
	local entries = {
		{ require("jj.cmd"), cmd_names },
		{ require("jj.picker"), "status file_history conflict conflict_sections" },
		{ require("jj.annotate"), "file line" },
		{ require("jj.browse"), "browse" },
		{ require("jj.file"), "read_target open_target" },
	}
	local ok, err = pcall(with_two_repos, false, function(dir)
		vim.cmd.edit(dir .. "/repo-b/sub/x.txt")
		for _, entry in ipairs(entries) do
			for name in entry[2]:gmatch("%S+") do
				seen = nil
				entry[1][name]({})
				assert_equals(dir .. "/repo-b", seen, name)
			end
		end
	end)
	utils.ensure_jj, utils.normalize_relative_path = saved_ensure, saved_name
	utils.notify = saved_notify
	assert(ok, err)
end)

run_test("context: :J log, :Jdiff and the picker open the repository of the current file", function()
	local terminal = require("jj.ui.terminal")
	local context = require("jj.core.context")
	local picker = require("jj.picker")
	local saved_config, saved_select, saved_notify = picker.config, vim.ui.select, utils.notify
	local notes = {}
	utils.notify = function(msg)
		table.insert(notes, msg)
	end
	require("jj.diff.native")
	require("jj.cmd").register_command()
	require("jj.diff").register_command()
	local ok, err = pcall(with_two_repos, true, function(dir)
		local b = dir .. "/repo-b"
		local function log_shows(text)
			return vim.wait(5000, function()
				local lines = vim.api.nvim_buf_get_lines(terminal.state.buf, 0, -1, false)
				return table.concat(lines, "\n"):find(text, 1, true) ~= nil
			end, 20)
		end
		vim.cmd.edit(b .. "/sub/x.txt")
		vim.cmd("J log")
		assert_equals(true, log_shows("commit of repo-b"))
		assert_equals(b, context.of_buffer(terminal.state.buf))
		terminal.close_terminal_buffer()

		vim.cmd.edit(b .. "/sub/x.txt")
		vim.api.nvim_buf_set_lines(0, 0, -1, false, { "changed" })
		vim.cmd("silent write")
		vim.cmd("Jdiff")
		assert_table_equals({}, notes)
		assert_table_equals({ "repo-b" }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
		-- The revision side belongs to that repository too
		assert_equals(b, context.start())
		vim.cmd("bwipeout!")
		vim.wait(50)

		local items
		picker.config = { snacks = false }
		vim.ui.select = function(list)
			items = list
		end
		vim.cmd.edit(b .. "/sub/x.txt")
		picker.status()
		assert_equals("sub/x.txt", items[1].file)

		-- From a file of Neovim's repository, back to that one
		vim.cmd.edit(dir .. "/repo-a/sub/x.txt")
		vim.cmd("J log")
		assert_equals(true, log_shows("commit of repo-a"))
		terminal.close_terminal_buffer()
	end)
	picker.config, vim.ui.select, utils.notify = saved_config, saved_select, saved_notify
	assert(ok, err)
end)

run_test("log: cwd shows the log of another repository and refreshes keep it", function()
	local context = require("jj.core.context")
	local log = require("jj.cmd.log")
	local terminal = require("jj.ui.terminal")
	local outer = vim.fs.normalize(vim.fn.tempname())
	vim.fn.mkdir(outer .. "/inner repo", "p")
	vim.fn.mkdir(outer .. "/plain", "p")
	-- Neovim reports its directory as a real path (/private/var on macOS)
	outer = vim.fs.normalize(vim.uv.fs_realpath(outer) --[[@as string]])
	vim.system({ "jj", "git", "init", outer }):wait()
	vim.system({ "jj", "git", "init", outer .. "/inner repo" }):wait()
	local saved = {
		run = terminal.run,
		is_open = terminal.is_log_buffer_open,
		notify = utils.notify,
		cwd = vim.uv.cwd(),
	}
	local runs, notes = {}, {}
	local saved_buf = terminal.state.buf
	terminal.state.buf = vim.api.nvim_create_buf(false, true)
	terminal.run = function(cmd)
		table.insert(runs, { cmd = cmd, cwd = context.cwd() })
	end
	terminal.is_log_buffer_open = function()
		return #runs > 0
	end
	utils.notify = function(msg)
		table.insert(notes, msg)
	end
	local ok, err = pcall(function()
		vim.cmd.cd(vim.fn.fnameescape(outer))
		log.log({ cwd = "inner repo", revisions = "all()" })
		assert_equals(outer .. "/inner repo", runs[1].cwd)
		-- Neovim's directory moves on: the refresh stays on the inner repository and its revset
		vim.cmd.cd(vim.fn.fnameescape(outer .. "/plain"))
		log.refresh()
		assert_equals(outer .. "/inner repo", runs[2].cwd)
		assert_equals("all()", runs[2].cmd[#runs[2].cmd])
		-- A fresh log without cwd shows the repository of Neovim's directory
		log.log()
		assert_equals(outer, runs[3].cwd)
		-- Wrong directories are reported and leave the log alone
		log.log({ cwd = outer .. "/missing" })
		vim.fn.writefile({}, outer .. "/file")
		log.log({ cwd = outer .. "/file" })
		local tmp = vim.fs.normalize(vim.fn.tempname())
		vim.fn.mkdir(tmp, "p")
		log.log({ cwd = tmp })
		assert_equals(3, #runs)
		assert_equals(true, notes[1]:find("does not exist", 1, true) ~= nil)
		assert_equals(true, notes[2]:find("Not a directory", 1, true) ~= nil)
		assert_equals(true, notes[3]:find("Not in a jj repository", 1, true) ~= nil)
		-- The log still refreshes the repository it showed
		log.refresh()
		assert_equals(outer, runs[4].cwd)
	end)
	terminal.run = saved.run
	terminal.is_log_buffer_open = saved.is_open
	terminal.state.buf = saved_buf
	utils.notify = saved.notify
	vim.cmd.cd(vim.fn.fnameescape(saved.cwd))
	vim.fn.delete(outer, "rf")
	if not ok then
		error(err)
	end
end)

run_test("file: jj:// buffers write into the repository they were read from", function()
	local context = require("jj.core.context")
	local file = require("jj.file")
	local repo = vim.fs.normalize(vim.uv.fs_realpath(vim.fn.tempname()) or vim.fn.tempname())
	vim.fn.mkdir(repo, "p")
	repo = vim.fs.normalize(vim.uv.fs_realpath(repo) --[[@as string]])
	vim.system({ "jj", "git", "init", repo }):wait()
	vim.fn.writefile({ "one" }, repo .. "/a.txt")
	vim.system({ "jj", "commit", "-m", "add a" }, { cwd = repo }):wait()
	local saved_notify = utils.notify
	utils.notify = function() end
	local ok, err = pcall(function()
		context.with(repo, file.open_target, { rev = "@-", path = "a.txt", split = "current" })
		local buf = vim.api.nvim_get_current_buf()
		assert_equals(repo, context.of_buffer(buf))
		vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "two" })
		-- Written while another buffer is current, outside any scope (like `:wa` can)
		vim.cmd("new")
		local write = vim.api.nvim_get_autocmds({ event = "BufWriteCmd", buffer = buf })[1].callback
		write()
		local out = vim.system({ "jj", "file", "show", "-r", "@-", "a.txt" }, { cwd = repo, text = true }):wait()
		assert_equals("two\n", out.stdout)
		vim.api.nvim_buf_delete(buf, { force = true })
	end)
	utils.notify = saved_notify
	vim.fn.delete(repo, "rf")
	if not ok then
		error(err)
	end
end)

run_test("args.take_repository takes -R or --repository, wherever it is", function()
	local take = jj_args.take_repository
	local function check(input, args, dir)
		local got_args, got_dir = take(input)
		assert_table_equals(args, got_args, vim.inspect(input))
		assert_equals(dir, got_dir, vim.inspect(input))
	end
	check({ "-R", "../other", "log" }, { "log" }, "../other")
	check({ "--repository", "a b", "st" }, { "st" }, "a b")
	check({ "-R../other", "log", "-r", "@" }, { "log", "-r", "@" }, "../other")
	check({ "--repository=x" }, {}, "x")
	check({ "log", "-R", "x" }, { "log" }, "x")
	check({ "log", "-r", "@", "-Rx", "--limit", "3" }, { "log", "-r", "@", "--limit", "3" }, "x")
	check({ "log", "--repository=x", "a.txt" }, { "log", "a.txt" }, "x")
	-- `-r` is a revision, and what follows `--` is not a flag
	check({ "log", "-r", "R" }, { "log", "-r", "R" }, nil)
	check({ "log", "--", "-R", "x" }, { "log", "--", "-R", "x" }, nil)
	check({ "log", "-R" }, { "log", "-R" }, nil)
	check({ "-R" }, { "-R" }, nil)
	check({}, {}, nil)
end)

run_test(":J -R runs the command in that repository", function()
	local context = require("jj.core.context")
	local cmd = require("jj.cmd")
	local repo = vim.fs.normalize(vim.uv.fs_realpath(vim.fn.tempname()) or vim.fn.tempname())
	vim.fn.mkdir(repo .. "/with space", "p")
	repo = vim.fs.normalize(vim.uv.fs_realpath(repo) --[[@as string]])
	vim.system({ "jj", "git", "init", repo .. "/with space" }):wait()
	local saved_j = cmd.j
	local seen
	cmd.j = function(args)
		seen = { args = args, cwd = context.cwd() }
	end
	local ok, err = pcall(function()
		cmd.register_command()
		vim.cmd("J -R " .. vim.fn.fnameescape(repo .. "/with space") .. " log -r @")
		assert_table_equals({ "log", "-r", "@" }, seen.args)
		assert_equals(repo .. "/with space", seen.cwd)
		vim.cmd("J log -R " .. vim.fn.fnameescape(repo .. "/with space") .. " -r @")
		assert_table_equals({ "log", "-r", "@" }, seen.args)
		assert_equals(repo .. "/with space", seen.cwd)
	end)
	cmd.j = saved_j
	vim.fn.delete(repo, "rf")
	if not ok then
		error(err)
	end
end)

print(string.format("\n=== Test Summary ==="))
print(string.format("Passed: %d", tests_passed))
print(string.format("Failed: %d", tests_failed))

if tests_failed > 0 then
	print("\n=== Failures ===")
	for _, failure in ipairs(failures) do
		print(string.format("\n%s:", failure.name))
		print(string.format("  %s", failure.error))
	end
	os.exit(1)
else
	print("\n✓ All tests passed!")
	os.exit(0)
end
