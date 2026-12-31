-- ============================================================
-- Blox Fruits 简易自动刷怪脚本 (Arceus X)
-- 功能：屏幕按钮开关 → 寻找最近敌人 → 靠近攻击 → 循环
-- ============================================================

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local VirtualUser = game:GetService("VirtualUser")

-- 自动刷怪开关状态
local autoFarmEnabled = false

-- ============================================================
-- 1. 创建屏幕开关按钮
-- ============================================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoFarmGui"
screenGui.Parent = game.CoreGui

local toggleButton = Instance.new("TextButton")
toggleButton.Name = "ToggleButton"
toggleButton.Size = UDim2.new(0, 120, 0, 50)
toggleButton.Position = UDim2.new(0, 20, 0.5, -25)
toggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.Text = "自动刷怪: 关"
toggleButton.TextSize = 16
toggleButton.Font = Enum.Font.SourceSansBold
toggleButton.Parent = screenGui

-- ============================================================
-- 2. 工具函数
-- ============================================================

-- 检查 NPC 是否有效（存活且存在）
local function isTargetValid(npc)
    local humanoid = npc:FindFirstChild("Humanoid")
    local rootPart = npc:FindFirstChild("HumanoidRootPart")
    return humanoid and humanoid.Health > 0 and rootPart ~= nil
end

-- 模拟点击攻击（同时防止挂机踢出）
local function autoClick()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton1(Vector2.new(9e9, 9e9))
end

-- 获取本地玩家的角色和根部件
local function getLocalCharacter()
    local char = LocalPlayer.Character
    if not char then return nil, nil end
    return char, char:FindFirstChild("HumanoidRootPart")
end

-- 装备背包中的第一件工具（武器）
local function equipAnyTool()
    local char = LocalPlayer.Character
    if not char then return end
    if char:FindFirstChildOfClass("Tool") then return end -- 已手持工具

    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        local tool = backpack:FindFirstChildOfClass("Tool")
        if tool then
            char.Humanoid:EquipTool(tool)
        end
    end
end

-- ============================================================
-- 3. 核心循环：寻找最近敌人并攻击
-- ============================================================
local function autoFarmLoop()
    while autoFarmEnabled do
        task.wait(0.15) -- 循环间隔，避免过度占用

        local char, myRoot = getLocalCharacter()
        if not char or not myRoot then
            task.wait(0.5)
            continue
        end

        -- 在 Workspace.Enemies 中寻找最近的有效敌人
        local enemiesFolder = workspace:FindFirstChild("Enemies")
        if not enemiesFolder then
            task.wait(0.5)
            continue
        end

        local closestEnemy = nil
        local shortestDistance = math.huge

        for _, npc in pairs(enemiesFolder:GetChildren()) do
            if isTargetValid(npc) then
                local npcRoot = npc:FindFirstChild("HumanoidRootPart")
                local distance = (npcRoot.Position - myRoot.Position).Magnitude
                if distance < shortestDistance then
                    shortestDistance = distance
                    closestEnemy = npc
                end
            end
        end

        -- 找到敌人后执行靠近 + 攻击
        if closestEnemy then
            -- 确保手中持有武器
            equipAnyTool()

            local enemyRoot = closestEnemy:FindFirstChild("HumanoidRootPart")
            if enemyRoot then
                -- 瞬移到敌人上方（偏移 5 格，避免卡模型）
                myRoot.CFrame = enemyRoot.CFrame * CFrame.new(0, 5, 0)

                -- 模拟点击攻击
                autoClick()
            end
        end
    end
end

-- ============================================================
-- 4. 按钮点击事件：切换开关
-- ============================================================
toggleButton.MouseButton1Click:Connect(function()
    autoFarmEnabled = not autoFarmEnabled

    if autoFarmEnabled then
        toggleButton.Text = "自动刷怪: 开"
        toggleButton.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
        -- 启动循环（协程方式，不阻塞 UI）
        task.spawn(autoFarmLoop)
    else
        toggleButton.Text = "自动刷怪: 关"
        toggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    end
end)

print("自动刷怪脚本已加载。点击屏幕按钮开启/关闭。")
