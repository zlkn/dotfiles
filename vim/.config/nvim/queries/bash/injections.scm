; extends

((comment) @injection.language
  (#lua-match? @injection.language "^#%s*language=%s*[%w%p]+")
  (#gsub! @injection.language "^#%s*language=%s*([%w%p]+).*" "%1")
  .
  (redirected_statement
    redirect: (heredoc_redirect
      (heredoc_start)
      (heredoc_body) @injection.content
      (heredoc_end))))

