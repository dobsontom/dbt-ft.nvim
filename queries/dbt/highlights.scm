[
  "{{"
  "{{-"
  "{{+"
  "}}"
  "-}}"
  "+}}"
  "{%"
  "{%-"
  "{%+"
  "%}"
  "-%}"
  "+%}"
] @keyword.directive

(comment) @comment @spell

(raw_content) @markup.raw.block @nospell

(string) @string

(escape_sequence) @string.escape

(integer) @number

(float) @number.float

(boolean) @boolean

(none) @constant

[
  ","
  "."
  ":"
] @punctuation.delimiter

[
  "("
  ")"
  "["
  "]"
  "{"
  "}"
] @punctuation.bracket

[
  "!="
  "%"
  "*"
  "**"
  "+"
  "-"
  "/"
  "//"
  "<"
  "<="
  "="
  "=="
  ">"
  ">="
  "|"
  "~"
] @operator

[
  "and"
  "is"
  "not"
  "not in"
  "or"
] @keyword.operator

[
  "elif"
  "else"
  "endif"
  "if"
] @keyword.conditional

[
  "break"
  "continue"
  "endfor"
  "for"
  "in"
] @keyword.repeat

[
  "as"
  "from"
  "import"
  "include"
] @keyword.import

[
  "call"
  "do"
  "docs"
  "endcall"
  "enddocs"
  "endfilter"
  "endmacro"
  "endmaterialization"
  "endraw"
  "endset"
  "endsnapshot"
  "endtest"
  "endwith"
  "filter"
  "macro"
  "materialization"
  "raw"
  "set"
  "snapshot"
  "test"
  "with"
] @keyword

[
  "context"
  "ignore"
  "missing"
  "recursive"
  "without"
] @attribute.builtin

(identifier) @variable

(filter_expression
  filter: (_) @function.call)

(filter_chain
  filter: (_) @function.call)

(test_expression
  test: (_) @function.call)

[
  (macro_definition
    name: (identifier) @function)
  (materialization_definition
    name: (identifier) @function)
  (test_definition
    name: (identifier) @function)
]

(snapshot_block
  name: (identifier) @label)

; From here on, priority 101 lifts each capture above the colour SQL gives the
; text inside {{ }}, and a later pattern wins a tie. First dbt's context
; variables, leaving out names also common as locals, such as model and schema.
; Only a name being read is dbt's, and tree-sitter-dbt has no one node for
; that, as _primary_expression isn't a supertype, so each place a read can sit
; is listed.
([
  (_expression/identifier) @variable.builtin
  (attribute
    object: (identifier) @variable.builtin)
  (subscript
    value: (identifier) @variable.builtin)
  (filter_expression
    value: (identifier) @variable.builtin)
  (test_expression
    value: (identifier) @variable.builtin)
  (conditional_expression
    consequence: (identifier) @variable.builtin)
  (conditional_expression
    condition: (identifier) @variable.builtin)
  (boolean_operator
    left: (identifier) @variable.builtin)
  (boolean_operator
    right: (identifier) @variable.builtin)
  (comparison_operator
    left: (identifier) @variable.builtin)
  (comparison_operator
    right: (identifier) @variable.builtin)
  (binary_operator
    left: (identifier) @variable.builtin)
  (binary_operator
    right: (identifier) @variable.builtin)
  (not_operator
    argument: (identifier) @variable.builtin)
  (unary_operator
    argument: (identifier) @variable.builtin)
  (for_statement
    right: (identifier) @variable.builtin)
  (for_statement
    filter: (identifier) @variable.builtin)
]
  (#any-of? @variable.builtin
    "adapter" "builtins" "dbt_version" "exceptions" "execute" "flags" "graph" "invocation_id"
    "modules" "project_name" "run_started_at" "selected_resources" "target" "this" "thread_id")
  (#set! priority 101))

; A member, parameter, or method named like a context variable, such as the
; `target` of `node.config.target`, isn't dbt's.
(attribute
  attribute: (identifier) @variable.member
  (#set! priority 101))

([
  (keyword_argument
    name: (identifier) @variable.parameter)
  (default_parameter
    name: (identifier) @variable.parameter)
  (parameters
    (identifier) @variable.parameter)
]
  (#set! priority 101))

(call
  function: [
    (identifier) @function.call
    (attribute
      attribute: (identifier) @function.call)
  ]
  (#set! priority 101))

; dbt's own functions, from
; https://docs.getdbt.com/reference/dbt-jinja-functions.
((call
  function: (identifier) @function.builtin)
  (#any-of? @function.builtin
    "config" "debug" "doc" "env_var" "fromjson" "fromyaml" "is_incremental" "load_result"
    "local_md5" "log" "print" "ref" "return" "run_query" "set" "set_strict" "source" "statement"
    "tojson" "toyaml" "var" "zip" "zip_strict")
  (#set! priority 101))
