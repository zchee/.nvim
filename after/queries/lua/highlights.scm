; extends

((identifier) @namespace.builtin
  (#eq? @namespace.builtin "vim"))

; One-letter names (`local M = {}`) are constants. The parents left out give
; the name another role; the ones that also hold a plain operand follow.
((identifier) @constant
  (#lua-match? @constant "^[A-Z]$")
  (#not-has-parent? @constant
    parameters function_declaration function_call field dot_index_expression
    method_index_expression))

(dot_index_expression
  table: (identifier) @constant
  (#lua-match? @constant "^[A-Z]$"))

(method_index_expression
  table: (identifier) @constant
  (#lua-match? @constant "^[A-Z]$"))

(field
  value: (identifier) @constant
  (#lua-match? @constant "^[A-Z]$"))

; _FOO is a variable.
((identifier) @variable
  (#lua-match? @variable "^_+[A-Z][A-Z%d_]+$")
  (#not-eq? @variable "_VERSION")
  (#not-has-parent? @variable
    parameters function_declaration function_call field dot_index_expression
    method_index_expression label_statement goto_statement))

(dot_index_expression
  table: (identifier) @variable
  (#lua-match? @variable "^_+[A-Z][A-Z%d_]+$"))

(method_index_expression
  table: (identifier) @variable
  (#lua-match? @variable "^_+[A-Z][A-Z%d_]+$"))

(field
  value: (identifier) @variable
  (#lua-match? @variable "^_+[A-Z][A-Z%d_]+$"))

; `M = function() end` still names a function.
(assignment_statement
  (variable_list
    .
    name: (identifier) @function)
  (expression_list
    .
    value: (function_definition))
  (#lua-match? @function "^_*[A-Z][A-Z%d_]*$"))
