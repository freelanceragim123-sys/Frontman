--[[
    Negoro Hard  |  Steal An Egg
    Anti-Ragdoll + Anti-AFK + Instant Prompt
    Hard resistance surface · circular floating X · all start OFF
    Ready for Delta Android / any executor with fireproximityprompt
]]

local Players                = game:GetService("Players")
local RunService             = game:GetService("RunService")
local VirtualUser            = game:GetService("VirtualUser")
local ProximityPromptService = game:GetService("ProximityPromptService")
local UserInputService       = game:GetService("UserInputService")
local CoreGui                = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local State = {
    AntiRagdoll   = false,
    AntiAFK       = false,
    InstantPrompt = false,
}

local Conn = {}
local rng = Random.new()

local function jitter(min, max)
    return rng:NextNumber(min, max)
end

-- ─────────────────────────────────────────────
-- 1. ANTI-RAGDOLL (soft only, throttled, no CFrame)
-- ─────────────────────────────────────────────
local function setAntiRagdoll(on)
    if Conn.ragdoll then
        Conn.ragdoll:Disconnect()
        Conn.ragdoll = nil
    end
    if Conn.ragChar then
        Conn.ragChar:Disconnect()
        Conn.ragChar = nil
    end
    if not on then return end

    local function apply(char)
        local hum = char:WaitForChild("Humanoid", 8)
        local hrp = char:WaitForChild("HumanoidRootPart", 8)
        if not hum or not hrp then return end

        pcall(function()
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        end)

        local lastVel = Vector3.zero
        local lastCheck = 0

        Conn.ragdoll = RunService.Heartbeat:Connect(function()
            if not hrp.Parent then return end
            local now = tick()
            if now - lastCheck < jitter(0.08, 0.22) then return end
            lastCheck = now

            for _, v in ipairs(hrp:GetChildren()) do
                if v:IsA("BodyVelocity") or v:IsA("BodyForce")
                or v:IsA("LinearVelocity") or v:IsA("VectorForce") then
                    v:Destroy()
                end
            end

            local ok, vel = pcall(function()
                return hrp.AssemblyLinearVelocity
            end)
            if ok and vel.Magnitude > 72 then
                hrp.AssemblyLinearVelocity = lastVel * jitter(0.25, 0.45)
            else
                lastVel = vel or lastVel
            end
        end)
    end

    if LocalPlayer.Character then
        apply(LocalPlayer.Character)
    end
    Conn.ragChar = LocalPlayer.CharacterAdded:Connect(function(char)
        task.wait(jitter(0.3, 0.8))
        apply(char)
    end)
end

-- ─────────────────────────────────────────────
-- 2. ANTI-AFK (rare, wide random window)
-- ─────────────────────────────────────────────
local function setAntiAFK(on)
    if Conn.afk then
        Conn.afk:Disconnect()
        Conn.afk = nil
    end
    if not on then return end

    Conn.afk = LocalPlayer.Idled:Connect(function()
        task.wait(jitter(2.4, 5.8))
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(rng:NextInteger(0, 8), rng:NextInteger(0, 8)))
        end)
    end)
end

-- ─────────────────────────────────────────────
-- 3. INSTANT PROMPT (HoldDuration only, heavy random delay)
-- ─────────────────────────────────────────────
local function setInstantPrompt(on)
    if Conn.prompt then
        Conn.prompt:Disconnect()
        Conn.prompt = nil
    end
    if Conn.promptAdd then
        Conn.promptAdd:Disconnect()
        Conn.promptAdd = nil
    end
    if not on then return end

    local function harden(p)
        if p:IsA("ProximityPrompt") then
            pcall(function()
                if p.HoldDuration > 0 then
                    p.HoldDuration = 0
                end
            end)
        end
    end

    for _, v in ipairs(workspace:GetDescendants()) do
        harden(v)
    end
    Conn.promptAdd = workspace.DescendantAdded:Connect(harden)

    Conn.prompt = ProximityPromptService.PromptShown:Connect(function(prompt)
        if not prompt or not prompt.Enabled then return end
        task.delay(jitter(0.12, 0.38), function()
            if prompt and prompt.Parent and prompt.Enabled then
                pcall(fireproximityprompt, prompt)
            end
        end)
    end)
end

-- ─────────────────────────────────────────────
-- FLOATING CIRCULAR X GUI
-- ─────────────────────────────────────────────
local function createGUI()
    pcall(function()
        local old = CoreGui:FindFirstChild("NegoroHardX")
        if old then old:Destroy() end
    end)

    local gui = Instance.new("ScreenGui")
    gui.Name = "NegoroHardX"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = CoreGui

    local bubble = Instance.new("Frame")
    bubble.Name = "Bubble"
    bubble.Size = UDim2.fromOffset(52, 52)
    bubble.Position = UDim2.new(0.88, 0, 0.32, 0)
    bubble.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
    bubble.BorderSizePixel = 0
    bubble.Parent = gui

    Instance.new("UICorner", bubble).CornerRadius = UDim.new(1, 0)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 50, 50)
    stroke.Thickness = 2
    stroke.Parent = bubble

    local logo = Instance.new("TextLabel")
    logo.Size = UDim2.fromScale(1, 1)
    logo.BackgroundTransparency = 1
    logo.Text = "X"
    logo.TextColor3 = Color3.fromRGB(255, 60, 60)
    logo.TextScaled = true
    logo.Font = Enum.Font.GothamBlack
    logo.Parent = bubble

    local panel = Instance.new("Frame")
    panel.Name = "Panel"
    panel.Size = UDim2.fromOffset(172, 132)
    panel.Position = UDim2.fromOffset(-182, 0)
    panel.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    panel.Visible = false
    panel.Parent = bubble

    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)

    local pStroke = Instance.new("UIStroke")
    pStroke.Color = Color3.fromRGB(50, 50, 60)
    pStroke.Thickness = 1
    pStroke.Parent = panel

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 26)
    title.BackgroundTransparency = 1
    title.Text = "Negoro Hard"
    title.TextColor3 = Color3.fromRGB(200, 200, 210)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.Parent = panel

    local function makeToggle(label, y, key, setter)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -14, 0, 26)
        btn.Position = UDim2.fromOffset(7, y)
        btn.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
        btn.Text = label .. "  OFF"
        btn.TextColor3 = Color3.fromRGB(160, 160, 170)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 12
        btn.AutoButtonColor = false
        btn.Parent = panel

        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

        btn.MouseButton1Click:Connect(function()
            State[key] = not State[key]
            if State[key] then
                btn.Text = label .. "  ON"
                btn.BackgroundColor3 = Color3.fromRGB(30, 75, 40)
                btn.TextColor3 = Color3.fromRGB(160, 255, 160)
            else
                btn.Text = label .. "  OFF"
                btn.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
                btn.TextColor3 = Color3.fromRGB(160, 160, 170)
            end
            setter(State[key])
        end)
    end

    makeToggle("Anti-Ragdoll", 30, "AntiRagdoll", setAntiRagdoll)
    makeToggle("Anti-AFK", 58, "AntiAFK", setAntiAFK)
    makeToggle("Instant Prompt", 86, "InstantPrompt", setInstantPrompt)

    local open = false
    bubble.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            open = not open
            panel.Visible = open
        end
    end)

    local dragging, dragStart, startPos
    bubble.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = bubble.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                      or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            bubble.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

createGUI()
print("[Negoro Hard] loaded · all features OFF · open the X")
