local M = {}

local default_config = {
	gc_after = 1,
	buftypes = { "", "terminal", "nofile" },
}

local function gc()
	local bufinfos = vim.iter(vim.fn.getbufinfo({ bufloaded = 1 }))
		:filter(function(bufinfo)
			return vim.tbl_isempty(bufinfo.windows)
				and bufinfo.changed == 0
				and vim.list_contains(
					M.config.buftypes,
					vim.bo[bufinfo.bufnr].buftype
				)
				and vim.b[bufinfo.bufnr].gc ~= 0
		end)
		:totable()

	table.sort(bufinfos, function(a, b)
		return a.lastused > b.lastused
	end)

	local garbage = vim.tbl_map(function(b)
		return b.bufnr
	end, vim.list_slice(bufinfos, M.config.gc_after + 1))

	if #garbage > 0 then
		vim.cmd.bdelete({ args = garbage })
	end
end

function M.setup(opts)
	M.config = vim.tbl_deep_extend("force", default_config, opts or {})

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
			vim.b[ev.buf].gc = 1
		end,
	})
	vim.api.nvim_create_autocmd("CursorHold", {
		group = augroup,
		callback = gc,
	})
end

return M
