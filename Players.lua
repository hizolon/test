-- players.lua (Вкладка для FCS)
local page = getgenv().FCS.pages["Players"]
if not page then return end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")
local Player = Players.LocalPlayer

local CONFIG = {
    BELOW_STUDS = 6,
    BEHIND_STUDS = 4,
    ABOVE_STUDS = 5,
    PING_COMPENSATE = true,
    PREDICTION_MULT = 1.0,
    PING_SAFETY = 1.15,
    MAX_LEAD_TIME = 0.20,
    PREDICTION_METHOD = "Linear",
    AVERAGE_FRAMES = 5,
    KALMAN_Q = 0.02,
    KALMAN_R = 0.08,
    LSQ_POINTS = 6,
    PID_KP = 1.0, PID_KI = 0.05, PID_KD = 0.1,
    PARALLEL_MODE = "Median",
    PARALLEL_METHODS = {
        "Linear", "Average", "Acceleration", "Parabolic",
        "Kalman", "Hermite", "LeastSquares", "Bezier", "PID"
    },
    HIGHLIGHT_COLOR = Color3.fromRGB(255, 140, 0),
    HIGHLIGHT_COLOR_2 = Color3.fromRGB(255, 0, 0),
    HIGHLIGHT_FILL_TRANSPARENCY = 0.7,
    HIGHLIGHT_PULSE_SPEED = 2.0,
    POSITION_MODE = "Below",
}

local GUI_W, GUI_H = 210, 265

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Position = UDim2.new(0, 0, 0, 4)
StatusLabel.Size = UDim2.new(1, 0, 0, 16)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Выбери цель и нажми START"
StatusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
StatusLabel.Font = Enum.Font.SourceSans
StatusLabel.TextSize = 11
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = page

local SelectionFrame = Instance.new("Frame")
SelectionFrame.Position = UDim2.new(0, 0, 0, 24)
SelectionFrame.Size = UDim2.new(1, 0, 0, 100)
SelectionFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
SelectionFrame.BorderSizePixel = 0
SelectionFrame.Parent = page
local SelectionCorner = Instance.new("UICorner"); SelectionCorner.CornerRadius = UDim.new(0, 4); SelectionCorner.Parent = SelectionFrame

local PlayerScrollFrame = Instance.new("ScrollingFrame")
PlayerScrollFrame.Position = UDim2.new(0, 2, 0, 2)
PlayerScrollFrame.Size = UDim2.new(1, -4, 1, -4)
PlayerScrollFrame.BackgroundTransparency = 1
PlayerScrollFrame.BorderSizePixel = 0
PlayerScrollFrame.ScrollBarThickness = 4
PlayerScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(255, 80, 80)
PlayerScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
PlayerScrollFrame.Parent = SelectionFrame

local ToggleButton = Instance.new("TextButton")
ToggleButton.Position = UDim2.new(0, 0, 0, 132)
ToggleButton.Size = UDim2.new(1, 0, 0, 26)
ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 180, 0)
ToggleButton.BorderSizePixel = 0
ToggleButton.Text = "START"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.TextSize = 12
ToggleButton.Parent = page
local ToggleCorner = Instance.new("UICorner"); ToggleCorner.CornerRadius = UDim.new(0, 4); ToggleCorner.Parent = ToggleButton

local PositionButton = Instance.new("TextButton")
PositionButton.Position = UDim2.new(0, 0, 0, 164)
PositionButton.Size = UDim2.new(0.5, -2, 0, 22)
PositionButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
PositionButton.BorderSizePixel = 0
PositionButton.Text = "ПОЗИЦИЯ: ПОД"
PositionButton.TextColor3 = Color3.fromRGB(255, 200, 80)
PositionButton.Font = Enum.Font.SourceSansBold
PositionButton.TextSize = 10
PositionButton.Parent = page
local PosCorner = Instance.new("UICorner"); PosCorner.CornerRadius = UDim.new(0, 4); PosCorner.Parent = PositionButton

local TeleportToPlayerButton = Instance.new("TextButton")
TeleportToPlayerButton.Position = UDim2.new(0.5, 2, 0, 164)
TeleportToPlayerButton.Size = UDim2.new(0.5, -2, 0, 22)
TeleportToPlayerButton.BackgroundColor3 = Color3.fromRGB(60, 60, 120)
TeleportToPlayerButton.BorderSizePixel = 0
TeleportToPlayerButton.Text = "ТЕЛЕПОРТ"
TeleportToPlayerButton.TextColor3 = Color3.fromRGB(255, 255, 255)
TeleportToPlayerButton.Font = Enum.Font.SourceSansBold
TeleportToPlayerButton.TextSize = 10
TeleportToPlayerButton.Parent = page
local TeleportCorner = Instance.new("UICorner"); TeleportCorner.CornerRadius = UDim.new(0, 4); TeleportCorner.Parent = TeleportToPlayerButton

-- Замена кнопки "Закрыть" на кнопку "Выключить"
local StopButton = Instance.new("TextButton")
StopButton.Position = UDim2.new(0, 0, 0, 194)
StopButton.Size = UDim2.new(1, 0, 0, 22)
StopButton.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
StopButton.BorderSizePixel = 0
StopButton.Text = "ПРИНУДИТЕЛЬНО ВЫКЛЮЧИТЬ"
StopButton.TextColor3 = Color3.fromRGB(255, 255, 255)
StopButton.Font = Enum.Font.SourceSansBold
StopButton.TextSize = 10
StopButton.Parent = page
local StopCorner = Instance.new("UICorner"); StopCorner.CornerRadius = UDim.new(0, 4); StopCorner.Parent = StopButton

local DropdownLabel = Instance.new("TextLabel")
DropdownLabel.Position = UDim2.new(0, 0, 0, 222)
DropdownLabel.Size = UDim2.new(1, 0, 0, 14)
DropdownLabel.BackgroundTransparency = 1
DropdownLabel.Text = "Метод:"
DropdownLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
DropdownLabel.Font = Enum.Font.SourceSans
DropdownLabel.TextSize = 10
DropdownLabel.TextXAlignment = Enum.TextXAlignment.Left
DropdownLabel.Parent = page

local DropdownButton = Instance.new("TextButton")
DropdownButton.Position = UDim2.new(0, 0, 0, 238)
DropdownButton.Size = UDim2.new(1, 0, 0, 22)
DropdownButton.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
DropdownButton.BorderSizePixel = 0
DropdownButton.Text = CONFIG.PREDICTION_METHOD
DropdownButton.TextColor3 = Color3.fromRGB(255, 200, 80)
DropdownButton.Font = Enum.Font.SourceSansBold
DropdownButton.TextSize = 11
DropdownButton.TextXAlignment = Enum.TextXAlignment.Left
DropdownButton.Parent = page
local DropdownCorner = Instance.new("UICorner"); DropdownCorner.CornerRadius = UDim.new(0, 4); DropdownCorner.Parent = DropdownButton

local DROPDOWN_VISIBLE = 4
local ITEM_H = 20
local DropdownFrame = Instance.new("Frame")
DropdownFrame.Position = UDim2.new(0, 0, 0, 238 - (DROPDOWN_VISIBLE * ITEM_H + 4) - 2)
DropdownFrame.Size = UDim2.fromOffset(GUI_W, DROPDOWN_VISIBLE * ITEM_H + 4)
DropdownFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
DropdownFrame.BorderSizePixel = 0
DropdownFrame.Visible = false
DropdownFrame.ZIndex = 10
DropdownFrame.Parent = page
local DropdownFrameCorner = Instance.new("UICorner"); DropdownFrameCorner.CornerRadius = UDim.new(0, 4); DropdownFrameCorner.Parent = DropdownFrame

local DropdownScroll = Instance.new("ScrollingFrame")
DropdownScroll.Position = UDim2.new(0, 2, 0, 2)
DropdownScroll.Size = UDim2.new(1, -4, 1, -4)
DropdownScroll.BackgroundTransparency = 1
DropdownScroll.BorderSizePixel = 0
DropdownScroll.ScrollBarThickness = 3
DropdownScroll.ScrollBarImageColor3 = Color3.fromRGB(255, 200, 80)
DropdownScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
DropdownScroll.ZIndex = 11
DropdownScroll.Parent = DropdownFrame

local PositionFrame = Instance.new("Frame")
PositionFrame.Position = UDim2.new(0, 0, 0, 164 - (3 * 20 + 4) - 2)
PositionFrame.Size = UDim2.fromOffset(GUI_W, 3 * 20 + 4)
PositionFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
PositionFrame.BorderSizePixel = 0
PositionFrame.Visible = false
PositionFrame.ZIndex = 10
PositionFrame.Parent = page
local PositionFrameCorner = Instance.new("UICorner"); PositionFrameCorner.CornerRadius = UDim.new(0, 4); PositionFrameCorner.Parent = PositionFrame

local positionOptions = {
    { key = "Below", label = "Под игроком" },
    { key = "Behind", label = "За игроком" },
    { key = "Above", label = "Над игроком" },
}

local function RefreshPositionList()
    for _, c in ipairs(PositionFrame:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    local y = 2
    for _, opt in ipairs(positionOptions) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -4, 0, 19)
        b.Position = UDim2.fromOffset(2, y)
        b.BackgroundColor3 = (CONFIG.POSITION_MODE == opt.key) and Color3.fromRGB(90, 90, 90) or Color3.fromRGB(55, 55, 55)
        b.BorderSizePixel = 0
        b.Text = opt.label
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.Font = Enum.Font.SourceSans
        b.TextSize = 10
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.ZIndex = 12
        b.Parent = PositionFrame
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 3); bc.Parent = b
        b.MouseButton1Click:Connect(function()
            CONFIG.POSITION_MODE = opt.key
            PositionButton.Text = "ПОЗИЦИЯ: " ..
                (opt.key == "Below" and "ПОД" or opt.key == "Behind" and "ЗА" or "НАД")
            PositionFrame.Visible = false
            RefreshPositionList()
        end)
        y = y + 20
    end
end

local positionOpen = false
PositionButton.MouseButton1Click:Connect(function()
    positionOpen = not positionOpen
    PositionFrame.Visible = positionOpen
    if positionOpen then
        dropdownOpen = false
        DropdownFrame.Visible = false
    end
    RefreshPositionList()
end)

local SelectedTarget, PlayerButtons
local BackstabActive = false
local PositionConnection, CharacterConnection, CameraConnection
local CleanupConnections = {}
local PreviousAutoRotate = nil
local TargetHighlight = nil
PlayerButtons = {}

local function getPing()
    local ok, ping = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    return ok and ping or 50
end

local function isAlive(plr)
    if not plr or not plr.Character then return false end
    local hum = plr.Character:FindFirstChildOfClass("Humanoid")
    return hum and hum.Health > 0
end

local function getHRP(plr)
    if not plr or not plr.Character then return nil end
    return plr.Character:FindFirstChild("HumanoidRootPart")
end

local Positioner = {}
local targetHistory, HISTORY_MAX = {}, 40
local lastHistoryTarget = nil
local kalmanState = { x=0, v=0, px=0, pv=0, init=false }
local pidIntegral, pidPrevErr = Vector3.zero, Vector3.zero

local function resetHistory()
    targetHistory = {}
    lastHistoryTarget = nil
    kalmanState = { x=0, v=0, px=0, pv=0, init=false }
    pidIntegral = Vector3.zero
    pidPrevErr = Vector3.zero
end

local function pushHistory(targetHRP, now)
    if lastHistoryTarget ~= targetHRP then
        resetHistory()
        lastHistoryTarget = targetHRP
    end
    table.insert(targetHistory, { pos=targetHRP.Position, vel=targetHRP.AssemblyLinearVelocity, t=now })
    while #targetHistory > HISTORY_MAX do
        table.remove(targetHistory, 1)
    end
end

local function getSmoothedVel(targetHRP)
    local n = math.min(4, #targetHistory)
    if n < 2 then return targetHRP.AssemblyLinearVelocity end
    local sum = Vector3.zero
    local count = 0
    for i = #targetHistory - n + 1, #targetHistory do
        sum = sum + targetHistory[i].vel
        count = count + 1
    end
    if count == 0 then return targetHRP.AssemblyLinearVelocity end
    return sum / count
end

local function predictLinear(targetHRP, leadTime)
    return targetHRP.Position + getSmoothedVel(targetHRP) * leadTime * CONFIG.PREDICTION_MULT
end

local function predictAverage(targetHRP, leadTime)
    if #targetHistory < 2 then return targetHRP.Position end
    local n = math.min(CONFIG.AVERAGE_FRAMES, #targetHistory)
    local first = targetHistory[#targetHistory-n+1]
    local last = targetHistory[#targetHistory]
    local dt = last.t - first.t
    if dt <= 0 then return last.pos end
    local avgVel = (last.pos - first.pos)/dt
    return last.pos + avgVel * leadTime * CONFIG.PREDICTION_MULT
end

local function predictAcceleration(targetHRP, leadTime)
    local vel = getSmoothedVel(targetHRP)
    local accel = Vector3.zero
    if #targetHistory >= 2 then
        local prev = targetHistory[#targetHistory-1]
        local last = targetHistory[#targetHistory]
        local dt = last.t - prev.t
        if dt > 0 then
            local prevVel = (last.pos - prev.pos)/dt
            accel = (vel - prevVel)/dt
        end
    end
    return targetHRP.Position + vel*leadTime*CONFIG.PREDICTION_MULT + 0.5*accel*(leadTime*leadTime)*CONFIG.PREDICTION_MULT
end

local function predictParabolic(targetHRP, leadTime)
    local pos = targetHRP.Position
    local vel = getSmoothedVel(targetHRP)
    local gravity = workspace.Gravity or 196.2
    return Vector3.new(
        pos.X + vel.X*leadTime*CONFIG.PREDICTION_MULT,
        pos.Y + vel.Y*leadTime*CONFIG.PREDICTION_MULT - 0.5*gravity*(leadTime*leadTime),
        pos.Z + vel.Z*leadTime*CONFIG.PREDICTION_MULT
    )
end

local function predictKalman(targetHRP, leadTime)
    local z = targetHRP.Position
    local dt = 1/60
    if #targetHistory >= 2 then
        dt = math.max(targetHistory[#targetHistory].t - targetHistory[#targetHistory-1].t, 0.001)
    end
    if not kalmanState.init then
        kalmanState.x = z.X; kalmanState.v = 0
        kalmanState.px = 1; kalmanState.pv = 1
        kalmanState.init = true
    end
    local Q, R = CONFIG.KALMAN_Q, CONFIG.KALMAN_R
    local xp = kalmanState.x + kalmanState.v*dt
    local pxp = kalmanState.px + kalmanState.pv*dt*dt + Q
    local K = pxp/(pxp+R)
    kalmanState.x = xp + K*(z.X - xp)
    kalmanState.v = kalmanState.v + (K*(z.X - xp))/math.max(dt,0.001)
    kalmanState.px = (1-K)*pxp
    return Vector3.new(kalmanState.x + kalmanState.v*leadTime*CONFIG.PREDICTION_MULT, z.Y, z.Z)
end

local function predictHermite(targetHRP, leadTime)
    if #targetHistory < 4 then return predictLinear(targetHRP, leadTime) end
    local p0 = targetHistory[#targetHistory-2].pos
    local p1 = targetHistory[#targetHistory-1].pos
    local p2 = targetHistory[#targetHistory].pos
    local p3 = p2 + getSmoothedVel(targetHRP)*0.05
    local t = math.min(leadTime/0.1, 1)
    local t2, t3 = t*t, t*t*t
    local h00 = 2*t3-3*t2+1
    local h10 = t3-2*t2+t
    local h01 = -2*t3+3*t2
    local h11 = t3-t2
    local function h(a,b,c,d) return a*h00+b*h10+c*h01+d*h11 end
    return Vector3.new(h(p0.X,p1.X,p2.X,p3.X), h(p0.Y,p1.Y,p2.Y,p3.Y), h(p0.Z,p1.Z,p2.Z,p3.Z))
end

local function predictLeastSquares(targetHRP, leadTime)
    local n = math.min(CONFIG.LSQ_POINTS, #targetHistory)
    if n < 3 then return predictLinear(targetHRP, leadTime) end
    local t0 = targetHistory[#targetHistory-n+1].t
    local sxx, sx2, sy2, sz2 = 0, 0, 0, 0
    for i = #targetHistory-n+1, #targetHistory do
        local p = targetHistory[i].pos
        local t = targetHistory[i].t - t0
        sxx = sxx+t*t
        sx2 = sx2+p.X*t*t; sy2 = sy2+p.Y*t*t; sz2 = sz2+p.Z*t*t
    end
    local t = math.min(leadTime, 1)
    return Vector3.new(
        targetHRP.Position.X + (sx2/sxx)*t,
        targetHRP.Position.Y + (sy2/sxx)*t,
        targetHRP.Position.Z + (sz2/sxx)*t
    )
end

local function predictBezier(targetHRP, leadTime)
    if #targetHistory < 3 then return predictLinear(targetHRP, leadTime) end
    local p0 = targetHistory[#targetHistory-2].pos
    local p1 = targetHistory[#targetHistory-1].pos
    local p2 = targetHistory[#targetHistory].pos
    local t = math.min(leadTime, 1)
    local u = 1-t
    return p0*(u*u) + p1*(2*u*t) + p2*(t*t)
end

local function predictPID(targetHRP, leadTime)
    local err = getSmoothedVel(targetHRP) * leadTime
    pidIntegral = pidIntegral + err*(1/60)
    local deriv = (err-pidPrevErr)/(1/60)
    pidPrevErr = err
    return targetHRP.Position + err + pidIntegral*CONFIG.PID_KI + deriv*CONFIG.PID_KD + getSmoothedVel(targetHRP)*leadTime*CONFIG.PID_KP
end

local methodMap = {
    Linear = predictLinear,
    Average = predictAverage,
    Acceleration = predictAcceleration,
    Parabolic = predictParabolic,
    Kalman = predictKalman,
    Hermite = predictHermite,
    LeastSquares = predictLeastSquares,
    Bezier = predictBezier,
    PID = predictPID,
}

local function predictParallel(targetHRP, leadTime)
    local results = {}
    local done = 0
    local total = #CONFIG.PARALLEL_METHODS
    for _, name in ipairs(CONFIG.PARALLEL_METHODS) do
        task.spawn(function()
            local fn = methodMap[name]
            if fn then
                results[name] = fn(targetHRP, leadTime)
            end
            done = done + 1
        end)
    end
    local timeout = 0
    while done < total and timeout < 1/60 do
        task.wait()
        timeout = timeout + 1/60
    end
    local xs, ys, zs = {}, {}, {}
    for _, p in pairs(results) do
        if p then
            table.insert(xs, p.X); table.insert(ys, p.Y); table.insert(zs, p.Z)
        end
    end
    if #xs == 0 then return targetHRP.Position end
    local function median(arr)
        if #arr == 0 then return 0 end
        table.sort(arr)
        local n = #arr
        if n % 2 == 1 then return arr[(n+1)//2] end
        return (arr[n//2] + arr[n//2+1]) / 2
    end

    local lin = results["Linear"] or targetHRP.Position
    local med = Vector3.new(median(xs), median(ys), median(zs))
    local ping = getPing()
    local maxAllowed = 2 * (1 + ping/100)
    if (med - lin).Magnitude > maxAllowed then
        med = (med + lin) / 2
    end

    if CONFIG.PARALLEL_MODE == "Average" then
        local sx, sy, sz = 0, 0, 0
        for _, p in pairs(results) do sx=sx+p.X; sy=sy+p.Y; sz=sz+p.Z end
        local n = #xs
        return Vector3.new(sx/n, sy/n, sz/n)
    elseif CONFIG.PARALLEL_MODE == "Median" then
        return med
    else
        return lin
    end
end

local function methodDispatch(targetHRP, leadTime)
    if CONFIG.PREDICTION_METHOD == "Parallel" then
        return predictParallel(targetHRP, leadTime)
    end
    local fn = methodMap[CONFIG.PREDICTION_METHOD]
    if fn then return fn(targetHRP, leadTime) end
    return predictLinear(targetHRP, leadTime)
end

function Positioner.getPositionCFrame(targetHRP)
    if not targetHRP then return nil end
    local pingRaw = getPing()/1000
    local leadTime = math.min(pingRaw*CONFIG.PING_SAFETY, CONFIG.MAX_LEAD_TIME)
    local predictedPos
    if CONFIG.PING_COMPENSATE then
        pushHistory(targetHRP, os.clock())
        predictedPos = methodDispatch(targetHRP, leadTime)
    else
        predictedPos = targetHRP.Position
    end

    if CONFIG.POSITION_MODE == "Below" then
        local belowPos = predictedPos - Vector3.new(0, CONFIG.BELOW_STUDS, 0)
        local lookUp = belowPos + Vector3.new(0, 1, 0)
        return CFrame.lookAt(belowPos, lookUp)
    elseif CONFIG.POSITION_MODE == "Behind" then
        local targetCF = targetHRP.CFrame
        local behindPos = predictedPos - targetCF.LookVector * CONFIG.BEHIND_STUDS + Vector3.new(0, 1, 0)
        return CFrame.lookAt(behindPos, predictedPos)
    else
        local abovePos = predictedPos + Vector3.new(0, CONFIG.ABOVE_STUDS, 0)
        return CFrame.lookAt(abovePos, predictedPos)
    end
end

function Positioner.teleport()
    if not SelectedTarget or not isAlive(SelectedTarget) then return end
    local targetHRP = getHRP(SelectedTarget)
    local myHRP = getHRP(Player)
    if not targetHRP or not myHRP then return end
    local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    if hum.AutoRotate then hum.AutoRotate = false end
    local newCF = Positioner.getPositionCFrame(targetHRP)
    if not newCF then return end
    myHRP.CFrame = newCF
    myHRP.AssemblyLinearVelocity = Vector3.zero
    myHRP.AssemblyAngularVelocity = Vector3.zero
end

local function TeleportToSelectedPlayer()
    if not SelectedTarget then
        StatusLabel.Text = "Сначала выбери цель!"
        task.wait(1); UpdateStatus(); return
    end
    if not isAlive(SelectedTarget) then
        StatusLabel.Text = "Цель мертва или недоступна"
        task.wait(1); UpdateStatus(); return
    end
    local targetHRP = getHRP(SelectedTarget)
    local myHRP = getHRP(Player)
    if not targetHRP or not myHRP then return end
    local myHum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
    if not myHum or myHum.Health <= 0 then return end
    local pos = targetHRP.Position + Vector3.new(0, 3, 0)
    myHRP.CFrame = CFrame.new(pos)
    myHRP.AssemblyLinearVelocity = Vector3.zero
    myHRP.AssemblyAngularVelocity = Vector3.zero
end

local noclipEnabled = false
local NoclipConnection = nil
local floatName = "HumanoidRootPart"

local function setAllCollide(state)
    local char = Player.Character
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then
            v.CanCollide = state; v.CanTouch = state; v.CanQuery = state
        end
    end
end

local function noclipEnable()
    if noclipEnabled then return end
    noclipEnabled = true
    NoclipConnection = RunService.Heartbeat:Connect(function()
        if not noclipEnabled then return end
        local char = Player.Character
        if not char then return end
        for _, v in ipairs(char:GetDescendants()) do
            if v:IsA("BasePart") then
                if v.CanCollide then v.CanCollide = false end
                if v.CanTouch then v.CanTouch = false end
                if v.CanQuery then v.CanQuery = false end
            end
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum:SetStateEnabled(Enum.HumanoidStateType.Landed, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
        end
        local hrp = char:FindFirstChild(floatName)
        if hrp and hrp.Position.Y < -100 then
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = { char }
            local result = Workspace:Raycast(Vector3.new(hrp.Position.X, 500, hrp.Position.Z), Vector3.new(0, -1000, 0), params)
            if result then
                hrp.CFrame = CFrame.new(hrp.Position.X, result.Position.Y + 3, hrp.Position.Z)
                hrp.AssemblyLinearVelocity = Vector3.zero
            end
        end
    end)
end

local function noclipDisable()
    noclipEnabled = false
    if NoclipConnection then NoclipConnection:Disconnect(); NoclipConnection = nil end
    setAllCollide(true)
    local char = Player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum:SetStateEnabled(Enum.HumanoidStateType.Landed, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, true)
    end
end

local function ClearTargetHighlight()
    if TargetHighlight then
        pcall(function() TargetHighlight:Destroy() end)
        TargetHighlight = nil
    end
end

local function ApplyTargetHighlight(plr)
    ClearTargetHighlight()
    if not plr or not plr.Character then return end
    local hl = Instance.new("Highlight")
    hl.Name = "TargetHighlight"
    hl.FillColor = CONFIG.HIGHLIGHT_COLOR
    hl.OutlineColor = CONFIG.HIGHLIGHT_COLOR
    hl.FillTransparency = CONFIG.HIGHLIGHT_FILL_TRANSPARENCY
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = plr.Character
    hl.Parent = plr.Character
    TargetHighlight = hl
end

task.spawn(function()
    local t = 0
    while page.Parent do
        local dt = RunService.Heartbeat:Wait()
        if TargetHighlight and TargetHighlight.Parent then
            t = t + dt * CONFIG.HIGHLIGHT_PULSE_SPEED
            local k = (math.sin(t * math.pi * 2) + 1) / 2
            local c = CONFIG.HIGHLIGHT_COLOR:Lerp(CONFIG.HIGHLIGHT_COLOR_2, k)
            TargetHighlight.FillColor = c
            TargetHighlight.OutlineColor = c
            TargetHighlight.FillTransparency = CONFIG.HIGHLIGHT_FILL_TRANSPARENCY
            TargetHighlight.OutlineTransparency = 0
        else
            t = 0
        end
    end
end)

local function UpdateStatus()
    local modeNames = { Below = "ПОД", Behind = "ЗА", Above = "НАД" }
    if BackstabActive then
        if SelectedTarget then
            StatusLabel.Text = modeNames[CONFIG.POSITION_MODE] .. ": " .. SelectedTarget.Name .. " [" .. CONFIG.PREDICTION_METHOD .. "]"
            StatusLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
        else
            StatusLabel.Text = "Нет цели"
        end
    else
        if SelectedTarget then
            StatusLabel.Text = "Цель: " .. SelectedTarget.Name
        else
            StatusLabel.Text = "Выбери цель и нажми START"
        end
    end
end

local function RefreshPlayerList()
    for _, child in pairs(PlayerScrollFrame:GetChildren()) do child:Destroy() end
    PlayerButtons = {}
    local list = Players:GetPlayers()
    table.sort(list, function(a,b) return a.Name:lower()<b.Name:lower() end)
    local y = 4
    for _, player in ipairs(list) do
        if player ~= Player then
            local isSelected = (SelectedTarget == player)
            local E = Instance.new("Frame")
            E.Size = UDim2.new(1, -6, 0, 21)
            E.Position = UDim2.new(0, 3, 0, y)
            E.BackgroundColor3 = isSelected and Color3.fromRGB(90, 60, 20) or Color3.fromRGB(50,50,50)
            E.BorderSizePixel = 0
            E.Parent = PlayerScrollFrame
            local ec = Instance.new("UICorner"); ec.CornerRadius = UDim.new(0,4); ec.Parent = E

            if isSelected then
                local selStroke = Instance.new("UIStroke")
                selStroke.Color = CONFIG.HIGHLIGHT_COLOR
                selStroke.Thickness = 1.5
                selStroke.Parent = E
            end

            local cb = Instance.new("TextButton")
            cb.Size = UDim2.new(0,17,0,17)
            cb.Position = UDim2.new(0,2,0.5,-8)
            cb.BackgroundColor3 = Color3.fromRGB(70,70,70)
            cb.BorderSizePixel = 0
            cb.Text = ""
            cb.Parent = E
            local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0,3); cc.Parent = cb
            local cm = Instance.new("TextLabel")
            cm.Size = UDim2.new(1,0,1,0); cm.BackgroundTransparency = 1
            cm.Text = "✓"; cm.TextColor3 = Color3.fromRGB(0,255,0)
            cm.TextSize = 12; cm.Font = Enum.Font.SourceSansBold
            cm.Visible = isSelected
            cm.Parent = cb

            local nl = Instance.new("TextLabel")
            nl.Size = UDim2.new(1,-25,1,0); nl.Position = UDim2.new(0,21,0,0)
            nl.BackgroundTransparency = 1
            nl.Text = player.DisplayName .. " (@" .. player.Name .. ")"
            nl.TextColor3 = Color3.new(1,1,1)
            nl.TextSize = 10; nl.Font = Enum.Font.SourceSans
            nl.TextXAlignment = Enum.TextXAlignment.Left
            nl.TextTruncate = Enum.TextTruncate.AtEnd
            nl.Parent = E

            local ca = Instance.new("TextButton")
            ca.Size = UDim2.new(1,0,1,0); ca.BackgroundTransparency = 1
            ca.Text = ""; ca.ZIndex = 2
            ca.Parent = E
            ca.MouseButton1Click:Connect(function()
                if SelectedTarget == player then
                    SelectedTarget = nil
                    ClearTargetHighlight()
                else
                    SelectedTarget = player
                    ApplyTargetHighlight(player)
                    resetHistory()
                end
                RefreshPlayerList()
                UpdateStatus()
            end)
            PlayerButtons[player.Name] = { Entry=E, Checkmark=cm }
            y = y + 25
        end
    end
    PlayerScrollFrame.CanvasSize = UDim2.new(0,0,0,y+4)
end

local function notify(t, x, d)
    pcall(function()
        StarterGui:SetCore("SendNotification", {Title=t, Text=x, Duration=d or 4})
    end)
end

local CameraOffset = Vector3.new(0, 12, 30)

local function bindCameraToTarget()
    if not SelectedTarget then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local targetHRP = SelectedTarget.Character and SelectedTarget.Character:FindFirstChild("HumanoidRootPart")
    if not targetHRP then return end
    cam.CameraType = Enum.CameraType.Scriptable
    local look = targetHRP.Position + Vector3.new(0, 1.5, 0)
    local pos = targetHRP.Position + CameraOffset
    cam.CFrame = CFrame.lookAt(pos, look)
end

local function unbindCamera()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    cam.CameraType = Enum.CameraType.Custom
    local selfHum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
    if selfHum then
        cam.CameraSubject = selfHum
    end
end

local function StartBackstab()
    if BackstabActive then return end
    if not SelectedTarget then
        StatusLabel.Text = "Сначала выбери цель!"
        task.wait(1); UpdateStatus(); return
    end
    BackstabActive = true
    resetHistory()
    local myHum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
    if myHum then
        PreviousAutoRotate = myHum.AutoRotate
        myHum.AutoRotate = false
    end
    bindCameraToTarget()
    if CameraConnection then CameraConnection:Disconnect() end
    CameraConnection = RunService.RenderStepped:Connect(function()
        if not BackstabActive then return end
        bindCameraToTarget()
    end)
    noclipEnable()
    ToggleButton.Text = "STOP"
    ToggleButton.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
    UpdateStatus()
    Positioner.teleport()
    PositionConnection = RunService.PreSimulation:Connect(function()
        pcall(Positioner.teleport)
    end)
end

local function StopBackstab()
    if not BackstabActive then return end
    BackstabActive = false
    if PositionConnection then PositionConnection:Disconnect(); PositionConnection = nil end
    if CameraConnection then CameraConnection:Disconnect(); CameraConnection = nil end
    local myHum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
    if myHum and PreviousAutoRotate ~= nil then myHum.AutoRotate = PreviousAutoRotate end
    PreviousAutoRotate = nil
    unbindCamera()
    noclipDisable()
    ToggleButton.Text = "START"
    ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 180, 0)
    resetHistory(); UpdateStatus()
end

ToggleButton.MouseButton1Click:Connect(function()
    if BackstabActive then StopBackstab() else StartBackstab() end
end)

TeleportToPlayerButton.MouseButton1Click:Connect(TeleportToSelectedPlayer)

StopButton.MouseButton1Click:Connect(function()
    StopBackstab()
    ClearTargetHighlight()
    if CharacterConnection then CharacterConnection:Disconnect() end
    if CameraConnection then CameraConnection:Disconnect() end
    for _, c in ipairs(CleanupConnections) do c:Disconnect() end
    notify("Скрипт", "Функции вкладки Players отключены", 3)
end)

local dropdownOpen = false
local methodButtons = {}
local predictMethods = {
    "Linear", "Average", "Acceleration", "Parabolic",
    "Kalman", "Hermite", "LeastSquares", "Bezier", "PID", "Parallel"
}

local function RefreshDropdown()
    for _, c in ipairs(DropdownScroll:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    methodButtons = {}
    local y = 2
    for _, name in ipairs(predictMethods) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -4, 0, ITEM_H)
        b.Position = UDim2.fromOffset(2, y)
        b.BackgroundColor3 = (name == CONFIG.PREDICTION_METHOD) and Color3.fromRGB(90, 90, 90) or Color3.fromRGB(55, 55, 55)
        b.BorderSizePixel = 0
        b.Text = name
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.Font = Enum.Font.SourceSans
        b.TextSize = 11
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.ZIndex = 12
        b.Parent = DropdownScroll
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 3); bc.Parent = b
        b.MouseButton1Click:Connect(function()
            CONFIG.PREDICTION_METHOD = name
            DropdownButton.Text = name
            resetHistory()
            UpdateStatus()
            dropdownOpen = false
            DropdownFrame.Visible = false
            RefreshDropdown()
        end)
        table.insert(methodButtons, b)
        y = y + ITEM_H + 1
    end
    DropdownScroll.CanvasSize = UDim2.new(0, 0, 0, y + 2)
end

DropdownButton.MouseButton1Click:Connect(function()
    dropdownOpen = not dropdownOpen
    DropdownFrame.Visible = dropdownOpen
    if dropdownOpen then
        positionOpen = false
        PositionFrame.Visible = false
    end
    RefreshDropdown()
end)

table.insert(CleanupConnections, Players.PlayerAdded:Connect(function() task.wait(0.5); RefreshPlayerList() end))

table.insert(CleanupConnections, Players.PlayerRemoving:Connect(function(p)
    if SelectedTarget == p then
        local name = SelectedTarget.Name
        local wasActive = BackstabActive
        if wasActive then
            StopBackstab()
        end
        ClearTargetHighlight()
        SelectedTarget = nil
        task.wait(0.1)
        RefreshPlayerList()
        UpdateStatus()
        notify("Цель вышла", (wasActive and "Скрипт остановлен. " or "") .. "Игрок " .. name .. " покинул сервер", 5)
    else
        task.wait(0.1)
        RefreshPlayerList()
    end
end))

CharacterConnection = Player.CharacterAdded:Connect(function(char)
    PreviousAutoRotate = nil
    resetHistory()
    if BackstabActive then
        local hum = char:WaitForChild("Humanoid", 10)
        if hum then PreviousAutoRotate = hum.AutoRotate; hum.AutoRotate = false end
    end
end)

task.spawn(function()
    while page.Parent do
        task.wait(1)
        if SelectedTarget and SelectedTarget.Character then
            if not TargetHighlight or TargetHighlight.Adornee ~= SelectedTarget.Character then
                ApplyTargetHighlight(SelectedTarget)
            end
            if BackstabActive then bindCameraToTarget() end
        elseif not SelectedTarget then
            ClearTargetHighlight()
        end
    end
end)

RefreshPlayerList()
RefreshDropdown()
RefreshPositionList()
UpdateStatus()
