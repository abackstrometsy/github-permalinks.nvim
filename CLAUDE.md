# github-permalinks.nvim

A Neovim plugin that copies GitHub permalink URLs to the clipboard.

## Structure

- `lua/github-permalinks/init.lua` — all plugin logic: git helpers, `copy_github_link`, `setup`
- `plugin/github-permalinks.lua` — entry point, calls `setup()` with no args

## Key function

`M.copy_github_link(ref_type, include_line, start_line, end_line)`

- `ref_type`: `"main"`, `"commit"`, or `"branch"`
- `include_line`: boolean
- `start_line`: optional; defaults to current cursor line
- `end_line`: optional; when provided and different from `start_line`, produces a `#L<start>-L<end>` range

## Keymaps

Registered in both `"n"` (normal) and `"v"` (visual) modes for the `_with_line` variants. Visual mode uses `line("v")` (anchor) and `line(".")` (cursor) for the live selection — not `'<`/`'>`, which are only updated after leaving visual mode. `_no_line` variants are normal mode only.

## User command

`:GithubLink [main|commit|branch] [noline]` — supports `range = true`, so `:'<,'>GithubLink` works from visual selections.

## Conventions

- No external dependencies beyond optional `which-key`
- No tests — verify manually in Neovim
- `_initialized` guard prevents double-setup
