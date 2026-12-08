-- Searchable list of shortcuts and commands, similar to IntelliJ "Find Action".
-- Order: shortcuts defined in this config, then all other shortcuts, then commands.
local M = {}

local own = {} -- [mode .. raw lhs] = true when this config defined the shortcut

local tiers = { "Yours", "Other", "Command" }
local modes = { "n", "x", "i", "t", "c", "o" }
local mode_names = { x = "visual", i = "insert", t = "terminal", c = "cmdline", o = "operator" }

-- Names for useful shortcuts that have no readable description of their own
local names = {
  ["<C-M>"] = "Multi-cursor: select next occurrence",
  ["<C-N>"] = { x = "Multi-cursor: select occurrences of selection" },
  ["<C-Up>"] = "Multi-cursor: add cursor above",
  ["<C-Down>"] = "Multi-cursor: add cursor below",
  ["<S-Left>"] = "Multi-cursor: extend selection left",
  ["<S-Right>"] = "Multi-cursor: extend selection right",
  ["\\\\A"] = "Multi-cursor: select all occurrences",
  ["\\\\\\"] = "Multi-cursor: add cursor here",
  ["\\\\/"] = "Multi-cursor: select by regex",
  ["\\\\gS"] = "Multi-cursor: reselect last",
  ["\\\\a"] = "Multi-cursor: add selection",
  ["\\\\c"] = "Multi-cursor: cursors on selected lines",
  ["\\\\f"] = "Multi-cursor: find in selection",
  ["grn"] = "LSP: rename symbol",
  ["grr"] = "LSP: find references",
  ["gri"] = "LSP: go to implementation",
  ["grt"] = "LSP: go to type definition",
  ["gra"] = "LSP: code action",
  ["gO"] = "LSP: file structure (document symbols)",
  ["<C-S>"] = { i = "LSP: signature help" },
}

local function raw(lhs)
  lhs = lhs:gsub("<[Ll]eader>", function()
    return vim.g.mapleader or "\\"
  end)
  return vim.api.nvim_replace_termcodes(lhs, true, true, true)
end

-- Record which shortcuts come from this config. Call before any are defined.
function M.track()
  local set = vim.keymap.set
  local root = vim.uv.fs_realpath(vim.fn.stdpath "config") .. "/"
  vim.keymap.set = function(mode, lhs, rhs, opts)
    local source = debug.getinfo(2, "S").source:sub(2)
    local mine = vim.startswith(vim.uv.fs_realpath(source) or source, root)
    for _, m in ipairs(type(mode) == "table" and mode or { mode }) do
      -- "v" covers visual and select mode
      own[(m == "v" and "x" or m) .. raw(lhs)] = mine
    end
    return set(mode, lhs, rhs, opts)
  end
end

-- Shortcuts that this config declares without calling vim.keymap.set itself
local function declared()
  local result = {}
  for _, spec in ipairs(require "plugins") do
    for _, key in ipairs(type(spec.keys) == "table" and spec.keys or {}) do
      local mode = key.mode or "n"
      for _, m in ipairs(type(mode) == "table" and mode or { mode }) do
        result[m .. raw(key[1])] = true
      end
    end
  end
  for _, lhs in pairs(vim.g.VM_maps or {}) do
    result["n" .. raw(lhs)] = true
  end
  return result
end

local function pretty(lhs)
  local parts = {}
  lhs = lhs:gsub(" ", "<Space>")
  local i = 1
  while i <= #lhs do
    local token = lhs:match("^<[^<>]+>", i)
    if token then
      local name = token:sub(2, -2):gsub("^C%-", "Ctrl "):gsub("S%-", "Shift "):gsub("^M%-", "Alt ")
      name = name:gsub("(%s)(%l)$", function(space, c)
        return space .. c:upper()
      end)
      parts[#parts + 1] = name
      i = i + #token
    else
      local char = lhs:match("^[%z\1-\127\194-\244][\128-\191]*", i)
      parts[#parts + 1] = char
      i = i + #char
    end
  end
  return table.concat(parts, " ")
end

local function label_for(map, mode)
  local name = names[map.lhs]
  if type(name) == "table" then
    name = name[mode]
  end
  if name then
    return name
  end
  local desc = map.desc
  -- skip Neovim's built-in defaults, which are described by code
  if not desc or desc == "" or desc:match "^%s*:" or desc:match "^vim%." then
    return nil
  end
  return (desc:gsub("^%l", string.upper))
end

function M.items()
  local items, seen, covered = {}, {}, {}
  local extra = declared()

  for _, mode in ipairs(modes) do
    -- buffer-local first: they take precedence over global ones
    local maps = vim.list_extend(vim.api.nvim_buf_get_keymap(0, mode), vim.api.nvim_get_keymap(mode))
    local used = {}
    for _, map in ipairs(maps) do
      local id = mode .. raw(map.lhs)
      local label = not map.lhs:match "^<Plug>" and not used[id] and label_for(map, mode)
      used[id] = true
      if label then
        local command = (map.rhs or ""):match "^<[Cc][Mm][Dd]>%s*(%w+)%s*<[Cc][Rr]>$"
        if command then
          covered[command] = true
        end
        local key = map.lhs .. "\0" .. label
        local item = seen[key]
        if not item then
          item = { label = label, lhs = map.lhs, keys = pretty(map.lhs), modes = {}, tier = 2 }
          seen[key] = item
          items[#items + 1] = item
        end
        item.modes[#item.modes + 1] = mode
        if own[id] or extra[id] then
          item.tier = 1
        end
      end
    end
  end

  local commands = vim.tbl_extend("force", vim.api.nvim_get_commands {}, vim.api.nvim_buf_get_commands(0, {}))
  for name, command in pairs(commands) do
    if type(name) == "string" and not covered[name] then
      local desc = command.definition or ""
      -- Vimscript commands report their code here; use the command name instead
      if not desc:match "^%u[%w ,.'%-]+" or not desc:match " " or desc:match "[(<]" then
        desc = name:gsub("(%l)(%u)", "%1 %2"):gsub("(%u)(%u%l)", "%1 %2")
      end
      items[#items + 1] = { label = desc, command = name, keys = ":" .. name, nargs = command.nargs, tier = 3 }
    end
  end

  table.sort(items, function(a, b)
    if a.tier ~= b.tier then
      return a.tier < b.tier
    end
    if a.label:lower() ~= b.label:lower() then
      return a.label:lower() < b.label:lower()
    end
    return a.keys < b.keys
  end)

  for _, item in ipairs(items) do
    if item.modes and not vim.tbl_contains(item.modes, "n") then
      item.mode_hint = table.concat(
        vim.tbl_map(function(m)
          return mode_names[m]
        end, item.modes),
        ", "
      )
    end
    item.text = item.label .. " " .. item.keys
  end
  return items
end

local function run(item)
  if item.command then
    if item.nargs == "1" or item.nargs == "+" then
      vim.api.nvim_feedkeys(":" .. item.command .. " ", "n", false)
    else
      vim.cmd(item.command)
    end
  elseif vim.tbl_contains(item.modes, "n") then
    vim.api.nvim_feedkeys(raw(item.lhs), "m", false)
  else
    vim.notify(("%s: press %s in %s mode"):format(item.label, item.keys, item.mode_hint))
  end
end

function M.open()
  Snacks.picker {
    title = "Actions",
    items = M.items(),
    layout = { preset = "select", layout = { width = 0.6, min_width = 90, height = 0.6 } },
    -- every typed word must appear as is; scattered-letter matches are noise here
    matcher = { fuzzy = false },
    sort = { fields = { "tier", "score:desc", "idx" } },
    format = function(item)
      local align = Snacks.picker.util.align
      local label = item.mode_hint and (item.label .. " (" .. item.mode_hint .. ")") or item.label
      return {
        { align(tiers[item.tier], 9), item.tier == 1 and "DiagnosticOk" or "Comment" },
        { align(label, 58, { truncate = true }) },
        { " " },
        { item.keys, "Special" },
      }
    end,
    confirm = function(picker, item)
      picker:close()
      if item then
        vim.schedule(function()
          run(item)
        end)
      end
    end,
  }
end

return M
