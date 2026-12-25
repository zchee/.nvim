; extends

; One-letter names, _A, _1 and __ are constants too.
(substitution
  (key) @constant
  (#lua-match? @constant "^[A-Z_][A-Z%d_]*$"))
