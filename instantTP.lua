local Players=game:GetService("Players")
local ProximityPromptService=game:GetService("ProximityPromptService")
local UserInputService=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
local savedCFrame=nil
local tpEnabled=false
local godModeEnabled=false
local function antiKick()
    for _,v in pairs(getconnections(player.Idled))do v:Disable()end
    game:GetService("ScriptContext").Error:Connect(function() return end)
    local mt=getrawmetatable(game)
    setreadonly(mt,false)
    local old=mt.__namecall
    mt.__namecall=newcclosure(function(self,...)
        local method=getnamecallmethod()
        if method:lower():find("kick")then return nil end
        return old(self,...)
    end)
end
antiKick()

local gui=Instance.new("ScreenGui",player:WaitForChild("PlayerGui"))
gui.Name="InstaStealHUD"
gui.IgnoreGuiInset=true
gui.ResetOnSpawn=false
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling

local frame=Instance.new("Frame",gui)
frame.Size=UDim2.new(0,280,0,200)
frame.Position=UDim2.new(0.5,-140,0.5,-100)
frame.BackgroundColor3=Color3.fromRGB(45,45,45)
frame.BorderSizePixel=0
Instance.new("UICorner",frame).CornerRadius=UDim.new(0,14)

local header=Instance.new("TextLabel",frame)
header.Size=UDim2.new(1,-20,0,28)
header.Position=UDim2.new(0,10,0,8)
header.BackgroundTransparency=1
header.Text="Instant Steal Hub"
header.Font=Enum.Font.GothamBold
header.TextSize=16
header.TextColor3=Color3.fromRGB(255,255,255)

local function createButton(text,y)
    local btn=Instance.new("TextButton",frame)
    btn.Size=UDim2.new(1,-30,0,38)
    btn.Position=UDim2.new(0,15,0,y)
    btn.Text=text
    btn.Font=Enum.Font.GothamMedium
    btn.TextSize=14
    btn.TextColor3=Color3.fromRGB(255,255,255)
    btn.BackgroundColor3=Color3.fromRGB(70,70,70)
    btn.BorderSizePixel=0
    Instance.new("UICorner",btn).CornerRadius=UDim.new(0,10)
    return btn
end

local setBtn=createButton("Set Checkpoint",45)
local tpBtn=createButton("TP: OFF",90)

local function activateGodMode()
    local getconnections=getconnections
    local godConnections={}
    local godHeartbeat
    local function apply(character)
        local humanoid=character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        humanoid.BreakJointsOnDeath=false
        humanoid.RequiresNeck=false
        if getconnections then
            for _,c in ipairs(getconnections(humanoid.Died))do c:Disable() table.insert(godConnections,c) end
        end
        table.insert(godConnections,humanoid:GetPropertyChangedSignal("Health"):Connect(function()
            if humanoid.Health<humanoid.MaxHealth then humanoid.Health=humanoid.MaxHealth end
        end))
        godHeartbeat=RunService.Heartbeat:Connect(function()
            if humanoid and humanoid.Health<humanoid.MaxHealth then humanoid.Health=humanoid.MaxHealth end
        end)
    end
    apply(player.Character or player.CharacterAdded:Wait())
    table.insert(godConnections,player.CharacterAdded:Connect(function(character) task.wait(0.5) apply(character) end))
end

setBtn.MouseButton1Click:Connect(function()
    local char=player.Character
    if char and char:FindFirstChild("HumanoidRootPart")then
        savedCFrame=char.HumanoidRootPart.CFrame
    end
end)

tpBtn.MouseButton1Click:Connect(function()
    tpEnabled=not tpEnabled
    tpBtn.Text=tpEnabled and "TP: ON" or "TP: OFF"
    tpBtn.BackgroundColor3=tpEnabled and Color3.fromRGB(0,170,255) or Color3.fromRGB(70,70,70)
end)

ProximityPromptService.PromptButtonHoldEnded:Connect(function(prompt,who)
    if who~=player or not tpEnabled or not savedCFrame then return end
    if prompt.Name=="Steal" or prompt.ActionText=="Steal" then
        local char=player.Character
        if char and char:FindFirstChild("HumanoidRootPart")then
            local fake=Instance.new("Model",workspace)
            player.Character=fake
            task.wait(0.05)
            player.Character=char
            fake:Destroy()
            for i=1,5 do
                task.spawn(function()
                    char.HumanoidRootPart.CFrame=savedCFrame
                end)
            end
            if not godModeEnabled then
                godModeEnabled=true
                activateGodMode()
            end
        end
    end
end)

local dragging=false
local dragStart
local startPos

frame.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
        dragging=true
        dragStart=input.Position
        startPos=frame.Position
    end
end)

frame.InputEnded:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
        dragging=false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
        local delta=input.Position-dragStart
        frame.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)
    end
end)
