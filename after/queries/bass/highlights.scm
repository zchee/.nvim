; extends

((symbol) @function.macro
  (#any-of? @function.macro "let" "for" "or" "and"))

; One-letter names are constants, unless they head a list.
(list
  (_)
  (symbol) @constant
  (#lua-match? @constant "^_*[A-Z]$"))
