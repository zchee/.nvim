; extends

; cpp, cuda, glsl, hlsl, ispc and objc inherit these patterns.

; Fields: upstream captures them as @variable.member.
((field_expression
  (field_identifier) @property) @_parent
  (#not-has-parent? @_parent function_declarator call_expression))

(field_designator) @property

((field_identifier) @property
  (#has-ancestor? @property field_declaration)
  (#not-has-ancestor? @property function_declarator))

"->" @operator

; Upstream also widened @constant to _FOO. That stays: those names are mostly
; macros, and clangd's @lsp.type.macro already painted them the same colour.
