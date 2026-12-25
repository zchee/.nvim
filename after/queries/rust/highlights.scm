;; extends

; tree-sitter parses a macro invocation body as a flat token_tree, so nothing
; inside `invocations!` carries Rust semantics: every name arrives as a bare
; identifier and lands on @variable, which is a shade off Normal and reads as
; unhighlighted. The DSL's own grammar survives in the token shape though, and
; `field: kind "flag";` is the only statement form it has (the flag is absent
; for the positional and trailing kinds), so match on that.
((macro_invocation
   macro: (identifier) @_macro
   (token_tree
     (token_tree
       (identifier) @property
       .
       ":"
       .
       (identifier) @keyword
       .
       [
         (string_literal)
         ";"
       ])))
 (#eq? @_macro "invocations")
 ; the base query also captures these identifiers as @variable; equal priority
 ; leaves the winner up to match order, so claim it outright.
 (#set! priority 110))

; One-letter names (const generics) are constants.
((identifier) @constant
  (#lua-match? @constant "^[A-Z]$")
  (#not-has-parent? @constant
    shorthand_field_initializer mod_item label function_item function_signature_item parameter
    ref_pattern mut_pattern call_expression generic_function scoped_identifier
    scoped_type_identifier scoped_use_list use_list use_as_clause attribute macro_invocation
    lifetime))

(scoped_identifier
  name: (identifier) @constant
  (#lua-match? @constant "^[A-Z]$"))

; `T::Output` and `T::default()`: the colour of a type, the bold of a constant.
([
  (scoped_identifier
    path: (identifier) @constant @type)
  (scoped_type_identifier
    path: (identifier) @constant @type)
]
  (#lua-match? @type "^[A-Z]$"))

; _FOO is not.
((identifier) @variable
  (#lua-match? @variable "^_+[A-Z][A-Z%d_]+$")
  (#not-has-parent? @variable
    shorthand_field_initializer mod_item label function_item function_signature_item parameter
    ref_pattern mut_pattern call_expression generic_function scoped_identifier
    scoped_type_identifier scoped_use_list attribute macro_invocation lifetime const_item
    enum_variant))
