; extends

; Module docstring
(module . (expression_statement (string) @comment))

; Class docstring
(class_definition
  body: (block . (expression_statement (string) @comment)))

; Function/method docstring
(function_definition
  body: (block . (expression_statement (string) @comment)))

; Attribute docstring
((expression_statement (assignment)) . (expression_statement (string) @comment))

"->" @operator

; One-letter names are constants, which keeps the LSP colours off them.
((identifier) @constant
  (#lua-match? @constant "^[A-Z]$")
  (#not-has-parent? @constant
    attribute call decorator class_definition function_definition type parameters lambda_parameters
    keyword_argument default_parameter typed_parameter typed_default_parameter list_splat_pattern
    dictionary_splat_pattern dotted_name aliased_import))

(attribute
  object: (identifier) @constant
  (#lua-match? @constant "^[A-Z]$"))

(keyword_argument
  value: (identifier) @constant
  (#lua-match? @constant "^[A-Z]$"))

((assignment
  left: (identifier) @type.definition
  right: (call
    function: (identifier) @_func))
  (#lua-match? @type.definition "^[A-Z]$")
  (#any-of? @_func "TypeVar" "NewType"))

(class_definition
  superclasses: (argument_list
    (identifier) @type)
  (#lua-match? @type "^[A-Z]$"))

; @variable is transparent in the colorscheme, so a variable inside an f-string
; shows the string's colour. _FOO is a variable, but upstream's @constant hides
; the string below it.
((identifier) @string
  (#lua-match? @string "^_+[A-Z][A-Z%d_]+$")
  (#not-lua-match? @string "^__.*__$")
  (#has-ancestor? @string interpolation)
  (#not-has-parent? @string attribute call keyword_argument))

(attribute
  object: (identifier) @string
  (#lua-match? @string "^_+[A-Z][A-Z%d_]+$")
  (#not-lua-match? @string "^__.*__$")
  (#has-ancestor? @string interpolation))
