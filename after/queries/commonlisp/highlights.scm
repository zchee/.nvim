; extends

; Definitions and control flow are macros, as every other form is.
(defun_keyword) @function.macro

[
  "when"
  "if"
  "unless"
  "else"
  "for"
  "do"
  "loop"
  "repeat"
  "while"
  "until"
  "return"
] @function.macro

; Upstream's old operator pattern never matched these four, so they stayed
; plain builtins.
(list_lit
  .
  (sym_lit) @function.builtin
  (#any-of? @function.builtin "-" "<=" ">=" "/="))
