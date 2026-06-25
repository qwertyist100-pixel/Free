-- Tsum Beta ESP v7 - ОПТИМИЗИРОВАННАЯ
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local ESPEnabled = false
local SelectedRarity = "All"
local ESPCache = {}

local RarityColors = {
    All        = Color3.fromRGB(255, 255, 255),
    Common     = Color3.fromRGB(180, 180, 180),
    Uncommon   = Color3.fromRGB(80, 200, 80),
    Rare       = Color3.fromRGB(80, 140, 255),
    Epic       = Color3.fromRGB(180, 50, 255),
    Legendary  = Color3.fromRGB(255, 190, 0),
}

local SHOP_ITEMS = {}
local RARITIES = {}

pcall(function()
    local cfg = require(RS:FindFirstChild("ClothingConfig"))
    if type(cfg.RARITIES) == "table" then
        for k, v in pairs(cfg.RARITIES) do RARITIES[k] = v end
    end
    if type(cfg.SHOP_ITEMS) == "table" then
        for _, items in pairs(cfg.SHOP_ITEMS) do
            if type(items) == "table" then
                for _, item in pairs(items) do
                    if type(item) == "table" then
                        local name = item.Name or item.name or item.ItemName
                        local rarity = item.Rarity or item.rarity or item.Type or "Common"
                        if name then SHOP_ITEMS[tostring(name)] = tostring(rarity) end
                    elseif type(item) == "string" then
                        SHOP_ITEMS[item] = "Common"
                    end
                end
            end
        end
    end
end)

pcall(function()
    local cfg = require(RS:FindFirstChild("TokyoClothingConfig"))
    if type(cfg.POOLS) == "table" then
        for _, items in pairs(cfg.POOLS) do
            if type(items) == "table" then
                for _, item in pairs(items) do
                    if type(item) == "table" then
                        local name = item.Name or item.name or item.ItemName
                        local rarity = item.Rarity or item.rarity or item.Type or "Common"
                        if name then SHOP_ITEMS[tostring(name)] = tostring(rarity) end
                    end
                end
            end
        end
    end
end)

local totalItems = 0
for _ in pairs(SHOP_ITEMS) do totalItems += 1 end
print("[ESP v7] Товаров: " .. totalItems)

local function getRarity(name)
    if SHOP_ITEMS[name] then return SHOP_ITEMS[name] end
    local nl = name:lower()
    for k, v in pairs(SHOP_ITEMS) do
        if k:lower() == nl then return v end
    end
    if nl:find("legendary") then return "Legendary"
    elseif nl:find("epic") then return "Epic"
    elseif nl:find("rare") then return "Rare"
    elseif nl:find("uncommon") then return "Uncommon"
    end
    return "Common"
end

local function getRarityColor(rarity)
    if RarityColors[rarity] then return RarityColors[rarity] end
    if RARITIES[rarity] then
        local rd = RARITIES[rarity]
        if rd.Color then return rd.Color end
        if rd.r then return Color3.fromRGB(rd.r, rd.g, rd.b) end
    end
    return RarityColors.Common
end

local function getPart(obj)
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") then
        return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
    end
end

local function findItemName(obj)
    for k, v in pairs(obj:GetAttributes()) do
        local vStr = tostring(v)
        if SHOP_ITEMS[vStr] then return vStr end
        local kl = k:lower()
        if (kl:find("item") or kl:find("cloth") or kl:find("name") or kl:find("product")) and vStr ~= "" then
            return vStr
        end
    end
    for _, child in ipairs(obj:GetChildren()) do
        if child:IsA("StringValue") then
            if SHOP_ITEMS[child.Value] then return child.Value end
            local nl = child.Name:lower()
            if (nl:find("item") or nl:find("cloth") or nl:find("name") or nl:find("product")) and child.Value ~= "" then
                return child.Value
            end
        end
    end
    if SHOP_ITEMS[obj.Name] then return obj.Name end
    return nil
end

local charSet = {}
local function rebuildCharCache()
    charSet = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then charSet[p.Character] = true end
    end
end
rebuildCharCache()

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function(c) charSet[c] = true end)
end)
Players.PlayerRemoving:Connect(function(p)
    if p.Character then charSet[p.Character] = nil end
end)

local function isPlayerChar(obj)
    for char in pairs(charSet) do
        if obj:IsDescendantOf(char) then return true end
    end
    return false
end

local function makeLabel(part, text, color)
    local BB = Instance.new("BillboardGui")
    BB.Adornee = part
    BB.Size = UDim2.new(0, 160, 0, 50)
    BB.StudsOffset = Vector3.new(0, 4, 0)
    BB.AlwaysOnTop = true
    BB.MaxDistance = 9999
    BB.Parent = part

    local BG = Instance.new("Frame")
    BG.Size = UDim2.new(1, 0, 1, 0)
    BG.BackgroundColor3 = Color3.fromRGB(6, 6, 16)
    BG.BackgroundTransparency = 0.15
    BG.BorderSizePixel = 0
    BG.Parent = BB
    Instance.new("UICorner", BG).CornerRadius = UDim.new(0, 8)

    local Stroke = Instance.new("UIStroke", BG)
    Stroke.Color = color
    Stroke.Thickness = 1.8

    local TL = Instance.new("TextLabel")
    TL.Size = UDim2.new(1, -8, 1, 0)
    TL.Position = UDim2.new(0, 4, 0, 0)
    TL.BackgroundTransparency = 1
    TL.Text = text
    TL.TextColor3 = color
    TL.Font = Enum.Font.GothamBold
    TL.TextSize = 11
    TL.TextStrokeTransparency = 0.25
    TL.TextXAlignment = Enum.TextXAlignment.Center
    TL.Parent = BG

    return BB
end

local function makeHL(part, color)
    local HL = Instance.new("SelectionBox")
    HL.Adornee = part
    HL.Color3 = color
    HL.LineThickness = 0.05
    HL.SurfaceTransparency = 0.88
    HL.SurfaceColor3 = color
    HL.Parent = workspace
    return HL
end

local function updateESP()
    if not ESPEnabled then
        for _, data in pairs(ESPCache) do
            pcall(function() if data.bb then data.bb.Enabled = false end end)
            pcall(function() if data.hl then data.hl.Visible = false end end)
        end
        return
    end

    rebuildCharCache()

    local found = {}

    for _, obj in ipairs(workspace:GetDescendants()) do
        if not (obj:IsA("Model") or obj:IsA("BasePart")) then continue end
        if isPlayerChar(obj) then continue end

        local itemName = findItemName(obj)
        if not itemName then continue end

        local rarity = getRarity(itemName)
        if SelectedRarity ~= "All" and rarity ~= SelectedRarity then continue end

        local part = getPart(obj)
        if not part then continue end

        found[obj] = { name = itemName, rarity = rarity, part = part }
    end

    if totalItems == 0 then
        local skip = {"продавец","барыга","цум","выход","вход","грузчик","сейф","battle","коробк","pass"}
        for _, obj in ipairs(workspace:GetDescendants()) do
            if isPlayerChar(obj) then continue end
            if not (obj:IsA("Model") or obj:IsA("BasePart")) then continue end
            if found[obj] then continue end
            for _, sg in ipairs(obj:GetDescendants()) do
                if sg:IsA("SurfaceGui") or sg:IsA("BillboardGui") then
                    for _, tc in ipairs(sg:GetDescendants()) do
                        if tc:IsA("TextLabel") and tc.Text ~= "" and #tc.Text > 2 and not tonumber(tc.Text) then
                            local txt = tc.Text:lower()
                            local isSkip = false
                            for _, s in ipairs(skip) do
                                if txt:find(s) then isSkip = true break end
                            end
                            if not isSkip then
                                local part = getPart(obj)
                                if part then
                                    found[obj] = { name = tc.Text, rarity = "?", part = part }
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    for obj, data in pairs(ESPCache) do
        if not found[obj] then
            pcall(function() if data.bb then data.bb:Destroy() end end)
            pcall(function() if data.hl then data.hl:Destroy() end end)
            ESPCache[obj] = nil
        end
    end

    for obj, info in pairs(found) do
        local color = getRarityColor(info.rarity)
        local label = info.name .. "\n[" .. info.rarity .. "]"

        if ESPCache[obj] then
            local data = ESPCache[obj]
            pcall(function()
                if data.bb then
                    data.bb.Enabled = true
                    local bg = data.bb:FindFirstChildWhichIsA("Frame")
                    if bg then
                        local tl = bg:FindFirstChildWhichIsA("TextLabel")
                        if tl then tl.Text = label end
                    end
                end
                if data.hl then data.hl.Visible = true end
            end)
        else
            local ok, bb = pcall(makeLabel, info.part, label, color)
            local ok2, hl = pcall(makeHL, info.part, color)
            if ok and ok2 then
                ESPCache[obj] = { bb = bb, hl = hl }
                obj.AncestryChanged:Connect(function()
                    if not obj:IsDescendantOf(game) then
                        pcall(function() bb:Destroy() end)
                        pcall(function() hl:Destroy() end)
                        ESPCache[obj] = nil
                    end
                end)
            end
        end
    end
end

local function clearAllESP()
    for _, data in pairs(ESPCache) do
        pcall(function() if data.bb then data.bb:Destroy() end end)
        pcall(function() if data.hl then data.hl:Destroy() end end)
    end
    ESPCache = {}
end

-- ========================
-- GUI — используем PlayerGui вместо CoreGui
-- ========================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TsumESP_v7"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Пробуем CoreGui, если не получится — PlayerGui
local guiParent = pcall(function()
    ScreenGui.Parent = game:GetService("CoreGui")
end)
if not guiParent or not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local OpenBtn = Instance.new("TextButton")
OpenBtn.Size = UDim2.new(0, 110, 0, 34)
OpenBtn.Position = UDim2.new(0, 12, 0.5, -17)
OpenBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 38)
OpenBtn.TextColor3 = Color3.fromRGB(200, 200, 255)
OpenBtn.Font = Enum.Font.GothamBold
OpenBtn.TextSize = 13
OpenBtn.Text = "☰ ESP Menu"
OpenBtn.AutoButtonColor = false
OpenBtn.ZIndex = 10
OpenBtn.Parent = ScreenGui
Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", OpenBtn).Color = Color3.fromRGB(90, 90, 160)

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 260, 0, 400)
Frame.Position = UDim2.new(0, 140, 0.5, -200)
Frame.BackgroundColor3 = Color3.fromRGB(14, 14, 24)
Frame.BackgroundTransparency = 0.08
Frame.BorderSizePixel = 0
Frame.Visible = false
Frame.ZIndex = 5
Frame.Parent = ScreenGui
Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 14)
local FStroke = Instance.new("UIStroke", Frame)
FStroke.Color = Color3.fromRGB(80, 80, 150)
FStroke.Thickness = 1.8

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 42)
TitleBar.BackgroundColor3 = Color3.fromRGB(26, 26, 46)
TitleBar.BorderSizePixel = 0
TitleBar.ZIndex = 6
TitleBar.Parent = Frame
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 14)
local TBFix = Instance.new("Frame")
TBFix.Size = UDim2.new(1,0,0.5,0)
TBFix.Position = UDim2.new(0,0,0.5,0)
TBFix.BackgroundColor3 = Color3.fromRGB(26,26,46)
TBFix.BorderSizePixel = 0
TBFix.ZIndex = 6
TBFix.Parent = TitleBar

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1,-44,1,0)
TitleLbl.Position = UDim2.new(0,12,0,0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "✦ Tsum Beta ESP v7"
TitleLbl.TextColor3 = Color3.fromRGB(200,200,255)
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 14
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.ZIndex = 7
TitleLbl.Parent = TitleBar

local CloseBtn2 = Instance.new("TextButton")
CloseBtn2.Size = UDim2.new(0,26,0,26)
CloseBtn2.Position = UDim2.new(1,-34,0.5,-13)
CloseBtn2.BackgroundColor3 = Color3.fromRGB(190,50,50)
CloseBtn2.Text = "✕"
CloseBtn2.TextColor3 = Color3.fromRGB(255,255,255)
CloseBtn2.Font = Enum.Font.GothamBold
CloseBtn2.TextSize = 12
CloseBtn2.AutoButtonColor = false
CloseBtn2.ZIndex = 8
CloseBtn2.Parent = TitleBar
Instance.new("UICorner", CloseBtn2).CornerRadius = UDim.new(1,0)

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(1,-24,0,22)
StatusLbl.Position = UDim2.new(0,12,0,48)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Text = "📦 Товаров в конфиге: " .. totalItems
StatusLbl.TextColor3 = totalItems > 0 and Color3.fromRGB(80,220,80) or Color3.fromRGB(255,100,100)
StatusLbl.Font = Enum.Font.Gotham
StatusLbl.TextSize = 10
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.ZIndex = 6
StatusLbl.Parent = Frame

local Div = Instance.new("Frame")
Div.Size = UDim2.new(1,-24,0,1)
Div.Position = UDim2.new(0,12,0,74)
Div.BackgroundColor3 = Color3.fromRGB(70,70,120)
Div.BorderSizePixel = 0
Div.ZIndex = 6
Div.Parent = Frame

local function makeRow(parent, y, text)
    local Row = Instance.new("TextButton")
    Row.Size = UDim2.new(1,-24,0,40)
    Row.Position = UDim2.new(0,12,0,y)
    Row.BackgroundColor3 = Color3.fromRGB(24,24,40)
    Row.BackgroundTransparency = 0.2
    Row.Text = ""
    Row.AutoButtonColor = false
    Row.ZIndex = 6
    Row.Parent = parent
    Instance.new("UICorner",Row).CornerRadius = UDim.new(0,10)
    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(1,-50,1,0)
    Lbl.Position = UDim2.new(0,12,0,0)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = text
    Lbl.TextColor3 = Color3.fromRGB(210,210,255)
    Lbl.Font = Enum.Font.GothamSemibold
    Lbl.TextSize = 13
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.ZIndex = 7
    Lbl.Parent = Row
    local Dot = Instance.new("Frame")
    Dot.Size = UDim2.new(0,14,0,14)
    Dot.Position = UDim2.new(1,-26,0.5,-7)
    Dot.BackgroundColor3 = Color3.fromRGB(200,50,50)
    Dot.BorderSizePixel = 0
    Dot.ZIndex = 7
    Dot.Parent = Row
    Instance.new("UICorner",Dot).CornerRadius = UDim.new(1,0)
    local DG = Instance.new("UIStroke",Dot)
    DG.Color = Color3.fromRGB(200,50,50)
    DG.Thickness = 2
    return Row, Dot, DG
end

local ESPRow, ESPDot, ESPDotGlow = makeRow(Frame, 82, "🔍 ESP Toggle")

local RLbl2 = Instance.new("TextLabel")
RLbl2.Size = UDim2.new(1,-24,0,22)
RLbl2.Position = UDim2.new(0,12,0,134)
RLbl2.BackgroundTransparency = 1
RLbl2.Text = "RARITY FILTER"
RLbl2.TextColor3 = Color3.fromRGB(110,110,170)
RLbl2.Font = Enum.Font.GothamBold
RLbl2.TextSize = 10
RLbl2.TextXAlignment = Enum.TextXAlignment.Left
RLbl2.ZIndex = 6
RLbl2.Parent = Frame

local rarities = {"All","Common","Uncommon","Rare","Epic","Legendary"}
local rarityData = {}
local icons = {All="⬡",Common="◈",Uncommon="◈",Rare="◈",Epic="◈",Legendary="★"}

for i, r in ipairs(rarities) do
    local col = RarityColors[r] or Color3.fromRGB(180,180,180)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1,-24,0,34)
    Btn.Position = UDim2.new(0,12,0, 158+(i-1)*40)
    Btn.BackgroundColor3 = Color3.fromRGB(20,20,36)
    Btn.BackgroundTransparency = r=="All" and 0.1 or 0.5
    Btn.Text = ""
    Btn.AutoButtonColor = false
    Btn.ZIndex = 6
    Btn.Parent = Frame
    Instance.new("UICorner",Btn).CornerRadius = UDim.new(0,9)
    local BS = Instance.new("UIStroke",Btn)
    BS.Color = col
    BS.Thickness = r=="All" and 2 or 1
    local BL = Instance.new("TextLabel")
    BL.Size = UDim2.new(1,-36,1,0)
    BL.Position = UDim2.new(0,10,0,0)
    BL.BackgroundTransparency = 1
    BL.Text = icons[r].."  "..r
    BL.TextColor3 = col
    BL.Font = Enum.Font.GothamSemibold
    BL.TextSize = 12
    BL.TextXAlignment = Enum.TextXAlignment.Left
    BL.ZIndex = 7
    BL.Parent = Btn
    local BD = Instance.new("Frame")
    BD.Size = UDim2.new(0,10,0,10)
    BD.Position = UDim2.new(1,-20,0.5,-5)
    BD.BackgroundColor3 = r=="All" and Color3.fromRGB(50,220,90) or Color3.fromRGB(50,50,70)
    BD.BorderSizePixel = 0
    BD.ZIndex = 7
    BD.Parent = Btn
    Instance.new("UICorner",BD).CornerRadius = UDim.new(1,0)
    rarityData[r] = {btn=Btn, stroke=BS, dot=BD}
end

-- ПЕРЕТАСКИВАНИЕ
local dragging, dragStart, frameStart = false, nil, nil
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        frameStart = Frame.Position
    end
end)
TitleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement or
        input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        Frame.Position = UDim2.new(
            frameStart.X.Scale, frameStart.X.Offset + delta.X,
            frameStart.Y.Scale, frameStart.Y.Offset + delta.Y
        )
    end
end)

-- КНОПКИ
ESPRow.MouseButton1Click:Connect(function()
    ESPEnabled = not ESPEnabled
    local c = ESPEnabled and Color3.fromRGB(50,220,90) or Color3.fromRGB(200,50,50)
    ESPDot.BackgroundColor3 = c
    ESPDotGlow.Color = c
    updateESP()
end)

local function selectRarity(r)
    SelectedRarity = r
    for name, data in pairs(rarityData) do
        local active = (name == r)
        data.btn.BackgroundTransparency = active and 0.1 or 0.5
        data.stroke.Thickness = active and 2 or 1
        data.dot.BackgroundColor3 = active and Color3.fromRGB(50,220,90) or Color3.fromRGB(50,50,70)
    end
    if ESPEnabled then
        clearAllESP()
        updateESP()
    end
end

for r, data in pairs(rarityData) do
    data.btn.MouseButton1Click:Connect(function() selectRarity(r) end)
end

OpenBtn.MouseButton1Click:Connect(function()
    Frame.Visible = not Frame.Visible
end)
CloseBtn2.MouseButton1Click:Connect(function()
    Frame.Visible = false
end)

local ticker = 0
RunService.Heartbeat:Connect(function(dt)
    ticker += dt
    if ticker >= 10 then
        ticker = 0
        if ESPEnabled then updateESP() end
    end
end)

print("[TsumESP v7] Готово!")
