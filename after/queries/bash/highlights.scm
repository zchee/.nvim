; extends

; One-letter names are constants, _FOO is not.
((variable_name) @constant
  (#lua-match? @constant "^[A-Z]$"))

((variable_name) @variable
  (#lua-match? @variable "^_+[A-Z][A-Z%d_]+$"))
