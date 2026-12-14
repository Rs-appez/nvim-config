local function fix_commit_message_with_claude()
	local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)

	local message = vim.tbl_filter(function(line)
		return not line:match("^#")
	end, lines)
	local text = vim.trim(table.concat(message, "\n"))

	if text == "" then
		vim.notify("Commit message is empty.", vim.log.levels.WARN)
		return
	end

	local diff = require("appez.utils.gen_commit_msg").get_staged_diff()
	if not diff then
		vim.notify("No staged changes found; sending message without diff.", vim.log.levels.WARN)
	end

	local parts = {
		"Correct my git commit message below.",
		"Use the staged git diff as context to make sure the message accurately describes the changes.",
		"Fix spelling and grammar",
		"Reply ONLY with the corrected raw commit message, no markdown or explanations.",
		"",
		"Commit message:",
		text,
	}

	if diff then
		vim.list_extend(parts, { "", "Staged diff:", diff })
	end

	local chat = require("codecompanion").chat()
	if not chat then
		vim.notify("Could not open CodeCompanion chat.", vim.log.levels.ERROR)
		return
	end

	chat:add_buf_message({ role = "user", content = table.concat(parts, "\n") })
	chat:submit()
end

vim.api.nvim_create_autocmd("FileType", {
    pattern = "gitcommit",
    callback = function()
        vim.keymap.set("n", "<leader>c", fix_commit_message_with_claude, {
            buffer = true,
            desc = "Fix commit message with Claude Code",
        })
    end,
})


