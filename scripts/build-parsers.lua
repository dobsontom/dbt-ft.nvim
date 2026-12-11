-- Run with nvim -l, which exits 1 on any error, so a failed build stops make
-- before it touches dbt.so.
local ts = require("nvim-treesitter")
ts.setup({ install_dir = vim.env.DBT_FT_TS_DIR })
assert(ts.install({ "dbt", "sql" }):wait(300000))
assert(ts.update("dbt"):wait(300000))
