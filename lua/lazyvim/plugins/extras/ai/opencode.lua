-- OpenCode.nvim 2.x integration (requires `opencode` v2+).
-- Companion guide: OPENCODE_V2_GUIDE.md
--
-- The OpenCode TUI owns prompts, sessions, commands, and diffs. Neovim supplies
-- file/line mentions, terminal lifecycle, and review.

local has_opencode = vim.fn.executable("opencode") == 1
local opencode_cmd = "opencode"

local snacks_terminal_opts = {
  win = {
    position = "right",
    width = 0.40,
    enter = false,
  },
  auto_close = false,
}

local function terminal_opts()
  return vim.tbl_deep_extend(
    "force",
    vim.deepcopy(snacks_terminal_opts),
    LazyVim.opts("opencode.nvim").snacks_terminal_opts or {},
    vim.g.opencode_terminal_opts or {}
  )
end

local function get_win(create)
  if create then
    return require("snacks.terminal").open(opencode_cmd, terminal_opts())
  end
  return require("snacks.terminal").get(opencode_cmd, { create = false })
end

local function focus()
  local win, created = require("snacks.terminal").get(opencode_cmd, terminal_opts())
  if not created then
    win:show():focus()
  end
  if vim.api.nvim_get_mode().mode ~= "t" then
    vim.cmd("startinsert")
  end
end

local function toggle()
  local win = get_win(false)
  if win and win:valid() then
    win:hide()
  else
    focus()
  end
end

local function hide()
  local win = get_win(false)
  if win then
    win:hide()
  end
end

local function kill()
  local win = get_win(false)
  if not win then
    vim.notify("No active OpenCode terminal to stop.", vim.log.levels.WARN, { title = "opencode" })
    return
  end
  if win.opts and win.opts.id then
    vim.fn.jobstop(win.opts.id)
  end
  win:close()
  vim.cmd("stopinsert")
  vim.notify("OpenCode process and terminal terminated.", vim.log.levels.INFO, { title = "opencode" })
end

---Absolute path for a real file-backed buffer.
local function file_path(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  local path = vim.api.nvim_buf_get_name(buf)
  if path == "" or vim.bo[buf].buftype ~= "" then
    return nil
  end
  return path
end

---Visual selection or current line as { path, from, to }.
local function current_range()
  local path = file_path()
  if not path then
    return nil
  end
  local mode = vim.api.nvim_get_mode().mode
  if mode:match("^[vV\22]") then
    local a, b = vim.fn.getpos("v")[2], vim.fn.getpos(".")[2]
    return { path = path, from = math.min(a, b), to = math.max(a, b) }
  end
  local line = vim.api.nvim_win_get_cursor(0)[1]
  return { path = path, from = line, to = line }
end

---Mention strings (whole file) or { path, from, to } ranges.
local function mention_entries(entries)
  local seen, count = {}, 0
  for _, entry in ipairs(entries or {}) do
    local path = type(entry) == "table" and entry.path or entry
    local from = type(entry) == "table" and entry.from or nil
    local to = type(entry) == "table" and entry.to or nil
    local key = from and (path .. ":" .. from .. ":" .. to) or path
    if path and path ~= "" and not seen[key] then
      seen[key] = true
      if require("opencode").mention(path, from, to) then
        count = count + 1
      end
    end
  end
  if count == 0 then
    vim.notify("Nothing mentionable found.", vim.log.levels.WARN, { title = "opencode" })
  end
  return count
end

local function mention_and_focus(entries)
  mention_entries(entries)
  focus()
end

local function mention_range()
  mention_and_focus({ current_range() })
end

local function git_files()
  local cwd = vim.fn.getcwd()
  local files = {}
  for _, args in ipairs({
    { "git", "-C", cwd, "diff", "--name-only" },
    { "git", "-C", cwd, "diff", "--cached", "--name-only" },
  }) do
    for _, file in ipairs(vim.fn.systemlist(args)) do
      if vim.v.shell_error == 0 and file ~= "" then
        table.insert(files, vim.fn.fnamemodify(file, ":p"))
      end
    end
  end
  return files
end

local function visible_range()
  local path = file_path()
  return path and { { path = path, from = vim.fn.line("w0"), to = vim.fn.line("w$") } } or {}
end

local function listed_buffers()
  local entries = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    local path = file_path(buf)
    if path and vim.bo[buf].buflisted and vim.uv.fs_stat(path) then
      table.insert(entries, path)
    end
  end
  return entries
end

local function quickfix_entries()
  local entries = {}
  for _, item in ipairs(vim.fn.getqflist()) do
    if item.filename and item.filename ~= "" then
      local path = vim.fn.fnamemodify(item.filename, ":p")
      local line = item.lnum and item.lnum > 0 and item.lnum or nil
      table.insert(entries, line and { path = path, from = line, to = line } or path)
    end
  end
  return entries
end

local function marked_entries()
  local entries = {}
  for _, ch in ipairs(vim.split("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789", "")) do
    local pos = vim.fn.getpos("'" .. ch)
    local path = pos[1] and pos[1] > 0 and pos[2] and pos[2] > 0 and file_path(pos[1])
    if path and vim.uv.fs_stat(path) then
      table.insert(entries, { path = path, from = pos[2], to = pos[2] })
    end
  end
  return entries
end

local function diagnostic_entries()
  local by_buf = {}
  for _, d in ipairs(vim.diagnostic.get()) do
    local range = by_buf[d.bufnr] or {}
    local from, to = d.lnum + 1, (d.end_lnum and d.end_lnum >= d.lnum) and (d.end_lnum + 1) or d.lnum + 1
    range.from = range.from and math.min(range.from, from) or from
    range.to = range.to and math.max(range.to, to) or to
    by_buf[d.bufnr] = range
  end
  local entries = {}
  for bufnr, range in pairs(by_buf) do
    local path = file_path(bufnr)
    if path then
      table.insert(entries, { path = path, from = range.from, to = range.to })
    end
  end
  return entries
end

---clipboard_mention stages clipboard text into a cache file, since mention() takes paths only.
local function clipboard_mention()
  local content = vim.trim(vim.fn.getreg("+"))
  if content == "" then
    content = vim.trim(vim.fn.getreg("*"))
  end
  if content == "" then
    vim.notify("Clipboard is empty.", vim.log.levels.WARN, { title = "opencode" })
    return
  end
  local dir = vim.fn.stdpath("cache") .. "/opencode-mentions"
  vim.fn.mkdir(dir, "p")
  local path = dir .. "/clipboard.md"
  local lines = vim.split(content, "\n", { plain = true })
  if vim.fn.writefile(lines, path) ~= 0 then
    vim.notify("Could not write clipboard mention file: " .. path, vim.log.levels.ERROR, { title = "opencode" })
    return
  end
  mention_and_focus({ { path = path, from = 1, to = #lines } })
end

return {
  {
    "nickjvandyke/opencode.nvim",
    version = false, -- 2.x lives on main HEAD; latest tag is still v1.0.2
    enabled = has_opencode,
    init = function()
      vim.g.opencode_opts = vim.tbl_deep_extend("force", {
        reload = { enabled = true },
        quickfix = { enabled = true, open = "first" },
      }, vim.g.opencode_opts or {})
    end,
    keys = {
      { "<leader>a", "", desc = "+ai", mode = { "n", "v" } },
      { "<leader>ag", "", desc = "git", mode = { "n", "v" } },
      { "gO", false, desc = "Keep built-in LSP 'go to declaration'" },
      {
        "go",
        function()
          return require("opencode").operator()
        end,
        expr = true,
        mode = { "n", "x" },
        desc = "Mention motion to OpenCode",
      },
      {
        "goo",
        function()
          return require("opencode").operator() .. "_"
        end,
        expr = true,
        mode = "n",
        desc = "Mention line to OpenCode",
      },
      -- Avoid <leader> in terminal mode: Neovim adds input delay watching for <leader>.
      { "<C-.>", toggle, mode = { "n", "t" }, desc = "Toggle OpenCode" },
      { "<leader>aa", toggle, desc = "Toggle OpenCode" },
      { "<leader>aq", kill, desc = "Stop/Kill OpenCode" },
      { "<leader>ai", focus, mode = { "n", "x" }, desc = "OpenCode prompt (focus TUI)" },
      { "<leader>aI", mention_range, mode = { "n", "x" }, desc = "Mention current line/selection" },
      {
        "<leader>ab",
        function()
          local path = file_path()
          mention_and_focus(path and { path } or {})
        end,
        mode = { "n", "x" },
        desc = "Mention current buffer",
      },
      {
        "<leader>aB",
        function()
          mention_and_focus(listed_buffers())
        end,
        mode = { "n", "x" },
        desc = "Mention all buffers",
      },
      {
        "<leader>av",
        function()
          mention_and_focus(visible_range())
        end,
        mode = { "n", "x" },
        desc = "Mention visible lines",
      },
      {
        "<leader>ax",
        function()
          mention_and_focus(quickfix_entries())
        end,
        mode = { "n", "x" },
        desc = "Mention quickfix files",
      },
      {
        "<leader>agd",
        function()
          mention_and_focus(git_files())
        end,
        mode = { "n", "x" },
        desc = "Mention git diff files",
      },
      {
        "<leader>am",
        function()
          mention_and_focus(marked_entries())
        end,
        mode = { "n", "x" },
        desc = "Mention marked lines",
      },
      {
        "<leader>ad",
        function()
          mention_and_focus(diagnostic_entries())
        end,
        mode = { "n", "x" },
        desc = "Mention diagnostics",
      },
      { "<leader>ay", clipboard_mention, mode = { "n", "x" }, desc = "Mention clipboard" },
      -- TUI command focus keys; native keybinds belong in ~/.config/opencode/cli.json.
      { "<leader>as", focus, mode = { "n", "x" }, desc = "OpenCode command palette (Ctrl+P)" },
      { "<leader>an", focus, desc = "New OpenCode session (<leader>n)" },
      { "<leader>ac", hide, desc = "Close OpenCode window (keep session)" },
    },
    config = function()
      -- Keep terminal out of the buffer list (also avoids marksman crashes).
      vim.api.nvim_create_autocmd("TermOpen", {
        group = vim.api.nvim_create_augroup("opencode_terminal", { clear = true }),
        pattern = "*:opencode*",
        callback = function(ev)
          vim.bo[ev.buf].buflisted = false
        end,
      })

      -- Reveal the embedded TUI when a turn starts (replaces old prompt.submit event).
      vim.api.nvim_create_autocmd("User", {
        group = vim.api.nvim_create_augroup("opencode_events", { clear = true }),
        pattern = "OpencodeEvent:session.execution.started",
        callback = function()
          local win = get_win(false)
          if win then
            win:show()
          end
        end,
      })

      vim.api.nvim_create_user_command("OpenCodeToggle", toggle, { desc = "Toggle OpenCode TUI" })
      vim.api.nvim_create_user_command("OpenCodeFocus", focus, { desc = "Focus OpenCode TUI" })
      vim.api.nvim_create_user_command("OpenCodeStop", kill, { desc = "Stop OpenCode TUI" })
    end,
  },
  -- Upstream 2.x recipe: mention selected items from any snacks.picker.
  {
    "folke/snacks.nvim",
    optional = true,
    enabled = has_opencode,
    opts = {
      picker = {
        win = {
          input = {
            keys = { ["<a-o>"] = { "opencode_mention", mode = { "n", "i" } } },
          },
        },
        actions = {
          opencode_mention = function(picker)
            local entries = {}
            for _, item in ipairs(picker:selected({ fallback = true })) do
              if item.file then
                local from = item.pos and item.pos[1]
                local to = item.end_pos and item.end_pos[1] or from
                table.insert(entries, from and { path = item.file, from = from, to = to } or item.file)
              end
            end
            mention_entries(entries)
          end,
        },
      },
    },
  },
}
