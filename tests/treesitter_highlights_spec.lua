---@diagnostic disable: undefined-global
-- Regression spec for the colours after/queries/*/highlights.scm and the
-- colorscheme's capture links keep stable across nvim-treesitter updates.
--
-- nvim-treesitter renames and merges highlight captures without a deprecation
-- period; one update turned Go's fields and calls white and moved `->` from
-- the operator colour to the delimiter colour in a dozen languages. For every
-- fixture below this parses the source with the installed parser, resolves the
-- queries nvim-treesitter ships plus this checkout's after/queries, and
-- compares the foreground each marked token ends up with against the group it
-- has to look like. It also compiles every after/queries highlights file.
-- Only parsers nvim-treesitter installed count, because its queries follow their
-- revisions and need not compile against the ones Neovim bundles. A language
-- without one is skipped by name; with none at all the spec prints SKIP.
local repo = vim.fn.getcwd()
local data = tostring(vim.fn.stdpath("data"))
local ts_runtime = vim.fs.joinpath(data, "lazy", "nvim-treesitter", "runtime")
assert(vim.uv.fs_stat(ts_runtime), "nvim-treesitter runtime queries should be installed at " .. ts_runtime)
assert(vim.uv.fs_stat(vim.fs.joinpath(repo, "after", "queries")), "run this from the repo root")

local parser_dir = vim.fs.joinpath(data, "tree-sitter-main", "parser")
if not vim.uv.fs_stat(parser_dir) then
  print("SKIP: no parsers are installed at " .. parser_dir .. " (run :TSEnsureInstalled)")
  return
end

-- nvim-treesitter's queries go first, as its install dir does in a real
-- session, so they are the base the files in after/ extend.
vim.o.runtimepath = table.concat({
  ts_runtime,
  repo,
  vim.env.VIMRUNTIME,
  vim.fs.joinpath(repo, "after"),
}, ",")
vim.cmd.colorscheme("equinusocio_material")

local function has_parser(lang)
  local path = vim.fs.joinpath(parser_dir, lang .. ".so")
  return vim.uv.fs_stat(path) ~= nil and vim.treesitter.language.add(lang, { path = path }) == true
end

--- Definition of a capture group, following the "@a.b.lang" -> "@a.b" -> "@a"
--- fallback the highlighter gets from Neovim.
local function resolve(group)
  local name = group
  while name do
    if next(vim.api.nvim_get_hl(0, { name = name, create = false })) then
      return vim.api.nvim_get_hl(0, { name = name, link = false })
    end
    name = name:match("^(.*)%.[^.]+$")
  end
  return {}
end

local normal = assert(resolve("Normal").fg, "the colorscheme should define Normal's fg")

--- Foreground of the byte at (row, col), painted capture by capture in the
--- order and with the priorities vim.treesitter.highlighter uses.
local function foreground(buf, row, col)
  local captures = vim.treesitter.get_captures_at_pos(buf, row, col)
  for i, c in ipairs(captures) do
    c.order = i
    c.priority = tonumber(c.metadata.priority or (c.metadata[c.id] or {}).priority) or vim.hl.priorities.treesitter
  end
  table.sort(captures, function(a, b)
    if a.priority ~= b.priority then
      return a.priority < b.priority
    end
    return a.order < b.order
  end)
  local fg, names = normal, {}
  for _, c in ipairs(captures) do
    fg = resolve(("@%s.%s"):format(c.capture, c.lang)).fg or fg
    names[#names + 1] = "@" .. c.capture
  end
  return fg, table.concat(names, " ")
end

-- «name» marks a token; the list gives the group each one has to look like,
-- in order of appearance.
local fixtures = {
  go = {
    "package p\ntype T struct { «Name» string }\nfunc (t T) «Do»() { fl := flag.«NewFlagSet»(t.«Name»); _ = fl }",
    { "Normal", "@function.method", "@property.go", "@property.go" },
  },
  c = {
    "struct s { int «n»; };\nint f(struct s *p) { struct s q = { .«n» = 1 }; return p«->»«n» + q.«n»; }",
    { "@property", "@property", "@operator", "@property", "@property" },
  },
  cpp = {
    "struct S { int n; S() : «n»(1) {} };\nauto f(S *p) «->» int { return p«->»«n»; }",
    { "@property", "@operator", "@operator", "@property" },
  },
  objc = { "int f(struct s *p) { return p«->»«n»; }", { "@operator", "@property" } },
  glsl = { "void main() { float a = v.«x»; }", { "@property" } },
  hlsl = { "float f(float3 v) { return v.«x»; }", { "@property" } },
  javascript = {
    "const «C» = 1; const «F» = () «=>» «C»; «g»(«C»);",
    { "@constant", "@function", "@operator", "@constant", "@function.call", "@constant" },
  },
  typescript = { "const f = (a: number) «=>» a;", { "@operator" } },
  tsx = { "const f = (a: number) «=>» a;", { "@operator" } },
  lua = {
    "local «M» = {}\nfunction «M».«f»() return «M», «_FOO», x.«M» end",
    { "@constant", "@constant", "@function", "@constant", "@variable", "@variable.member" },
  },
  python = {
    'def f(a) «->» int:\n    return f"{«_FOO»} {«a»}"',
    { "@operator", "@string", "@string" },
  },
  rust = {
    "fn f<const «N»: usize>(x: [u8; «N»]) -> u8 { g(«_FOO») }\nfn h() { «T»::new() }",
    { "@constant.rust", "@constant.rust", "@variable", "@type" },
  },
  java = { "class A { void f() { g(x «->» x); g(A«::»f); } }", { "@operator", "@operator" } },
  kotlin = {
    "val «L» = 10\nfun f(x: Any) { x«?.»y; x «is» A; x «as» B; g { a «->» a } }",
    { "@constant", "@operator", "@operator", "@operator", "@operator" },
  },
  php = {
    "<?php $a«->»b; A«::»c(); $x = $a «??» 1; $y = [1 «=>» 2];",
    { "@operator", "@operator", "@keyword.conditional", "@operator" },
  },
  ruby = { "a = { 1 «=>» 2 }", { "@operator" } },
  perl = { 'if («not» $a) { «print» "x"; }', { "@operator", "@function" } },
  zsh = { "«A»=1\n«_FOO»=2\n«FOO»=3", { "@constant", "@variable", "@constant" } },
  bash = { "echo $«A» $«_FOO» $«FOO»", { "@constant", "@variable", "@constant" } },
  cue = {
    "a: x.«name»\nb: list.«Contains»(c)\nd: int & «>»0\n",
    { "@variable", "@variable", "@punctuation.bracket" },
  },
  commonlisp = {
    "(«defun» f (x) (g («-» x 1)))",
    { "@function.macro", "@function.builtin" },
  },
  ebnf = { 'A «=» "b" .', { "@keyword.operator" } },
  gomod = { "module m\n\nreplace a «=>» ../a\n", { "@operator" } },
  matlab = { "x = «'»abc';\n", { "@string" } },
  yaml = { "a: «0.5»\n", { "@number" } },
  dart = { "f() «=>» «0.5»;", { "@operator", "@number" } },
  json5 = { "{ a: «null» }", { "@constant" } },
  hcl = { "a = <<«EOT»\nx\nEOT\n", { "@punctuation.delimiter" } },
  gotmpl = { "«{{» .A «}}»", { "@punctuation.bracket", "@punctuation.bracket" } },
  zig = { "const a: «_FOO» = b;", { "@type" } },
}

local failures, skipped, checked = {}, {}, 0

for lang, fixture in vim.spairs(fixtures) do
  if not has_parser(lang) then
    skipped[#skipped + 1] = lang
  else
    local text, marks, from = "", {}, 1
    for before, token, after in fixture[1]:gmatch("(.-)«(.-)»()") do
      text = text .. before
      marks[#marks + 1] = { offset = #text, token = token }
      text = text .. token
      from = after
    end
    text = text .. fixture[1]:sub(from)
    assert(#marks == #fixture[2], lang .. ": every marked token needs a group")

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(text, "\n", { plain = true }))
    vim.treesitter.get_parser(buf, lang):parse(true)
    vim.treesitter.highlighter.new(vim.treesitter.get_parser(buf, lang))
    for i, mark in ipairs(marks) do
      local head = text:sub(1, mark.offset)
      local row = select(2, head:gsub("\n", ""))
      local col = #head:match("[^\n]*$")
      local got, names = foreground(buf, row, col)
      local want = resolve(fixture[2][i]).fg or normal
      checked = checked + 1
      if got ~= want then
        failures[#failures + 1] = ("%s: token %d `%s` should look like %s (#%06x), got #%06x from %s"):format(
          lang,
          i,
          mark.token,
          fixture[2][i],
          want,
          got,
          names
        )
      end
    end
    vim.api.nvim_buf_delete(buf, { force = true })
  end
end

-- `ecma` and `php_only` have no parser of their own to compile against; the
-- fixtures of the languages that inherit them cover those files.
local compiled = 0
for lang, kind in vim.fs.dir(vim.fs.joinpath(repo, "after", "queries")) do
  local path = vim.fs.joinpath(repo, "after", "queries", lang, "highlights.scm")
  if kind == "directory" and vim.uv.fs_stat(path) and has_parser(lang) then
    local ok, err = pcall(vim.treesitter.query.parse, lang, table.concat(vim.fn.readfile(path), "\n"))
    if ok then
      compiled = compiled + 1
    else
      failures[#failures + 1] = ("%s should compile against the %s parser: %s"):format(path, lang, err)
    end
  end
end

if #skipped > 0 then
  print("SKIP (parser not installed): " .. table.concat(skipped, " "))
end
assert(checked > 0, "no fixture ran, although parsers are installed at " .. parser_dir)
if #failures > 0 then
  error(#failures .. " highlight(s) changed:\n" .. table.concat(failures, "\n"))
end
print(("ALL PASS: %d tokens, %d query files compiled"):format(checked, compiled))
