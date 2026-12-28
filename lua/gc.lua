local M = {
	config = {
		gc_after = 3,
		buftypes = { "", "terminal", "nofile" },
	},
}

function M.setup(opts)
	M.config = vim.tbl_deep_extend("force", M.config, opts or {})
end

function M.gc()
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
	end, vim.list_slice(bufinfos, M.config.gc_after))

	if #garbage > 0 then
		vim.cmd.bdelete({ args = garbage })
	end
end

return M
