; extends

; _FOO is a type name by upstream's own rule, not a constant.
((identifier) @type
  (#lua-match? @type "^_+[A-Z][A-Z%d_]+$")
  (#not-has-parent? @type
    field_expression container_field block_label break_label field_initializer call_expression
    function_declaration calling_convention))

(container_field
  type: (identifier) @type
  (#lua-match? @type "^_+[A-Z][A-Z%d_]+$"))

(field_expression
  object: (identifier) @type
  (#lua-match? @type "^_+[A-Z][A-Z%d_]+$"))
