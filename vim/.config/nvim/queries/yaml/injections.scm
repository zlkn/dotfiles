; extends

; Support Idea-style injection: # language=<lang>
; Uses custom predicate/directive from lua/plugins/treesitter/queries.lua so comments
; absorbed by tree-sitter-yaml into a preceding nested block/list still match.
((block_mapping_pair
  value: (block_node
    (block_scalar) @injection.content)) @_pair
  (#has-prev-lang-comment? @_pair)
  (#set-lang-from-prev-comment! @_pair)
  ; Start parse at column 0 of the line after the block indicator (`|`, `>`, etc.)
  (#offset-next-line! @injection.content)
  (#set! injection.include-children))

((block_mapping_pair
  value: (flow_node
    (plain_scalar
      (string_scalar) @injection.content))) @_pair
  (#has-prev-lang-comment? @_pair)
  (#set-lang-from-prev-comment! @_pair))

((block_mapping_pair
  value: (flow_node
    [
      (double_quote_scalar)
      (single_quote_scalar)
    ] @injection.content)) @_pair
  (#has-prev-lang-comment? @_pair)
  (#set-lang-from-prev-comment! @_pair)
  ; Don't parse surrounding quotes as injected language
  (#offset! @injection.content 0 1 0 -1))

; Go template injection (e.g. ArgoCD ApplicationSet `{{ .field }}`, `{{ $var }}`, `{{ dig "k" "v" . }}`)
((block_scalar) @injection.content
  (#not-has-prev-lang-comment? @injection.content)
  (#match? @injection.content "\\$@<!\\{\\{-?([^}]*\\s)?[.$]\\_.*\\}\\}")
  (#offset-next-line! @injection.content)
  (#set! injection.include-children)
  (#set! injection.language "gotmpl"))

((plain_scalar) @injection.content
  (#not-has-prev-lang-comment? @injection.content)
  (#match? @injection.content "\\$@<!\\{\\{-?([^}]*\\s)?[.$]\\_.*\\}\\}")
  (#set! injection.language "gotmpl"))

([
  (double_quote_scalar)
  (single_quote_scalar)
] @injection.content
  (#not-has-prev-lang-comment? @injection.content)
  (#match? @injection.content "\\$@<!\\{\\{-?([^}]*\\s)?[.$]\\_.*\\}\\}")
  (#offset! @injection.content 0 1 0 -1)
  (#set! injection.language "gotmpl"))

; Jinja template injection (skip GitHub Actions `${{ ... }}`, Go templates, and explicit `# language=` blocks)
((block_scalar) @injection.content
  (#not-has-prev-lang-comment? @injection.content)
  (#not-match? @injection.content "\\$@<!\\{\\{-?([^}]*\\s)?[.$]\\_.*\\}\\}")
  (#match? @injection.content "(\\$@<!\\{\\{\\_.*\\}\\}|\\{\\%\\_.*\\%\\})")
  (#offset-next-line! @injection.content)
  (#set! injection.include-children)
  (#set! injection.language "jinja"))

((plain_scalar) @injection.content
  (#not-has-prev-lang-comment? @injection.content)
  (#not-match? @injection.content "\\$@<!\\{\\{-?([^}]*\\s)?[.$]\\_.*\\}\\}")
  (#match? @injection.content "(\\$@<!\\{\\{\\_.*\\}\\}|\\{\\%\\_.*\\%\\})")
  (#set! injection.language "jinja"))

([
  (double_quote_scalar)
  (single_quote_scalar)
] @injection.content
  (#not-has-prev-lang-comment? @injection.content)
  (#not-match? @injection.content "\\$@<!\\{\\{-?([^}]*\\s)?[.$]\\_.*\\}\\}")
  (#match? @injection.content "(\\$@<!\\{\\{\\_.*\\}\\}|\\{\\%\\_.*\\%\\})")
  (#offset! @injection.content 0 1 0 -1)
  (#set! injection.language "jinja"))
