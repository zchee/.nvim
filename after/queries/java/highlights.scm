; extends

[
  "->"
  "::"
] @operator

; _A, _1 and __ are constants too.
((identifier) @constant
  (#lua-match? @constant "^_[A-Z%d_]+$")
  (#not-has-parent? @constant annotation marker_annotation labeled_statement))
