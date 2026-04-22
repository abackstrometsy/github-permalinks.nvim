# github-permalink.nvim

Copy GitHub permalink URLs for the current file and line to the clipboard.

## Keymaps

| Keymap | Mode | Description |
|--------|------|-------------|
| `<leader>bgm` | normal | Copy link at `main` with line number |
| `<leader>bgm` | visual | Copy link at `main` with line range |
| `<leader>bgM` | normal | Copy link at `main` without line number |
| `<leader>bgy` | normal | Copy link at current commit with line number |
| `<leader>bgy` | visual | Copy link at current commit with line range |
| `<leader>bgY` | normal | Copy link at current commit without line number |
| `<leader>bgb` | normal | Copy link at current branch with line number |
| `<leader>bgb` | visual | Copy link at current branch with line range |
| `<leader>bgB` | normal | Copy link at current branch without line number |

In visual mode, select lines with `v`, `V`, or `<C-v>` and press the keymap. The link will include the selected line range, e.g. `#L10-L20`.

## Installation

```lua
-- lazy.nvim
{
    "abackstrometsy/github-permalinks.nvim",
    opts = {}
}
```

## Configuration

All keymaps can be overridden in `opts`. Set a keymap to `false` to disable it.

```lua
{
  "abackstrometsy/github-permalinks.nvim",
  opts = {
    keymaps = {
      main_with_line   = "<leader>bgm",
      main_no_line     = "<leader>bgM",
      commit_with_line = "<leader>bgy",
      commit_no_line   = "<leader>bgY",
      branch_with_line = "<leader>bgb",
      branch_no_line   = "<leader>bgB",
    },
  },
}
```

## Commands

`:GithubLink [main|commit|branch] [noline]`

Supports visual ranges: `:'<,'>GithubLink [main|commit|branch]`
