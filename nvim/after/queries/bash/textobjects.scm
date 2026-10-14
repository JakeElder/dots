; extends

; strings - single quotes are raw_string with no content node, outer only
(string) @string.outer

(raw_string) @string.outer

(string
  (string_content) @string.inner)
