; extends

[
  "->"
  "?."
] @operator

; One-letter names are constants.
((simple_identifier) @constant
  (#lua-match? @constant "^[A-Z]$")
  (#not-has-parent? @constant
    navigation_suffix enum_entry identifier function_declaration parameter
    parameter_with_optional_type call_expression callable_reference)
  (#not-has-ancestor? @constant lambda_parameters))

((_
  (navigation_suffix
    (simple_identifier) @constant)) @_expression
  (#lua-match? @constant "^[A-Z]$")
  (#not-has-parent? @_expression call_expression))

; _FOO is not.
((simple_identifier) @variable
  (#lua-match? @variable "^_+[A-Z][A-Z%d_]+$")
  (#not-has-parent? @variable
    navigation_suffix enum_entry function_declaration parameter parameter_with_optional_type
    call_expression callable_reference)
  (#not-has-ancestor? @variable lambda_parameters package_header))

((_
  (navigation_suffix
    (simple_identifier) @variable.member)) @_expression
  (#lua-match? @variable.member "^_+[A-Z][A-Z%d_]+$")
  (#not-has-parent? @_expression call_expression))
