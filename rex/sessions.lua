local directory = debug.getinfo(1, "S").source:gsub("^@", ""):match("^(.*)/")
local home = assert(os.getenv("HOME"))
local nu = "/opt/homebrew/bin/nu"
local projects = require("projects")

local function checked(result, err)
  if err then error(err, 0) end
  return result
end

rex.action {
  name = "picker_entries",
  title = "List Session Picker Entries",
  category = "Session Tools",
  run = function()
    local entries = {}
    local result = checked(rex.call("session.list"))
    for _, session in ipairs(result.sessions or {}) do
      entries[#entries + 1] = {
        kind = "session", value = session.session_id, label = session.label,
      }
    end
    for _, project in ipairs(projects) do
      local path = project.path:gsub("^~(/?)", home .. "%1")
      entries[#entries + 1] = {
        kind = "pin", value = path, label = project.name,
      }
    end
    return { entries = entries }
  end,
}

local function connect(entry)
  local session_id = entry.value
  if entry.kind ~= "session" then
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
    connect({ kind = "project", cwd = args.cwd, label = args.label })
  end,
}

rex.action {
  name = "session_picker",
  title = "Open Project / Session Picker",
  keywords = "sesh zoxide directory project",
  run = function(ctx)
    if not ctx.client_id then error("Open the picker from Rex with Alt+S.", 0) end
    checked(rex.session.new_layer {
      bounds = { 0.1, 0.15, 0.8, 0.7 },
      focus = true,
      layout = rex.layout.block {
        flavor = "com.superlogical.terminal.shell",
        options = {
          shell = "none",
          command = { nu, "--no-config-file", directory .. "/session-picker.nu", ctx.client_id },
        },
      },
    })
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
