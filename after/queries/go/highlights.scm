;; extends

; ((identifier) @conditional.case (#eq? @conditional.case "case"))
; ((identifier) @conditional.default (#eq? @conditional.default "default"))
[ "case" ] @keyword.case
[ "default" ] @keyword.defer
[ "defer" ] @keyword.defer

((identifier) @variable.err (#eq? @variable.err "err"))
((type_identifier) @type.builtin.error (#eq? @type.builtin.error "error"))
((type_identifier) @type.builtin.any (#eq? @type.builtin.any "any"))
; (format_verb) @format_verb.go (#lua-match? @format_verb.go "\%[a-x,A-X,\%]")
((type_identifier) @conditional.type (#eq? @conditional.type "type"))

(raw_string_literal) @string.raw_string_literal

((call_expression (identifier) @function.call.builtin_type)
 ((#any-of? @function.call.builtin_type
           "any"
           "bool"
           "byte"
           "comparable"
           "complex128"
           "complex64"
           "error"
           "float32"
           "float64"
           "int"
           "int16"
           "int32"
           "int64"
           "int8"
           "rune"
           "string"
           "uint"
           "uint16"
           "uint32"
           "uint64"
           "uint8"
           "uintptr")))

((call_expression (identifier) @function.call.builtin_type.any)
 ((#any-of? @function.call.builtin_type.any "any")))

((import_spec (interpreted_string_literal) @namespace.package)
 (#lua-match? @namespace.package "[a-z,A-Z-\/]"))

((comment) @comment.documentation.pragma
 (#lua-match? @comment.documentation.pragma "^\/\/go\:.*"))

((comment) @comment.documentation.nolint
 (#lua-match? @comment.documentation.nolint "^\/\/nolint\:.*"))

((const_spec (expression_list) @spell.const_string_literal)
 (#lua-match? @spell.const_string_literal "[a-z,A-Z-\/]"))

; Upstream captures every field as @variable.member, declarations and uses
; alike. Uses are @property here, so restate that and then, because the last
; match on a node wins, the patterns that tell the other roles apart.
(field_identifier) @property

(call_expression
  function: (selector_expression
    field: (field_identifier) @function.method.call))

(method_declaration
  name: (field_identifier) @function.method)

(method_elem
  name: (field_identifier) @function.method)

(field_declaration
  name: (field_identifier) @variable.member)
