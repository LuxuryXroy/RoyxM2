--// ================================
--// AUTO M1 - BLOX FRUITS CHÍNH THỨC
--// Mobile Executor (Delta, etc.)
--// ================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer

-- REMOTE BLOX FRUITS THẬT
local Remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
local CommF_  = Remotes and Remotes:WaitForChild("CommF_", 10)

-- CONFIG
local RANGE    = 15   -- M1 range thực tế BF (~15 studs)
local COOLDOWN = 0.35 -- delay giữa M1 (giống animation thật ~0.3-0.4s)
local ENABLED  = true
local LastHit  = 0

-- Kiểm tra còn sống
local function IsAlive(model)
    local h = model:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

-- Lấy target gần nhất
local function GetTarget()
    local char = Player.Character
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end

    local best, bestDist = nil, RANGE

    for _, model in pairs(workspace:GetDescendants()) do
        if  model:IsA("Model")
        and model ~= char
        and model:FindFirstChild("HumanoidRootPart")
        and IsAlive(model) then
            local dist = (hrp.Position - model.HumanoidRootPart.Position).Magnitude
            if dist < bestDist then
                bestDist = dist
                best = model
            end
        end
    end

    return best
end

-- Teleport sát target để M1 chạm
local function TeleportClose(target)
    local char = Player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local thrp = target:FindFirstChild("HumanoidRootPart")
    if not hrp or not thrp then return end

    local dir = (hrp.Position - thrp.Position).Unit
    hrp.CFrame = CFrame.new(thrp.Position + dir * 5)
end

-- M1 Attack - Blox Fruits dùng CommF_ InvokeServer
local function DoM1(target)
    if not CommF_ then
        warn("[M1] Không tìm thấy CommF_!")
        return
    end

    local char = Player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local thrp = target:FindFirstChild("HumanoidRootPart")
    if not hrp or not thrp then return end

    -- Teleport sát để hit
    TeleportClose(target)

    local dir = (thrp.Position - hrp.Position).Unit

    -- Thử các action name phổ biến BF
    local actions = {
        "UserAttack",
        "Attack",  
        "M1",
        "Punch",
        "SwordAttack",
        "FruitAttack",
    }

    for _, action in ipairs(actions) do
        pcall(function()
            CommF_:InvokeServer(action, {
                Target    = target,
                TargetHRP = thrp,
                Direction = dir,
                Position  = thrp.Position,
            })
        end)
    end

    -- Backup: FireServer thẳng
    local CommE = Remotes:FindFirstChild("CommE")
    if CommE then
        pcall(CommE.FireServer, CommE, "Attack", target, thrp)
    end
end

-- Toggle bằng cách chạy lại script
ENABLED = true
print("✅ Auto M1 BF bật! Đang tìm target...")

-- Main loop
RunService.Heartbeat:Connect(function()
    if not ENABLED then return end

    local now = tick()
    if now - LastHit < COOLDOWN then return end

    local target = GetTarget()
    if not target then return end

    LastHit = now
    DoM1(target)
end)
