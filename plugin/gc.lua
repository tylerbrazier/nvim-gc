local augroup = vim.api.nvim_create_augroup("gc", { clear = true })

vim.api.nvim_create_autocmd("OptionSet", {
	pattern = "modified",
	group = augroup,
	callback = function(ev)
		vim.b[ev.buf].gc = 0
	end,
})
vim.api.nvim_create_autocmd({ "BufWrite", "TermOpen" }, {
	group = augroup,
	callback = function(ev)
		vim.b[ev.buf].gc = 0
	end,
})
vim.api.nvim_create_autocmd("TermClose", {
	group = augroup,
	callback = function(ev)
		if vim.api.nvim_buf_is_loaded(ev.buf) then
			vim.b[ev.buf].gc = 1
		end
	end,
})
vim.api.nvim_create_autocmd("CursorHold", {
	group = augroup,
	callback = function()
		require("gc").gc()
	end,
})
