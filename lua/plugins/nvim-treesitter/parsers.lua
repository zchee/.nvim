-- Custom and forked grammars for nvim-treesitter's parser registry.
--
-- plugins.tree-sitter merges this table into require("nvim-treesitter.parsers")
-- on the `User TSUpdate` event. nvim-treesitter re-requires its registry right
-- before every install and update, which drops earlier changes to it, and then
-- fires that event so they can be applied again.
local util = require("util")

---@type table<string, ParserInfo>
local parsers = {}

-- custom grammars (not in the upstream registry). nvim-treesitter ships no
-- queries for these, so `queries` makes install copy (url) or symlink (path)
-- the grammar repo's own queries/ next to the parser. Without one the parser
-- still attaches, vim.treesitter.start clears 'syntax', and the buffer has no
-- highlighting. hujson's repo queries target Zed (see queries/hujson) and
-- modulemap's repo has none.
parsers.goasm = {
  -- local checkout: nvim-treesitter symlinks its queries/, so query edits
  -- there show up without a reinstall
  install_info = {
    path = util.src_path("github.com/zchee/tree-sitter-goasm"),
    queries = "queries",
  },
  maintainers = { "@zchee" },
  tier = 3,
}
parsers.cel = {
  install_info = {
    url = "https://github.com/bufbuild/tree-sitter-cel",
    branch = "main",
    queries = "queries",
  },
  tier = 3,
}
parsers.hujson = {
  install_info = {
    url = "https://github.com/ggfevans/tree-sitter-hujson",
    branch = "main",
  },
  tier = 3,
}
parsers.modulemap = {
  install_info = {
    url = "https://github.com/panicinc/tree-sitter-modulemap",
    branch = "main",
  },
  tier = 3,
}
parsers.ghostty = {
  install_info = {
    url = "https://github.com/bezhermoso/tree-sitter-ghostty",
    branch = "main",
    queries = "queries/ghostty",
  },
  tier = 3,
}
parsers.mustache = {
  install_info = {
    url = "https://github.com/zchee/tree-sitter-mustache",
    branch = "dev",
    queries = "queries",
  },
  tier = 3,
}
parsers.x86asm = {
  install_info = {
    url = "https://github.com/bearcove/tree-sitter-x86asm",
    branch = "main",
    queries = "queries",
  },
  tier = 3,
}

-- forks replacing upstream registry entries
parsers.dockerfile = {
  install_info = {
    url = "https://github.com/zchee/tree-sitter-dockerfile",
    branch = "main",
  },
  tier = 3,
}
parsers.mlir = {
  install_info = {
    url = "https://github.com/zchee/tree-sitter-mlir",
    branch = "dev",
  },
  tier = 3,
}
parsers.swift = {
  -- local checkout; parser.c is pre-generated there
  install_info = {
    path = util.src_path("github.com/alex-pinkus/tree-sitter-swift"),
  },
  tier = 3,
}

return parsers
