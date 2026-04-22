# github-permalink.nvim

Copy GitHub permalink URLs for the current file and line to the clipboard.

## Keymaps

| Keymap | Description |
|--------|-------------|
| `<leader>bgm` | Copy link at `main` with line number |
| `<leader>bgM` | Copy link at `main` without line number |
| `<leader>bgy` | Copy link at current commit with line number |
| `<leader>bgY` | Copy link at current commit without line number |
| `<leader>bgb` | Copy link at current branch with line number |
| `<leader>bgB` | Copy link at current branch without line number |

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
