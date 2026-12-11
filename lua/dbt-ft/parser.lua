local M = {}

-- queries/dbt/ names this revision's nodes, so the two change together.
local revision = "3d5ae1720a97270b41f3a77e054221683c905f42"

function M.register()
  require("nvim-treesitter.parsers").dbt = {
    install_info = { url = "https://github.com/sirh3e/tree-sitter-dbt", revision = revision },
    requires = { "sql" },
  }
end

-- nvim-treesitter's public API doesn't give an installed parser's revision.
local function installed_revision()
  local path = vim.fs.joinpath(require("nvim-treesitter.config").get_install_dir("parser-info"), "dbt.revision")
  return vim.fn.filereadable(path) == 1 and vim.fn.readfile(path)[1] or nil
end

function M.ensure()
  local ok, ts = pcall(require, "nvim-treesitter")
  -- Its archived master branch has no get_installed, install, or update.
  if not ok or not ts.get_installed then
    if not vim.treesitter.language.add("dbt") then
      vim.notify(
        "dbt-ft.nvim: Can't load the dbt parser, so models aren't highlighted. See :help dbt-ft-parser-install.",
        vim.log.levels.WARN
      )
    end
    return
  end
  if vim.list_contains(ts.get_installed("parsers"), "dbt") then
    if installed_revision() ~= revision then
      -- Neovim never reloads a parser a session has loaded.
      vim.notify("dbt-ft.nvim: Updating the dbt parser. Restart Neovim once it's installed.", vim.log.levels.INFO)
    end
    -- Also updates sql, its requirement, and does nothing when both are current.
    ts.update("dbt")
  -- One installed some other way is left to whatever installed it.
  elseif not vim.treesitter.language.add("dbt") then
    vim.notify("dbt-ft.nvim: Installing the dbt parser.", vim.log.levels.INFO)
    ts.install("dbt"):await(vim.schedule_wrap(function()
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == "dbt" then
          -- Re-firing FileType has the ftplugin start Tree-sitter, and makes
          -- Neovim drop the fold state it kept from before the parser existed.
          vim.bo[buf].filetype = "dbt"
          for _, win in ipairs(vim.fn.win_findbuf(buf)) do
            if vim.wo[win].foldmethod == "expr" then
              vim.fn.win_execute(win, "normal! zx")
            end
          end
        end
      end
    end))
  end
end

return M
