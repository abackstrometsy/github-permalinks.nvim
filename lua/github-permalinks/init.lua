local M = {}
local _initialized = false

-- Default configuration
local default_config = {
  keymaps = {
    main_with_line = "<leader>bgm",
    main_no_line = "<leader>bgM",
    commit_with_line = "<leader>bgy",
    commit_no_line = "<leader>bgY",
    branch_with_line = "<leader>bgb",
    branch_no_line = "<leader>bgB",
  },
}

-- Helper function to execute git commands
local function git_command(args, cwd)
  local result = vim.fn.systemlist("git " .. args, cwd)
  if vim.v.shell_error ~= 0 then
    return nil
  end
  return result
end

-- Get the git root directory
local function get_git_root()
  local result = git_command("rev-parse --show-toplevel")
  if result and #result > 0 then
    return result[1]
  end
  return nil
end

-- Get the current git commit hash
local function get_commit_hash()
  local result = git_command("rev-parse HEAD")
  if result and #result > 0 then
    return result[1]
  end
  return nil
end

-- Get the current git branch name
local function get_branch_name()
  local result = git_command("rev-parse --abbrev-ref HEAD")
  if result and #result > 0 then
    return result[1]
  end
  return nil
end

-- Get the GitHub remote URL
local function get_github_url()
  local result = git_command("config --get remote.origin.url")
  if not result or #result == 0 then
    return nil
  end

  local url = result[1]

  -- Convert SSH URL to HTTPS
  -- git@github.com:user/repo.git -> https://github.com/user/repo
  url = url:gsub("^git@github%.com:", "https://github.com/")

  -- Remove .git suffix
  url = url:gsub("%.git$", "")

  -- Ensure it starts with https://github.com
  if not url:match("^https://github%.com/") then
    return nil
  end

  return url
end

-- Get the relative path from git root
local function get_relative_path(file_path, git_root)
  if file_path:sub(1, #git_root) == git_root then
    return file_path:sub(#git_root + 2) -- +2 to skip the trailing slash
  end
  return file_path
end

-- Copy GitHub link to clipboard
-- ref_type: "main", "commit", or "branch"
-- include_line: boolean
-- line_start: optional line number (defaults to current line)
-- line_end: optional end line for range (produces #L1-L2 format)
function M.copy_github_link(ref_type, include_line, line_start, line_end)
  local file_path = vim.fn.expand("%:p")

  if file_path == "" then
    vim.notify("No file in current buffer", vim.log.levels.ERROR)
    return
  end

  local git_root = get_git_root()
  if not git_root then
    vim.notify("Not in a git repository", vim.log.levels.ERROR)
    return
  end

  local github_url = get_github_url()
  if not github_url then
    vim.notify("Could not get GitHub remote URL", vim.log.levels.ERROR)
    return
  end

  local ref
  if ref_type == "main" then
    ref = "main"
  elseif ref_type == "commit" then
    local commit_hash = get_commit_hash()
    if not commit_hash then
      vim.notify("Could not get git commit hash", vim.log.levels.ERROR)
      return
    end
    ref = commit_hash
  elseif ref_type == "branch" then
    local branch_name = get_branch_name()
    if not branch_name then
      vim.notify("Could not get git branch name", vim.log.levels.ERROR)
      return
    end
    ref = branch_name
  else
    vim.notify("Invalid ref_type: " .. ref_type, vim.log.levels.ERROR)
    return
  end

  local relative_path = get_relative_path(file_path, git_root)

  local link
  if include_line then
    local start_line = line_start or vim.fn.line(".")
    local end_line = line_end
    if end_line and end_line ~= start_line then
      link = string.format("%s/blob/%s/%s#L%d-L%d", github_url, ref, relative_path, start_line, end_line)
    else
      link = string.format("%s/blob/%s/%s#L%d", github_url, ref, relative_path, start_line)
    end
  else
    link = string.format("%s/blob/%s/%s", github_url, ref, relative_path)
  end

  vim.fn.setreg("+", link)
  vim.notify("Copied: " .. link, vim.log.levels.INFO)
end

-- Convenience functions for backward compatibility
function M.copy_permalink()
  M.copy_github_link("commit", true)
end

function M.copy_branch_link()
  M.copy_github_link("branch", true)
end

-- Setup function
function M.setup(opts)
  if _initialized then
    return
  end
  _initialized = true

  local config = vim.tbl_deep_extend("force", default_config, opts or {})

  -- Register which-key group
  local ok, wk = pcall(require, "which-key")
  if ok then
    wk.add({
      { "<leader>bg", group = "github" },
    })
  end

  -- Create user command
  -- Usage: :GithubLink [main|commit|branch] [noline]
  -- Supports ranges: :'<,'>GithubLink
  vim.api.nvim_create_user_command("GithubLink", function(cmd_opts)
    local args = vim.split(cmd_opts.args, "%s+")
    local ref_type = args[1] or "commit"
    local include_line = not vim.tbl_contains(args, "noline")

    if cmd_opts.range > 0 then
      M.copy_github_link(ref_type, include_line, cmd_opts.line1, cmd_opts.line2)
    else
      M.copy_github_link(ref_type, include_line)
    end
  end, { nargs = "*", range = true, desc = "Copy GitHub link" })

  -- Setup keymaps
  if config.keymaps.main_with_line then
    vim.keymap.set("n", config.keymaps.main_with_line, function()
      M.copy_github_link("main", true)
    end, { desc = "Copy GitHub main link with line" })
    vim.keymap.set("v", config.keymaps.main_with_line, function()
      M.copy_github_link("main", true, math.min(vim.fn.line("v"), vim.fn.line(".")), math.max(vim.fn.line("v"), vim.fn.line(".")))
    end, { desc = "Copy GitHub main link with line range" })
  end

  if config.keymaps.main_no_line then
    vim.keymap.set("n", config.keymaps.main_no_line, function()
      M.copy_github_link("main", false)
    end, { desc = "Copy GitHub main link" })
  end

  if config.keymaps.commit_with_line then
    vim.keymap.set("n", config.keymaps.commit_with_line, function()
      M.copy_github_link("commit", true)
    end, { desc = "Copy GitHub commit link with line" })
    vim.keymap.set("v", config.keymaps.commit_with_line, function()
      M.copy_github_link("commit", true, math.min(vim.fn.line("v"), vim.fn.line(".")), math.max(vim.fn.line("v"), vim.fn.line(".")))
    end, { desc = "Copy GitHub commit link with line range" })
  end

  if config.keymaps.commit_no_line then
    vim.keymap.set("n", config.keymaps.commit_no_line, function()
      M.copy_github_link("commit", false)
    end, { desc = "Copy GitHub commit link" })
  end

  if config.keymaps.branch_with_line then
    vim.keymap.set("n", config.keymaps.branch_with_line, function()
      M.copy_github_link("branch", true)
    end, { desc = "Copy GitHub branch link with line" })
    vim.keymap.set("v", config.keymaps.branch_with_line, function()
      M.copy_github_link("branch", true, math.min(vim.fn.line("v"), vim.fn.line(".")), math.max(vim.fn.line("v"), vim.fn.line(".")))
    end, { desc = "Copy GitHub branch link with line range" })
  end

  if config.keymaps.branch_no_line then
    vim.keymap.set("n", config.keymaps.branch_no_line, function()
      M.copy_github_link("branch", false)
    end, { desc = "Copy GitHub branch link" })
  end
end

return M

