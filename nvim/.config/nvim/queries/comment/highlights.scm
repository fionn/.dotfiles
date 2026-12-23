; Vendored from
; https://github.com/tree-sitter-grammars/tree-sitter-comment/blob/master/queries/highlights.scm
; / https://github.com/nvim-treesitter/nvim-treesitter/blob/main/runtime/queries/comment/highlights.scm
; with priority bumped to 126 in order to beat LSP semantic tokens for comments,
; which cannot be disabled without losing things like type annotations or links.

((name) @comment.todo @nospell
  (#any-of? @comment.todo "TODO" "WIP") (#set! priority 126))

((name) @comment.note @nospell
  (#any-of? @comment.note "NOTE" "XXX" "INFO" "DOCS" "PERF" "TEST") (#set! priority 126))

((name) @comment.warning @nospell
  (#any-of? @comment.warning "HACK" "WARNING" "WARN" "FIX") (#set! priority 126))

((name) @comment.error @nospell
  (#any-of? @comment.error "FIXME" "BUG" "ERROR") (#set! priority 126))

((tag
  (name) @_name
  ("(" @punctuation.bracket
    (user) @constant
    ")" @punctuation.bracket)?
  ":" @punctuation.delimiter)
  (#any-of? @_name
    "TODO" "WIP" "NOTE" "XXX" "INFO" "DOCS" "PERF" "TEST" "HACK" "WARNING" "WARN" "FIX" "FIXME"
    "BUG" "ERROR") (#set! priority 126))

((issue) @number (#set! priority 126))

; Don't set priority on uri nodes since the underline is merged and we might
; want semantic tokens to highlight these in some cases.
(uri) @string.special.url @nospell
