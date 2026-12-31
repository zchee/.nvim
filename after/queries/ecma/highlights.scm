; extends

; javascript, typescript and tsx inherit these patterns.

"=>" @operator

; One-letter names are constants too. The functions they may name are
; captured again below, because these patterns run after upstream's.
((identifier) @constant
  (#lua-match? @constant "^_*[A-Z]$")
  (#not-has-parent? @constant
    function_expression function_declaration generator_function generator_function_declaration
    call_expression new_expression decorator namespace_import namespace_export))

((shorthand_property_identifier) @constant
  (#lua-match? @constant "^_*[A-Z]$"))

(variable_declarator
  name: (identifier) @function
  value: [
    (arrow_function)
    (function_expression)
  ]
  (#lua-match? @function "^_*[A-Z]$"))

(assignment_expression
  left: (identifier) @function
  right: [
    (arrow_function)
    (function_expression)
  ]
  (#lua-match? @function "^_*[A-Z]$"))
