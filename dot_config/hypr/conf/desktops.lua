-- Desktops, macOS style. Hyprland's workspace list is the only list of desktops: each one is a persistent
-- workspace, so it stays when empty until you remove it. The top bar and Mission Control read that list and
-- call the functions below (hyprctl dispatch 'function() desk.remove(2) end').
--
--   numbering     by position: removing or dragging a desktop renumbers, so SUPER+N is always "Desktop N"
--   saved in      ~/.local/state/dotfiles/desktops (the list) and app-desktops (app -> desktop)
--   apps          Mission Control: right-click a window > "Always open ... here"
--   jump to app   an app that asks for attention (e.g. opening a link) takes you to its desktop;
--                 set focus_on_activate = false below to stop that

hl.config({
    misc     = { focus_on_activate = true },
    -- swiping past the last desktop must not leave a new one behind
    gestures = { workspace_swipe_create_new = false },
})

local MAX   = 10     -- SUPER+1..0
local PARK  = 9000   -- temporary ids while renumbering
local state = os.getenv("HOME") .. "/.local/state/dotfiles/"

local M = {
    follow = true,   -- an app with an assigned desktop takes you there when it opens
}
local set  = {}      -- [id] = true: the desktops
local home = {}      -- [id] = monitor name its rule is bound to
local apps = {}      -- [class] = id

local function read(name)
    local f, lines = io.open(state .. name, "r"), {}
    if not f then return lines end
    for line in f:lines() do lines[#lines + 1] = line end
    f:close()
    return lines
end

local function write(name, lines)
    local f = io.open(state .. name .. ".tmp", "w")
    if not f then
        os.execute("mkdir -p '" .. state .. "'")
        f = io.open(state .. name .. ".tmp", "w")
    end
    if not f then return end
    for _, line in ipairs(lines) do f:write(line, "\n") end
    f:close()
    os.rename(state .. name .. ".tmp", state .. name)
end

local function sorted()
    local ids = {}
    for id in pairs(set) do ids[#ids + 1] = id end
    table.sort(ids)
    return ids
end

local function save()
    local list, assigned = {}, {}
    for _, id in ipairs(sorted()) do list[#list + 1] = tostring(id) end
    for class, id in pairs(apps) do assigned[#assigned + 1] = class .. "\t" .. id end
    table.sort(assigned)
    write("desktops", list)
    write("app-desktops", assigned)
end

local function changed()
    save()
    hl.dispatch(hl.dsp.event("desktops"))   -- quickshell re-reads the workspace list
end

-- Each rule names the desktop's monitor: without one, Hyprland pulls every persistent workspace
-- to the focused monitor whenever rules are refreshed.
local function persist(id, on, monitor)
    local ws = hl.get_workspace(id)
    monitor = monitor or (ws and ws.monitor and ws.monitor.name) or nil
    home[id] = on and monitor or nil
    hl.workspace_rule({ workspace = tostring(id), persistent = on, monitor = monitor })
end

local function regular(ws)
    return ws and ws.id and ws.id > 0 and ws.id < PARK
end

-- test outputs (hyprctl output create headless) have no description; their workspaces are not saved
local function onRealMonitor(ws)
    return ws.monitor ~= nil and ws.monitor.description ~= ""
end

local function on(monitor)
    local ids = {}
    for _, ws in ipairs(hl.get_workspaces()) do
        if regular(ws) and ws.monitor and ws.monitor.name == monitor.name then ids[#ids + 1] = ws.id end
    end
    table.sort(ids)
    return ids
end

local function register()
    local new = false
    for _, ws in ipairs(hl.get_workspaces()) do
        if regular(ws) and not set[ws.id] and onRealMonitor(ws) then
            set[ws.id], new = true, true
            persist(ws.id, true)
        end
    end
    if new then changed() end
end

local function appRule(class)
    local id = apps[class]
    hl.window_rule({
        name      = "desk-app-" .. class,
        enabled   = id ~= nil,
        match     = { class = "^(" .. class:gsub("[%^%$%(%)%.%[%]%*%+%-%?{}|\\]", "\\%0") .. ")$" },
        workspace = tostring(id or 1) .. (M.follow and "" or " silent"),
    })
end

-- change a workspace's number to a temporary one that nothing uses, and return it
local function park(id)
    local free = PARK
    while hl.get_workspace(free) do free = free + 1 end
    hl.dispatch(hl.dsp.workspace.change_id({ workspace = id, id = free }))
    return free
end

-- Give the desktops in `order` the numbers in `slots` (same length), keeping their windows and layout.
local function renumber(order, slots)
    local moved, parked = {}, {}
    for i, id in ipairs(order) do
        if id ~= slots[i] then
            moved[id], parked[id] = slots[i], park(id)
        end
    end
    for id, slot in pairs(moved) do
        hl.dispatch(hl.dsp.workspace.change_id({ workspace = parked[id], id = slot }))
    end
    for class, id in pairs(apps) do
        if moved[id] then
            apps[class] = moved[id]
            appRule(class)
        end
    end
end

local function clamp(n)
    local ids = sorted()
    local last = ids[#ids] or 1
    if set[n] or n <= last then return n end
    local ws = hl.get_workspace(last)
    if ws and ws.is_empty then return last end
    return math.min(last + 1, MAX)
end

-- SUPER+N. Past the last desktop it makes one new desktop at the end (not desktops 4 to 9).
function M.go(n)
    hl.dispatch(hl.dsp.focus({ workspace = clamp(n) }))
end

function M.send(n, window)
    hl.dispatch(hl.dsp.window.move({ workspace = clamp(n), window = window }))
end

local function neighbour(dir)
    local monitor = hl.get_active_monitor()
    if not monitor or not monitor.active_workspace then return end
    local ids, current = on(monitor), monitor.active_workspace.id
    for i, id in ipairs(ids) do
        if id == current then return ids[i + dir], current end
    end
end

-- previous / next desktop, stopping at the ends like macOS
function M.step(dir)
    local id = neighbour(dir)
    if id then hl.dispatch(hl.dsp.focus({ workspace = id })) end
end

-- move the focused window one desktop over and follow it; past the last one makes a new desktop
function M.carry(dir)
    if not hl.get_active_window() then return M.step(dir) end
    local id, current = neighbour(dir)
    if not id and dir > 0 and current and current < MAX then id = current + 1 end
    if id then hl.dispatch(hl.dsp.window.move({ workspace = id })) end
end

-- new empty desktop (optionally on a named monitor); returns its number
function M.add(monitorName)
    if #sorted() >= MAX then return end
    local id = 1
    while set[id] or hl.get_workspace(id) do id = id + 1 end
    set[id] = true
    local monitor = hl.get_active_monitor()
    persist(id, true, monitorName or (monitor and monitor.name))
    changed()
    return id
end

-- move one window (address "0x...") to a new desktop without leaving this one
function M.addWith(window, monitorName)
    local id = M.add(monitorName)
    if id then hl.dispatch(hl.dsp.window.move({ workspace = id, follow = false, window = window })) end
end

-- remove a desktop: its windows go to the one on its left, the ones after it shift down
function M.remove(id)
    local ws = hl.get_workspace(id)
    if not ws or not ws.monitor then return end
    local monitor = ws.monitor
    local ids, target = on(monitor), nil
    for i, v in ipairs(ids) do
        if v == id then target = ids[i - 1] or ids[i + 1] end
    end
    if not target then return end   -- a monitor always keeps one desktop

    for _, w in ipairs(hl.get_workspace_windows(id)) do
        hl.dispatch(hl.dsp.window.move({ workspace = target, follow = false, window = w }))
    end
    if monitor.active_workspace and monitor.active_workspace.id == id then
        monitor:set_workspace(target)
    end

    for class, v in pairs(apps) do
        if v == id then
            apps[class] = nil
            appRule(class)
        end
    end

    local order, slots = {}, sorted()
    for _, v in ipairs(slots) do
        if v ~= id then order[#order + 1] = v end
    end
    set[id] = nil
    park(id)
    local freed = table.remove(slots)
    renumber(order, slots)
    set = {}
    for _, v in ipairs(slots) do
        set[v] = true
        persist(v, true)
    end
    persist(freed, false)
    changed()
end

-- drag to reorder: desktop `from` takes the place of desktop `to`
function M.move(from, to)
    if from == to or not set[from] or not set[to] then return end
    local slots, order, at = sorted(), {}, nil
    for i, v in ipairs(slots) do
        if v ~= from then order[#order + 1] = v end
        if v == to then at = i end
    end
    table.insert(order, at, from)
    renumber(order, slots)
    for _, v in ipairs(slots) do persist(v, true) end
    changed()
end

-- "Always open <app> on desktop N"; id = nil removes the assignment
function M.assign(class, id)
    if not class or class == "" then return end
    apps[class] = id
    appRule(class)
    changed()
end

-- load: the saved list plus whatever is open right now (first run: desktop 1)
for _, line in ipairs(read("desktops")) do
    local id = tonumber(line)
    if id and id > 0 and id < PARK then set[id] = true end
end
for _, ws in ipairs(hl.get_workspaces()) do
    if regular(ws) and onRealMonitor(ws) then set[ws.id] = true end
end
if not next(set) then set[1] = true end
for _, id in ipairs(sorted()) do persist(id, true) end
for _, line in ipairs(read("app-desktops")) do
    local class, id = line:match("^(.-)\t(%d+)$")
    if class and set[tonumber(id)] then
        apps[class] = tonumber(id)
        appRule(class)
    end
end
save()

-- an unplugged monitor's desktops stay desktops on one that is left
hl.on("monitor.removed", function(gone)
    local other
    for _, m in ipairs(hl.get_monitors()) do
        if m.name ~= gone.name then other = other or m.name end
    end
    if not other then return end
    for id, name in pairs(home) do
        if name == gone.name then persist(id, true, other) end
    end
end)

-- a desktop made any other way (SUPER+N, moving a window there) is kept too; wait for its monitor to be set
hl.on("workspace.created", function()
    hl.timer(register, { timeout = 30, type = "oneshot" })
end)

desk = M
return M
