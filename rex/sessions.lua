local directory = debug.getinfo(1, "S").source:gsub("^@", ""):match("^(.*)/")
local home = assert(os.getenv("HOME"))
local nu = "/opt/homebrew/bin/nu"
local projects = require("projects")
local sources = {
  { id = "sessions", title = "Sessions", icon = "terminal" },
  { id = "pins", title = "Pinned projects", icon = "star" },
  { id = "zoxide", title = "Zoxide directories", icon = "clock" },
  { id = "find", title = "Browse folders", icon = "folder" },
}
local picker_titles = { all = "Open Project or Session" }
for _, source in ipairs(sources) do
  picker_titles[source.id] = source.title
end

local function checked(result, err)
  if err then error(err, 0) end
  return result
end

local function directory_data(command, arg)
  local result, err = rex.exec({
    nu, "--no-config-file", directory .. "/session-picker.nu", command, arg,
  }, { timeout = 10 })
  if not result then return nil, err end
  if not result.ok then
    local message = result.stderr:gsub("%s+$", "")
    return nil, message ~= "" and message or "Directory lookup failed."
  end
  return rex.json.decode(result.stdout)
end

local function display_path(path)
  if path == home then return "~" end
  if path:sub(1, #home + 1) == home .. "/" then
    return "~" .. path:sub(#home + 1)
  end
  return path
end

local function picker_entries(mode)
  local items, targets = {}, {}
  local function add(item, target)
    if #items >= 2000 then return end
    item.id = item.id or tostring(#items + 1)
    items[#items + 1] = item
    targets[item.id] = target
  end

  if mode == "all" or mode == "sessions" then
    local result = checked(rex.call("session.list"))
    for _, session in ipairs(result.sessions or {}) do
      add({ title = session.label, icon = "terminal", detail = "Session" }, {
        session_id = session.session_id,
      })
    end
  end
  if mode == "all" or mode == "pins" then
    for _, project in ipairs(projects) do
      add({ title = project.name, subtitle = project.path, icon = "star", detail = "Pinned" }, {
        cwd = project.path, label = project.name,
      })
    end
  end
  if mode == "all" then
    for _, source in ipairs(sources) do add(source) end
  end
  if mode == "all" or mode == "zoxide" or mode == "find" then
    local source = mode == "find" and "find" or "zoxide"
    local paths, err = directory_data("list", source)
    if err then
      if mode ~= "all" then error(err, 0) end
      rex.log("warn", "Session picker: " .. err)
    end
    for _, path in ipairs(paths or {}) do
      add({ title = display_path(path):gsub("%c", " "), icon = "folder" }, { cwd = path })
    end
  end
  return items, targets
end

local function pick_entry(mode)
  local items, targets = picker_entries(mode)
  local id, reason, detail = rex.ui.pick {
    title = picker_titles[mode],
    placeholder = "Filter entries",
    items = items,
  }
  if id then return id, targets[id] end
  if reason ~= "cancelled" and reason ~= "timeout" then
    error("Could not open session picker: " .. (detail or reason), 0)
  end
end

local function connect(entry)
  local session_id = entry.session_id
  if not session_id then
    local result = checked(rex.call("session.list"))
    local matches = {}
    for _, session in ipairs(result.sessions or {}) do
      if session.label == entry.label then matches[#matches + 1] = session.session_id end
    end
    if #matches > 1 then error("Multiple sessions named " .. entry.label, 0) end
    session_id = matches[1]
    if not session_id then
      local created = checked(rex.call("session.create", {
        label = entry.label,
        initial_windows = { {
          layout = rex.layout.block {
            flavor = "com.superlogical.terminal.shell",
            options = { command = { nu }, shell = "none", cwd = entry.cwd },
          },
        } },
      }))
      session_id = created.session_id
    end
  end
  rex.client.queue("session.select", { session_id = session_id })
end

rex.action {
  name = "open_project",
  title = "Open Project Session",
  args = { cwd = "string", label = "string" },
  run = function(ctx, args)
    if not ctx.client_id then error("Run this action inside Rex or pass --client.", 0) end
    connect(args)
  end,
}

rex.action {
  name = "session_picker",
  title = "Open Project / Session Picker",
  keywords = "sesh zoxide directory project",
  run = function(ctx)
    if not ctx.client_id then error("Open the picker from Rex with Alt+S.", 0) end
    local id, entry = pick_entry("all")
    if id and not entry then
      id, entry = pick_entry(id)
    end
    if not entry then return end
    if entry.cwd then
      local project = checked(directory_data("resolve", entry.cwd))
      project.label = entry.label or project.label
      entry = project
    end
    connect(entry)
  end,
}

rex.action {
  name = "open_yazi",
  title = "Open Yazi in New Tab",
  run = function(ctx)
    local pwd = checked(rex.block.call("com.superlogical.terminal", "process", {
      block_id = ctx.block_id,
    }))
    local cwd = (pwd.foreground and pwd.foreground.cwd) or (pwd.child and pwd.child.cwd) or home
    checked(rex.session.new_window {
      layout = rex.layout.block {
        flavor = "com.superlogical.terminal.shell",
        options = { command = { "/opt/homebrew/bin/yazi" }, shell = "none", cwd = cwd },
      },
    })
  end,
}
