local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera

local player = Players.LocalPlayer
local character = player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- 设置变量
local lockEnabled = false
local lockKey = Enum.KeyCode.L  -- 按L键锁定/解锁
local targetPart = nil  -- 要锁定的目标部件

-- 创建屏幕提示
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player.PlayerGui

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0, 200, 0, 50)
statusLabel.Position = UDim2.new(0, 10, 0, 10)
statusLabel.BackgroundColor3 = Color3.new(0, 0, 0)
statusLabel.BackgroundTransparency = 0.5
statusLabel.TextColor3 = Color3.new(1, 1, 1)
statusLabel.Text = "视角锁定: 关闭 (按L切换)"
statusLabel.Parent = screenGui

-- 按键监听
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == lockKey then
        lockEnabled = not lockEnabled
        if lockEnabled then
            statusLabel.Text = "视角锁定: 开启 (按L切换)"
            -- 锁定最近的敌人（示例）
            lockToNearestEnemy()
        else
            statusLabel.Text = "视角锁定: 关闭 (按L切换)"
            targetPart = nil
        end
    end
    
    -- 按R重置视角
    if input.KeyCode == Enum.KeyCode.R then
        Camera.CameraType = Enum.CameraType.Custom
        Camera.CFrame = CFrame.new(character.HumanoidRootPart.Position + Vector3.new(0, 5, 10), character.HumanoidRootPart.Position)
    end
end)

-- 锁定到最近敌人的函数
function lockToNearestEnemy()
    local nearestDistance = math.huge
    local nearestEnemy = nil
    
    for _, otherPlayer in ipairs(Players:GetPlayers()) do
        if otherPlayer ~= player then
            local otherChar = otherPlayer.Character
            if otherChar and otherChar:FindFirstChild("HumanoidRootPart") then
                local distance = (character.HumanoidRootPart.Position - otherChar.HumanoidRootPart.Position).Magnitude
                if distance < nearestDistance then
                    nearestDistance = distance
                    nearestEnemy = otherChar
                end
            end
        end
    end
    
    if nearestEnemy then
        targetPart = nearestEnemy:FindFirstChild("Head") or nearestEnemy:FindFirstChild("HumanoidRootPart")
    end
end

-- 视角更新循环
RunService.RenderStepped:Connect(function()
    if lockEnabled and targetPart and targetPart.Parent then
        -- 获取当前角色位置
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if rootPart then
            -- 计算朝向目标的角度
            local targetPosition = targetPart.Position
            local lookAt = CFrame.lookAt(rootPart.Position + Vector3.new(0, 2, 0), targetPosition)
            
            -- 平滑移动相机
            local currentCFrame = Camera.CFrame
            local newCFrame = currentCFrame:Lerp(lookAt, 0.1)
            Camera.CFrame = newCFrame
        end
    end
end)

-- 角色重生时更新
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
end)