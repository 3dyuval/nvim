;; extends

; Inject markdown into block comments that contain fenced code blocks
((comment) @injection.content
  (#lua-match? @injection.content "^/%*")
  (#lua-match? @injection.content "```")
  (#set! injection.language "markdown")
  (#set! injection.include-children))
