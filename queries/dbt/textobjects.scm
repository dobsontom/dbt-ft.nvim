[
  (call_block)
  (filter_block)
  (for_statement) @loop.outer
  (if_statement) @conditional.outer
  (macro_definition) @function.outer
  (materialization_definition) @function.outer
  (raw_block)
  (set_block)
  (snapshot_block)
  (test_definition) @function.outer
  (with_block)
] @block.outer

[
  (call_block
    body: (_)+ @block.inner)
  (filter_block
    body: (_)+ @block.inner)
  (raw_block
    (raw_content) @block.inner)
  (set_block
    body: (_)+ @block.inner)
  (snapshot_block
    body: (_)+ @block.inner)
  (with_block
    body: (_)+ @block.inner)
]

(for_statement
  [
    body: (_)
    alternative: (_)
  ]+ @block.inner)

(for_statement
  body: (_)+ @loop.inner)

(if_statement
  [
    consequence: (_)
    alternative: (_)
  ]+ @block.inner)

(if_statement
  consequence: (_)+ @conditional.inner)

(if_statement
  alternative: [
    (elif_clause
      consequence: (_)+ @conditional.inner)
    (else_clause
      body: (_)+ @conditional.inner)
  ])

[
  (macro_definition
    body: (_)+ @block.inner @function.inner)
  (materialization_definition
    body: (_)+ @block.inner @function.inner)
  (test_definition
    body: (_)+ @block.inner @function.inner)
]

(comment) @comment.outer
