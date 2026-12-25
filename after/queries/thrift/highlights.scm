; extends

; One-letter names, _A, _1 and __ are constants too.
((identifier) @constant
  (#lua-match? @constant "^[A-Z]$")
  (#not-has-parent? @constant enum_definition annotation_identifier fb_annotation_definition))

((identifier) @constant
  (#lua-match? @constant "^_[A-Z%d_]*$")
  (#not-has-parent? @constant enum_definition annotation_identifier fb_annotation_definition))
