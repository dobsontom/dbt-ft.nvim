local M = {}

function M.register()
  require("nvim-treesitter.parsers").dbt = {
    install_info = {
      url = "https://github.com/sirh3e/tree-sitter-dbt",
      -- queries/dbt/ names this revision's nodes, so the two change together.
      revision = "3d5ae1720a97270b41f3a77e054221683c905f42",
    },
    requires = { "sql" },
  }
end

function M.ensure()
  local ok, ts = pcall(require, "nvim-treesitter")
  -- Its archived master branch has no get_installed, install, or update.
  if not ok or not ts.get_installed then
    return
  end
  if vim.list_contains(ts.get_installed("parsers"), "dbt") then
    -- Also updates sql, its requirement, and does nothing when both are current.
    ts.update("dbt")
  -- One installed some other way is left to whatever installed it.
  elseif not vim.treesitter.language.add("dbt") then
    ts.install("dbt")
    -- Not :edit, as LazyVim only looks for new parsers after its own installs.
    vim.notify("dbt-ft.nvim: installing the dbt parser, which models use once Neovim restarts")
  end
end

return M
