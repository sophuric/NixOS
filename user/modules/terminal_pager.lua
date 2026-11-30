vim.api.nvim_open_term(0, {})

-- prevent user from entering terminal mode and getting stuck
vim.api.nvim_create_autocmd("TermEnter", {
	buf = 0,
	callback = function(_)
		if vim.api.nvim_get_mode().mode == "t" then
			vim.api.nvim_input("<C-\\><C-n>") -- exit terminal mode
		end
	end
})

vim.o.modified = false
vim.o.modifiable = false
vim.o.list = false
