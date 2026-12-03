--[[
    Copyright (c) 2026 IdkRandomUsernameok
    Licensed under the PolyForm Strict License 1.0.0.
    https://raw.githubusercontent.com/IdkRandomUsernameok/PublicScripts/refs/heads/main/LICENSE.md
]]

---@diagnostic disable: undefined-global

-------------------------------------------------------------------------------------------------------------------------------
-- Animation Logger v2
-- Written by: .kingdream
--
-- Notice:
-- YOU CAN ONLY EXPORT IDS IN THE GAME YOU ORIGINALLY
-- LOGGED THEM IN!!!!
-------------------------------------------------------------------------------------------------------------------------------

if not game:IsLoaded() then game.Loaded:Wait() end

local env = getgenv and getgenv() or getrenv and getrenv() or _G
if env.animationlogger then pcall(env.animationlogger) end

local cloneref = cloneref or function(x) return x end
local players = cloneref(game:GetService("Players"))
local tweenservice = cloneref(game:GetService("TweenService"))
local userinputservice = cloneref(game:GetService("UserInputService"))
local marketplaceservice = cloneref(game:GetService("MarketplaceService"))
local coregui = cloneref(game:GetService("CoreGui"))
local lp = players.LocalPlayer
local gethui = get_hidden_ui or gethui or function() return coregui end
local hui = gethui()
local clip = setclipboard or toclipboard

local theme = {
bg = Color3.fromRGB(17, 17, 20),
surface = Color3.fromRGB(25, 25, 29),
hover = Color3.fromRGB(36, 36, 42),
border = Color3.fromRGB(44, 44, 51),
text = Color3.fromRGB(236, 236, 240),
muted = Color3.fromRGB(138, 138, 150),
subtle = Color3.fromRGB(92, 92, 104),
accent = Color3.fromRGB(102, 140, 255),
danger = Color3.fromRGB(235, 92, 92),
success = Color3.fromRGB(86, 200, 140),
}

local width, height, headerheight = 560, 420, 56
local fast = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local sans = "rbxasset://fonts/families/BuilderSans.json"
local mono = "rbxasset://fonts/families/RobotoMono.json"

local entries, pending, infocache, cons = {}, {}, {}, {}
local gamename = game.Name ~= "" and game.Name or "unknown"
local order = 0
local generation = 0
local cleaning = false
local saving = false
local saveinstance, savekind
local gui, window, body, footer, statuslabel, subtitle, searchbox, countlabel, emptylabel
local overlay, sheet, sheettitle, sheetbox, sheetprimary, sheetalt, sheetcancel
local currenttrack
local currenttrack

local ignored = {
WalkAnim = true, RunAnim = true, JumpAnim = true, FallAnim = true,
IdleAnim = true, SwimAnim = true, SwimIdleAnim = true, ClimbAnim = true,
}

local function randomstring()
local length = math.random(10, 20)
local array = {}
for i = 1, length do
array[i] = string.char(math.random(32, 126))
end
return table.concat(array)
end

local function clik()
local s = Instance.new("Sound")
s.Name = randomstring()
s.SoundId = "rbxassetid://87152549167464"
s.Parent = workspace
s.Volume = 1.2
s.TimePosition = 0.1
s:Play()
task.delay(1, function() s:Destroy() end)
end

local function extractid(raw)
return tostring(raw):match("%d+")
end

local function sanitize(name)
local n = tostring(name):gsub("[^%w%s%-_]", "")
return n ~= "" and n or "unknown"
end

local function ensurefolder(path)
if not isfolder(path) then makefolder(path) end
end

local function getinfo(id)
if infocache[id] then return infocache[id] end
local ok, res = pcall(marketplaceservice.GetProductInfo, marketplaceservice, tonumber(id), Enum.InfoType.Asset)
local info = {
name = ok and res and res.Name or "unknown animation",
creator = ok and res and res.Creator and res.Creator.Name or "unknown",
}
infocache[id] = info
return info
end

local function font(weight, family)
return Font.new(family or sans, weight or Enum.FontWeight.Regular)
end

local function create(class, props, parent)
local inst = Instance.new(class)
for k, v in pairs(props or {}) do
inst[k] = v
end
if not props or props.Name == nil then inst.Name = randomstring() end
inst.Parent = parent
return inst
end

local function corner(parent, r)
return create("UICorner", {CornerRadius = UDim.new(0, r or 8)}, parent)
end

local function stroke(parent, color)
return create("UIStroke", {
Color = color or theme.border,
Thickness = 1,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, parent)
end

local function pad(parent, t, r, b, l)
return create("UIPadding", {
PaddingTop = UDim.new(0, t),
PaddingRight = UDim.new(0, r or t),
PaddingBottom = UDim.new(0, b or t),
PaddingLeft = UDim.new(0, l or r or t),
}, parent)
end

local function hlist(parent, gap)
return create("UIListLayout", {
FillDirection = Enum.FillDirection.Horizontal,
HorizontalAlignment = Enum.HorizontalAlignment.Right,
VerticalAlignment = Enum.VerticalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, gap or 4),
}, parent)
end

local function text(parent, props)
local base = {
BackgroundTransparency = 1,
FontFace = font(),
TextSize = 14,
TextColor3 = theme.text,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Size = UDim2.new(1, 0, 0, 18),
}
for k, v in pairs(props or {}) do base[k] = v end
return create("TextLabel", base, parent)
end

local function button(parent, labeltext, opts)
opts = opts or {}
local variant = opts.variant or "ghost"
local solid = variant == "solid"
local rest = solid and 0 or 1
local b = create("TextButton", {
AutoButtonColor = false,
BackgroundColor3 = solid and theme.accent or theme.hover,
BackgroundTransparency = rest,
Size = opts.size or UDim2.fromOffset(0, 28),
AutomaticSize = opts.size and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
Text = labeltext,
FontFace = font(Enum.FontWeight.Medium),
TextSize = opts.textsize or 13,
TextColor3 = solid and Color3.new(1, 1, 1) or variant == "danger" and theme.danger or opts.color or theme.text,
LayoutOrder = opts.order or 0,
}, parent)
corner(b, 6)
if not opts.size then pad(b, 0, 10) end
b.MouseEnter:Connect(function()
tweenservice:Create(b, fast, {BackgroundTransparency = solid and 0.15 or 0}):Play()
end)
b.MouseLeave:Connect(function()
tweenservice:Create(b, fast, {BackgroundTransparency = rest}):Play()
end)
return b
end

local function divider(parent, y)
return create("Frame", {
Position = y,
Size = UDim2.new(1, 0, 0, 1),
BackgroundColor3 = theme.border,
BorderSizePixel = 0,
}, parent)
end

local function connect(signal, fn)
local c = signal:Connect(fn)
cons[#cons + 1] = c
return c
end

gui = create("ScreenGui", {
Name = randomstring(),
ResetOnSpawn = false,
DisplayOrder = 9999,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, hui)
if protectgui then pcall(protectgui, gui) end

window = create("Frame", {
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0.5, -height / 2),
Size = UDim2.fromOffset(width, height),
BackgroundColor3 = theme.bg,
ClipsDescendants = true,
}, gui)
corner(window, 12)
stroke(window)

local header = create("Frame", {
Size = UDim2.new(1, 0, 0, headerheight),
BackgroundTransparency = 1,
}, window)
pad(header, 0, 12, 0, 18)

text(header, {
Text = "animation logger",
FontFace = font(Enum.FontWeight.SemiBold),
TextSize = 16,
Position = UDim2.fromOffset(0, 10),
Size = UDim2.new(1, -280, 0, 20),
})
subtitle = text(header, {
Text = "loading...",
TextSize = 12,
TextColor3 = theme.muted,
Position = UDim2.fromOffset(0, 30),
Size = UDim2.new(1, -280, 0, 16),
})

local headeractions = create("Frame", {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -12, 0.5, 0),
Size = UDim2.fromOffset(270, 28),
BackgroundTransparency = 1,
}, header)
hlist(headeractions)

local importbtn = button(headeractions, "input", {order = 1})
local exportbtn = button(headeractions, "export", {order = 2})
local clearbtn = button(headeractions, "remove", {order = 3})
create("Frame", {
Size = UDim2.fromOffset(1, 16),
BackgroundColor3 = theme.border,
BorderSizePixel = 0,
LayoutOrder = 4,
}, headeractions)
local minbtn = button(headeractions, "–", {order = 5, size = UDim2.fromOffset(28, 28), color = theme.muted})
local closebtn = button(headeractions, "×", {order = 6, size = UDim2.fromOffset(28, 28), textsize = 18, color = theme.muted})

divider(window, UDim2.fromOffset(0, headerheight))

body = create("Frame", {
Position = UDim2.fromOffset(0, headerheight + 1),
Size = UDim2.new(1, 0, 1, -(headerheight + 1) - 33),
BackgroundTransparency = 1,
}, window)

local searchbar = create("Frame", {
Position = UDim2.fromOffset(16, 12),
Size = UDim2.new(1, -32, 0, 34),
BackgroundColor3 = theme.surface,
}, body)
corner(searchbar, 8)
local searchstroke = stroke(searchbar)

searchbox = create("TextBox", {
Size = UDim2.new(1, -100, 1, 0),
BackgroundTransparency = 1,
Text = "",
PlaceholderText = "search by name, id or creator",
PlaceholderColor3 = theme.subtle,
TextColor3 = theme.text,
FontFace = font(),
TextSize = 14,
TextXAlignment = Enum.TextXAlignment.Left,
ClearTextOnFocus = false,
}, searchbar)
pad(searchbox, 0, 0, 0, 12)

countlabel = text(searchbar, {
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, -12, 0, 0),
Size = UDim2.new(0, 90, 1, 0),
Text = "0 logged",
TextSize = 12,
TextColor3 = theme.subtle,
TextXAlignment = Enum.TextXAlignment.Right,
})

searchbox.Focused:Connect(function()
tweenservice:Create(searchstroke, fast, {Color = theme.accent}):Play()
end)
searchbox.FocusLost:Connect(function()
tweenservice:Create(searchstroke, fast, {Color = theme.border}):Play()
end)

local list = create("ScrollingFrame", {
Position = UDim2.fromOffset(16, 56),
Size = UDim2.new(1, -26, 1, -60),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ScrollBarThickness = 3,
ScrollBarImageColor3 = theme.border,
ScrollingDirection = Enum.ScrollingDirection.Y,
AutomaticCanvasSize = Enum.AutomaticSize.Y,
CanvasSize = UDim2.new(),
}, body)
pad(list, 0, 10, 8, 0)
create("UIListLayout", {
Padding = UDim.new(0, 6),
SortOrder = Enum.SortOrder.LayoutOrder,
}, list)

emptylabel = text(body, {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0.5, 0, 0.5, 20),
Size = UDim2.new(1, -32, 0, 20),
Text = "play an animation to see it here",
TextColor3 = theme.subtle,
TextXAlignment = Enum.TextXAlignment.Center,
})

footer = create("Frame", {
Position = UDim2.new(0, 0, 1, -33),
Size = UDim2.new(1, 0, 0, 33),
BackgroundTransparency = 1,
}, window)
divider(footer, UDim2.new())

statuslabel = text(footer, {
Position = UDim2.fromOffset(18, 1),
Size = UDim2.new(1, -36, 1, -1),
Text = "",
TextSize = 12,
TextColor3 = theme.muted,
})

local statustoken = 0
local function setstatus(msg, kind)
if kind ~= "success" and kind ~= "error" then return end
statustoken += 1
local token = statustoken
statuslabel.Text = string.lower(tostring(msg))
statuslabel.TextColor3 = kind == "error" and theme.danger or theme.success
task.delay(3, function()
if statustoken == token and not cleaning then statuslabel.Text = "" end
end)
end

overlay = create("Frame", {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.35,
Visible = false,
Active = true,
ZIndex = 10,
}, window)

sheet = create("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(480, 320),
BackgroundColor3 = theme.surface,
}, overlay)
corner(sheet, 12)
stroke(sheet)
pad(sheet, 16)
local sheetscale = create("UIScale", {Scale = 1}, sheet)

sheettitle = text(sheet, {
Text = "",
FontFace = font(Enum.FontWeight.SemiBold),
TextSize = 15,
Size = UDim2.new(1, -40, 0, 22),
})
local sheetclose = button(sheet, "×", {size = UDim2.fromOffset(28, 28), textsize = 18, color = theme.muted})
sheetclose.AnchorPoint = Vector2.new(1, 0)
sheetclose.Position = UDim2.new(1, 4, 0, -4)

sheetbox = create("TextBox", {
Position = UDim2.fromOffset(0, 34),
Size = UDim2.new(1, 0, 1, -78),
BackgroundColor3 = theme.bg,
Text = "",
PlaceholderColor3 = theme.subtle,
TextColor3 = theme.text,
FontFace = font(Enum.FontWeight.Regular, mono),
TextSize = 13,
MultiLine = true,
TextWrapped = true,
ClearTextOnFocus = false,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Top,
}, sheet)
corner(sheetbox, 8)
stroke(sheetbox)
pad(sheetbox, 10)

local sheetfooter = create("Frame", {
Position = UDim2.new(0, 0, 1, -32),
Size = UDim2.new(1, 0, 0, 32),
BackgroundTransparency = 1,
}, sheet)
local sheetbuttons = create("Frame", {
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.fromScale(1, 0),
Size = UDim2.new(1, 0, 1, 0),
BackgroundTransparency = 1,
}, sheetfooter)
hlist(sheetbuttons, 6)
sheetcancel = button(sheetbuttons, "cancel", {order = 1})
sheetalt = button(sheetbuttons, "", {order = 2})
sheetprimary = button(sheetbuttons, "done", {order = 3, variant = "solid"})

local previous, remember
local function closesheet()
overlay.Visible = false
sheetbox:ReleaseFocus()
if remember then previous = sheetbox.Text end
remember = false
sheetaction = nil
sheetaltaction = nil
end

local function opensheet(o)
remember = o.keep
sheettitle.Text = o.title
sheetbox.Text = o.body or (o.keep and previous) or ""
sheetbox.PlaceholderText = o.placeholder or ""
sheetbox.TextEditable = o.editable
sheetprimary.Text = o.primary
sheetcancel.Visible = o.editable
sheetalt.Visible = o.alt ~= nil
sheetalt.Text = o.alt or ""
sheetaction = o.onPrimary
sheetaltaction = o.onAlt
overlay.Visible = true
sheetscale.Scale = 0.96
tweenservice:Create(sheetscale, fast, {Scale = 1}):Play()
task.defer(function()
if not overlay.Visible then return end
sheetbox:CaptureFocus()
if not o.editable then
sheetbox.SelectionStart = 1
sheetbox.CursorPosition = #sheetbox.Text + 1
end
end)
end

sheetclose.MouseButton1Click:Connect(closesheet)
sheetcancel.MouseButton1Click:Connect(closesheet)
sheetprimary.MouseButton1Click:Connect(function()
local action = sheetaction
closesheet()
if action then action() end
end)
sheetalt.MouseButton1Click:Connect(function()
local action = sheetaltaction
closesheet()
if action then action() end
end)

local function showcopy(title, bodytext)
opensheet({title = title, body = bodytext, editable = false, primary = "done"})
end

local function cleanup()
if cleaning then return end
cleaning = true
generation += 1
if currenttrack then pcall(function() currenttrack:Stop() currenttrack:Destroy() end) currenttrack = nil end
for _, c in ipairs(cons) do
pcall(function() c:Disconnect() end)
end
if gui then gui:Destroy() end
if env.animationlogger == cleanup then env.animationlogger = nil end
end
env.animationlogger = cleanup

local function refresh()
local q = string.lower(searchbox.Text)
local total, shown = 0, 0
for id, e in pairs(entries) do
total += 1
local hay = string.lower(table.concat({id, e.name, e.creator, e.animname, e.source}, " "))
local visible = q == "" or string.find(hay, q, 1, true) ~= nil
e.row.Visible = visible
if visible then shown += 1 end
end
countlabel.Text = q == "" and total .. " logged" or shown .. " of " .. total
emptylabel.Visible = shown == 0
emptylabel.Text = total == 0 and "play an animation to see it here" or "no matches"
end

local function stopcurrent()
if currenttrack then
currenttrack:Stop(0.1)
currenttrack:Destroy()
currenttrack = nil
end
end

local function toggleplay(id, btn)
if btn.Text == "stop" then
stopcurrent()
btn.Text = "play"
return
end
stopcurrent()
local char = lp.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not hum then
setstatus("no character to preview on", "error")
return
end
local animator = hum:FindFirstChildOfClass("Animator")
if not animator then
animator = Instance.new("Animator")
animator.Parent = hum
end
local animation = Instance.new("Animation")
animation.AnimationId = "rbxassetid://" .. id
local ok, track = pcall(animator.LoadAnimation, animator, animation)
animation:Destroy()
if not ok or not track then
setstatus("couldn't load that animation", "error")
return
end
track.Priority = Enum.AnimationPriority.Movement
track:Play(0.1)
currenttrack = track
btn.Text = "stop"
track.Stopped:Connect(function()
if currentplaybtn ~= btn then return end
if currenttrack == track then currenttrack = nil end
btn.Text = "play"
end)
btn.Destroying:Connect(function() if currenttrack == track then stopcurrent() end end)
end

local function createrow(id, info, animname)
order += 1
local row = create("Frame", {
Size = UDim2.new(1, 0, 0, 56),
BackgroundColor3 = theme.surface,
BackgroundTransparency = 1,
LayoutOrder = -order,
}, list)
corner(row, 8)
pad(row, 0, 8, 0, 14)
text(row, {
Text = info.name,
FontFace = font(Enum.FontWeight.Medium),
Position = UDim2.fromOffset(0, 10),
Size = UDim2.new(1, -200, 0, 18),
})
text(row, {
Text = id .. "  ·  " .. info.creator .. "  ·  " .. animname,
TextSize = 12,
TextColor3 = theme.muted,
Position = UDim2.fromOffset(0, 30),
Size = UDim2.new(1, -200, 0, 16),
})
local actions = create("Frame", {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.fromScale(1, 0.5),
Size = UDim2.fromOffset(190, 28),
BackgroundTransparency = 1,
}, row)
hlist(actions)
local playbtn = button(actions, "play", {order = 1, color = theme.accent})
local copybtn = button(actions, "copy id", {order = 2})
local removebtn = button(actions, "×", {order = 3, size = UDim2.fromOffset(28, 28), textsize = 18, color = theme.subtle})
row.MouseEnter:Connect(function()
tweenservice:Create(row, fast, {BackgroundColor3 = theme.hover}):Play()
end)
row.MouseLeave:Connect(function()
tweenservice:Create(row, fast, {BackgroundColor3 = theme.surface}):Play()
end)
playbtn.MouseButton1Click:Connect(function()
clik()
toggleplay(id, playbtn)
end)
copybtn.MouseButton1Click:Connect(function()
clik()
showcopy("animation id", id)
end)
removebtn.MouseButton1Click:Connect(function()
clik()
if playbtn.Text == "stop" then stopcurrent() end
entries[id] = nil
refresh()
local t = tweenservice:Create(row, fast, {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0)})
t.Completed:Connect(function() row:Destroy() end)
t:Play()
end)
tweenservice:Create(row, TweenInfo.new(0.2), {BackgroundTransparency = 0}):Play()
return row
end

local function loganimation(rawid, animname, source)
local id = extractid(rawid)
if not id or entries[id] or pending[id] or ignored[animname] then return end
pending[id] = true
local gen = generation
task.spawn(function()
local info = getinfo(id)
if gen ~= generation or cleaning then return end
pending[id] = nil
if entries[id] or info.creator == "Roblox" then return end
entries[id] = {
row = createrow(id, info, animname),
name = info.name,
creator = info.creator,
animname = animname,
source = source,
}
refresh()
end)
end

local function getfolder()
local base = "AnimationExports"
local folder = base .. "/" .. sanitize(gamename)
ensurefolder(base)
ensurefolder(folder)
return folder
end

local function getkffolder()
local folder = getfolder() .. "/exported-keyframes"
ensurefolder(folder)
return folder
end

local saveurls = {
"https://raw.githubusercontent.com/xelasleepi/SleepySaves/main/sleepysaves.luau",
"https://codeberg.org/phoriah/UniversalSynSaveInstance/raw/branch/main/saveinstance.luau"
}

local function getssi()
if saveinstance then return saveinstance end
for i, url in ipairs(saveurls) do
local ok, result = pcall(function()
local source = game:HttpGet(url, true)
return loadstring(source, "saveinstance")()
end)
if ok and type(result) == "function" then
saveinstance = result
savekind = i == 1 and "sleepy" or "ussi"
return saveinstance
end
end
setstatus("failed to load saveinstance", "error")
end

local function savecontainer(container, path)
local fn = getssi()
if not fn then return false end
local folder, name = path:match("^(.*)/([^/]+)%.rbxm$")
if savekind == "sleepy" then
local result
local ok, err = pcall(fn, {
Mode = "objects",
Objects = {container},
Folder = folder or "",
FileName = name or path,
Format = "binary",
Callback = function(r) result = r end,
ShowStatus = false,
ReadMe = false,
SaveBytecode = false,
Decompile = false,
DecompileCache = false,
CrashGuard = false,
IgnoreDefaultProperties = false,
IgnoreNotArchivable = false,
WriteReport = false,
WriteAssetManifest = false,
NativeCopy = false,
RecoverAnimations = false,
NilInstances = false,
SaveLocalPlayer = false,
SaveOtherPlayers = false,
LocalPlayerToStarter = false,
SaveUnknownServices = false,
ForceStreaming = false,
AntiIdle = false,
})
if not ok then setstatus("save failed: " .. tostring(err), "error") return false end
if result and result.incomplete then setstatus("save incomplete: " .. tostring(result.incomplete), "error") return false end
local out = result and result.path or path
if not isfolder then return true, out end
if not isfile(out) and isfile(path) then out = path end
if not isfile(out) and result and type(result.data) == "string" and #result.data > 0 then
local tried, err = pcall(writefile, out, result.data)
if not tried then setstatus("write failed: " .. tostring(err), "error") return false end
end
if listfiles and not isfile(out) and isfolder and isfolder(folder or "") then
for _, f in ipairs(listfiles(folder or "")) do
if f:sub(-5) == ".rbxm" then out = f end
end
end
if isfile(out) then return true, out end
setstatus("save returned no file", "error")
return false
end
local data
local ok, err = pcall(fn, {
Object = container,
Callback = function(d) data = d end,
mode = "full",
Binary = true,
ReadMe = false,
SaveBytecode = false,
ShowStatus = false,
IgnoreNotArchivable = true,
IgnoreDefaultProperties = false
})
if not ok then setstatus("save failed: " .. tostring(err), "error") return false end
if type(data) ~= "string" or #data == 0 then setstatus("save returned no data", "error") return false end
local written, writeerr = pcall(writefile, path, data)
if not written then setstatus("write failed: " .. tostring(writeerr), "error") return false end
if isfile and not isfile(path) then setstatus("save did not write: " .. path, "error") return false end
return true, path
end

local function runsave(fn)
if saving then setstatus("a save is already running", "error") return end
saving = true
task.spawn(function()
local ok, err = pcall(fn)
if not ok then setstatus("save failed: " .. tostring(err), "error") end
saving = false
end)
end

local function getexportlines()
local lines = {}
for id, e in pairs(entries) do
lines[#lines + 1] = string.format('"%s" -- %s', id, (tostring(e.name):gsub("[\r\n]", " ")))
end
table.sort(lines)
return lines
end

local function exportids()
local lines = getexportlines()
if #lines == 0 then setstatus("nothing to export yet", "error") return end
local path = getfolder() .. "/animation_ids.txt"
local ok, err = pcall(writefile, path, table.concat(lines, "\n"))
if not ok then setstatus("write failed: " .. tostring(err), "error") return end
if isfile and not isfile(path) then setstatus("write failed: " .. path, "error") return end
setstatus("exported " .. #lines .. " ids to " .. path, "success")
end

local function exportkeyframes()
local ids = {}
for id in pairs(entries) do ids[#ids + 1] = id end
if #ids == 0 then setstatus("nothing to export yet", "error") return end
saving = true
table.sort(ids)
local folder = getkffolder()
local container = create("Folder", {Name = randomstring()}, hui)
local count = 0
for _, id in ipairs(ids) do
local ok, obj = pcall(function()
return game:GetObjects("rbxassetid://" .. id)[1]
end)
if ok and obj and obj:IsA("KeyframeSequence") then
obj.Name = id
obj.Parent = container
count += 1
end
end
if count == 0 then
container:Destroy()
saving = false
setstatus("no keyframes available in this game", "error")
return
end
local ok, saved, outpath = pcall(savecontainer, container, folder .. "/output.rbxm")
container:Destroy()
saving = false
if not ok then setstatus("save failed: " .. tostring(saved), "error") return end
if saved and not cleaning then setstatus("exported " .. count .. " keyframes to " .. tostring(outpath), "success") end
end

local function parseids(textvalue)
local ids, seen = {}, {}
for id in tostring(textvalue):gmatch("%d+") do
if not seen[id] then
seen[id] = true
ids[#ids + 1] = id
end
end
return ids
end

local function importids(textvalue)
local ids = parseids(textvalue)
if #ids == 0 then setstatus("no ids found", "error") return end
local count = 0
for _, id in ipairs(ids) do
if not entries[id] and not pending[id] then count += 1 end
loganimation(id, "imported", "imported")
end
if count == 0 then setstatus("no new ids found", "error") return end
setstatus("added " .. count .. " animation" .. (count == 1 and "" or "s"), "success")
end

local function hookcharacter(char)
local hum = char:WaitForChild("Humanoid", 10)
if not hum or cleaning then return end
local animator = hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 10)
if cleaning then return end
local animate = char:FindFirstChild("Animate")
if animate then
for _, v in ipairs(animate:GetDescendants()) do
if v:IsA("Animation") then
loganimation(v.AnimationId, v.Name, "animate script")
end
end
end
local signal = animator and animator.AnimationPlayed or hum.AnimationPlayed
connect(signal, function(track)
if track.Animation then
loganimation(track.Animation.AnimationId, track.Animation.Name, "played")
end
end)
end

connect(lp.CharacterAdded, hookcharacter)
connect(lp.CharacterRemoving, stopcurrent)
if lp.Character then task.spawn(hookcharacter, lp.Character) end

importbtn.MouseButton1Click:Connect(function()
clik()
opensheet({
title = "import animations",
keep = true,
placeholder = "paste ids or urls, one per line",
editable = true,
primary = "load ids",
onPrimary = function() importids(sheetbox.Text) end,
})
end)

exportbtn.MouseButton1Click:Connect(function()
clik()
local lines = getexportlines()
if #lines == 0 then setstatus("nothing to export yet", "error") return end
opensheet({
title = "export · " .. #lines .. " animations",
body = table.concat(lines, "\n"),
editable = false,
primary = "save ids",
onPrimary = exportids,
alt = "animation ids to clipboard",
onAlt = function() runsave(exportkeyframes) end,
})
end)

clearbtn.MouseButton1Click:Connect(function()
clik()
stopcurrent()
generation += 1
table.clear(entries)
table.clear(pending)
for _, v in ipairs(list:GetChildren()) do
if v:IsA("Frame") then v:Destroy() end
end
refresh()
end)

local minimized = false
minbtn.MouseButton1Click:Connect(function()
clik()
minimized = not minimized
minbtn.Text = minimized and "+" or "–"
if minimized then
closesheet()
body.Visible, footer.Visible = false, false
end
local t = tweenservice:Create(window, fast, {
Size = UDim2.fromOffset(width, minimized and headerheight or height),
})
t.Completed:Connect(function()
if not minimized then body.Visible, footer.Visible = true, true end
end)
t:Play()
end)

closebtn.MouseButton1Click:Connect(function()
clik()
cleanup()
end)

connect(searchbox:GetPropertyChangedSignal("Text"), refresh)

local dragging, dragstart, startpos = false, Vector3.zero, window.Position
header.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging, dragstart, startpos = true, input.Position, window.Position
input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then dragging = false end
end)
end
end)

connect(userinputservice.InputChanged, function(input)
if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
local d = input.Position - dragstart
window.Position = UDim2.new(startpos.X.Scale, startpos.X.Offset + d.X, startpos.Y.Scale, startpos.Y.Offset + d.Y)
end
end)

connect(userinputservice.InputBegan, function(input, processed)
if not processed and input.KeyCode == Enum.KeyCode.RightControl and gui then
gui.Enabled = not gui.Enabled
end
end)

task.spawn(function()
local ok, info = pcall(marketplaceservice.GetProductInfo, marketplaceservice, game.PlaceId)
if ok and info and info.Name then gamename = info.Name end
if not cleaning then subtitle.Text = gamename end
end)

refresh()
