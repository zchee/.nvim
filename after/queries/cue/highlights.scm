; extends

; Selected fields and called functions keep the plain variable colour; only
; definitions (#Name) stand out.
(identifier) @variable

((identifier) @type
  (#lua-match? @type "^_?#"))

[
  "<"
  ">"
] @punctuation.bracket
