-- Anmol Hub | Roblox Studio LocalScript, StarterPlayerScripts.
-- UI settings are stored as attributes on PlayerGui.AnmolHub.
local playerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local input = game:GetService("UserInputService")
local gui = Instance.new("ScreenGui")
gui.Name = "AnmolHub"
gui.ResetOnSpawn = false
gui.Parent = playerGui
local red = Color3.fromRGB(185, 30, 56)
local dark = Color3.fromRGB(38, 37, 42)
local function box(kind, parent, name, y, h)
    local obj = Instance.new(kind)
    obj.Name = name
    obj.Position = UDim2.new(0, 8, 0, y)
    obj.Size = UDim2.new(1, -16, 0, h)
    obj.BackgroundColor3 = dark
    obj.BorderSizePixel = 0
    if obj:IsA("TextLabel") or obj:IsA("TextButton") then
        obj.Text = name
        obj.TextColor3 = Color3.new(1, 1, 1)
        obj.TextSize = 16
        obj.Font = Enum.Font.GothamMedium
    end
    obj.Parent = parent
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = obj
    return obj
end
local panel = box("Frame", gui, "Panel", 8, 278)
panel.Size = UDim2.new(0.94, 0, 0, 278)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.BackgroundColor3 = Color3.fromRGB(21, 20, 24)
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(420, 278)
limit.Parent = panel
box("TextLabel", panel, "Anmol Hub", 8, 30)
local function tabs(parent, names, y)
    local pages, buttons = {}, {}
    for index, name in ipairs(names) do
        local button = box("TextButton", parent, name, y, 36)
        button.Position = UDim2.new((index-1)/#names, 4, 0, y)
        button.Size = UDim2.new(1/#names, -8, 0, 36)
        local page = box("Frame", parent, name .. "Page", y+40, 0)
        page.BackgroundTransparency = 1
        page.Size = UDim2.new(1, -16, 1, -y-40)
        pages[name], buttons[name] = page, button
        page.Visible = index == 1
        button.BackgroundColor3 = page.Visible and red or dark
        button.Activated:Connect(function()
            for key, target in pairs(pages) do
                target.Visible = key == name
                buttons[key].BackgroundColor3 = target.Visible and red or dark
            end
        end)
    end
    return pages
end
local function toggle(page, name, key, y, default)
    local button = box("TextButton", page, name, y, 38)
    gui:SetAttribute(key, default == true)
    local function paint()
        local on = gui:GetAttribute(key)
        button.Text = name .. (on and "     ON" or "     OFF")
        button.BackgroundColor3 = on and red or dark
    end
    button.Activated:Connect(function()
        gui:SetAttribute(key, not gui:GetAttribute(key))
        paint()
    end)
    paint()
end
local pages = tabs(panel, {"Player", "ESP", "Kill Aura"}, 44)
local movement = Instance.new("ScrollingFrame")
movement.Size = UDim2.fromScale(1, 1)
movement.BackgroundTransparency = 1
movement.BorderSizePixel = 0
movement.ScrollBarThickness = 4
movement.Parent = pages.Player
local y = 4
local function row(h)
    local top = y
    y = y + h + 6
    return top
end
local function section(name)
    box("TextLabel", movement, name, row(30), 30)
end
local function switch(name, key, default)
    toggle(movement, name, key, row(38), default)
end
local function range(name, key, low, high, step, default)
    local label = box("TextLabel", movement, name, row(30), 30)
    local track = box("TextButton", movement, key, row(24), 24)
    track.Text = ""
    local fill = box("Frame", track, "Fill", 0, 24)
    fill.Position = UDim2.fromOffset(0, 0)
    fill.BackgroundColor3 = red
    local function selectValue(value)
        label.Text = name .. "   " .. tostring(value)
        gui:SetAttribute(key, value)
        fill.Size = UDim2.fromScale((value-low)/(high-low), 1)
    end
    selectValue(default)
    local drag
    local function update(x)
        local fraction = math.clamp((x-track.AbsolutePosition.X)/math.max(1,track.AbsoluteSize.X),0,1)
        selectValue(low + step * math.floor(fraction*(high-low)/step + 0.5))
    end
    track.InputBegan:Connect(function(event)
        if event.UserInputType == Enum.UserInputType.MouseButton1 or event.UserInputType == Enum.UserInputType.Touch then
            drag = event
            movement.ScrollingEnabled = false
            update(event.Position.X)
        end
    end)
    input.InputChanged:Connect(function(event)
        if drag and (event == drag or (drag.UserInputType == Enum.UserInputType.MouseButton1 and event.UserInputType == Enum.UserInputType.MouseMovement)) then
            update(event.Position.X)
        end
    end)
    input.InputEnded:Connect(function(event)
        if event == drag then
            drag = nil
            movement.ScrollingEnabled = true
        end
    end)
end
section("Movement")
switch("Speed Hack", "SpeedEnabled")
switch("God Mode (hitbox under the floor)", "GodMode")
range("God Mode Depth (studs under the floor)", "GodModeDepth", 5, 25, 1, 10)
switch("God Mode Noclip (hitbox + body)", "GodModeNoclip", true)
range("Speed Boost", "SpeedBoost", 0, 200, 5, 50)
range("Speed Multiplier", "SpeedMultiplier", 1, 10, 0.5, 2)
range("Jump Power", "JumpPower", 50, 200, 5, 50)
switch("Fly", "FlyEnabled")
range("Fly Speed (IY)", "FlySpeed", 1, 10, 0.5, 1)
switch("Noclip", "Noclip")
section("Visual")
switch("Fullbright", "Fullbright", true)
section("Actions")
for _, name in ipairs({"Self Revive (Kit / Robux)", "Exit Spectate"}) do
    local button = box("TextButton", movement, name, row(38), 38)
    button.Activated:Connect(function() gui:SetAttribute("SelectedAction", name) end)
end
section("Keybinds")
local pending
for _, name in ipairs({"Run", "Kill Aura", "Auto Loot", "Speed", "Fly", "Noclip"}) do
    local button = box("TextButton", movement, name, row(38), 38)
    local key = name:gsub(" ", "") .. "Key"
    gui:SetAttribute(key, "Unknown")
    button.Text = name .. "   Unknown"
    button.Activated:Connect(function()
        if pending then pending.button.Text = pending.name .. "   " .. gui:GetAttribute(pending.key) end
        pending = {name = name, button = button, key = key}
        button.Text = name .. "   Press a key"
    end)
end
input.InputBegan:Connect(function(event)
    if pending and event.UserInputType == Enum.UserInputType.Keyboard then
        gui:SetAttribute(pending.key, event.KeyCode.Name)
        pending.button.Text = pending.name .. "   " .. event.KeyCode.Name
        pending = nil
    end
end)
movement.CanvasSize = UDim2.fromOffset(0, y)
local espList = Instance.new("ScrollingFrame")
espList.Name = "StructureTraces"
espList.Size = UDim2.fromScale(1, 1)
espList.BackgroundTransparency = 1
espList.BorderSizePixel = 0
espList.ScrollBarThickness = 4
espList.ScrollingDirection = Enum.ScrollingDirection.Y
espList.Parent = pages.ESP
local structures = {
    {"Dungeon T1", "DungeonT1Trace"},
    {"Dungeon T2", "DungeonT2Trace"},
    {"Dungeon T3", "DungeonT3Trace"},
    {"Spider Pit", "SpiderPitTrace"},
    {"Goblin Ring", "GoblinRingTrace"},
    {"Church Trace", "ChurchTrace"},
}
for index, structure in ipairs(structures) do
    toggle(espList, structure[1], structure[2], 4 + (index - 1) * 44)
end
espList.CanvasSize = UDim2.fromOffset(0, #structures * 44 + 4)
local weapons = tabs(pages["Kill Aura"], {"Gun", "Sword"}, 4)
toggle(weapons.Gun, "Silent Aim", "SilentAim", 4)
toggle(weapons.Gun, "Automatic Head", "AutomaticHead", 48)
toggle(weapons.Sword, "Auto Swing", "AutoSwing", 4)
