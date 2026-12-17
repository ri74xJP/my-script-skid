-- =====================================================
-- LEVIUS Private | Complete Edition (Final Ultimate)
-- =====================================================

local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Options = Library.Options
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")
local LocalPlayer = Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local Stats = game:GetService("Stats")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

-- =====================================================
-- Notification Sound
-- =====================================================
local SOUND_ACHIEVEMENT = "rbxassetid://78959439349986"
local SOUND_DEFAULT_VOLUME = 2

local function playSound(soundId, volume)
    pcall(function()
        local s = Instance.new("Sound")
        s.SoundId = soundId or SOUND_ACHIEVEMENT
        s.Volume = volume or SOUND_DEFAULT_VOLUME
        s.Parent = Workspace
        s:Play()
        game:GetService("Debris"):AddItem(s, 5)
    end)
end

local function notifyWithSound(title, desc, time, soundId)
    playSound(soundId)
    if Library and Library.Notify then
        Library:Notify({
            Title = "<b>" .. (title or "LEVIUS") .. "</b>",
            Description = desc or "",
            Time = time or 3,
        })
    end
end

-- =====================================================
-- Typing Sound (Background / Always Active)
-- =====================================================
local typingSoundMap = {
    ['Normal Typing'] = 'rbxassetid://72486459002567',
    ['Thocky Typing'] = 'rbxassetid://76696739955497',
    ['Clean Typing']  = 'rbxassetid://131944804697356',
    ['Clicky Typing'] = 'rbxassetid://9116149587',
}
local typingSoundId = typingSoundMap['Normal Typing']
local typingVolume = 100

local typingSound = Instance.new('Sound')
typingSound.Name = "LEVIUS_TypingSound"
typingSound.SoundId = typingSoundId
typingSound.Looped = true
typingSound.Volume = typingVolume / 100
typingSound.Parent = SoundService

UserInputService.TextBoxFocused:Connect(function()
    if typingSound.SoundId ~= '' and not typingSound.IsPlaying then
        typingSound:Play()
    end
end)

UserInputService.TextBoxFocusReleased:Connect(function()
    typingSound:Stop()
end)

getgenv().LEVIUS_TypingSound = {
    Enable = function(state)
        if not state then typingSound:Stop() end
        typingSound.Enabled = state
    end,
    SetVolume = function(percent)
        typingSound.Volume = math.clamp(percent, 0, 100) / 100
    end,
    SetType = function(name)
        local id = typingSoundMap[name]
        if id then
            typingSound:Stop()
            typingSound.SoundId = id
            typingSound.TimePosition = 0
        end
    end,
    Sound = typingSound
}

-- =====================================================
-- UI & Background Image
-- =====================================================
local Window = Library:CreateWindow({
    Title = "LEVIUS",
    Footer = "LEVIUS Private",
    NotifySide = "Right",
    ShowCustomCursor = true,
    EnableCompacting = true,
    SidebarCompacted = false,
    BackgroundImage = "88383625678518",
})

ThemeManager:SetLibrary(Library)
ThemeManager:SetDefaultTheme({
    AccentColor = Color3.fromRGB(255, 255, 255),
    OutlineColor = Color3.fromRGB(50, 50, 50),
    BackgroundColor = Color3.fromRGB(10, 10, 10),
    MainColor = Color3.fromRGB(20, 20, 20),
    FontColor = Color3.fromRGB(255, 255, 255),
    FontFace = "BuilderSans",
})

local Tabs = {
    Main = Window:AddTab("Main", "house"),
    Target = Window:AddTab("Target", "crosshair"),
    Defense = Window:AddTab("Defense", "shield"),
    Visual = Window:AddTab("Visual", "eye"),
}

task.delay(0.5, function()
    notifyWithSound("LEVIUS", "Script loaded successfully", 3)
end)

-- =====================================================
-- Watermark
-- =====================================================
local Watermark = Library:AddDraggableLabel("LEVIUS | 0 fps | 0 ms", "activity")
Watermark:SetVisible(true)

task.spawn(function()
    while Watermark and Watermark.Label and Watermark.Label.Parent do
        local ok, ping = pcall(function()
            return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        if ok and ping then
            Watermark:SetText(("LEVIUS | %d fps | %d ms"):format(
                math.floor(Stats.Workspace.Heartbeat:GetValue()),
                ping
            ))
        end
        task.wait(1)
    end
end)

-- =====================================================
-- Common
-- =====================================================
local CharacterEvents = ReplicatedStorage:WaitForChild("CharacterEvents")
local Struggle = CharacterEvents:WaitForChild("Struggle")
local RagdollRemote = CharacterEvents:WaitForChild("RagdollRemote")
local GrabEvents = ReplicatedStorage:WaitForChild("GrabEvents")
local SetNetworkOwner = GrabEvents:WaitForChild("SetNetworkOwner")
local DestroyGrabLine = GrabEvents:FindFirstChild("DestroyGrabLine")
local CreateGrabLine = GrabEvents:FindFirstChild("CreateGrabLine")
local ExtendGrabLine = GrabEvents:FindFirstChild("ExtendGrabLine")
local MenuToys = ReplicatedStorage:WaitForChild("MenuToys")
local SpawnToyRemoteFunction = MenuToys:FindFirstChild("SpawnToyRemoteFunction")
local DestroyToyRemote = MenuToys:FindFirstChild("DestroyToy")
local PlayerEvents = ReplicatedStorage:WaitForChild("PlayerEvents")
local StickyPartEvent = PlayerEvents:WaitForChild("StickyPartEvent")
local HoldEvents = ReplicatedStorage:FindFirstChild("HoldEvents")

local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local toysFolder = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")

local function GetHRH(c)
    return c and c:FindFirstChild("Head"), c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChild("Humanoid")
end

local function Teleport(part, cf, offset)
    if part and cf and offset then part.CFrame = cf * offset; part.Velocity = Vector3.zero; part.RotVelocity = Vector3.zero end
end

local function Ownerboat(part)
    if not part then return nil end
    SetNetworkOwner:FireServer(part, part.CFrame)
    if part:FindFirstChild("PartOwner") and part.PartOwner.Value == LocalPlayer.Name then return part.PartOwner end
    return nil
end

local function SpawnToy(name, cf) task.spawn(function() SpawnToyRemoteFunction:InvokeServer(name, cf, Vector3.zero) end) end
local function DestroyT(toy) if toy then DestroyToyRemote:FireServer(toy) end end

local function GetPlayerFromDisplay(display)
    for _, player in ipairs(Players:GetPlayers()) do
        if (player.DisplayName .. " (@" .. player.Name .. ")") == display then return player end
    end
    return nil
end

-- =====================================================
-- Anti State
-- =====================================================
local AntiState = {
    AutoAntiLag = true,
    AntiGrab = false, AntiGrabMode = "Ragdoll", AntiBlob = false, AntiBurn = false, AntiExplode = false,
    AntiSnowball = false, AntiVoid = false, AntiPaint = false, AntiStickyWD = false, AntiBanana = false,
    AntiLag = false, Gucci = false, GucciMethod = "Blobman",
    AntiKick = false, AntiKickSticked = false, AutoReset = false, AutoLeave = false,
    AutoLeaveSens = 3, AntiNetwork = false, LoopTP = false,
    CounterAttack = false, CounterMethod = "Kill",
    AntiKickVisualize = false,
    AntiKickRotationX = 90, AntiKickRotationY = 111, AntiKickRotationZ = 0,
    AntiKickOffsetX = 0, AntiKickOffsetY = 0, AntiKickOffsetZ = 0.1,
    AntiKickTransparency = 0,
    MyPCLD = nil,
}

-- =====================================================
-- Auto Anti Lag
-- =====================================================
RunService.Heartbeat:Connect(function(dt)
    if not AntiState.AutoAntiLag then return end
    if dt <= 0 then return end
    local fps = math.floor(1 / dt)
    if fps < 20 and not AntiState.AntiLag then
        AntiState.AntiLag = true
        if Options.Nile_AntiLag then Options.Nile_AntiLag:SetValue(true) end
        notifyWithSound("LEVIUS", "Auto Anti-Lag Enabled (Low FPS)", 4)
    end
end)

-- =====================================================
-- Anti Functions
-- =====================================================
local AntiGrabConn = nil
local function StartAntiGrab()
    if AntiGrabConn then AntiGrabConn:Disconnect() end
    AntiGrabConn = RunService.Stepped:Connect(function()
        if not AntiState.AntiGrab then return end
        if not LocalPlayer:FindFirstChild("IsHeld") or not LocalPlayer.IsHeld.Value then return end
        local c, h, hum = GetHRH(char)
        if not c or not h or not hum or hum.Health <= 0 then return end
        h.Anchored = true; Struggle:FireServer(); task.wait(); h.Anchored = false
        if AntiState.AntiGrabMode == "Ragdoll" and hum:FindFirstChild("Ragdolled") and not hum.Ragdolled.Value then
            RagdollRemote:FireServer(h, 0)
        elseif AntiState.AntiGrabMode == "Tractor Escape" then
            local tractor = toysFolder:FindFirstChild("TractorGreen") or (function()
                SpawnToy("TractorGreen", CFrame.new(300, 30, 500))
                return toysFolder:WaitForChild("TractorGreen", 1.5)
            end)()
            if tractor then
                local seat = tractor:WaitForChild("VehicleSeat", 1)
                if seat and seat.Parent and not seat.Occupant and hum and hum.Health > 0 then
                    while task.wait() and AntiState.AntiGrab and AntiState.AntiGrabMode == "Tractor Escape" and seat and seat.Parent and not seat.Occupant and hum and hum.Parent and hum.Health > 0 do seat:Sit(hum) end
                    if hum and hum.Parent and hum.Health > 0 and seat and seat.Parent and seat.Occupant == hum then DestroyT(tractor); hum.Sit = true end
                else DestroyT(tractor) end
            end
        end
    end)
end

local function StartAntiBlob()
    local _, h, _ = GetHRH(char)
    if h and h:FindFirstChild("RootAttachment") then task.wait(0.1); h.RootAttachment:Destroy(); Instance.new("Folder", h).Name = "RootAttachment" end
end

local AntiBurnConn = nil
local function StartAntiBurn()
    if AntiBurnConn then AntiBurnConn:Disconnect() end
    local barrier = Workspace.Plots.Plot3.Barrier.PlotBarrier
    local originCF = barrier.CFrame
    AntiBurnConn = RunService.Heartbeat:Connect(function()
        if not AntiState.AntiBurn then return end
        local _, h, _ = GetHRH(char)
        if h and h:FindFirstChild("FirePlayerPart") and h.FirePlayerPart:FindFirstChild("CanBurn") and h.FirePlayerPart.CanBurn.Value then
            barrier.CFrame = h.CFrame; task.wait(); barrier.CFrame = originCF
        end
    end)
end

Workspace.ChildAdded:Connect(function(child)
    if AntiState.AntiExplode and char and child.Name == "Part" and child:IsA("Part") then
        local _, h, hum = GetHRH(char)
        if not h or not hum or hum.Health <= 0 then return end
        if (child.Position - h.Position).Magnitude <= 20 then
            h.Anchored = true; h.Velocity = Vector3.zero; task.wait(); h.Anchored = false
        end
    end
end)

local function StartAntiSnowball()
    task.spawn(function()
        while AntiState.AntiSnowball do
            task.wait()
            local _, h, hum = GetHRH(char)
            if h and hum and hum.Health > 0 then RagdollRemote:FireServer(h, 0.75) end
        end
    end)
end

local function StartAntiVoid()
    if AntiState.AntiVoid then Workspace.FallenPartsDestroyHeight = 0/0 else Workspace.FallenPartsDestroyHeight = -100 end
end

local function StartAntiPaint()
    if AntiState.AntiPaint then
        if char then for _, v in char:GetChildren() do if v:IsA("Part") then v.CanTouch = false end end end
    else
        if char then for _, v in char:GetChildren() do if v:IsA("Part") then v.CanTouch = true end end end
    end
end

local function StartAntiStickyWD()
    task.spawn(function()
        while AntiState.AntiStickyWD do
            task.wait()
            if char then
                local _, h, hum = GetHRH(char)
                if h and hum then
                    local sprayCan = toysFolder:FindFirstChild("AntiSticky(WD)") or (function()
                        SpawnToy("SprayCanWD", h.CFrame * CFrame.new(0, 10, 20))
                        return toysFolder:WaitForChild("SprayCanWD", 1)
                    end)()
                    if sprayCan then
                        sprayCan.Name = "AntiSticky(WD)"
                        local hitbox = sprayCan:WaitForChild("Hitbox", 1)
                        local straw = sprayCan:WaitForChild("Straw", 1)
                        if hitbox and straw then
                            local owner, start = nil, tick()
                            repeat task.wait() owner = Ownerboat(hitbox) until (not AntiState.AntiStickyWD or not hitbox or owner or tick() - start > 1.5)
                            if owner then
                                for _, v in sprayCan:GetChildren() do if v:IsA("Part") or v:IsA("MeshPart") then v.Transparency = 1; v.CanCollide = false; v.CanQuery = false end end
                                sprayCan:FindFirstChild("Attachment0", true):Destroy(); sprayCan:FindFirstChild("SurfaceGui", true):Destroy()
                                hitbox.CFrame = CFrame.new(0, 676767, 0); hitbox.Velocity = Vector3.zero; hitbox.RotVelocity = Vector3.zero
                                local bp = Instance.new("BodyPosition", hitbox); bp.Position = Vector3.new(0, 676767, 0); bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge); bp.D = 100
                                while AntiState.AntiStickyWD and hitbox and hitbox.Parent and hitbox:FindFirstChild("PartOwner") and hitbox.PartOwner.Value == LocalPlayer.Name and task.wait() do
                                    if char then
                                        local _, h2 = GetHRH(char)
                                        if h2 and hitbox then
                                            hitbox.CFrame = h2.CFrame * CFrame.new(-3, 0, 3); hitbox.Velocity = Vector3.zero; hitbox.RotVelocity = Vector3.zero
                                            task.wait(0.05)
                                            hitbox.CFrame = CFrame.new(0, 676767, 0); hitbox.Velocity = Vector3.zero; hitbox.RotVelocity = Vector3.zero
                                        end
                                    end
                                end
                                if toysFolder:FindFirstChild("AntiSticky(WD)") then DestroyT(toysFolder["AntiSticky(WD)"]) end
                            else DestroyT(sprayCan) end
                        end
                    end
                end
            end
        end
    end)
end

local function StartAntiBanana()
    task.spawn(function()
        while AntiState.AntiBanana do
            task.wait()
            if char then
                local _, h, hum = GetHRH(char)
                if h and hum and hum.Health > 0 then
                    if (char:FindFirstChild("Left Leg") or char:FindFirstChild("Right Leg")) and not LocalPlayer.IsHeld.Value then
                        local start = tick()
                        repeat RagdollRemote:FireServer(h, 0.5); task.wait(0.1) until (not h or not hum or hum.Health <= 0 or hum:FindFirstChild("Ragdolled") and hum.Ragdolled.Value or not AntiState.AntiBanana or tick() - start > 1.5)
                        if h and hum and hum.Health > 0 and hum:FindFirstChild("Ragdolled") and hum.Ragdolled.Value and not LocalPlayer.IsHeld.Value then
                            if char:FindFirstChild("Left Leg") then char["Left Leg"].CFrame = CFrame.new(100000, -100000, 100000) end
                            if char:FindFirstChild("Right Leg") then char["Right Leg"].CFrame = CFrame.new(100000, -100000, 100000) end
                            task.wait(0.1)
                            if h and hum and hum.Health > 0 then SetNetworkOwner:FireServer(h, h.CFrame) end
                            task.wait(0.5)
                        end
                    end
                end
            end
        end
    end)
end

local function StartAntiLag()
    if AntiState.AntiLag then
        LocalPlayer.PlayerScripts.CharacterAndBeamMove.Disabled = true
        for _, v in Players:GetPlayers() do
            if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("GrabParts") then v.Character:FindFirstChild("GrabParts"):Destroy() end
        end
    else LocalPlayer.PlayerScripts.CharacterAndBeamMove.Disabled = false end
end

-- =====================================================
-- Anti Kick
-- =====================================================
local function FindMyPCLD()
    while task.wait() and AntiState.AntiKick do
        if char and char:FindFirstChild("HumanoidRootPart") then
            for _, v in Workspace:GetChildren() do
                if v.Name == "PlayerCharacterLocationDetector" and (v.Position - char.HumanoidRootPart.Position).Magnitude < 0.75 then
                    return v
                end
            end
        end
    end
end

local function StartAntiKick()
    task.spawn(function()
        local owner = nil
        while AntiState.AntiKick do
            task.wait()
            if not AntiState.MyPCLD or not AntiState.MyPCLD.Parent then
                AntiState.MyPCLD = FindMyPCLD()
            end
            if char and AntiState.MyPCLD then
                local c, h, hum = GetHRH(char)
                if h and h:FindFirstChild("FirePlayerPart") and hum and hum.Health > 0 then
                    local firePlayerPart = h:FindFirstChild("FirePlayerPart")
                    local antiKick = toysFolder:FindFirstChild("AntiKick") or (function()
                        SpawnToy("NinjaShuriken", AntiState.MyPCLD.CFrame * CFrame.new(0, 0, 20))
                        return toysFolder:WaitForChild("NinjaShuriken", 1.5)
                    end)()
                    if antiKick then
                        antiKick.Name = "AntiKick"
                        local stickyPart = antiKick:WaitForChild("StickyPart", 1)
                        if stickyPart then
                            local stickyWeld = stickyPart:WaitForChild("StickyWeld", 1)
                            local targetPart = nil
                            for _, v in antiKick:GetChildren() do
                                if v:IsA("Part") and v.CanQuery then targetPart = v; break end
                            end
                            if stickyWeld and targetPart and (AntiState.MyPCLD.Position - targetPart.Position).Magnitude < 20 then
                                local start = tick()
                                repeat
                                    owner = Ownerboat(targetPart)
                                    task.wait()
                                until (not AntiState.AntiKick or not hum or hum.Health <= 0 or not targetPart or not targetPart.Parent or (AntiState.MyPCLD.Position - targetPart.Position).Magnitude > 20 or tick() - start > 1 or owner)
                                if owner and stickyPart and stickyPart.Parent and firePlayerPart and hum and hum.Health > 0 then
                                    local rotStart = tick()
                                    repeat
                                        task.wait(0.1)
                                        StickyPartEvent:FireServer(stickyPart, firePlayerPart,
                                            CFrame.new(AntiState.AntiKickOffsetX, AntiState.AntiKickOffsetY, AntiState.AntiKickOffsetZ) *
                                            CFrame.Angles(math.rad(AntiState.AntiKickRotationX), math.rad(AntiState.AntiKickRotationY), math.rad(AntiState.AntiKickRotationZ)))
                                        local done = not AntiState.AntiKick or not hum or hum.Health <= 0 or not owner
                                        done = done or (stickyWeld and stickyWeld.Part1 and stickyWeld.Part1 == firePlayerPart) or tick() - rotStart > 1
                                    until done
                                    if firePlayerPart and hum and hum.Health > 0 and stickyWeld and stickyWeld.Part1 and stickyWeld.Part1 == firePlayerPart then
                                        while AntiState.AntiKick and task.wait() and hum and hum.Health > 0 and stickyWeld and stickyWeld.Parent and stickyWeld.Part1 and stickyWeld.Part1 == firePlayerPart do
                                            AntiState.AntiKickSticked = true
                                            for _, v in antiKick:GetChildren() do
                                                if v:IsA("Part") or v:IsA("MeshPart") then
                                                    if v.Transparency ~= 1 then v.Transparency = AntiState.AntiKickTransparency end
                                                    v.CanCollide = false
                                                end
                                            end
                                        end
                                        AntiState.AntiKickSticked = false
                                    end
                                end
                            else
                                DestroyT(antiKick)
                            end
                        else
                            DestroyT(antiKick)
                        end
                    end
                end
            end
        end
    end)
end

-- =====================================================
-- Gucci
-- =====================================================
local function StartGucci()
    for _, v in toysFolder:GetChildren() do
        if v.Name == "guchi" or v.Name == "CreatureBlobman" or v.Name == "TractorGreen" then v.Name = "delete"; DestroyT(v) end
    end
    local _, h, hum = GetHRH(char)
    if h and hum and hum.Health > 0 and hum:FindFirstChild("Ragdolled") and not hum.Ragdolled.Value then
        if AntiState.GucciMethod == "Blobman" then
            SpawnToy("CreatureBlobman", CFrame.new(0, 1000000, 20))
            local blob = toysFolder:WaitForChild("CreatureBlobman", 1.5)
            if blob then
                blob.Name = "guchi"
                local seat, hrp = blob:WaitForChild("VehicleSeat", 1), blob:WaitForChild("HumanoidRootPart", 1)
                if seat and hrp then
                    seat.Anchored = true
                    local flag = true
                    task.spawn(function()
                        while task.wait() and flag and seat and seat.Parent and h and hum and hum.Health > 0 do
                            h.Anchored = true; RagdollRemote:FireServer(h, 0)
                            for _, v in char:GetChildren() do if v.Name == "LocalCreatureControl" then v.Enabled = false end end
                        end
                    end)
                    while hum and hum.Health > 0 and seat and seat.Parent and not seat.Occupant do seat:Sit(hum); task.wait() end
                    if hum and hum.Health > 0 and seat and seat.Parent and seat.Occupant == hum then hum.Sit = false end
                    local start = tick()
                    repeat task.wait() Ownerboat(hrp) until (not blob or not blob.Parent or blob:FindFirstChild("Head") and blob.Head:FindFirstChild("PartOwner") and blob.Head.PartOwner.Value == LocalPlayer.Name or not hum or hum.Health < 0 or tick() - start > 1)
                    flag = false
                    if h and hum and hum.Health > 0 then h.Velocity = Vector3.zero; h.Anchored = false end
                    if seat and seat.Parent then return end
                end
            end
        end
    end
end

-- =====================================================
-- Counter Attack
-- =====================================================
local function StartCounterAttack()
    task.spawn(function()
        LocalPlayer.CharacterAdded:Connect(function(character)
            local head = character:WaitForChild("Head", 5)
            if not head then return end
            head.ChildAdded:Connect(function(child)
                if not AntiState.CounterAttack then return end
                if not child:IsA("StringValue") or child.Name ~= "PartOwner" then return end
                local owner = Players:FindFirstChild(child.Value)
                if not owner or owner == LocalPlayer then return end
                local char2 = owner.Character
                if not char2 then return end
                local hrp = char2:FindFirstChild("HumanoidRootPart")
                local hum = char2:FindFirstChildOfClass("Humanoid")
                if not hrp or not hum then return end

                local m = AntiState.CounterMethod
                if m == "Kill" then
                    hum.BreakJointsOnDeath = false
                    hum:ChangeState(Enum.HumanoidStateType.Dead)
                    pcall(function() hrp.CFrame = CFrame.new(0, -5000, 0) end)
                elseif m == "Void" then
                    local cf = CFrame.new(0, 9e9, 0)
                    SetNetworkOwner:FireServer(hrp, cf)
                    hrp.CFrame = cf
                    hrp.AssemblyLinearVelocity = Vector3.new(0, 9e9, 0)
                elseif m == "Kick" then
                    task.spawn(function()
                        local start = tick()
                        while tick() - start < 0.5 do
                            if not hrp.Parent then break end
                            SetNetworkOwner:FireServer(hrp, hrp.CFrame)
                            if DestroyGrabLine then DestroyGrabLine:FireServer(hrp) end
                            task.wait()
                        end
                    end)
                elseif m == "Delete Limbs" then
                    for _, v in ipairs(char2:QueryDescendants("BasePart")) do
                        if v.Name:find("Arm") or v.Name:find("Leg") then
                            SetNetworkOwner:FireServer(v, v.CFrame)
                            v.CFrame = CFrame.new(0, -1e5, 0)
                        end
                    end
                elseif m == "Fling" then
                    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if myRoot then hrp.AssemblyLinearVelocity = myRoot.CFrame.LookVector * 100 + Vector3.new(0, 25, 0) end
                elseif m == "Teleport to Spawn" then
                    hrp.CFrame = CFrame.new(0, 100, 0)
                elseif m == "Anchor" then
                    hrp.Anchored = true
                end
            end)
        end)
    end)
end

-- =====================================================
-- Anti Network
-- =====================================================
local AntiNetItem = "FoodHamburger"
local AntiNetDelay = 0.08
local function StartAntiNetwork()
    task.spawn(function()
        while AntiState.AntiNetwork do
            task.wait(AntiNetDelay)
            if not LocalPlayer.InPlot.Value and LocalPlayer.CanSpawnToy.Value then
                local existing = toysFolder:FindFirstChild("AntiNetwork")
                if not existing then SpawnToy(AntiNetItem, CFrame.new(52, 228, 67)); existing = toysFolder:WaitForChild(AntiNetItem, 1) end
                if existing then
                    existing.Name = "AntiNetwork"
                    local hp = existing:WaitForChild("HoldPart", 1)
                    if hp then
                        local rigid, hold, drop = hp:WaitForChild("RigidConstraint", 1), hp:WaitForChild("HoldItemRemoteFunction", 1), hp:WaitForChild("DropItemRemoteFunction", 1)
                        if rigid and hold and drop then
                            if rigid.Attachment1 ~= nil and rigid.Attachment1.Parent and rigid.Attachment1.Parent.Parent and rigid.Attachment1.Parent.Parent.Name ~= LocalPlayer.Name then DestroyT(existing)
                            else
                                task.spawn(function() hold:InvokeServer(existing, char) end)
                                task.spawn(function() task.wait(AntiNetDelay); drop:InvokeServer(existing, CFrame.new(52, 1488, 67), Vector3.zero) end)
                            end
                        end
                    end
                end
            end
        end
    end)
end

-- =====================================================
-- Loop TP
-- =====================================================
local function StartLoopTP()
    task.spawn(function()
        while AntiState.LoopTP do
            task.wait(0.01)
            local _, h, hum = GetHRH(char)
            if h and hum and hum.Health > 0 then
                local origCF = h.CFrame
                while AntiState.LoopTP and h and hum and hum.Health > 0 do
                    Teleport(h, CFrame.new(math.random(-500, 500), -8, math.random(-500, 500)), CFrame.new())
                    task.wait(0.01)
                end
                if h and hum and hum.Health > 0 then Teleport(h, origCF, CFrame.new()) end
            end
        end
    end)
end

-- =====================================================
-- Dragonic (Ragdoll Kill / Loop Banana)
-- =====================================================
local Dragonic = {
    SelectedPlayer = nil,
    IsRagdollActive = false,
    RagdollMonitorTask = nil,
}

local function DragonicGetLocalChar() return LocalPlayer.Character end
local function DragonicGetHRP()
    local c = DragonicGetLocalChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function DragonicGetToysFolder()
    return Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
end

local function DragonicDestroyAllPencils()
    local folder = DragonicGetToysFolder()
    if not folder then return end
    for _, child in folder:GetChildren() do
        if child.Name == "ToolPencil" then
            pcall(function() DestroyToyRemote:FireServer(child) end)
        end
    end
end

local function DragonicCountPencils()
    local folder = DragonicGetToysFolder()
    if not folder then return 0 end
    local count = 0
    for _, child in folder:GetChildren() do
        if child.Name == "ToolPencil" then count += 1 end
    end
    return count
end

local function DragonicIsPencilWelded()
    local folder = DragonicGetToysFolder()
    if not folder then return false end
    local target = Players:FindFirstChild(Dragonic.SelectedPlayer)
    if not target or not target.Character then return false end
    local targetHead = target.Character:FindFirstChild("Head")
    if not targetHead then return false end
    for _, child in folder:GetChildren() do
        if child.Name == "ToolPencil" then
            local sp = child:FindFirstChild("StickyPart")
            if sp then
                local weld = sp:FindFirstChild("StickyWeld")
                if weld and weld.Part1 == targetHead then return true end
            end
        end
    end
    return false
end

local function DragonicSpawnPencil()
    local hrp = DragonicGetHRP()
    if not hrp then return nil end
    local spawnPos = hrp.CFrame * CFrame.new(0, 14, 20)
    local folder = DragonicGetToysFolder()
    if not folder then return nil end
    local spawned = nil
    local conn
    conn = folder.ChildAdded:Connect(function(child)
        if child.Name == "ToolPencil" then
            spawned = child
            conn:Disconnect()
        end
    end)
    task.spawn(function()
        pcall(function() SpawnToyRemoteFunction:InvokeServer("ToolPencil", spawnPos, Vector3.zero) end)
    end)
    local start = tick()
    repeat task.wait(0.05) until spawned or (tick() - start) > 3
    if conn then pcall(function() conn:Disconnect() end) end
    return spawned
end

local function DragonicSetNetOwnerPencil(part)
    if not part then return end
    pcall(function()
        SetNetworkOwner:FireServer(part, part.CFrame)
        SetNetworkOwner:FireServer(part, part.CFrame)
        SetNetworkOwner:FireServer(part, part.CFrame)
        SetNetworkOwner:FireServer(part, part.CFrame)
        SetNetworkOwner:FireServer(part, part.CFrame)
    end)
end

local function DragonicDoSticky()
    if not Dragonic.SelectedPlayer or Dragonic.SelectedPlayer == "" then return false end
    local target = Players:FindFirstChild(Dragonic.SelectedPlayer)
    if not target or not target.Character then return false end
    local targetHead = target.Character:FindFirstChild("Head")
    if not targetHead then return false end
    DragonicDestroyAllPencils()
    task.wait(0.05)
    local pencil = DragonicSpawnPencil()
    if not pencil then return false end
    local soundPart = pencil:FindFirstChild("SoundPart")
    local stickyPart = pencil:FindFirstChild("StickyPart")
    if soundPart then DragonicSetNetOwnerPencil(soundPart) end
    task.wait(0.05)
    if stickyPart then
        pcall(function()
            StickyPartEvent:FireServer(stickyPart, targetHead, CFrame.new(0, 0/0, 0))
            StickyPartEvent:FireServer(stickyPart, targetHead, CFrame.new(0, 0/0, 0))
        end)
        task.wait(0.5)
        if not DragonicIsPencilWelded() then
            DragonicDestroyAllPencils()
            task.wait(0.05)
            DragonicDoSticky()
        end
        return true
    end
    return false
end

local function DragonicPencilMonitor()
    while Dragonic.IsRagdollActive do
        local count = DragonicCountPencils()
        if count == 0 then
            DragonicDoSticky()
        elseif count >= 2 then
            DragonicDestroyAllPencils()
            task.wait(0.05)
            DragonicDoSticky()
        elseif count == 1 then
            if not DragonicIsPencilWelded() then
                DragonicDestroyAllPencils()
                task.wait(0.05)
                DragonicDoSticky()
            end
        end
        task.wait(0.1)
    end
end

local function DragonicStartRagdollKill()
    if not Dragonic.SelectedPlayer or Dragonic.SelectedPlayer == "" then return end
    Dragonic.IsRagdollActive = true
    DragonicDoSticky()
    local target = Players:FindFirstChild(Dragonic.SelectedPlayer)
    if target then
        target.CharacterAdded:Connect(function()
            if Dragonic.IsRagdollActive then DragonicDoSticky() end
        end)
    end
    Dragonic.RagdollMonitorTask = task.spawn(DragonicPencilMonitor)
end

local function DragonicStopRagdollKill()
    Dragonic.IsRagdollActive = false
    if Dragonic.RagdollMonitorTask then
        task.cancel(Dragonic.RagdollMonitorTask)
        Dragonic.RagdollMonitorTask = nil
    end
    DragonicDestroyAllPencils()
end

-- Banana (Loop Banana Ragdoll)
local Banana = {
    IsLooping = false,
    LoopConnection = nil,
    MonitorConnection = nil,
    CurrentBanana = nil,
    IsTargetDead = false,
}

local function BananaSpawn()
    local hrp = DragonicGetHRP()
    if not hrp then return nil end
    local spawnPos = hrp.CFrame * CFrame.new(0, 14, 20)
    local folder = DragonicGetToysFolder()
    if not folder then return nil end
    local spawned = nil
    local conn
    conn = folder.ChildAdded:Connect(function(child)
        if child.Name == "FoodBanana" then
            spawned = child
            conn:Disconnect()
        end
    end)
    task.spawn(function()
        pcall(function() SpawnToyRemoteFunction:InvokeServer("FoodBanana", spawnPos, Vector3.zero) end)
    end)
    local start = tick()
    repeat task.wait(0.05) until spawned or (tick() - start) > 3
    if conn then pcall(function() conn:Disconnect() end) end
    return spawned
end

local function BananaHold(banana)
    if not banana then return end
    local holdPart = banana:FindFirstChild("HoldPart")
    if not holdPart then return end
    local holdRemote = holdPart:FindFirstChild("HoldItemRemoteFunction")
    if not holdRemote then return end
    local c = DragonicGetLocalChar()
    if not c then return end
    for i = 1, 5 do
        if not banana or not banana.Parent then break end
        local ok = pcall(function() return holdRemote:InvokeServer(banana, c) end)
        if ok then return true end
        task.wait(0.05)
    end
    return false
end

local function BananaUse(banana)
    if not banana then return end
    if not HoldEvents then return end
    local use = HoldEvents:FindFirstChild("Use")
    if not use then return end
    pcall(function() use:FireServer(banana) end)
end

local function BananaDrop(banana)
    if not banana then return end
    local holdPart = banana:FindFirstChild("HoldPart")
    if not holdPart then return end
    local dropRemote = holdPart:FindFirstChild("DropItemRemoteFunction")
    if not dropRemote then return end
    local hrp = DragonicGetHRP()
    if not hrp then return end
    local dropPos = hrp.CFrame * CFrame.new(0, 15, 0)
    pcall(function() dropRemote:InvokeServer(banana, dropPos, dropPos) end)
end

local function BananaGetTargetLeg()
    if not Dragonic.SelectedPlayer then return nil end
    local target = Players:FindFirstChild(Dragonic.SelectedPlayer)
    if not target or not target.Character then return nil end
    return target.Character:FindFirstChild("Left Leg")
end

local function BananaGetTargetHealth()
    if not Dragonic.SelectedPlayer then return 0 end
    local target = Players:FindFirstChild(Dragonic.SelectedPlayer)
    if not target or not target.Character then return 0 end
    local hum = target.Character:FindFirstChildOfClass("Humanoid")
    return hum and hum.Health or 0
end

local function BananaFullCycle()
    if not Dragonic.SelectedPlayer or Dragonic.SelectedPlayer == "" then return false end
    local banana = BananaSpawn()
    if not banana then return false end
    BananaHold(banana)
    task.wait(0.05)
    BananaHold(banana)
    task.wait(0.05)
    task.wait(0.5)
    BananaUse(banana)
    task.wait(2.3)
    BananaDrop(banana)
    task.wait(0.05)
    BananaDrop(banana)
    task.wait(0.3)
    return banana
end

local function BananaRestartLoop(banana)
    if Banana.LoopConnection then
        Banana.LoopConnection:Disconnect()
        Banana.LoopConnection = nil
    end
    Banana.CurrentBanana = banana
    local hitboxPart = banana:FindFirstChild("HitboxPart")
    if not hitboxPart then return end
    Banana.LoopConnection = RunService.Heartbeat:Connect(function()
        if not Banana.IsLooping then
            BananaStopLoop()
            return
        end
        if not Banana.CurrentBanana or not Banana.CurrentBanana.Parent then return end
        local folder = DragonicGetToysFolder()
        local bananaExists = false
        if folder then
            for _, child in folder:GetChildren() do
                if child.Name == "FoodBanana" then
                    bananaExists = true
                    Banana.CurrentBanana = child
                    hitboxPart = child:FindFirstChild("HitboxPart")
                    break
                end
            end
        end
        if not bananaExists or not hitboxPart then
            if Banana.LoopConnection then
                Banana.LoopConnection:Disconnect()
                Banana.LoopConnection = nil
            end
            Banana.CurrentBanana = nil
            return
        end
        local hrp = DragonicGetHRP()
        if not hrp then return end
        local targetPos, targetCFrame
        local health = BananaGetTargetHealth()
        if health <= 0 then
            Banana.IsTargetDead = true
            targetPos = hrp.CFrame * CFrame.new(0, 7, 0)
            targetCFrame = CFrame.new(targetPos.Position)
        else
            Banana.IsTargetDead = false
            local leg = BananaGetTargetLeg()
            if leg then
                targetPos = leg.CFrame * CFrame.new(0, 0.5, 0)
                targetCFrame = leg.CFrame
            else
                targetPos = hrp.CFrame * CFrame.new(0, 7, 0)
                targetCFrame = CFrame.new(targetPos.Position)
            end
        end
        pcall(function() SetNetworkOwner:FireServer(hitboxPart, hitboxPart.CFrame) end)
        pcall(function() DestroyGrabLine:FireServer(hitboxPart) end)
        local bp = hitboxPart:FindFirstChild("BodyPosition")
        if bp then
            bp.Position = targetPos.Position
        else
            bp = Instance.new("BodyPosition")
            bp.P = 10000; bp.D = 100
            bp.MaxForce = Vector3.new(1e9, 1e9, 1e9)
            bp.Position = targetPos.Position
            bp.Parent = hitboxPart
        end
        local bg = hitboxPart:FindFirstChild("BodyGyro")
        if bg then
            bg.CFrame = targetCFrame
        else
            bg = Instance.new("BodyGyro")
            bg.P = 10000; bg.D = 100
            bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
            bg.CFrame = targetCFrame
            bg.Parent = hitboxPart
        end
    end)
end

local function BananaStartLoop()
    if Banana.IsLooping then return end
    if not Dragonic.SelectedPlayer or Dragonic.SelectedPlayer == "" then return end
    Banana.IsLooping = true
    Banana.IsTargetDead = false
    local banana = BananaFullCycle()
    if banana then BananaRestartLoop(banana) end
    Banana.MonitorConnection = RunService.Heartbeat:Connect(function()
        if not Banana.IsLooping then return end
        local folder = DragonicGetToysFolder()
        local bananaExists = false
        if folder then
            for _, child in folder:GetChildren() do
                if child.Name == "FoodBanana" then bananaExists = true; break end
            end
        end
        if not bananaExists then
            if Banana.LoopConnection then
                Banana.LoopConnection:Disconnect()
                Banana.LoopConnection = nil
            end
            task.wait(0.05)
            local newBanana = BananaFullCycle()
            if newBanana then BananaRestartLoop(newBanana) end
        end
    end)
end

function BananaStopLoop()
    Banana.IsLooping = false
    if Banana.LoopConnection then
        Banana.LoopConnection:Disconnect()
        Banana.LoopConnection = nil
    end
    if Banana.MonitorConnection then
        Banana.MonitorConnection:Disconnect()
        Banana.MonitorConnection = nil
    end
    if Banana.CurrentBanana then
        pcall(function() DestroyToyRemote:FireServer(Banana.CurrentBanana) end)
        local hitboxPart = Banana.CurrentBanana:FindFirstChild("HitboxPart")
        if hitboxPart then
            local bp = hitboxPart:FindFirstChild("BodyPosition")
            if bp then bp:Destroy() end
            local bg = hitboxPart:FindFirstChild("BodyGyro")
            if bg then bg:Destroy() end
        end
        Banana.CurrentBanana = nil
    end
    local folder = DragonicGetToysFolder()
    if folder then
        for _, child in folder:GetChildren() do
            if child.Name == "FoodBanana" then
                pcall(function() DestroyToyRemote:FireServer(child) end)
            end
        end
    end
end

-- =====================================================
-- Line Lag / Packet Lag
-- =====================================================
local LagState = {
    Line = false, Packet = false,
    LinesAmount = 5,
    LinePosX = -2.3e9, LinePosZ = -2.3e9,
    PacketPrefix = "LEVIUS | ",
    PacketMultipler = 50000,
    PacketInterval = 1,
    AntiDetect = false,
    LineThread = nil, PacketThread = nil,
}

local function StartLineLag()
    if LagState.LineThread then task.cancel(LagState.LineThread); LagState.LineThread = nil end
    LagState.Line = true
    LagState.LineThread = task.spawn(function()
        while LagState.Line do
            for i = 1, LagState.LinesAmount do
                CreateGrabLine:FireServer(Workspace.SpawnLocation, CFrame.new(LagState.LinePosX, 0, LagState.LinePosZ))
            end
            task.wait(0.001)
        end
    end)
end

local function StopLineLag()
    LagState.Line = false
    if LagState.LineThread then task.cancel(LagState.LineThread); LagState.LineThread = nil end
end

local function StartPacketLag()
    if LagState.PacketThread then task.cancel(LagState.PacketThread); LagState.PacketThread = nil end
    LagState.Packet = true
    LagState.PacketThread = task.spawn(function()
        while LagState.Packet do
            local payload = LagState.PacketPrefix .. string.rep("0", LagState.PacketMultipler - #LagState.PacketPrefix)
            if LagState.AntiDetect then
                ExtendGrabLine:FireServer({ pitux = { payload } })
            else
                ExtendGrabLine:FireServer(payload)
            end
            task.wait(LagState.PacketInterval)
        end
    end)
end

local function StopPacketLag()
    LagState.Packet = false
    if LagState.PacketThread then task.cancel(LagState.PacketThread); LagState.PacketThread = nil end
end

local function SendOnePacket()
    local payload = LagState.PacketPrefix .. string.rep("0", LagState.PacketMultipler - #LagState.PacketPrefix)
    if LagState.AntiDetect then
        ExtendGrabLine:FireServer({ pitux = { payload } })
    else
        ExtendGrabLine:FireServer(payload)
    end
end

-- =====================================================
-- Kick all (No blob)
-- =====================================================
local KickAllState = { Active = false, LineSpam = false, Height = "Spawn", Whitelist = false }

local function getAllOtherPlayers()
    local list = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            if KickAllState.Whitelist then
                local isFriend = false
                pcall(function() isFriend = LocalPlayer:IsFriendsWith(plr.UserId) end)
                if isFriend then continue end
            end
            table.insert(list, plr)
        end
    end
    return list
end

local function startLineLagSpam()
    if KickAllState.LineSpam then return end
    KickAllState.LineSpam = true
    task.spawn(function()
        if not CreateGrabLine then return end
        while KickAllState.LineSpam do
            local sp = Workspace:FindFirstChild("SpawnLocation") or Workspace:FindFirstChild("Spawn") or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
            if sp then
                local rx, rz = math.random(-9e9, 9e9), math.random(-9e9, 9e9)
                for _, pos in pairs({
                    CFrame.new(rx, 0, rz), CFrame.new(-rx, 0, -rz),
                    CFrame.new(rx, 0, -rz), CFrame.new(-rx, 0, rz),
                }) do
                    pcall(function() CreateGrabLine:FireServer(sp, pos) end)
                end
            end
            task.wait()
        end
    end)
end

local function stopLineLagSpam() KickAllState.LineSpam = false end

local function ExecuteKickAllNoBlob()
    if KickAllState.Active then
        notifyWithSound("LEVIUS", "Kick all already running...", 2)
        return
    end
    KickAllState.Active = true
    task.spawn(function()
        local height = (KickAllState.Height == "Heaven") and 1e9 or 25
        local radius = (KickAllState.Height == "Heaven") and 40 or 18
        startLineLagSpam()
        task.wait(1)
        local players = getAllOtherPlayers()
        if #players == 0 then
            stopLineLagSpam(); KickAllState.Active = false
            notifyWithSound("LEVIUS", "Kick all: No players found!", 3)
            return
        end
        local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not myHrp then
            stopLineLagSpam(); KickAllState.Active = false
            notifyWithSound("LEVIUS", "Kick all: Character missing!", 3)
            return
        end
        local playerData = {}
        for _, plr in ipairs(players) do
            local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp then table.insert(playerData, { player = plr, hrp = hrp }) end
        end
        if #playerData == 0 then
            stopLineLagSpam(); KickAllState.Active = false
            notifyWithSound("LEVIUS", "Kick all: No valid targets!", 3)
            return
        end
        for _, data in ipairs(playerData) do
            pcall(function()
                myHrp.CFrame = data.hrp.CFrame * CFrame.new(0, 5, 5)
                myHrp.AssemblyLinearVelocity = Vector3.zero
            end)
            task.wait(0.2)
            pcall(function() SetNetworkOwner:FireServer(data.hrp, data.hrp.CFrame) end)
            task.wait()
        end
        
        local angleStep = (math.pi * 2) / #playerData
        for idx, data in ipairs(playerData) do
            local angle = (idx - 1) * angleStep
            local x = math.cos(angle) * radius
            local z = math.sin(angle) * radius
            local spawnPos = Vector3.new(x, height, z)
            
            pcall(function()
                data.hrp.CFrame = CFrame.new(spawnPos)
                data.hrp.AssemblyLinearVelocity = Vector3.zero
            end)
            
            local bp = Instance.new("BodyPosition")
            bp.MaxForce = Vector3.new(9e9, 9e9, 9e9); bp.P = 50000000
            bp.Position = spawnPos; bp.Parent = data.hrp
            task.delay(2, function() pcall(function() bp:Destroy() end) end)
            task.wait()
        end
        for i = 1, 8 do
            for _, data in ipairs(playerData) do
                pcall(function()
                    if CreateGrabLine then CreateGrabLine:FireServer(data.hrp, CFrame.new(0, 1e9, 0)) end
                    task.wait()
                    if DestroyGrabLine then DestroyGrabLine:FireServer(data.hrp) end
                end)
            end
            task.wait(0.3)
        end
        stopLineLagSpam(); KickAllState.Active = false
        notifyWithSound("LEVIUS", "Kick all (No blob) completed!", 3)
    end)
end

-- =====================================================
-- Kick Notification
-- =====================================================
local KickNotifyState = { Enabled = true, KickCount = 0, SoundId = nil, Time = 5 }

Workspace.ChildAdded:Connect(function(child)
    if not KickNotifyState.Enabled or child.Name ~= "BlackHoleKick" then return end
    for _, v in Players:GetPlayers() do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("HumanoidRootPart")
            and v.Character.HumanoidRootPart.Anchored
            and v.Character.HumanoidRootPart.Name ~= "Kicked" then
            local lastGrabber = "\nLast Grabber: Unknown"
            local head = v.Character:FindFirstChild("Head")
            local partOwner = head and head:FindFirstChild("PartOwner")
            if partOwner then
                local owner = Players:FindFirstChild(partOwner.Value)
                if owner then
                    lastGrabber = "\nLast Grabber: " .. owner.DisplayName .. " [@" .. owner.Name .. "]"
                end
            end
            v.Character.HumanoidRootPart.Name = "Kicked"
            KickNotifyState.KickCount += 1
            notifyWithSound("LEVIUS",
                v.DisplayName .. " [@" .. v.Name .. "] Kicked!" .. lastGrabber .. "\nTotal Kicks: " .. KickNotifyState.KickCount,
                KickNotifyState.Time, KickNotifyState.SoundId)
        end
    end
end)

-- =====================================================
-- Main Tab (Avatar + Stats + Server)
-- =====================================================
local MainAvatarGroup = Tabs.Main:AddLeftGroupbox("Welcome", "chess-queen")
local thumbnail = string.format("rbxthumb://type=AvatarBust&id=%d&w=180&h=180", LocalPlayer.UserId)
pcall(function()
    local img = MainAvatarGroup:AddImage("MyIcon", {
        Image = thumbnail, Height = 180, Color = Color3.new(1, 1, 1),
        Transparency = 0, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
    })
    task.spawn(function()
        local holder = img and img.Holder
        local image = holder and holder:FindFirstChildWhichIsA("ImageLabel", true)
        if not image then return end
        for attempt = 1, 6 do
            if not image.Parent then return end
            local ok, content, ready = pcall(function()
                return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.AvatarBust, Enum.ThumbnailSize.Size180x180)
            end)
            if ok and ready and type(content) == "string" and content ~= "" then
                image.Image = content; img.Image = content; return
            end
            task.wait(math.min(attempt * 0.5, 2))
            if image.IsLoaded then return end
        end
        if image.Parent then image.Image = thumbnail; img.Image = thumbnail end
    end)
end)

local hour = tonumber(os.date("%H")) or 12
local greeting = "Night"
if hour >= 5 and hour < 12 then greeting = "Morning"
elseif hour >= 12 and hour < 17 then greeting = "Afternoon"
elseif hour >= 17 and hour < 21 then greeting = "Evening"
end
MainAvatarGroup:AddLabel({ Text = ("%s, <b>%s</b>"):format(greeting, LocalPlayer.DisplayName), DoesWrap = true })
MainAvatarGroup:AddDivider()
MainAvatarGroup:AddLabel({ Text = "Welcome to <b><font color=\"#fffb00\">LEVIUS</font></b>", DoesWrap = true })
MainAvatarGroup:AddLabel({ Text = "Private Edition", DoesWrap = true })

local MainStatsGroup = Tabs.Main:AddRightGroupbox("Session Stats", "chart-no-axes-combined")
MainStatsGroup:AddLabel("CurrentTime", { Text = "Current time: --:--", DoesWrap = true })
MainStatsGroup:AddLabel("SessionTime", { Text = "Session: 0 seconds", DoesWrap = true })
MainStatsGroup:AddLabel("KickCount", { Text = "Kicked players: 0", DoesWrap = true })

task.spawn(function()
    local sessionStart = tick()
    while true do
        pcall(function()
            Library.Labels.CurrentTime:SetText("Current time: <b>" .. os.date("%H:%M") .. "</b>")
            Library.Labels.SessionTime:SetText("Session: <b>" .. math.floor(tick() - sessionStart) .. " seconds</b>")
            Library.Labels.KickCount:SetText("Kicked players: <b>" .. KickNotifyState.KickCount .. "</b>")
        end)
        task.wait(1)
    end
end)

-- Server Group
local MainServerGroup = Tabs.Main:AddRightGroupbox("Server", "server")
local AutoRejoinEnabled = false
local AutoRejoinJobId = game.JobId

MainServerGroup:AddButton({
    Text = "Rejoin",
    Func = function()
        notifyWithSound("LEVIUS", "Rejoining server...", 2)
        local placeId = game.PlaceId
        local jobId = game.JobId
        if #Players:GetPlayers() <= 1 then
            LocalPlayer:Kick("Rejoining...")
            task.wait(0.25)
            TeleportService:Teleport(placeId, LocalPlayer)
        else
            TeleportService:TeleportToPlaceInstance(placeId, jobId, LocalPlayer)
        end
    end,
})

MainServerGroup:AddButton({
    Text = "Server Hop",
    Func = function()
        notifyWithSound("LEVIUS", "Searching for a new server...", 2)
        task.spawn(function()
            local placeId = game.PlaceId
            local jobId = game.JobId
            local ok, result = pcall(function()
                local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(placeId)
                return HttpService:JSONDecode(game:HttpGet(url))
            end)
            if not ok or not result or not result.data then
                notifyWithSound("LEVIUS", "Failed to fetch servers!", 3); return
            end
            local candidates = {}
            for _, server in ipairs(result.data) do
                if server.id ~= jobId and server.playing < server.maxPlayers and server.playing > 0 then
                    table.insert(candidates, server)
                end
            end
            if #candidates == 0 then
                notifyWithSound("LEVIUS", "No available servers found!", 3); return
            end
            local target = candidates[math.random(1, #candidates)]
            notifyWithSound("LEVIUS", ("Hopping to server (%d/%d)..."):format(target.playing, target.maxPlayers), 2)
            pcall(function()
                TeleportService:TeleportToPlaceInstance(placeId, target.id, LocalPlayer)
            end)
        end)
    end,
})

MainServerGroup:AddToggle("AutoRejoin", {
    Text = "Auto Rejoin",
    Default = false,
    Callback = function(v) AutoRejoinEnabled = v end,
})

game:GetService("GuiService").ErrorMessageChanged:Connect(function(msg)
    if AutoRejoinEnabled and msg and msg ~= "" then
        local lower = tostring(msg):lower()
        if lower:find("kicked") or lower:find("disconnected") or lower:find("error") then
            task.wait(1)
            pcall(function()
                TeleportService:TeleportToPlaceInstance(game.PlaceId, AutoRejoinJobId, LocalPlayer)
            end)
        end
    end
end)

-- =====================================================
-- Target Tab
-- =====================================================
local TargetGroup = Tabs.Target:AddLeftGroupbox("Target", "crosshair")
local TargetDropdown = TargetGroup:AddDropdown("SelectedTarget", {
    Text = "Select Target",
    Values = (function()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then table.insert(list, p.DisplayName .. " (@" .. p.Name .. ")") end
        end
        return list
    end)(),
    Default = nil, Multi = false, AllowNull = true, Searchable = true,
    Callback = function(v)
        local p = nil
        for _, plr in ipairs(Players:GetPlayers()) do
            if (plr.DisplayName .. " (@" .. plr.Name .. ")") == v then p = plr; break end
        end
        Dragonic.SelectedPlayer = p and p.Name or nil
    end,
})
TargetGroup:AddButton({ Text = "Refresh", Func = function()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(list, p.DisplayName .. " (@" .. p.Name .. ")") end
    end
    TargetDropdown:SetValues(list)
end })

-- Bring
local function StartBring(target)
    if not target then return end
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    local tChar = target.Character
    local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
    if not tRoot then return end
    local cFrame = myRoot.CFrame
    local now = tick()
    local owner = nil
    task.spawn(function()
        while tick() - now < 1 do
            task.wait()
            Teleport(myRoot, tRoot.CFrame, CFrame.new(0, -1.5, 1.5))
            owner = Ownerboat(tRoot)
            if owner or not tRoot.Parent then break end
        end
        if owner and tRoot.Parent then
            Teleport(tRoot, cFrame, CFrame.new(0, 1.5, -1.5))
            local tHum = tChar:FindFirstChild("Humanoid")
            if tHum then tHum.Sit = false end
            if DestroyGrabLine then DestroyGrabLine:FireServer(tRoot) end
        end
        if myRoot then
            Teleport(myRoot, cFrame, CFrame.new(0, 0, 0))
        end
    end)
end

TargetGroup:AddButton({ Text = "Bring", Func = function()
    local target = GetPlayerFromDisplay(TargetDropdown.Value)
    if target then StartBring(target) end
end })

Players.PlayerAdded:Connect(function()
    task.wait(0.5)
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(list, p.DisplayName .. " (@" .. p.Name .. ")") end
    end
    TargetDropdown:SetValues(list)
end)

local NoBlobGroup = Tabs.Target:AddLeftGroupbox("No Blobman", "user")

-- Grab Kick
local GrabKickActive = false
local function StartGrabKick(target)
    if not target then return end
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    task.spawn(function()
        while GrabKickActive do
            local tChar = target and target.Character
            if not tChar then task.wait(0.5); continue end
            local tRoot = tChar:FindFirstChild("HumanoidRootPart")
            if not tRoot then task.wait(); continue end
            local dist = (myRoot.Position - tRoot.Position).Magnitude
            if dist > 25 then
                local oldCF = myRoot.CFrame
                myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 2)
                for i = 1, 15 do SetNetworkOwner:FireServer(tRoot, tRoot.CFrame); task.wait() end
                myRoot.CFrame = oldCF
            end
            SetNetworkOwner:FireServer(tRoot, tRoot.CFrame)
            if DestroyGrabLine then DestroyGrabLine:FireServer(tRoot) end
            tRoot.AssemblyLinearVelocity = Vector3.zero
            tRoot.AssemblyAngularVelocity = Vector3.zero
            local bp = tRoot:FindFirstChild("ControlBP")
            if not bp then
                bp = Instance.new("BodyPosition")
                bp.Name = "ControlBP"
                bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                bp.P = 800000
                bp.Parent = tRoot
            end
            bp.Position = myRoot.Position + Vector3.new(5, 10, 5)
            task.wait()
        end
        local tChar = target and target.Character
        local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
        if tRoot and tRoot:FindFirstChild("ControlBP") then tRoot.ControlBP:Destroy() end
    end)
end

NoBlobGroup:AddToggle("GrabKick", { Text = "Grab Kick", Default = false, Callback = function(v) 
    GrabKickActive = v
    if v then
        local target = GetPlayerFromDisplay(TargetDropdown.Value)
        StartGrabKick(target)
    end
end })

-- Loop Kill
local LoopKillActive = false
local function StartLoopKill(target)
    if not target then return end
    task.spawn(function()
        while LoopKillActive do
            local tChar = target and target.Character
            if not tChar then task.wait(0.5); continue end
            local tRoot = tChar:FindFirstChild("HumanoidRootPart")
            local tHum = tChar:FindFirstChildOfClass("Humanoid")
            if tRoot and tHum and tHum.Health > 0 then
                local myChar = LocalPlayer.Character
                local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
                if myRoot then
                    local currentPos = myRoot.CFrame
                    local attackStart = tick()
                    while tick() - attackStart < 0.35 and LoopKillActive do
                        if not tRoot.Parent then break end
                        myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 2)
                        myRoot.Velocity = Vector3.zero
                        pcall(function()
                            SetNetworkOwner:FireServer(tRoot, myRoot.CFrame)
                            tHum.BreakJointsOnDeath = false
                            tHum:ChangeState(Enum.HumanoidStateType.Dead)
                            if CreateGrabLine then CreateGrabLine:FireServer(tRoot, Vector3.zero, tRoot.Position, false) end
                            if DestroyGrabLine then DestroyGrabLine:FireServer(tRoot) end
                        end)
                        RunService.Heartbeat:Wait()
                    end
                    myRoot.CFrame = currentPos
                    myRoot.Velocity = Vector3.zero
                end
            end
            task.wait(0.05)
        end
    end)
end

NoBlobGroup:AddToggle("LoopKill", {
    Text = "Loop Kill",
    Default = false,
    Callback = function(v)
        LoopKillActive = v
        if v then
            local target = GetPlayerFromDisplay(TargetDropdown.Value)
            StartLoopKill(target)
        end
    end,
})

NoBlobGroup:AddToggle("RagdollKill", {
    Text = "Ragdoll Kill",
    Default = false,
    Callback = function(v)
        if v then
            if not Dragonic.SelectedPlayer or Dragonic.SelectedPlayer == "" then
                notifyWithSound("LEVIUS", "Select a target first!", 2); return
            end
            DragonicStartRagdollKill()
        else
            DragonicStopRagdollKill()
        end
    end,
})
NoBlobGroup:AddToggle("LoopBanana", {
    Text = "Loop Banana",
    Default = false,
    Callback = function(v)
        if v then
            if not Dragonic.SelectedPlayer or Dragonic.SelectedPlayer == "" then
                notifyWithSound("LEVIUS", "Select a target first!", 2); return
            end
            BananaStopLoop(); BananaStartLoop()
        else
            BananaStopLoop()
        end
    end,
})

-- Blobman Group
local BlobGroup = Tabs.Target:AddRightGroupbox("Blobman", "user")
local BlobKickActive = false
local StartBlobKick = function(target)
    if not target then return end
    task.spawn(function()
        local savedPos, dragging, grabStartTime = nil, false, 0
        while BlobKickActive do
            if not target or not target.Character then task.wait(0.3); continue end
            local c = LocalPlayer.Character
            local hum = c and c:FindFirstChild("Humanoid")
            local seat = hum and hum.SeatPart
            if not seat or seat.Parent.Name ~= "CreatureBlobman" then task.wait(0.3); continue end
            local blob = seat.Parent
            local blobRoot = blob:FindFirstChild("HumanoidRootPart") or blob.PrimaryPart
            local scriptObj = blob:FindFirstChild("BlobmanSeatAndOwnerScript")
            local CG = scriptObj and scriptObj:FindFirstChild("CreatureGrab")
            local CD = scriptObj and scriptObj:FindFirstChild("CreatureDrop")
            local R_Det = blob:FindFirstChild("RightDetector")
            if not blobRoot or not CG or not CD or not R_Det then task.wait(0.3); continue end
            savedPos = blobRoot.CFrame; dragging = false; grabStartTime = 0
            while BlobKickActive do
                if not target.Character then break end
                local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
                local tHum = target.Character:FindFirstChild("Humanoid")
                if not tRoot or not tHum or tHum.Health <= 0 then break end
                tRoot.Velocity = Vector3.zero
                if not dragging then
                    blobRoot.CFrame = tRoot.CFrame; blobRoot.Velocity = Vector3.zero
                    pcall(function()
                        tHum.PlatformStand = true; tHum.Sit = true
                        SetNetworkOwner:FireServer(tRoot, blobRoot.CFrame)
                        if DestroyGrabLine then DestroyGrabLine:FireServer(tRoot) end
                    end)
                    if grabStartTime == 0 then grabStartTime = tick() end
                    if tick() - grabStartTime > 0.35 then
                        dragging = true; grabStartTime = 0; blobRoot.CFrame = savedPos
                    end
                else
                    blobRoot.CFrame = savedPos; blobRoot.Velocity = Vector3.zero
                    local lockPos = savedPos * CFrame.new(0, 23, 0)
                    tRoot.CFrame = lockPos; tHum.PlatformStand = true; tHum.Sit = true
                    pcall(function()
                        SetNetworkOwner:FireServer(tRoot, lockPos)
                        if DestroyGrabLine then DestroyGrabLine:FireServer(tRoot) end
                        local weld = R_Det:FindFirstChild("RightWeld") or R_Det:FindFirstChildWhichIsA("Weld")
                        if weld then CD:FireServer(weld); CG:FireServer(R_Det, tRoot, weld) end
                    end)
                end
                task.wait()
            end
            if blobRoot then blobRoot.CFrame = savedPos end
            task.wait(0.1)
        end
    end)
end

BlobGroup:AddToggle("BlobKick", { Text = "Blob Kick", Default = false, Callback = function(v) BlobKickActive = v; if v then StartBlobKick(GetPlayerFromDisplay(TargetDropdown.Value)) end end })

local DriftKickActive = false
local StartDriftKick = function(target)
    if not target then return end
    task.spawn(function()
        local initialTargetPos, hasCaptured, angle = nil, false, 0
        local adjY, adjRadius, adjSpeed = 23, 18, 0.15
        while DriftKickActive do
            if not target.Character then task.wait(0.3); continue end
            local c = LocalPlayer.Character
            local hum = c and c:FindFirstChild("Humanoid")
            local folder = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
            local blob = folder and folder:FindFirstChild("CreatureBlobman")
            if not blob then
                SpawnToy("CreatureBlobman", c.HumanoidRootPart.CFrame * CFrame.new(0, 0, -5))
                task.wait(0.5); continue
            end
            local seat = blob:FindFirstChildOfClass("VehicleSeat")
            if seat and hum and hum.SeatPart ~= seat then seat:Sit(hum) end
            local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
            local tHum = target.Character:FindFirstChild("Humanoid")
            local blobRoot = blob:FindFirstChild("HumanoidRootPart") or blob.PrimaryPart
            if tRoot and tHum and tHum.Health > 0 and blobRoot then
                if not initialTargetPos then initialTargetPos = tRoot.Position end
                local centerPoint = initialTargetPos + Vector3.new(0, adjY, 0)
                if not hasCaptured then
                    tRoot.CFrame = CFrame.new(centerPoint)
                    tHum.PlatformStand = true
                    SetNetworkOwner:FireServer(tRoot, tRoot.CFrame)
                    task.wait(0.1); hasCaptured = true
                end
                angle = angle + adjSpeed
                blobRoot.CFrame = CFrame.new(centerPoint + Vector3.new(math.cos(angle) * adjRadius, 0, math.sin(angle) * adjRadius), centerPoint)
                blobRoot.Velocity = Vector3.zero
                tRoot.CFrame = CFrame.new(centerPoint)
                local scriptObj = blob:FindFirstChild("BlobmanSeatAndOwnerScript")
                if scriptObj then
                    local CG = scriptObj:FindFirstChild("CreatureGrab")
                    local CD = scriptObj:FindFirstChild("CreatureDrop")
                    local R_Det = blob:FindFirstChild("RightDetector")
                    local weld = R_Det and (R_Det:FindFirstChild("RightWeld") or R_Det:FindFirstChildWhichIsA("Weld"))
                    if weld and CD then CD:FireServer(weld) end
                    SetNetworkOwner:FireServer(tRoot, tRoot.CFrame)
                    if DestroyGrabLine then DestroyGrabLine:FireServer(tRoot) end
                    if CG and R_Det and weld then CG:FireServer(R_Det, tRoot, weld) end
                end
            else
                initialTargetPos = nil; hasCaptured = false
            end
            task.wait()
        end
        if blob then DestroyT(blob) end
    end)
end

BlobGroup:AddToggle("DriftKick", { Text = "Drift Kick", Default = false, Callback = function(v) DriftKickActive = v; if v then StartDriftKick(GetPlayerFromDisplay(TargetDropdown.Value)) end end })

BlobGroup:AddButton({ Text = "Sit on Blobman", Func = function()
    local c = LocalPlayer.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    local hum = c and c:FindFirstChild("Humanoid")
    if not hrp or not hum then return end
    local folderName = LocalPlayer.Name .. "SpawnedInToys"
    local folder = Workspace:FindFirstChild(folderName)
    local blob = folder and folder:FindFirstChild("CreatureBlobman")
    if not blob then
        task.spawn(function() SpawnToy("CreatureBlobman", hrp.CFrame) end)
        if not folder then folder = Workspace:WaitForChild(folderName, 5) end
        if folder then blob = folder:WaitForChild("CreatureBlobman", 5) end
    end
    if blob then
        local seat = blob:WaitForChild("VehicleSeat", 5)
        if seat then
            local t = tick()
            repeat
                if not hum.SeatPart then
                    hrp.CFrame = seat.CFrame + Vector3.new(0, 1, 0)
                    hrp.Velocity = Vector3.zero
                    seat:Sit(hum)
                end
                task.wait()
            until hum.SeatPart == seat or tick() - t > 1.5
        end
    end
end })

-- ★ Blobman 追加コード (Blob Kill / Blobman Kick All / Blobman Kill All)
do
    if not _G.isWhitelisted then
        _G.isWhitelisted = function(plr) return plr == LocalPlayer end
    end

    local function checkgrab(itm)
        for _, prt in pairs(itm:GetChildren()) do
            if prt:IsA("BasePart") and prt:FindFirstChild("PartOwner")
               and prt.PartOwner.Value == LocalPlayer.Name then
                return true
            end
        end
        return false
    end

    -- Blob Kill
    local BlobKillList   = {}
    local blobKillActive = false
    local blobKillThread = nil

    local function BlobKick()
        while true do
            local gotsomeone = false
            for _, plr in pairs(Players:GetPlayers()) do
                if BlobKillList[plr.UserId] and blobKillActive then
                    local j, h
                    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                        j = LocalPlayer.Character.HumanoidRootPart.CFrame
                        h = LocalPlayer.Character.HumanoidRootPart.AssemblyLinearVelocity
                    end

                    if plr ~= LocalPlayer then
                        local continue = false
                        if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                            if plr.Character.HumanoidRootPart.Massless then
                                if plr.Character.Humanoid.SeatPart then continue = true end
                            else
                                continue = true
                            end
                        end

                        local smegma = true
                        while smegma and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                              and plr and plr.Character and plr.Character.Parent == Workspace
                              and plr.Character:FindFirstChild("HumanoidRootPart")
                              and plr.Character:FindFirstChild("Humanoid")
                              and plr.Character.Humanoid:GetState() ~= Enum.HumanoidStateType.Dead
                              and continue do

                            if not BlobKillList[plr.UserId] or not blobKillActive then
                                smegma = false
                                break
                            end

                            gotsomeone = true
                            continue = false
                            continue = true

                            local vel = plr.Character.HumanoidRootPart.AssemblyLinearVelocity
                            if vel.Magnitude > 10000 then vel = Vector3.zero end
                            if plr.Character.HumanoidRootPart.CFrame.Position.Magnitude > 1000000 then
                                continue = false
                            end

                            if smegma and continue
                               and LocalPlayer.Character
                               and LocalPlayer.Character:FindFirstChild("Humanoid")
                               and plr.Character.Humanoid:GetState() ~= Enum.HumanoidStateType.Dead
                               and LocalPlayer.Character.Humanoid.SeatPart
                               and LocalPlayer.Character.Humanoid.SeatPart.Parent
                               and LocalPlayer.Character.Humanoid.SeatPart.Parent.Name == "CreatureBlobman" then

                                local blob = LocalPlayer.Character.Humanoid.SeatPart.Parent
                                if (plr.Character.HumanoidRootPart.CFrame.Position
                                    - LocalPlayer.Character.HumanoidRootPart.CFrame.Position
                                    + LocalPlayer.Character.HumanoidRootPart.AssemblyLinearVelocity).Magnitude > 30
                                    and plr.Character.Parent == Workspace then

                                    LocalPlayer.Character.HumanoidRootPart.CFrame =
                                        plr.Character.HumanoidRootPart.CFrame
                                        + (plr.Character.HumanoidRootPart.AssemblyLinearVelocity / math.pi)
                                    LocalPlayer.Character.HumanoidRootPart.AssemblyLinearVelocity =
                                        plr.Character.HumanoidRootPart.AssemblyLinearVelocity

                                    if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                                        if plr.Character:FindFirstChild("Humanoid")
                                           and plr.Character.Humanoid:GetState() ~= Enum.HumanoidStateType.Dead
                                           and blob
                                           and blob:FindFirstChild("RightDetector")
                                           and blob.RightDetector:FindFirstChild("RightWeld")
                                           and blob:FindFirstChild("BlobmanSeatAndOwnerScript")
                                           and blob.BlobmanSeatAndOwnerScript:FindFirstChild("CreatureGrab")
                                           and blob.BlobmanSeatAndOwnerScript:FindFirstChild("CreatureRelease") then

                                            plr.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Dead)
                                            task.wait(0.15)
                                            blob.BlobmanSeatAndOwnerScript.CreatureGrab:FireServer(
                                                blob.RightDetector,
                                                plr.Character.HumanoidRootPart,
                                                blob.RightDetector.RightWeld
                                            )
                                            task.wait(0.1)
                                            blob.BlobmanSeatAndOwnerScript.CreatureRelease:FireServer(
                                                blob.RightDetector.RightWeld,
                                                plr.Character.HumanoidRootPart
                                            )
                                        end
                                    end
                                end
                            elseif continue then
                                if LocalPlayer.Character:FindFirstChild("Humanoid")
                                   and LocalPlayer.Character.Humanoid.SeatPart
                                   and (LocalPlayer.Character.Humanoid.SeatPart.Parent
                                        and LocalPlayer.Character.Humanoid.SeatPart.Name ~= "CreatureBlobman"
                                        or not LocalPlayer.Character.Humanoid.SeatPart.Parent) then
                                    LocalPlayer.Character.Humanoid.Sit = false
                                end

                                local blob = nil
                                local foundblob = false
                                local toys = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
                                if toys then
                                    for _, itm in pairs(toys:GetChildren()) do
                                        if itm.Name == "CreatureBlobman" and itm:FindFirstChild("VehicleSeat") then
                                            foundblob = true
                                            blob = itm
                                        elseif itm.Name == "CreatureBlobman" then
                                            while itm do
                                                R.MenuToys.DestroyToy:FireServer(itm)
                                                task.wait(0.1)
                                            end
                                        end
                                    end
                                end

                                if blob and LocalPlayer.Character
                                   and LocalPlayer.Character:FindFirstChild("Humanoid")
                                   and plr.Character.Humanoid:GetState() ~= Enum.HumanoidStateType.Dead then
                                    blob.VehicleSeat:Sit(LocalPlayer.Character.Humanoid)
                                end

                                if not foundblob then
                                    task.wait(1)
                                    while smegma and not blob do
                                        local toys2 = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
                                        if toys2 and toys2:FindFirstChild("CreatureBlobman") then
                                            blob = toys2.CreatureBlobman
                                        else
                                            task.spawn(function()
                                                R.MenuToys.SpawnToyRemoteFunction:InvokeServer(
                                                    "CreatureBlobman",
                                                    CFrame.new(LocalPlayer.Character.HumanoidRootPart.CFrame.Position)
                                                        + Vector3.new(0, 0, 15),
                                                    Vector3.new(0, 0, 0)
                                                )
                                            end)
                                        end
                                        task.wait()
                                    end
                                end
                            end
                            task.wait(0.15)
                        end

                        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and j then
                            LocalPlayer.Character.HumanoidRootPart.CFrame = j
                            LocalPlayer.Character.HumanoidRootPart.AssemblyLinearVelocity = h
                        end
                    end
                end
            end

            if not gotsomeone then
                local ch = LocalPlayer.Character
                local hu = ch and ch:FindFirstChild("Humanoid")
                if hu and hu.SeatPart and hu.SeatPart.Parent
                   and hu.SeatPart.Parent.Name == "CreatureBlobman" then
                    hu.Sit = false
                end
                task.wait()
                local seatParent = hu and hu.SeatPart and hu.SeatPart.Parent
                if seatParent and seatParent:FindFirstChild("HumanoidRootPart") then
                    seatParent.HumanoidRootPart.CFrame = CFrame.new(0, 1e15, 0)
                end
            end
            task.wait(0.5)
        end
    end

    BlobGroup:AddToggle("BlobKillTarget", {
        Text = "Blob Kill",
        Default = false,
        Callback = function(Value)
            blobKillActive = Value
            local target = GetPlayerFromDisplay(TargetDropdown.Value)

            if Value then
                if not target then
                    blobKillActive = false
                    if Options.BlobKillTarget then Options.BlobKillTarget:SetValue(false) end
                    return
                end
                BlobKillList[target.UserId] = true

                if not blobKillThread or coroutine.status(blobKillThread) == "dead" then
                    blobKillThread = task.spawn(BlobKick)
                end
            else
                if target then BlobKillList[target.UserId] = nil end
                BlobKillList = {}
            end
        end
    })

    -- Blobman Kick All / Kill All 共通サービス
    local hkBlobRunning   = false
    local hkBlob          = nil
    local hkExpectingBlob = false
    local hkFoundBlob     = false
    local hkBringTargets  = {}
    local hkKickTargets   = {}
    local hkKillTargets   = {}
    local hkKickAll       = false
    local hkKillAll       = false

    local function hkIsGrabbed(char)
        if not char then return false end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then return false end
        return hum.SeatPart ~= nil
    end

    local function hkDestroyBlob(blob)
        if blob and blob.Parent then
            pcall(function() ReplicatedStorage.MenuToys.DestroyToy:FireServer(blob) end)
        end
    end

    local function hkBlobService()
        while true do
            hkBlobRunning = false

            for _, plr in pairs(Players:GetPlayers()) do
                if plr == LocalPlayer then continue end

                if hkBringTargets[plr.UserId] and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") and hkIsGrabbed(plr.Character) then
                    if hkBringTargets[plr.UserId] == "none" or hkBringTargets[plr.UserId] == "crip" or not hkBringTargets[plr.UserId] or hkBringTargets[plr.UserId] == "bris" then
                        if hkBringTargets[plr.UserId] == "crip" then
                            local hum = plr.Character:FindFirstChild("Humanoid")
                            if hum then hum.WalkSpeed = 0 end
                        end
                        hkBringTargets[plr.UserId] = nil
                    else
                        local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            hrp.CFrame = hkBringTargets[plr.UserId]
                            hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                        end
                        hkBringTargets[plr.UserId] = nil
                    end
                elseif hkKickTargets[plr.UserId] or hkKillTargets[plr.UserId] or hkBringTargets[plr.UserId] or hkKickAll or hkKillAll then
                    local j, h
                    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                        j = LocalPlayer.Character.HumanoidRootPart.CFrame
                        h = LocalPlayer.Character.HumanoidRootPart.AssemblyLinearVelocity
                    end

                    local hkAction = nil
                    if hkBringTargets[plr.UserId] and hkBringTargets[plr.UserId] ~= "bris" then
                        hkAction = "Bring"
                    elseif hkKillTargets[plr.UserId] or hkBringTargets[plr.UserId] == "bris" then
                        hkAction = "Kill"
                    elseif hkKickTargets[plr.UserId] then
                        hkAction = "Kick"
                    else
                        if hkKickAll and not _G.isWhitelisted(plr) then hkAction = "Kick" end
                        if hkKillAll and not _G.isWhitelisted(plr) then hkAction = "Kill" end
                    end

                    if plr ~= LocalPlayer and hkAction then
                        local continue = false
                        if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                            if plr.Character.HumanoidRootPart.Massless then
                                if plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.SeatPart then continue = true end
                            else
                                continue = true
                            end
                        end

                        local hkActive = true
                        while hkActive and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                              and plr and plr.Character and (hkAction == "Kick" or hkAction == "Bring" or hkAction == "Kill")
                              and plr.Character:FindFirstChild("HumanoidRootPart")
                              and plr.Character.HumanoidRootPart.CFrame.Position.Magnitude < 1000000
                              and plr.Character:FindFirstChild("Humanoid")
                              and plr.Character.Humanoid:GetState() ~= Enum.HumanoidStateType.Dead
                              and continue do

                            if not hkKickAll and not hkKillAll and not hkKickTargets[plr.UserId] and not hkKillTargets[plr.UserId] and not hkBringTargets[plr.UserId] then
                                hkActive = false
                            elseif _G.isWhitelisted(plr) then
                                hkActive = false
                            end

                            hkBlobRunning = true
                            continue = true

                            local vel = plr.Character.HumanoidRootPart.AssemblyLinearVelocity
                            if vel.Magnitude > 10000 then vel = Vector3.zero end

                            if hkActive and continue
                               and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
                               and plr.Character.Humanoid:GetState() ~= Enum.HumanoidStateType.Dead
                               and LocalPlayer.Character.Humanoid.SeatPart
                               and LocalPlayer.Character.Humanoid.SeatPart.Parent
                               and LocalPlayer.Character.Humanoid.SeatPart.Parent.Name == "CreatureBlobman" then

                                hkExpectingBlob = true
                                hkBlob = LocalPlayer.Character.Humanoid.SeatPart.Parent

                                if hkBlob:FindFirstChild("HumanoidCreature") then
                                    hkBlob.HumanoidCreature.PlatformStand = true
                                end

                                local rightDetector   = hkBlob:FindFirstChild("RightDetector")
                                local rightWeld       = rightDetector and rightDetector:FindFirstChild("RightWeld")
                                local scriptObj       = hkBlob:FindFirstChild("BlobmanSeatAndOwnerScript")
                                local creatureGrab    = scriptObj and scriptObj:FindFirstChild("CreatureGrab")
                                local creatureRelease = scriptObj and scriptObj:FindFirstChild("CreatureRelease")
                                local creatureDrop    = scriptObj and scriptObj:FindFirstChild("CreatureDrop")

                                if rightDetector and rightWeld and creatureGrab and creatureRelease then
                                    local plrHRP = plr.Character:FindFirstChild("HumanoidRootPart")
                                    if plrHRP then
                                        LocalPlayer.Character.HumanoidRootPart.CFrame =
                                            (plrHRP.CFrame * CFrame.new(0, -20, 10)) + (plrHRP.AssemblyLinearVelocity / math.pi)
                                        LocalPlayer.Character.HumanoidRootPart.AssemblyLinearVelocity = plrHRP.AssemblyLinearVelocity

                                        if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                                            if hkAction == "Bring" then
                                                local plrHum = plr.Character:FindFirstChild("Humanoid")
                                                if plrHum and plrHum.Health ~= 0 and hkBlob then
                                                    if hkIsGrabbed(plr.Character) then
                                                        local target = hkBringTargets[plr.UserId]
                                                        if target == "none" or target == "crip" or not target then
                                                            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                                                            if hrp then
                                                                hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                                                                if target == "crip" then plrHum.WalkSpeed = 0 end
                                                            end
                                                            hkBringTargets[plr.UserId] = nil
                                                        else
                                                            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                                                            if hrp then
                                                                hrp.CFrame = target
                                                                hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                                                            end
                                                            hkBringTargets[plr.UserId] = nil
                                                        end
                                                    else
                                                        creatureGrab:FireServer(rightDetector, plrHRP, rightWeld)
                                                        creatureRelease:FireServer(rightWeld, plrHRP)
                                                    end
                                                end
                                            elseif hkAction == "Kick" then
                                                if plr.Character.Parent == workspace then
                                                    local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                                                    if hrp then
                                                        ReplicatedStorage.GrabEvents.SetNetworkOwner:FireServer(hrp, hrp.CFrame)
                                                        hrp.AssemblyLinearVelocity = Vector3.new(0, 1E10, 0)
                                                        ReplicatedStorage.GrabEvents.DestroyGrabLine:FireServer(hrp)
                                                        local myHRP = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                                                        creatureGrab:FireServer(rightDetector, hrp, rightWeld)
                                                        if myHRP then creatureGrab:FireServer(rightDetector, myHRP, rightWeld) end
                                                        creatureDrop:FireServer(rightWeld, hrp)
                                                    end
                                                else
                                                    hkBringTargets[plr.UserId] = CFrame.new(-73, -6, -265.5)
                                                    hkActive = false
                                                end
                                            elseif hkAction == "Kill" then
                                                local plrHum = plr.Character:FindFirstChild("Humanoid")
                                                if plrHum and plrHum.Health ~= 0 and hkBlob then
                                                    if hkBringTargets[plr.UserId] == "bris" then hkBringTargets[plr.UserId] = nil end
                                                    plrHum:ChangeState(Enum.HumanoidStateType.Dead)
                                                    local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                                                    if hrp then
                                                        creatureGrab:FireServer(rightDetector, hrp, rightWeld)
                                                        creatureRelease:FireServer(rightWeld, hrp)
                                                    end
                                                end
                                            end
                                        end
                                    end
                                else
                                    local toysFolder = workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
                                    if toysFolder then
                                        local blob = toysFolder:FindFirstChild("CreatureBlobman")
                                        if blob then hkDestroyBlob(blob) end
                                    end
                                end
                            elseif continue then
                                hkExpectingBlob = true
                                local playerHum = LocalPlayer.Character:FindFirstChild("Humanoid")
                                if playerHum and playerHum.SeatPart and (not playerHum.SeatPart.Parent or playerHum.SeatPart.Parent.Name ~= "CreatureBlobman") then
                                    playerHum.Sit = false
                                end

                                if hkBlob and hkBlob:FindFirstChild("VehicleSeat") then
                                    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid:GetState() ~= Enum.HumanoidStateType.Dead then
                                        hkBlob.VehicleSeat:Sit(LocalPlayer.Character.Humanoid)
                                    end
                                else
                                    hkFoundBlob = false
                                    hkBlob = nil
                                    local toysFolder = workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
                                    if toysFolder then
                                        for _, itm in pairs(toysFolder:GetChildren()) do
                                            if itm.Name == "CreatureBlobman" and itm:FindFirstChild("VehicleSeat") then
                                                local rd = itm:FindFirstChild("RightDetector")
                                                local rw = rd and rd:FindFirstChild("RightWeld")
                                                if rd and rw then hkFoundBlob = true; hkBlob = itm
                                                else hkDestroyBlob(itm) end
                                            elseif itm.Name == "CreatureBlobman" then
                                                hkDestroyBlob(itm); task.wait(0.1)
                                            end
                                        end
                                    end

                                    if hkBlob and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid:GetState() ~= Enum.HumanoidStateType.Dead then
                                        hkBlob.VehicleSeat:Sit(LocalPlayer.Character.Humanoid)
                                    end

                                    if not hkFoundBlob then
                                        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                                        if hrp then
                                            if LocalPlayer.Character.Parent ~= workspace then
                                                hrp.CFrame = CFrame.new(0, -10, 0)
                                                hrp.AssemblyLinearVelocity = Vector3.zero
                                            end
                                            while hkActive and not hkBlob do
                                                if not hkKickAll and not hkKillAll and not hkKickTargets[plr.UserId] and not hkKillTargets[plr.UserId] and not hkBringTargets[plr.UserId] then
                                                    hkActive = false
                                                elseif _G.isWhitelisted(plr) then
                                                    hkActive = false
                                                end

                                                local toysFolder2 = workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
                                                if toysFolder2 then
                                                    local blob = toysFolder2:FindFirstChild("CreatureBlobman")
                                                    if blob then
                                                        local rd = blob:FindFirstChild("RightDetector")
                                                        local rw = rd and rd:FindFirstChild("RightWeld")
                                                        if rd and rw then hkBlob = blob
                                                        else hkDestroyBlob(blob) end
                                                    end
                                                end

                                                if not hkBlob then
                                                    task.spawn(function()
                                                        pcall(function()
                                                            ReplicatedStorage.MenuToys.SpawnToyRemoteFunction:InvokeServer(
                                                                "CreatureBlobman",
                                                                CFrame.new(LocalPlayer.Character.HumanoidRootPart.CFrame.Position) + Vector3.new(0, 0, 15),
                                                                Vector3.new(0, 0, 0)
                                                            )
                                                        end)
                                                    end)
                                                end
                                                task.wait()
                                            end
                                        end
                                    end
                                end
                            end
                            task.wait()
                        end
                    end

                    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                        LocalPlayer.Character.HumanoidRootPart.CFrame = j
                        LocalPlayer.Character.HumanoidRootPart.AssemblyLinearVelocity = h
                    end
                end
            end

            if not hkBlobRunning and hkBlob then
                local ch = LocalPlayer.Character
                local hu = ch and ch:FindFirstChild("Humanoid")
                if hu and hu.SeatPart and hu.SeatPart.Parent == hkBlob then hu.Sit = false end
                task.wait()
                if hkBlob and hkBlob:FindFirstChild("HumanoidRootPart") then
                    hkBlob.HumanoidRootPart.CFrame = CFrame.new(0, 1e15, 0)
                end
            end
            hkExpectingBlob = false
            task.wait()
        end
    end

    task.spawn(hkBlobService)

    BlobGroup:AddToggle("BlobKickAll", {
        Text = "Blobman Kick All",
        Default = false,
        Callback = function(Value) hkKickAll = Value end
    })

    BlobGroup:AddToggle("BlobKillAll", {
        Text = "Blobman Kill All",
        Default = false,
        Callback = function(Value) hkKillAll = Value end
    })
end

-- Server Lag
local TargetLagGroup = Tabs.Target:AddRightGroupbox("Server Lag", "zap")
TargetLagGroup:AddSlider("LinesAmount", { Text = "Lines Amount", Default = 5, Min = 1, Max = 10, Rounding = 0, Compact = true, Callback = function(v) LagState.LinesAmount = v end })
TargetLagGroup:AddToggle("LineLag", { Text = "Line Lag", Default = false, Callback = function(v) if v then StartLineLag() else StopLineLag() end end })
TargetLagGroup:AddDivider()
TargetLagGroup:AddInput("PacketPrefix", { Text = "Packet Prefix", Default = "LEVIUS | ", Finished = false, ClearTextOnFocus = false, Callback = function(v) LagState.PacketPrefix = v end })
TargetLagGroup:AddSlider("PacketMultipler", { Text = "Packet Amount", Default = 50000, Min = 1000, Max = 100000, Rounding = 0, Compact = true, Callback = function(v) LagState.PacketMultipler = v end })
TargetLagGroup:AddSlider("PacketInterval", { Text = "Send Interval", Default = 1, Min = 0.01, Max = 1, Rounding = 2, Compact = true, Callback = function(v) LagState.PacketInterval = v end })
TargetLagGroup:AddToggle("AntiDetect", { Text = "Anti Detect", Default = false, Callback = function(v) LagState.AntiDetect = v end })
TargetLagGroup:AddToggle("PacketLag", { Text = "Packet Lag", Default = false, Callback = function(v) if v then StartPacketLag() else StopPacketLag() end end })
TargetLagGroup:AddButton({ Text = "Send One Packet", Func = function() SendOnePacket() end })
TargetLagGroup:AddDivider()
TargetLagGroup:AddDropdown("KickAllHeight", { Text = "Kick all Height", Values = { "Spawn", "Heaven" }, Default = "Spawn", Callback = function(v) KickAllState.Height = v end })
TargetLagGroup:AddToggle("KickAllWhitelist", { Text = "Whitelist Friends", Default = false, Callback = function(v) KickAllState.Whitelist = v end })
TargetLagGroup:AddButton({ Text = "Kick all (No blob)", Func = function() ExecuteKickAllNoBlob() end })

-- =====================================================
-- Defense Tab
-- =====================================================
local DefenseGroup = Tabs.Defense:AddLeftGroupbox("Defense", "shield")
local GucciGroup = Tabs.Defense:AddRightGroupbox("Gucci", "shield-plus")
local CounterGroup = Tabs.Defense:AddLeftGroupbox("Counter Attack", "airplay")
local AntiKickGroup = Tabs.Defense:AddRightGroupbox("Anti Kick", "pickaxe")

DefenseGroup:AddDropdown("Nile_AntiGrabMode", { Text = "Anti Grab Mode", Values = {"Ragdoll", "Tractor Escape", "No Ragdoll"}, Default = "Ragdoll", Callback = function(v) AntiState.AntiGrabMode = v end })
DefenseGroup:AddToggle("Nile_AntiGrab", { Text = "Anti Grab", Default = false, Callback = function(v) AntiState.AntiGrab = v; if v then StartAntiGrab() end end })
DefenseGroup:AddToggle("Nile_AntiBlob", { Text = "Anti Blob", Default = false, Callback = function(v) AntiState.AntiBlob = v; if v then StartAntiBlob() end end })
DefenseGroup:AddToggle("Nile_AntiBurn", { Text = "Anti Burn", Default = false, Callback = function(v) AntiState.AntiBurn = v; if v then StartAntiBurn() end end })
DefenseGroup:AddToggle("Nile_AntiExplode", { Text = "Anti Explode", Default = false, Callback = function(v) AntiState.AntiExplode = v end })
DefenseGroup:AddToggle("Nile_AntiSnowball", { Text = "Anti Snowball", Default = false, Callback = function(v) AntiState.AntiSnowball = v; if v then StartAntiSnowball() end end })
DefenseGroup:AddToggle("Nile_AntiVoid", { Text = "Anti Void", Default = false, Callback = function(v) AntiState.AntiVoid = v; StartAntiVoid() end })
DefenseGroup:AddToggle("Nile_AntiPaint", { Text = "Anti Paint/Sticky", Default = false, Callback = function(v) AntiState.AntiPaint = v; StartAntiPaint() end })
DefenseGroup:AddToggle("Nile_AntiStickyWD", { Text = "Anti Sticky (WD)", Default = false, Callback = function(v) AntiState.AntiStickyWD = v; if v then StartAntiStickyWD() end end })
DefenseGroup:AddToggle("Nile_AntiBanana", { Text = "Anti Banana", Default = false, Callback = function(v) AntiState.AntiBanana = v; if v then StartAntiBanana() end end })
DefenseGroup:AddToggle("Nile_AntiLag", { Text = "Anti Lag", Default = false, Callback = function(v) AntiState.AntiLag = v; StartAntiLag() end })
DefenseGroup:AddToggle("Nile_AntiNetwork", { Text = "Anti Network", Default = false, Callback = function(v) AntiState.AntiNetwork = v; if v then StartAntiNetwork() end end })
DefenseGroup:AddToggle("Nile_LoopTP", { Text = "Loop TP (Random)", Default = false, Callback = function(v) AntiState.LoopTP = v; if v then StartLoopTP() end end })

AntiKickGroup:AddToggle("Nile_AntiKick", { Text = "Anti Kick", Default = false, Callback = function(v) AntiState.AntiKick = v; if v then StartAntiKick() end end })
AntiKickGroup:AddDivider("Anti Kick Settings")
AntiKickGroup:AddSlider("AKRotationX", { Text = "Rotation X", Default = 90, Min = -360, Max = 360, Rounding = 0, Compact = true, Callback = function(v) AntiState.AntiKickRotationX = v end })
AntiKickGroup:AddSlider("AKRotationY", { Text = "Rotation Y", Default = 111, Min = -360, Max = 360, Rounding = 0, Compact = true, Callback = function(v) AntiState.AntiKickRotationY = v end })
AntiKickGroup:AddSlider("AKRotationZ", { Text = "Rotation Z", Default = 0, Min = -360, Max = 360, Rounding = 0, Compact = true, Callback = function(v) AntiState.AntiKickRotationZ = v end })

GucciGroup:AddDropdown("Nile_GucciMethod", { Text = "Gucci Method", Values = {"Blobman", "Tractor [Invisible]"}, Default = "Blobman", Callback = function(v) AntiState.GucciMethod = v end })
GucciGroup:AddToggle("Nile_Gucci", { Text = "Gucci", Default = false, Callback = function(v) AntiState.Gucci = v; if v then StartGucci() end end })

CounterGroup:AddDropdown("Nile_CounterMethod", { Text = "Method", Values = {"Kill", "Void", "Kick", "Delete Limbs", "Fling", "Teleport to Spawn", "Anchor"}, Default = "Kill", Callback = function(v) AntiState.CounterMethod = v end })
CounterGroup:AddToggle("Nile_CounterAttack", { Text = "Counter Attack", Default = false, Callback = function(v) AntiState.CounterAttack = v; if v then StartCounterAttack() end end })

-- =====================================================
-- Visual Tab (ESP + 3rd Person + Watermark + AntiKickESP)
-- =====================================================
local ESPGroup = Tabs.Visual:AddLeftGroupbox("ESP", "eye")
local ThirdPersonGroup = Tabs.Visual:AddRightGroupbox("3rd Person", "camera")
local VisualMiscGroup = Tabs.Visual:AddLeftGroupbox("Misc", "settings")

-- PCLD ESP
local PCLDESPEnabled = false
local PCLDColor = Color3.fromRGB(150, 50, 255)
local TransparencyPCLD = 0.5
local SelectionBoxEnabled = true
local SelectionBoxColor = Color3.fromRGB(150, 50, 255)

local function UpdatePCLD(parent)
    if parent.Name ~= "PlayerCharacterLocationDetector" then return end
    task.spawn(function()
        if parent.Position == Vector3.zero then
            while true do
                task.wait()
                if parent and parent.Position ~= Vector3.zero then break end
            end
        end
        local clonedPCLD = parent:FindFirstChild("ClonedPCLD")
        if PCLDESPEnabled and not clonedPCLD then
            clonedPCLD = parent:Clone()
            clonedPCLD.Name = "ClonedPCLD"
            clonedPCLD.Material = Enum.Material.Neon
            clonedPCLD.Transparency = 1
            clonedPCLD.Parent = parent
            parent:GetPropertyChangedSignal("CFrame"):Connect(function()
                if clonedPCLD and clonedPCLD.Parent then
                    TweenService:Create(clonedPCLD, TweenInfo.new(0.15, Enum.EasingStyle.Linear), { CFrame = parent.CFrame }):Play()
                end
            end)
        end
        if clonedPCLD then
            if PCLDESPEnabled then
                clonedPCLD.Transparency = TransparencyPCLD
                clonedPCLD.Color = PCLDColor
                clonedPCLD.Material = Enum.Material.SmoothPlastic
                local sb = clonedPCLD:FindFirstChild("SelectionBox")
                if not sb then
                    sb = Instance.new("SelectionBox")
                    sb.Adornee = clonedPCLD
                    sb.Parent = clonedPCLD
                end
                sb.Color3 = SelectionBoxColor
                sb.LineThickness = 0.05
                sb.SurfaceTransparency = 0.75
                sb.SurfaceColor3 = PCLDColor
            else
                clonedPCLD.Transparency = 1
                local sb = clonedPCLD:FindFirstChild("SelectionBox")
                if sb then sb:Destroy() end
            end
        end
    end)
end

local function UpdateAllPCLD()
    for _, v in Workspace:GetChildren() do
        UpdatePCLD(v)
    end
end

Workspace.ChildAdded:Connect(function(child)
    if child.Name == "PlayerCharacterLocationDetector" then
        UpdatePCLD(child)
    end
end)

ESPGroup:AddToggle("PLCD", { Text = "PCLD ESP", Default = false, Callback = function(v)
    PCLDESPEnabled = v
    UpdateAllPCLD()
    if not v then
        for _, part in Workspace:GetChildren() do
            if part.Name == "PlayerCharacterLocationDetector" then
                local clone = part:FindFirstChild("ClonedPCLD")
                if clone then clone:Destroy() end
            end
        end
    end
end })
ESPGroup:AddColorPicker("PCLDColor", { Default = Color3.fromRGB(150, 50, 255), Callback = function(v) PCLDColor = v; UpdateAllPCLD() end })
ESPGroup:AddToggle("PCLDSelectionBox", { Text = "Box Frame", Default = true, Callback = function(v) SelectionBoxEnabled = v; UpdateAllPCLD() end })
ESPGroup:AddColorPicker("SelectionBoxColor", { Default = Color3.fromRGB(150, 50, 255), Callback = function(v) SelectionBoxColor = v; UpdateAllPCLD() end })
ESPGroup:AddSlider("PLCDTransparency", { Text = "Transparency", Default = 0.5, Min = 0, Max = 1, Rounding = 2, Compact = true, Callback = function(v) TransparencyPCLD = v; UpdateAllPCLD() end })

-- Anti Kick ESP
local AntiKickESPEnabled = false
local YourAntiKickColor = Color3.fromRGB(0, 255, 0)
local OtherAntiKickColor = Color3.fromRGB(255, 0, 0)

local function UpdateAntiKickESP()
    task.spawn(function()
        while AntiKickESPEnabled do
            task.wait(0.5)
            for _, player in ipairs(Players:GetPlayers()) do
                local folder = Workspace:FindFirstChild(player.Name .. "SpawnedInToys")
                if folder then
                    for _, toy in ipairs(folder:GetChildren()) do
                        if toy.Name == "AntiKick" or toy:FindFirstChild("StickyPart") then
                            local hl = toy:FindFirstChild("AntiKickESP_Highlight")
                            if not hl then
                                hl = Instance.new("Highlight", toy)
                                hl.Name = "AntiKickESP_Highlight"
                            end
                            hl.FillColor = (player == LocalPlayer) and YourAntiKickColor or OtherAntiKickColor
                            hl.OutlineColor = Color3.new(1, 1, 1)
                            hl.FillTransparency = 0.5
                            hl.OutlineTransparency = 0
                        end
                    end
                end
            end
        end
    end)
end

ESPGroup:AddToggle("AntiKickESP", { Text = "Anti Kick ESP", Default = false, Callback = function(v) AntiKickESPEnabled = v; if v then UpdateAntiKickESP() end end })
ESPGroup:AddColorPicker("YourAKColor", { Default = Color3.fromRGB(0, 255, 0), Callback = function(v) YourAntiKickColor = v end })
ESPGroup:AddColorPicker("OtherAKColor", { Default = Color3.fromRGB(255, 0, 0), Callback = function(v) OtherAntiKickColor = v end })

VisualMiscGroup:AddToggle("WatermarkToggle", { Text = "Show Watermark", Default = true, Callback = function(v) Watermark:SetVisible(v) end })

-- 三人称
local ThirdPersonActive = false
local ThirdPersonConn = nil
ThirdPersonGroup:AddToggle("ThirdPerson", { Text = "Third Person", Default = false, Callback = function(v)
    ThirdPersonActive = v
    if v then
        LocalPlayer.CameraMode = Enum.CameraMode.Classic
        LocalPlayer.CameraMaxZoomDistance = 128
        LocalPlayer.CameraMinZoomDistance = 0.5
        ThirdPersonConn = RunService.RenderStepped:Connect(function()
            local c = LocalPlayer.Character
            local hum = c and c:FindFirstChildOfClass("Humanoid")
            local cam = Workspace.CurrentCamera
            if hum and cam then
                cam.CameraSubject = hum
                if c:FindFirstChild("Head") then
                    c.Head.Transparency = 0
                    for _, p in c:GetChildren() do
                        if p:IsA("Accessory") and p.Name ~= "TypingKeyboardMyWorld" then p.Handle.Transparency = 0 end
                        if p:IsA("Part") and p.Name ~= "HumanoidRootPart" and p.Name ~= "CamPart" then p.Transparency = 0 end
                    end
                end
            end
        end)
    else
        if ThirdPersonConn then ThirdPersonConn:Disconnect(); ThirdPersonConn = nil end
        LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
    end
end })

-- =====================================================
-- Init
-- =====================================================
Library:Init()