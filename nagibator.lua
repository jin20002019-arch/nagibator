end)

local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -28, 0, 1)
divider.Position = UDim2.new(0, 14, 0, 56)
divider.BackgroundColor3 = Color3.fromRGB(70, 35, 35)
divider.BorderSizePixel = 0
divider.ZIndex = 10
divider.Parent = mainFrame

local divGrad = Instance.new("UIGradient")
divGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 10, 10)),
    ColorSequenceKeypoint.new(0.3, Color3.fromRGB(180, 60, 60)),
    ColorSequenceKeypoint.new(0.7, Color3.fromRGB(180, 60, 60)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(25, 10, 10)),
})
divGrad.Parent = divider

local semiTPEnabled = false
local speedAfterSteal = false
local autoWalkEnabled = false
local speedConnection = nil
local autoWalkConnection = nil
local speedAfterStealValue = 29

local toggleDefs = {
    { label = "Half Tp",           yPos = 65 },
    { label = "Speed After Steal", yPos = 94 },
    { label = "Auto Walk",         yPos = 123 },
}

local function createToggleRow(def, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -28, 0, 24)
    row.Position = UDim2.new(0, 14, 0, def.yPos)
    row.BackgroundColor3 = C.card
    row.BackgroundTransparency = 0.2
    row.BorderSizePixel = 0
    row.ZIndex = 15
    row.Parent = mainFrame
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

    local rowStroke = Instance.new("UIStroke", row)
    rowStroke.Thickness = 1
    rowStroke.Color = Color3.fromRGB(72, 33, 33)
    rowStroke.Transparency = 0.2

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -56, 1, 0)
    lbl.Position = UDim2.new(0, 11, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = def.label
    lbl.TextColor3 = C.text
    lbl.TextSize = 11
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 20
    lbl.Parent = row

    local pill = Instance.new("TextButton")
    pill.Size = UDim2.new(0, 38, 0, 20)
    pill.Position = UDim2.new(1, -48, 0.5, -10)
    pill.BackgroundColor3 = Color3.fromRGB(42, 20, 20)
    pill.Text = ""
    pill.BorderSizePixel = 0
    pill.ZIndex = 25
    pill.Parent = row
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local pillStroke = Instance.new("UIStroke", pill)
    pillStroke.Thickness = 1
    pillStroke.Color = Color3.fromRGB(88, 38, 38)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(0, 3, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(155, 100, 100)
    knob.BorderSizePixel = 0
    knob.ZIndex = 30
    knob.Parent = pill
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local active = false
    pill.MouseButton1Click:Connect(function()
        active = not active
        local kPos   = active and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
        local pColor = active and C.accentSoft               or Color3.fromRGB(42, 20, 20)
        local kColor = active and Color3.fromRGB(255, 205, 205) or Color3.fromRGB(155, 100, 100)
        local sColor = active and C.accent                   or Color3.fromRGB(88, 38, 38)
        TweenService:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = kPos, BackgroundColor3 = kColor}):Play()
        TweenService:Create(pill, TweenInfo.new(0.18), {BackgroundColor3 = pColor}):Play()
        TweenService:Create(pillStroke, TweenInfo.new(0.18), {Color = sColor}):Play()
        callback(active)
    end)
end

createToggleRow(toggleDefs[1], function(s) semiTPEnabled = s end)

createToggleRow(toggleDefs[2], function(s)
    speedAfterSteal = s
    if s then
        if speedConnection then speedConnection:Disconnect() end
        speedConnection = RunService.Heartbeat:Connect(function()
            if not speedAfterSteal then return end
            if not player:GetAttribute("Stealing") then return end
            local char = player.Character
            if not char then return end
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            local root = char:FindFirstChild("HumanoidRootPart")
            if not humanoid or not root then return end
            local moveDir = humanoid.MoveDirection
            if moveDir.Magnitude == 0 then return end
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = {char}
            local grounded = workspace:Raycast(root.Position, Vector3.new(0, -4, 0), params) ~= nil
            local cur = root.AssemblyLinearVelocity
            local target = moveDir.Unit * speedAfterStealValue
            local lerp = grounded and 0.35 or 0.25
            local smoothed = Vector3.new(cur.X, 0, cur.Z):Lerp(target, lerp)
            root.AssemblyLinearVelocity = Vector3.new(smoothed.X, cur.Y, smoothed.Z)
        end)
    else
        if speedConnection then speedConnection:Disconnect(); speedConnection = nil end
    end
end)

createToggleRow(toggleDefs[3], function(s)
    autoWalkEnabled = s
    if not s and autoWalkConnection then
        autoWalkConnection:Disconnect()
        autoWalkConnection = nil
    end
end)

local sectionLabel = Instance.new("TextLabel")
sectionLabel.Size = UDim2.new(1, -28, 0, 14)
sectionLabel.Position = UDim2.new(0, 14, 0, 155)
sectionLabel.BackgroundTransparency = 1
sectionLabel.Text = "Semi Instant TP"
sectionLabel.TextColor3 = C.textDim
sectionLabel.TextSize = 9
sectionLabel.Font = Enum.Font.GothamBold
sectionLabel.TextXAlignment = Enum.TextXAlignment.Left
sectionLabel.ZIndex = 10
sectionLabel.Parent = mainFrame

local speedBoxFrame = Instance.new("Frame")
speedBoxFrame.Size = UDim2.new(1, -28, 0, 24)
speedBoxFrame.Position = UDim2.new(0, 14, 0, 172)
speedBoxFrame.BackgroundColor3 = C.card
speedBoxFrame.BackgroundTransparency = 0.2
speedBoxFrame.BorderSizePixel = 0
speedBoxFrame.ZIndex = 15
speedBoxFrame.Parent = mainFrame
Instance.new("UICorner", speedBoxFrame).CornerRadius = UDim.new(0, 7)

local speedBoxStroke = Instance.new("UIStroke", speedBoxFrame)
speedBoxStroke.Thickness = 1
speedBoxStroke.Color = Color3.fromRGB(72, 33, 33)
speedBoxStroke.Transparency = 0.2

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0, 100, 1, 0)
speedLabel.Position = UDim2.new(0, 11, 0, 0)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Speed Value:"
speedLabel.TextColor3 = C.text
speedLabel.TextSize = 11
speedLabel.Font = Enum.Font.GothamSemibold
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.ZIndex = 20
speedLabel.Parent = speedBoxFrame

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(0, 60, 0, 20)
speedBox.Position = UDim2.new(1, -71, 0.5, -10)
speedBox.BackgroundColor3 = Color3.fromRGB(30, 12, 12)
speedBox.Text = "29"
speedBox.TextColor3 = C.text
speedBox.TextSize = 11
speedBox.Font = Enum.Font.GothamMedium
speedBox.PlaceholderText = "29"
speedBox.ZIndex = 20
speedBox.Parent = speedBoxFrame
Ins
