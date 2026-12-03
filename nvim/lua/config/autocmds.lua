-- Turn off paste mode when leaving insert
vim.api.nvim_create_autocmd("InsertLeave", {
	pattern = "*",
	command = "set nopaste",
})

-- Disable the concealing in some file formats
-- The default conceallevel is 3 in LazyVim
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "json", "jsonc", "markdown" },
	callback = function()
		vim.opt.conceallevel = 0
	end,
})

-- Jinja highlighting
local jinja_rules = {
	{ "{#\\_.\\{-}#}", "Comment" }, -- {# comments #}
	{ "{%\\_.\\{-}%}", "PreProc" }, -- {% statements %}
	{ "{{\\_.\\{-}}}", "Special" }, -- {{ expressions }}
}

local function apply_jinja()
	-- clear anything we added to this window earlier
	if vim.w.jinja_match_ids then
		for _, id in ipairs(vim.w.jinja_match_ids) do
			pcall(vim.fn.matchdelete, id)
		end
		vim.w.jinja_match_ids = nil
	end
	if vim.bo.filetype ~= "sql" then
		return
	end

	local ids = {}
	for _, rule in ipairs(jinja_rules) do
		-- priority 200 beats Treesitter's default of 100
		table.insert(ids, vim.fn.matchadd(rule[2], rule[1], 200))
	end
	vim.w.jinja_match_ids = ids
end

vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
	group = vim.api.nvim_create_augroup("jinja_in_sql", { clear = true }),
	callback = apply_jinja,
})

-- Load global transparency enforcement
pcall(require, "config.transparent")
