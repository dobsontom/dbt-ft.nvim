-- Not `vim.treesitter.query`, which also loads the language tree at startup.
local query = require("vim.treesitter.query")

query.add_predicate("dbt-sql?", function(match, _, source, pred)
  if type(source) ~= "number" then
    return false
  end
  return require("dbt-ft.injection").renders_sql(match[pred[2]][1], source)
end, { force = true })

query.add_directive("dbt-sql-range!", function(match, _, source, pred, metadata)
  -- Only reached after dbt-sql?, which rejects any source but a buffer.
  ---@cast source integer
  local id = pred[2]
  local range = require("dbt-ft.injection").range(match[id][1], source)
  if range then
    metadata[id] = { range = range }
  end
end, { force = true })

-- Below the handlers, which the `dbt` queries call even with the plugin off.
-- Only the user sets the flag: this file and ftdetect/ are both safe to run
-- twice, so neither needs a load guard, and if either set it, the other would
-- read it as turned off.
if vim.g.loaded_dbt_ft then
  return
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("dbt-ft.dbtpal", {}),
  pattern = "sql",
  callback = function(args)
    -- Looked for here, not at load, as dbtpal may load after this file.
    if vim.fn.exists("#dbtPal#BufRead") == 0 then
      return
    end
    local dbt_ft = require("dbt-ft")
    local path = dbt_ft.buf_path(args.buf)
    if path and dbt_ft.detect(path) then
      vim.bo[args.buf].filetype = "dbt"
    end
  end,
})

local parser = vim.api.nvim_create_augroup("dbt-ft.parser", {})

vim.api.nvim_create_autocmd("User", {
  group = parser,
  pattern = "TSUpdate",
  callback = function()
    require("dbt-ft.parser").register()
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = parser,
  pattern = "dbt",
  once = true,
  callback = function()
    if require("dbt-ft").enabled("dbt_ft_install_parser") then
      require("dbt-ft.parser").ensure()
    end
  end,
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("dbt-ft.yaml", {}),
  callback = function(args)
    require("dbt-ft.yaml").attach(assert(vim.lsp.get_client_by_id(args.data.client_id)), args.buf)
  end,
})
