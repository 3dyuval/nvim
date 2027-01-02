# DAP basics

Drill: [../references/2027-01-01-dap-basics.ts](../references/2027-01-01-dap-basics.ts)

## Concepts

- Breakpoint: a line where the program freezes, before that line runs.
- Continue: run until the next breakpoint or the end.
- Step over: run this line, including any calls in it.
- Step into: enter the function called on this line.
- Step out: finish the current function and return to its caller.

## Config notes

- `dap.lua` launches the current file with `pwa-node`; Node strips the types.
- The debugger runs the file on disk, so save first.
- The debug panels close when the program ends.

## Hints

| line | anchor | keys |
|---|---|---|
| §1 | `const need` | `<leader>dd`, `<leader>dc` |
| §2 | `let total` | `<leader>do` |
| §3 | `const clean` | `<leader>di`, `<leader>du` |
| §4 | `if (sum` | `<leader>dr` |
| §5 | `best =` | `<leader>dc`, `<leader>dl` |

## Sessions
