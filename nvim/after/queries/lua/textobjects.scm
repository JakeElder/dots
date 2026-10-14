; extends

(field
  name: (identifier) @assignment.lhs)

(field
  value: (_) @assignment.rhs)

(field) @assignment.outer

; strings
(string) @string.outer

(string
  (string_content) @string.inner)
