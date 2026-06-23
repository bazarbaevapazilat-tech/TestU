-- ==========================================================
-- 💎 NAGI-HUB SUPREME V14: STEALTH REMOTE BYPASS 💎
-- ==========================================================
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")

if getgenv().NagiHubExecuted then return end
getgenv().NagiHubExecuted = true

getgenv().Nagi = {
    Recording = false,
    Playing = false,
    SavedRemotes = {},
    LoopSpeed = 0.5
}

-- ==========================================================
-- 🛡️ НЕВИДИМЫЙ ПЕРЕХВАТЧИК (STEALTH BYPASS)
-- ==========================================================
local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
setreadonly(mt, false)

-- Оборачиваем нашу функцию в newcclosure, чтобы античит видел ее как код движка (C-Closure), а не чит (L-Closure)
mt.__namecall = newcclosure(function(self, ...)
    local method = getnamecallmethod()
    
    if getgenv().Nagi.Recording and not checkcaller() then
        if method == "FireServer" or method == "InvokeServer" then
            local remoteName = tostring(self)
            -- Фильтруем мусорные пакеты, чтобы не записать лишнего
            if not string.find(remoteName:lower(), "mouse") and not string.find(remoteName:lower(), "move") then
                table.insert(getgenv().Nagi.SavedRemotes, {
                    Remote = self,
                    Method = method,
                    Args = {...}
                })
                -- Оповещаем в консоль F9 для надежности
                print("[NAGI-HUB] Пойман пакет от: " .. remoteName)
            end
        end
    end
    
    return oldNamecall(self, ...)
end)
setreadonly(mt, true)

-- ==========================================================
-- 🎨 МИНИ-ИНТЕРФЕЙС
-- ==========================================================
local UI = Instance.new("ScreenGui", CoreGui)
UI.Name = "NagiStealthHub"

local function ShowToast(text)
    local toast = Instance.new("TextLabel", UI)
    toast.Size = UDim2.new(0, 250, 0, 40)
    toast.Position = UDim2.new(0.5, -125, 0.1, 0)
    toast.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    toast.TextColor3 = Color3.new(1, 1, 1)
    toast.Text = text
    toast.Font = Enum.Font.GothamBold
    toast.TextSize = 14
    Instance.new("UICorner", toast).CornerRadius = UDim.new(0, 8)
    task.spawn(function() task.wait(2.5); toast:Destroy() end)
end

local MainFrame = Instance.new("Frame", UI)
MainFrame.Size = UDim2.new(0, 260, 0, 260)
MainFrame.Position = UDim2.new(0.6, 0, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
MainFrame.Active = true
MainFrame.Draggable = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", MainFrame).Color = Color3.fromRGB(255, 50, 50)

local Layout = Instance.new("UIListLayout", MainFrame)
Layout.Padding = UDim.new(0, 10)
Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundTransparency = 1
Title.Text = "STEALTH MACRO v14"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 16

local function CreateButton(name, color, callback)
    local Btn = Instance.new("TextButton", MainFrame)
    Btn.Size = UDim2.new(0.9, 0, 0, 45)
    Btn.BackgroundColor3 = color
    Btn.Text = name
    Btn.TextColor3 = Color3.new(1, 1, 1)
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 14
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)
    Btn.MouseButton1Click:Connect(callback)
    return Btn
end

CreateButton("🔴 1. ЗАПИСЬ ПАКЕТА", Color3.fromRGB(180, 40, 40), function()
    getgenv().Nagi.Recording = not getgenv().Nagi.Recording
    if getgenv().Nagi.Recording then
        getgenv().Nagi.SavedRemotes = {}
        ShowToast("⏺ СТАВЬ ЮНИТА ПРЯМО СЕЙЧАС")
    else
        ShowToast("✅ ЗАПИСАНО: " .. #getgenv().Nagi.SavedRemotes .. " ПАКЕТОВ")
    end
end)

CreateButton("▶ 2. ВОСПРОИЗВЕСТИ", Color3.fromRGB(40, 180, 40), function()
    getgenv().Nagi.Playing = not getgenv().Nagi.Playing
    if getgenv().Nagi.Playing then ShowToast("🚀 АВТО-УСТАНОВКА АКТИВНА") else ShowToast("⏸ ОСТАНОВЛЕНО") end
end)

CreateButton("🗑 ОЧИСТИТЬ", Color3.fromRGB(80, 80, 90), function()
    getgenv().Nagi.SavedRemotes = {}
    ShowToast("🧹 ПАМЯТЬ ПУСТА")
end)

-- ==========================================================
-- ⚙️ СПАВНЕР (ОБХОД МЫШИ)
-- ==========================================================
task.spawn(function()
    while true do
        task.wait(getgenv().Nagi.LoopSpeed)
        if getgenv().Nagi.Playing and #getgenv().Nagi.SavedRemotes > 0 then
            for _, data in ipairs(getgenv().Nagi.SavedRemotes) do
                if not getgenv().Nagi.Playing then break end
                pcall(function()
                    if data.Method == "FireServer" then
                        data.Remote:FireServer(unpack(data.Args))
                    elseif data.Method == "InvokeServer" then
                        task.spawn(function() data.Remote:InvokeServer(unpack(data.Args)) end)
                    end
                end)
            end
        end
    end
end)
