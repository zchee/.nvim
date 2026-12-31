; extends

[
  "->"
  "=>"
  "."
  "?."
] @operator

; One-letter names are constants.
((member_access_expression
  (identifier) @constant) @_access
  (#lua-match? @constant "^[A-Z]$")
  (#not-has-parent? @_access method_call_expression))
