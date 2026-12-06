; Keywords
[
  "let"
  "function"
  "return"
] @keyword

(version_definition
  "rules_version" @keyword)

(service_definition
  "service" @keyword)

(match_definition
  "match" @keyword)

(rule_definition
  [
    "if"
    "allow"
  ] @keyword)

(rule_definition
  (action) @keyword)

(function_definition
  (identifier) @function)

; Calls and property access
(call_expression
  (identifier) @function.call)

(member_expression
  "."
  .
  (identifier) @property)

; let bindings and path wildcards
(variable_declaration
  (identifier) @variable)

; Path segments (paths are expressions, so they also appear outside match)
(path_segment
  (segment_identifier) @string)

; wildcard names take priority over the literal-segment capture above
(path_segment
  "{"
  (segment_identifier) @variable
  (#set! "priority" 110))

; Operators
[
  "="
  "+"
  "-"
  "*"
  "/"
  "%"
  "<"
  ">"
  "<="
  ">="
  "=="
  "!="
  "&&"
  "||"
  "?"
  "in"
  "is"
] @operator

; Punctuation
[
  "$("
  "("
  ")"
  "{"
  "}"
  "["
  "]"
] @punctuation.bracket

[
  "."
  ","
  ";"
  ":"
] @punctuation.delimiter

(path_segment
  "/" @punctuation.delimiter)

; primitives
(string) @string

(number) @number

(boolean) @boolean

(null) @constant

; types
(type) @type

; Service names
(service_name) @type

; Comments
(comment) @comment
