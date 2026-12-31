-- ============================================================
-- Script Simples de Auto Farm para Blox Fruits (Arceus X Mobile)
-- ============================================================

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local VirtualUser = game:GetService("VirtualUser")

local autoFarmAtivo = false

-- ============================================================
-- 1. Botão na tela
-- ============================================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoFarmGui"
screenGui.Parent = game.CoreGui

local botao = Instance.new("TextButton")
botao.Size = UDim2.new(0, 150, 0, 50)
botao.Position = UDim2.new(0, 20, 0.5, -25)
botao.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
botao.TextColor3 = Color3.fromRGB(255, 255, 255)
botao.Text = "Auto Farm: Desligado"
botao.TextSize = 14
botao.Font = Enum.Font.SourceSansBold
botao.Parent = screenGui

-- ============================================================
-- 2. Funções
-- ============================================================

local function alvoValido(npc)
    local humanoid = npc:FindFirstChild("Humanoid")
    local rootPart = npc:FindFirstChild("HumanoidRootPart")
    return humanoid and humanoid.Health > 0 and rootPart ~= nil
end

local function obterPersonagem()
    local char = LocalPlayer.Character
    if not char then return nil, nil end
    return char, char:FindFirstChild("HumanoidRootPart")
end

local function equiparArma()
    local char = LocalPlayer.Character
    if not char then return end
    if char:FindFirstChildOfClass("Tool") then return end
    local mochila = LocalPlayer:FindFirstChild("Backpack")
    if mochila then
        local ferramenta = mochila:FindFirstChildOfClass("Tool")
        if ferramenta then
            char.Humanoid:EquipTool(ferramenta)
        end
    end
end

-- Ataque para celular: simula toque na tela + ativa arma
local function atacar()
    local char = LocalPlayer.Character
    if not char then return end

    -- 1) Se tiver arma na mão, ativa ela
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function() tool:Activate() end)
    end

    -- 2) Simula toque no centro da tela (é o que funciona no seu celular)
    local camera = workspace.CurrentCamera
    local centro = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)

    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(centro)
    end)

    -- 3) Alternativa: dispara toque direto via UserInputService
    pcall(function()
        local UIS = game:GetService("UserInputService")
        local input = Instance.new("InputObject")
        -- alguns executores aceitam simular via VirtualUser; o clique acima já cobre
    end)
end

-- ============================================================
-- 3. Loop principal
-- ============================================================
local function loopAutoFarm()
    while autoFarmAtivo do
        task.wait(0.25)

        local char, meuRoot = obterPersonagem()
        if not char or not meuRoot then
            task.wait(0.5)
            continue
        end

        local pastaInimigos = workspace:FindFirstChild("Enemies")
        if not pastaInimigos then
            task.wait(0.5)
            continue
        end

        local inimigoMaisProximo = nil
        local menorDistancia = math.huge

        for _, npc in pairs(pastaInimigos:GetChildren()) do
            if alvoValido(npc) then
                local npcRoot = npc:FindFirstChild("HumanoidRootPart")
                local distancia = (npcRoot.Position - meuRoot.Position).Magnitude
                if distancia < menorDistancia then
                    menorDistancia = distancia
                    inimigoMaisProximo = npc
                end
            end
        end

        if inimigoMaisProximo then
            equiparArma()

            local inimigoRoot = inimigoMaisProximo:FindFirstChild("HumanoidRootPart")
            if inimigoRoot then
                -- Fica colado no NPC (offset pequeno)
                meuRoot.CFrame = inimigoRoot.CFrame * CFrame.new(0, 1, 0)

                -- Ataca 3 vezes por ciclo
                atacar()
                task.wait(0.1)
                atacar()
                task.wait(0.1)
                atacar()
            end
        end
    end
end

-- ============================================================
-- 4. Botão
-- ============================================================
botao.MouseButton1Click:Connect(function()
    autoFarmAtivo = not autoFarmAtivo

    if autoFarmAtivo then
        botao.Text = "Auto Farm: Ligado"
        botao.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
        task.spawn(loopAutoFarm)
    else
        botao.Text = "Auto Farm: Desligado"
        botao.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    end
end)

print("Auto Farm (Mobile) carregado. Clique no botão para ligar/desligar.")
