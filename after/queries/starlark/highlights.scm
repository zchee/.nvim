; extends

"->" @operator

; One-letter names are constants.
((identifier) @constant
  (#lua-match? @constant "^[A-Z]$")
  (#not-has-parent? @constant
    attribute call decorator function_definition type parameters lambda_parameters
    keyword_argument default_parameter typed_parameter typed_default_parameter list_splat_pattern
    dictionary_splat_pattern))

(attribute
  object: (identifier) @constant
  (#lua-match? @constant "^[A-Z]$"))

((attribute
  attribute: (identifier) @constant) @_attribute
  (#lua-match? @constant "^[A-Z]$")
  (#not-has-parent? @_attribute call decorator))

(keyword_argument
  value: (identifier) @constant
  (#lua-match? @constant "^[A-Z]$"))

(default_parameter
  value: (identifier) @constant
  (#lua-match? @constant "^[A-Z]$"))

; _FOO is not; __FOO__ is upstream's @constant.builtin.
((identifier) @variable
  (#lua-match? @variable "^_+[A-Z][A-Z%d_]+$")
  (#not-lua-match? @variable "^__.*__$")
  (#not-has-parent? @variable
    attribute call decorator function_definition type parameters lambda_parameters
    keyword_argument default_parameter typed_parameter typed_default_parameter list_splat_pattern
    dictionary_splat_pattern))

(attribute
  object: (identifier) @variable
  (#lua-match? @variable "^_+[A-Z][A-Z%d_]+$")
  (#not-lua-match? @variable "^__.*__$"))

(keyword_argument
  value: (identifier) @variable
  (#lua-match? @variable "^_+[A-Z][A-Z%d_]+$")
  (#not-lua-match? @variable "^__.*__$"))

(default_parameter
  value: (identifier) @variable
  (#lua-match? @variable "^_+[A-Z][A-Z%d_]+$")
  (#not-lua-match? @variable "^__.*__$"))
