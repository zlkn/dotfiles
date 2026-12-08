; extends

((comment) @injection.language
  (#lua-match? @injection.language "^#%s*language=%s*[%w_%-]+")
  (#gsub! @injection.language "^#%s*language=%s*([%w_%-]+).*" "%1")
  .
  (expression_statement
    (assignment
      right: (string
        (string_start)
        (string_content) @injection.content
        (string_end)))))
