; extends

; Support Idea-style injection: # language=<lang>
; Uses custom predicate/directive from lua/plugins/treesitter/queries.lua so comments
; absorbed by tree-sitter-yaml into a preceding nested block/list still match.
((block_mapping_pair
  value: (block_node
    (block_scalar) @injection.content)) @_pair
  (#has-prev-lang-comment? @_pair)
  (#set-lang-from-prev-comment! @_pair)
  ; Start parse only after block indicator
  (#offset! @injection.content 1 0 0 0))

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

; Jinja template injection (skip GitHub Actions `${{ ... }}` and explicit `# language=` blocks)
((block_scalar) @injection.content
  (#not-has-prev-lang-comment? @injection.content)
  (#match? @injection.content "\\$@<!\\{\\{.*\\}\\}")
  (#set! injection.language "jinja"))

((plain_scalar) @injection.content
  (#not-has-prev-lang-comment? @injection.content)
  (#match? @injection.content "\\$@<!\\{\\{.*\\}\\}")
  (#set! injection.language "jinja"))

((double_quote_scalar) @injection.content
  (#not-has-prev-lang-comment? @injection.content)
  (#match? @injection.content "\\$@<!\\{\\{.*\\}\\}")
  (#set! injection.language "jinja"))

((single_quote_scalar) @injection.content
  (#not-has-prev-lang-comment? @injection.content)
  (#match? @injection.content "\\$@<!\\{\\{.*\\}\\}")
  (#set! injection.language "jinja"))
