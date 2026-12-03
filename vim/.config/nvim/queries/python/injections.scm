; extends

((comment) @injection.language
  (#lua-match? @injection.language "^#%s*language=%s*[%w%p]+")
  (#gsub! @injection.language "^#%s*language=%s*([%w%p]+).*" "%1")
  .
  (expression_statement
    (assignment
      right: (string
        (string_start)
        (string_content) @injection.content
        (string_end)))))

