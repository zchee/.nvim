; extends

; _A, _1 and __ are constants too.
((symbol) @constant
  (#lua-match? @constant "^_[A-Z%d_]+$")
  (#not-has-parent? @constant
    entry_command output_section memory_command phdrs_command region lma_region phdr))
