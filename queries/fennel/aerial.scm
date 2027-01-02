(fn_form
  name: (_) @name
  (#set! "kind" "Function")) @symbol

(lambda_form
  name: (_) @name
  (#set! "kind" "Function")) @symbol

(macro_form
  name: (_) @name
  (#set! "kind" "Function")) @symbol

(local_form
  (binding_pair
    lhs: (symbol_binding) @name
    rhs: [
      (fn_form)
      (lambda_form)
      (hashfn_form)
    ])
  (#set! "kind" "Function")) @symbol

(var_form
  (binding_pair
    lhs: (symbol_binding) @name
    rhs: [
      (fn_form)
      (lambda_form)
      (hashfn_form)
    ])
  (#set! "kind" "Function")) @symbol

(program
  (local_form
    (binding_pair
      lhs: (symbol_binding) @name
      rhs: [
        (symbol)
        (multi_symbol)
        (list)
        (table)
        (sequence)
        (string)
        (number)
        (boolean)
      ])
    (#set! "kind" "Variable")) @symbol)

(program
  (var_form
    (binding_pair
      lhs: (symbol_binding) @name
      rhs: [
        (symbol)
        (multi_symbol)
        (list)
        (table)
        (sequence)
        (string)
        (number)
        (boolean)
      ])
    (#set! "kind" "Variable")) @symbol)

; plugin specs: {1 "author/plugin" ...}, alone or in a list
(table
  item: (table_pair
    key: (number) @_index
    value: (string
      (string_content) @name))
  (#eq? @_index "1")
  (#lua-match? @name "^[%w_.-]+/[%w_.-]+$")
  (#set! "kind" "Module")) @symbol

; options of a file-level table, two levels deep
(program
  (table
    item: (table_pair
      key: (string
        (string_content) @name)
      value: [
        (table)
        (sequence)
        (fn_form)
      ]
      (#set! "kind" "Property")) @symbol))

(program
  (table
    item: (table_pair
      value: (table
        item: (table_pair
          key: (string
            (string_content) @name)
          value: [
            (table)
            (sequence)
            (fn_form)
          ]
          (#set! "kind" "Property")) @symbol))))

(program
  (sequence
    item: (table
      item: (table_pair
        key: (string
          (string_content) @name)
        value: [
          (table)
          (sequence)
          (fn_form)
        ]
        (#set! "kind" "Property")) @symbol)))

; keymaps, by description
(list
  item: (table
    item: (table_pair
      key: (string
        (string_content) @_key)
      value: (string
        (string_content) @name)))
  (#eq? @_key "desc")
  (#set! "kind" "Key")) @symbol

(table_pair
  value: (table
    item: (table_pair
      key: (string
        (string_content) @_key)
      value: (string
        (string_content) @name)))
  (#eq? @_key "desc")
  (#set! "kind" "Key")) @symbol

(sequence
  item: (table
    item: (table_pair
      key: (string
        (string_content) @_key)
      value: (string
        (string_content) @name))
    (#eq? @_key "desc")
    (#set! "kind" "Key")) @symbol)

; (register "<leader>g" {...})
(program
  (list
    call: (symbol) @_call
    item: (string
      (string_content) @name)
    (#eq? @_call "register")
    (#set! "kind" "Namespace")) @symbol)

; file-level (require :module)
(program
  (list
    call: (symbol) @_call
    item: (string
      (string_content) @name)
    (#eq? @_call "require")
    (#set! "kind" "Package")) @symbol)
