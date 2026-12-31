; extends

; php inherits these patterns.

[
  "->"
  "?->"
  "=>"
  "::"
] @operator

"??" @keyword.conditional

; One-letter names are constants, `$A` included.
((name) @constant
  (#lua-match? @constant "^_?[A-Z]$")
  (#not-has-parent? @constant
    named_type qualified_name relative_name class_declaration base_clause enum_declaration
    interface_declaration trait_declaration namespace_use_clause class_interface_clause
    scoped_call_expression class_constant_access_expression scoped_property_access_expression
    use_declaration use_instead_of_clause use_as_clause binary_expression method_declaration
    function_call_expression member_call_expression nullsafe_member_call_expression
    function_definition object_creation_expression argument member_access_expression
    nullsafe_member_access_expression namespace_name property_hook))
