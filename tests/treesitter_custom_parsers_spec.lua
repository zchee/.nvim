---@diagnostic disable: undefined-global
-- Regression spec for the custom grammars in nvim-treesitter's registry.
--
-- nvim-treesitter re-requires its parser registry before every install and
-- update and then fires `User TSUpdate`. plugins.tree-sitter merges
-- lua/plugins/nvim-treesitter/parsers.lua into the registry on that event.
-- Without the merge the custom grammars are "unsupported" and the forks are
-- replaced by upstream's, so this spec reloads the registry the way install
-- does and asserts the merge happens again each time.
vim.opt.runtimepath:append(vim.fn.getcwd())
package.path = table.concat({
  vim.fn.getcwd() .. "/lua/?.lua",
  vim.fn.getcwd() .. "/lua/?/init.lua",
  package.path,
}, ";")

local function assert_equal(expected, actual, message)
  if expected ~= actual then
    error(string.format("%s: expected %s, got %s", message, vim.inspect(expected), vim.inspect(actual)))
  end
end

local ts_dir = vim.fs.joinpath(tostring(vim.fn.stdpath("data")), "lazy", "nvim-treesitter")
assert(vim.uv.fs_stat(ts_dir), "nvim-treesitter plugin should be installed at " .. ts_dir)
vim.opt.runtimepath:append(ts_dir)

-- needs its own plugin, and has nothing to do with the registry
package.loaded["plugins.ts_context_commentstring"] = true
require("plugins.tree-sitter")

local function reload()
  package.loaded["nvim-treesitter.parsers"] = nil
  local registry = require("nvim-treesitter.parsers")
  assert(registry.goasm == nil, "the reloaded registry should be upstream's own, without goasm")
  vim.api.nvim_exec_autocmds("User", { pattern = "TSUpdate" })
  return registry
end

for round = 1, 2 do
  local parsers = reload()
  local label = "reload " .. round .. ": "

  assert(parsers.go ~= nil, label .. "upstream's entries (go) should survive the merge")
  assert(parsers.lua ~= nil, label .. "upstream's entries (lua) should survive the merge")

  assert(parsers.goasm ~= nil, label .. "custom goasm grammar should be registered")
  assert_equal(
    require("util").src_path("github.com/zchee/tree-sitter-goasm"),
    parsers.goasm.install_info.path,
    label .. "goasm entry should build from the local grammar checkout"
  )

  -- nvim-treesitter ships no queries for a custom grammar, so each entry must
  -- name the grammar repo's query dir or its buffers render with no colour
  for lang, dir in pairs({
    goasm = "queries",
    cel = "queries",
    ghostty = "queries/ghostty",
    mustache = "queries",
    x86asm = "queries",
  }) do
    assert(parsers[lang] ~= nil, label .. "custom " .. lang .. " grammar should be registered")
    assert_equal(
      dir,
      parsers[lang].install_info.queries,
      label .. lang .. " entry should install the grammar repo's queries"
    )
  end

  -- fork replacing an upstream entry
  assert_equal(
    "https://github.com/zchee/tree-sitter-dockerfile",
    parsers.dockerfile.install_info.url,
    label .. "dockerfile entry should be the fork, not upstream's"
  )
end

print("ALL PASS: treesitter_custom_parsers_spec")
