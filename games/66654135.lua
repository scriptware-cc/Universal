-- open scr bc why not
if getgenv and getgenv().ScriptwareRunning then
    if getgenv().ScriptwareUnload then
        pcall(getgenv().ScriptwareUnload)
    end
end
if getgenv then
    getgenv().ScriptwareRunning = true
end

local cloneref = (cloneref or clonereference or function(instance: any) return instance end)
local Players = cloneref(game:GetService("Players"))
local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local TweenService = cloneref(game:GetService("TweenService"))
local VirtualInputManager = cloneref(game:GetService("VirtualInputManager"))
local InsertService = cloneref(game:GetService("InsertService"))
local Debris = cloneref(game:GetService("Debris"))
local CoreGui = cloneref(game:GetService("CoreGui"))
local GuiService = cloneref(game:GetService("GuiService"))
local Lighting = cloneref(game:GetService("Lighting"))
local HttpService = cloneref(game:GetService("HttpService"))
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Mouse = LocalPlayer:GetMouse()

local Hub = {
    Running = true,
    Unloaded = false,
    Connections = {},
    Drawings = {},
    Folders = {},

    State = {
        RolesData = {},
        MurdererName = nil,
        SheriffName = nil,
        HeroName = nil,
        RemotesHooked = false,

        AutoShootActive = false,
        ShootSessionCounter = 0,
        LastShotTime = 0,
        LastTrailToken = nil,
        WallShotActive = false,
        WallShotSession = 0,
        LastTriggerBotTime = 0,

        IsFlinging = false,
        OldFlingPos = nil,
        OriginalFPDH = nil,

        FlyActive = false,
        FlyAnimTrack = nil,
        FlyBodyVelocity = nil,
        FlyBodyGyro = nil,

        EspHighlights = {},
        EspBoxes = {},
        EspNames = {},
        GunEspCache = {},
        DroppedGuns = {},
        PlayerMenuFrames = {},

        PlayerChamsFolder = nil,
        PartBackups = {},
        WeaponBackups = {},
        ChamsHighlights = {},
        WeaponHighlights = {},
        ChamsDescendantConn = nil,
        ChamsToolAddedConn = nil,
        ChamsToolRemovedConn = nil,
        ChamsRefreshToken = 0,

        CurrentSkyInstance = nil,
        CurrentAtmosphereInstance = nil,
        CrosshairWatcher = nil,
        CrosshairIcon = "",
        ActiveAuras = {},
        LastJumpCircleTime = 0,

        FarmCoinsThisRound = 0,
        FarmRoundMax = 50,
        FarmSessionCoins = 0,
        FarmTarget = nil,
        FarmContainers = {},
        LastContainerScan = 0,
        LastCoinSyncTime = 0,

        ActiveEmoteKey = nil,
        ActiveEmoteTrack = nil,
        CustomAvatarActive = false,
        AvatarBackupFolder = nil,
        ActivePetModel = nil,
        ActivePetType = nil,
        DeathNoteGui = nil,

        KeybindListActive = false,
        KeybindListFrame = nil,
        FpsBannerFrame = nil,
        PingBannerFrame = nil,
        FpsCounter = 0,
        FpsLastUpdate = tick(),
        CurrentFps = 60,
    },

    Assets = {
        FlyAnimation = "rbxassetid://185997187244500",
        Skyboxes = {
            Pink = 12635340429,
            PinkIshak = 106301897120310,
            Night = 10610570551,
            Sunset = 18763720423,
            Tropical = 93465206119408,
            RedNight = 105587979946220,
        },
        Atmospheres = {
            Pink = { Color = Color3.fromRGB(255, 185, 215), Decay = Color3.fromRGB(255, 140, 180), Glare = 0.1, Haze = 0.8 },
            PinkIshak = { Color = Color3.fromRGB(255, 160, 200), Decay = Color3.fromRGB(240, 120, 160), Glare = 0.15, Haze = 0.9 },
            Night = { Color = Color3.fromRGB(55, 65, 115), Decay = Color3.fromRGB(30, 35, 70), Glare = 0.05, Haze = 0.6 },
            Sunset = { Color = Color3.fromRGB(255, 145, 85), Decay = Color3.fromRGB(220, 80, 40), Glare = 0.2, Haze = 1.0 },
            Tropical = { Color = Color3.fromRGB(120, 220, 255), Decay = Color3.fromRGB(60, 160, 230), Glare = 0.12, Haze = 0.9 },
            RedNight = { Color = Color3.fromRGB(120, 25, 35), Decay = Color3.fromRGB(70, 10, 15), Glare = 0.1, Haze = 0.85 },
        },
        Crosshairs = {
            ["Love Cursor"] = "11726322336",
            ["Anime Cursor"] = "2207556771",
            ["Tyanka Cursor"] = "6828124952",
            ["Anime Love Cursor"] = "5446957620",
            ["Tyanka Cursor 2"] = "97196679470262",
            ["Pixel Cursor"] = "973819997",
            ["Default Dot"] = "417446600",
        },
        Auras = {
            WingsAura = { assetId = 90816193741219, scale = 0.34 },
            StarrBallAura = { assetId = 108484995254710, scale = 0.34 },
            RedAura = { assetId = 81562119173687, scale = 0.34 },
        },
        Emotes = {
            FortniteGriddy = { id = 124285036925320, name = "Fortnite Griddy" },
            FortniteTrollDance = { id = 87560149954505, name = "Fortnite Troll Dance" },
            KotoNaiDance = { id = 91927498467600, name = "Koto Nai Dance" },
            TornadoEmote = { id = 95466351204687, name = "Tornado" },
        },

        SkinAssetIds = {
            RonaldoSkin = { Shirt = "rbxassetid://0", Pants = "rbxassetid://0", Accessories = {} },
            RonaldoEmote = { Animation = "rbxassetid://0" },
            ElEtoYa = { Shirt = "rbxassetid://0", Pants = "rbxassetid://0", Accessories = {} },
            LightYagami = { Shirt = "rbxassetid://0", Pants = "rbxassetid://0", Face = "rbxassetid://0", Accessories = {} },
        }
    },

    RoleColors = {
        Murderer = Color3.fromRGB(255, 59, 78),
        Sheriff = Color3.fromRGB(59, 130, 246),
        Hero = Color3.fromRGB(96, 165, 250),
        Innocent = Color3.fromRGB(46, 204, 94),
        Dead = Color3.fromRGB(138, 143, 152),
    },

    ExecutorProfiles = {
        { keys = { "delta" }, id = "delta", name = "Delta", platform = "Mobile", gui = 70, hud = 74, probe = function() return _G.Delta or _G.DeltaExecutor end },
        { keys = { "arceusx", "arceus", "arceusxneo" }, id = "arceusx", name = "Arceus X", platform = "Mobile", gui = 72, hud = 76, probe = function() return _G.ArceusX or _G.Arceus end },
        { keys = { "codex" }, id = "codex", name = "Codex", platform = "Mobile", gui = 72, hud = 76, probe = function() return _G.Codex or _G.CodexExploit end },
        { keys = { "krnlmobile", "krnlios" }, id = "krnlmobile", name = "Krnl Mobile", platform = "Mobile", gui = 74, hud = 78, probe = function() return _G.KRNL_MOBILE end },
        { keys = { "fluxusmobile", "fluxusios" }, id = "fluxusmobile", name = "Fluxus Mobile", platform = "Mobile", gui = 74, hud = 78 },
        { keys = { "evonmobile", "evon" }, id = "evonmobile", name = "Evon", platform = "Mobile", gui = 73, hud = 77, probe = function() return _G.Evon end },
        { keys = { "hydrogen" }, id = "hydrogen", name = "Hydrogen", platform = "Mobile", gui = 73, hud = 77, probe = function() return _G.Hydrogen end },
        { keys = { "appleware" }, id = "appleware", name = "Appleware", platform = "Mobile", gui = 72, hud = 76 },
        { keys = { "xenomobile" }, id = "xenomobile", name = "Xeno Mobile", platform = "Mobile", gui = 74, hud = 78 },
        { keys = { "ronix" }, id = "ronix", name = "Ronix", platform = "Mobile", gui = 73, hud = 77 },
        { keys = { "crypticmobile" }, id = "crypticmobile", name = "Cryptic Mobile", platform = "Mobile", gui = 73, hud = 77 },
        { keys = { "iosfreemium", "iflux" }, id = "iosfreemium", name = "iOS Freemium", platform = "Mobile", gui = 72, hud = 76 },
        { keys = { "synapse", "synapsex" }, id = "synapse", name = "Synapse X", platform = "PC", gui = 100, hud = 100, probe = function() return syn end },
        { keys = { "scriptware", "sw" }, id = "scriptware", name = "Script-Ware", platform = "PC", gui = 100, hud = 100, probe = function() return _G.SW_LOADED or _G.scriptware end },
        { keys = { "krnl" }, id = "krnl", name = "Krnl", platform = "PC", gui = 100, hud = 100, probe = function() return KRNL_LOADED or _G.krnl end },
        { keys = { "fluxus" }, id = "fluxus", name = "Fluxus", platform = "PC", gui = 98, hud = 100, probe = function() return fluxus or _G.Fluxus end },
        { keys = { "solara" }, id = "solara", name = "Solara", platform = "PC", gui = 98, hud = 100, probe = function() return _G.Solara end },
        { keys = { "wave" }, id = "wave", name = "Wave", platform = "PC", gui = 100, hud = 100, probe = function() return _G.WaveLoaded or _G.wave end },
        { keys = { "electron" }, id = "electron", name = "Electron", platform = "PC", gui = 100, hud = 100, probe = function() return _G.Electron end },
        { keys = { "oxygen" }, id = "oxygen", name = "Oxygen U", platform = "PC", gui = 100, hud = 100, probe = function() return _G.Oxygen end },
        { keys = { "vega" }, id = "vega", name = "Vega X", platform = "PC", gui = 98, hud = 100 },
        { keys = { "jjsploit" }, id = "jjsploit", name = "JJSploit", platform = "PC", gui = 96, hud = 98 },
        { keys = { "comet" }, id = "comet", name = "Comet", platform = "PC", gui = 98, hud = 100, probe = function() return _G.Comet end },
        { keys = { "xeno" }, id = "xeno", name = "Xeno", platform = "PC", gui = 98, hud = 100, probe = function() return _G.Xeno end },
        { keys = { "potassium" }, id = "potassium", name = "Potassium", platform = "PC", gui = 100, hud = 100, probe = function() return _G.Potassium end },
        { keys = { "seliware" }, id = "seliware", name = "Seliware", platform = "PC", gui = 100, hud = 100 },
        { keys = { "cryptic" }, id = "cryptic", name = "Cryptic", platform = "PC", gui = 98, hud = 100 },
        { keys = { "nihon" }, id = "nihon", name = "Nihon", platform = "PC", gui = 98, hud = 100 },
        { keys = { "trigon" }, id = "trigon", name = "Trigon", platform = "PC", gui = 98, hud = 100, probe = function() return _G.Trigon end },
        { keys = { "evon" }, id = "evon", name = "Evon", platform = "PC", gui = 98, hud = 100 },
        { keys = { "celery" }, id = "celery", name = "Celery", platform = "PC", gui = 98, hud = 100 },
        { keys = { "macsploit" }, id = "macsploit", name = "MacSploit", platform = "PC", gui = 100, hud = 100, probe = function() return _G.MacSploit end },
        { keys = { "sirhurt" }, id = "sirhurt", name = "SirHurt", platform = "PC", gui = 100, hud = 100 },
        { keys = { "bunni" }, id = "bunni", name = "Bunni", platform = "PC", gui = 98, hud = 100 },
        { keys = { "horizon" }, id = "horizon", name = "Horizon", platform = "PC", gui = 98, hud = 100 },
    }
}

local function GetOrCreateFolder(name: string): Folder
    local folder = workspace:FindFirstChild(name)
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = name
        folder.Parent = workspace
    end
    table.insert(Hub.Folders, folder)
    return folder
end

local BulletTrailsFolder = GetOrCreateFolder("ScriptwareBulletTrails")
local JumpCirclesFolder = GetOrCreateFolder("ScriptwareJumpCircles")

local function GetGuiParent()
    local ok, res = pcall(function()
        return (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")
    end)
    return (ok and res) or CoreGui
end

local PlayerMenusFolder = Instance.new("Folder")
PlayerMenusFolder.Name = "ScriptwarePlayerMenus"
pcall(function()
    PlayerMenusFolder.Parent = GetGuiParent()
end)
table.insert(Hub.Folders, PlayerMenusFolder)

local ChamsFolder = Instance.new("Folder")
ChamsFolder.Name = "ScriptwarePlayerChams"
pcall(function()
    ChamsFolder.Parent = GetGuiParent()
end)
Hub.State.PlayerChamsFolder = ChamsFolder
table.insert(Hub.Folders, ChamsFolder)

function Hub:DetectExecutor()
    local rawName = "Unknown"
    local rawVer = ""
    pcall(function()
        if identifyexecutor then
            local n, v = identifyexecutor()
            if n then rawName = tostring(n) end
            if v then rawVer = tostring(v) end
        elseif getexecutorname then
            rawName = tostring(getexecutorname())
        end
    end)

    local cleanName = string.lower(string.gsub(rawName, "[%s_%-%.%(%)]+", ""))
    local isMobileTouch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

    for _, profile in ipairs(Hub.ExecutorProfiles) do
        for _, key in ipairs(profile.keys) do
            if cleanName == key or string.find(cleanName, key, 1, true) then
                return {
                    name = profile.name,
                    platform = profile.platform,
                    version = rawVer,
                    guiScale = profile.gui,
                    hudScale = profile.hud,
                }
            end
        end
        if profile.probe then
            local ok, res = pcall(profile.probe)
            if ok and res then
                return {
                    name = profile.name,
                    platform = profile.platform,
                    version = rawVer,
                    guiScale = profile.gui,
                    hudScale = profile.hud,
                }
            end
        end
    end

    local defPlatform = isMobileTouch and "Mobile" or "PC"
    return {
        name = rawName,
        platform = defPlatform,
        version = rawVer,
        guiScale = isMobileTouch and 72 or 100,
        hudScale = isMobileTouch and 76 or 100,
    }
end

local ExecutorInfo = Hub:DetectExecutor()

local Repository = "https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/"
local Library = loadstring(game:HttpGet(Repository .. "Library.lua"))()
local SaveManager = loadstring(game:HttpGet(Repository .. "addons/SaveManager.lua"))()
local ThemeManager = loadstring(game:HttpGet(Repository .. "addons/ThemeManager.lua"))()

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)

SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ "MenuKeybind" })
ThemeManager:SetFolder("Scriptware")
SaveManager:SetFolder("Scriptware/configs")
SaveManager:SetLoadingOrder(true, { "Dropdown", "ColorPicker", "KeyPicker", "Slider", "Input", "Toggle" })

local Options = Library.Options
local Toggles = Library.Toggles

local function HasDrawingSupport(): boolean
    local ok = pcall(function()
        return Drawing and type(Drawing.new) == "function"
    end)
    return ok and Drawing ~= nil and type(Drawing.new) == "function"
end

ThemeManager:SetDefaultTheme({
    FontColor        = Color3.fromRGB(232, 230, 240),
    MainColor        = Color3.fromRGB(23, 26, 36),
    AccentColor      = Color3.fromRGB(215, 38, 61),
    BackgroundColor  = Color3.fromRGB(13, 15, 22),
    OutlineColor     = Color3.fromRGB(46, 50, 68),
    FontFace         = Enum.Font.SpecialElite,
    BackgroundImage  = nil,
})
ThemeManager:SaveDefault("Crimson Noir")

Library:SetFont(Font.fromEnum(Enum.Font.SpecialElite))

local Loader = Library:CreateLoading({
    Title = "Scriptware",
    CurrentStep = 0,
    TotalSteps = 5,
    AutoResizeHeight = true,
    AlwaysOnTop = true,
})

if not HasDrawingSupport() then
    Loader:ShowErrorPage(true)
    Loader:SetErrorMessage("Drawing API is not supported by your executor.\nSome 2D visuals may degrade gracefully.")
    Loader:SetErrorButtons({
        {
            Text = "Copy Obsidian Docs",
            Func = function()
                if setclipboard then
                    setclipboard("https://docs.mspaint.cc/obsidian")
                    Library:Notify({ Title = "Scriptware", Description = "Obsidian docs link copied!", Time = 3, Icon = "check" })
                end
            end
        }
    })
    task.wait(2.5)
    Loader:ShowErrorPage(false)
end

Loader:SetCurrentStep(1)
Loader:SetMessage("Loading core systems...")
task.wait(0.08)

local Window = Library:CreateWindow({
    Title = "Scriptware",
    Footer = "Murder Mystery 2 | v1.0",
    NotifySide = "Right",
    ShowCustomCursor = true,
    AutoShow = true,
    ShowMobileButtons = true,
    EnableSidebarResize = true,
    SidebarCompacted = true,
    Snapping = true,
    Resizable = true,
    GlobalSearch = true,
    UnlockMouseWhileOpen = false,
    TabTransitionTime = 0.25,
    TabSwipeFrom = "bottom",
})
Window:SetCornerRadius(4)

pcall(function()
    if Library.Cursor then
        Library.Cursor:ChangeIcon("skull")
        Library.Cursor:ChangeIconColor(Color3.fromRGB(215, 38, 61))
    end
end)

local Tabs = {
    Home     = Window:AddTab("Home", "house", "Status & briefings"),
    Combat   = Window:AddTab("Combat", "crosshair", "Gunfight & kills"),
    Movement = Window:AddTab("Movement", "move", "Fly, speed & tricks"),
    Visuals  = Window:AddTab("Visuals", "eye", "ESP, chams & world"),
    Farm     = Window:AddTab("Farm", "coins", "Auto coin farm"),
    Fun      = Window:AddTab("Fun", "laugh", "Emotes, skins & toys"),
    Settings = Window:AddTab("Settings", "settings", "Customize your hub"),
    Credits  = Window:AddTab("Credits", "info", "About"),
}

local function AddSupportBox(parentTab)
    local supportBox = parentTab:AddGroupbox({
        Side = "Right",
        Name = "Support",
        IconName = "message-circle",
    })
    supportBox:AddButton({
        Text = "Copy Obsidian Docs",
        Func = function()
            if setclipboard then
                setclipboard("https://docs.mspaint.cc/obsidian")
                Library:Notify({
                    Title = "Scriptware",
                    Description = "Obsidian docs link copied!",
                    Time = 3,
                    Icon = "check",
                })
            end
        end,
        Tooltip = "Copies Obsidian UI library documentation link to your clipboard",
    })
end

Loader:SetCurrentStep(2)
Loader:SetMessage("Hooking gameplay remotes...")

local isMM2 = false
local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 5)
if remotesFolder then
    local gameplayFolder = remotesFolder:WaitForChild("Gameplay", 5)
    if gameplayFolder then
        isMM2 = true
        local playerDataChanged = gameplayFolder:WaitForChild("PlayerDataChanged", 5)
        if playerDataChanged and playerDataChanged:IsA("RemoteEvent") then
            local conn = playerDataChanged.OnClientEvent:Connect(function(data)
                Hub.State.RolesData = data or {}
                Hub:UpdateRoleState()
            end)
            table.insert(Hub.Connections, conn)
            Hub.State.RemotesHooked = true
        end

        local coinCollected = gameplayFolder:FindFirstChild("CoinCollected")
        if coinCollected and coinCollected:IsA("RemoteEvent") then
            local coinConn = coinCollected.OnClientEvent:Connect(function(a, b, c)
                local count = tonumber(b) or tonumber(a) or tonumber(c)
                if count then
                    Hub.State.FarmCoinsThisRound = count
                    Hub.State.FarmSessionCoins = Hub.State.FarmSessionCoins + 1
                    Hub:UpdateFarmLabels()
                end
            end)
            table.insert(Hub.Connections, coinConn)
        end

        local roundStart = gameplayFolder:FindFirstChild("RoundStart")
        if roundStart and roundStart:IsA("RemoteEvent") then
            local startConn = roundStart.OnClientEvent:Connect(function()
                Hub.State.FarmCoinsThisRound = 0
                Hub.State.FarmRoundMax = 50
                Hub:UpdateFarmLabels()
            end)
            table.insert(Hub.Connections, startConn)
        end
    end
end

if not isMM2 then
    Window:AddDialog("NotMM2Dialog", {
        Title = "Game Notice",
        Description = "MM2 gameplay remotes were not found. Some combat & farm features might not respond.",
        Icon = "alert-triangle",
        TitleColor = Color3.fromRGB(255, 100, 100),
        FooterButtons = {
            {
                Text = "Continue",
                Func = function() end,
            }
        }
    })
end

Loader:SetCurrentStep(3)
Loader:SetMessage(string.format("Detected Executor: %s (%s)", ExecutorInfo.name, ExecutorInfo.platform))
task.wait(0.08)

Loader:SetCurrentStep(4)
Loader:SetMessage("Configuring themes & configs...")
task.wait(0.08)

Loader:SetCurrentStep(5)
Loader:SetMessage("Finalizing setup...")
task.wait(0.08)

Loader:Destroy()

Library:Notify({
    Title = "Scriptware",
    Description = "Loaded successfully! Press RightShift to toggle the menu.",
    Time = 5,
})

function Hub:GetPlayerRole(player: Player): string
    if not player then return "Default" end

    local name = player.Name
    if Hub.State.RolesData and Hub.State.RolesData[name] then
        local role = Hub.State.RolesData[name].Role
        if role and role ~= "" then
            return role
        end
    end

    local character = player.Character
    local backpack = player:FindFirstChild("Backpack")

    if (character and character:FindFirstChild("Knife")) or (backpack and backpack:FindFirstChild("Knife")) then
        return "Murderer"
    end

    if (character and (character:FindFirstChild("Gun") or character:FindFirstChild("Revolver"))) or
       (backpack and (backpack:FindFirstChild("Gun") or backpack:FindFirstChild("Revolver"))) then
        return "Sheriff"
    end

    return "Innocent"
end

function Hub:FindMurderer(): Player?
    for _, player in ipairs(Players:GetPlayers()) do
        local backpack = player:FindFirstChild("Backpack")
        if backpack and backpack:FindFirstChild("Knife") then
            return player
        end
        local char = player.Character
        if char and char:FindFirstChild("Knife") then
            return player
        end
    end

    if Hub.State.RolesData then
        for name, data in pairs(Hub.State.RolesData) do
            if data.Role == "Murderer" and not data.Killed and not data.Dead then
                local p = Players:FindFirstChild(name)
                if p then return p end
            end
        end
    end
    return nil
end

function Hub:FindSheriff(): Player?
    for _, player in ipairs(Players:GetPlayers()) do
        local backpack = player:FindFirstChild("Backpack")
        if backpack and (backpack:FindFirstChild("Gun") or backpack:FindFirstChild("Revolver")) then
            return player
        end
        local char = player.Character
        if char and (char:FindFirstChild("Gun") or char:FindFirstChild("Revolver")) then
            return player
        end
    end

    if Hub.State.RolesData then
        for name, data in pairs(Hub.State.RolesData) do
            if (data.Role == "Sheriff" or data.Role == "Hero") and not data.Killed and not data.Dead then
                local p = Players:FindFirstChild(name)
                if p then return p end
            end
        end
    end
    return nil
end

function Hub:FindSheriffNotSelf(): Player?
    local s = Hub:FindSheriff()
    if s and s ~= LocalPlayer then
        return s
    end
    return nil
end

function Hub:FindKnifePlayer(): Player?
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Knife") then
            return player
        end
    end
    return nil
end

function Hub:FindMurdererTarget(): Player?
    local m = Hub:FindMurderer()
    if m and m ~= LocalPlayer then
        local hum = m.Character and m.Character:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 then
            return m
        end
    end
    return Hub:FindKnifePlayer()
end

function Hub:EquipGun(): boolean
    local char = LocalPlayer.Character
    if not char then return false end

    if char:FindFirstChild("Gun") or char:FindFirstChild("Revolver") then
        return true
    end

    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        local gunTool = backpack:FindFirstChild("Gun") or backpack:FindFirstChild("Revolver")
        if gunTool then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum:EquipTool(gunTool)
                return true
            end
        end
    end
    return false
end

function Hub:PredictTargetPosition(targetPlayer: Player, speed: number): Vector3
    if not targetPlayer or not targetPlayer.Character then
        return Vector3.zero
    end

    local char = targetPlayer.Character
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")

    if not torso or not hum then
        return Vector3.zero
    end

    local direct = Toggles.ShootDirect and Toggles.ShootDirect.Value
    if direct then
        return torso.Position
    end

    local vel = torso.AssemblyLinearVelocity or torso.Velocity or Vector3.zero
    local moveDir = hum.MoveDirection or Vector3.zero
    local pingComp = Options.PingCompensation and Options.PingCompensation.Value or 0
    local pingMult = (LocalPlayer:GetNetworkPing() * 1000 * ((pingComp - 1) * 0.01) + 1)

    local pred = (torso.Position + vel * Vector3.new(0.75, 0.5, 0.75) * (speed / 15) + moveDir * speed) * pingMult
    return pred
end

function Hub:SpawnBulletTrail(hitPos: Vector3, originPos: Vector3, token: string)
    if not Toggles.BulletTracker or not Toggles.BulletTracker.Value then
        return
    end
    if not hitPos or not originPos then return end
    if token and token == Hub.State.LastTrailToken then return end
    Hub.State.LastTrailToken = token

    local color = Options.BulletColor and Options.BulletColor.Value or Color3.fromRGB(255, 200, 50)
    local sizeVal = Options.BulletSize and Options.BulletSize.Value or 15
    local width = sizeVal / 55

    local p0 = Instance.new("Part")
    p0.Anchored = true
    p0.CanCollide = false
    p0.CanQuery = false
    p0.CanTouch = false
    p0.Transparency = 1
    p0.Size = Vector3.new(0.05, 0.05, 0.05)
    p0.CFrame = CFrame.new(originPos)
    p0.Parent = BulletTrailsFolder

    local p1 = Instance.new("Part")
    p1.Anchored = true
    p1.CanCollide = false
    p1.CanQuery = false
    p1.CanTouch = false
    p1.Transparency = 1
    p1.Size = Vector3.new(0.05, 0.05, 0.05)
    p1.CFrame = CFrame.new(hitPos)
    p1.Parent = BulletTrailsFolder

    local att0 = Instance.new("Attachment", p0)
    local att1 = Instance.new("Attachment", p1)

    local beam = Instance.new("Beam")
    beam.Attachment0 = att0
    beam.Attachment1 = att1
    beam.Color = ColorSequence.new(color)
    beam.LightEmission = 1
    beam.LightInfluence = 0
    beam.FaceCamera = true
    beam.Width0 = width
    beam.Width1 = width * 0.35
    beam.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.05),
        NumberSequenceKeypoint.new(0.85, 0.35),
        NumberSequenceKeypoint.new(1, 1),
    })
    beam.Parent = p0

    local ball = Instance.new("Part")
    ball.Anchored = true
    ball.CanCollide = false
    ball.CanQuery = false
    ball.CanTouch = false
    ball.Shape = Enum.PartType.Ball
    ball.Material = Enum.Material.Neon
    ball.Color = color
    ball.Size = Vector3.new(width * 2.2, width * 2.2, width * 2.2)
    ball.CFrame = CFrame.new(hitPos)
    ball.Transparency = 0.2
    ball.Parent = BulletTrailsFolder

    task.spawn(function()
        local t = 0
        while t < 8 and p0.Parent and ball.Parent do
            local dt = task.wait(0.05)
            t = t + dt
            local alpha = t / 8
            if beam.Parent then
                beam.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, math.clamp(0.05 + alpha * 0.95, 0, 1)),
                    NumberSequenceKeypoint.new(1, 1),
                })
            end
            if ball.Parent then
                ball.Transparency = math.clamp(0.2 + alpha * 0.8, 0, 1)
            end
        end
        p0:Destroy()
        p1:Destroy()
        ball:Destroy()
    end)
    Debris:AddItem(p0, 8.5)
    Debris:AddItem(p1, 8.5)
    Debris:AddItem(ball, 8.5)
end

function Hub:ShootAtPlayer(targetPlayer: Player): boolean
    if not targetPlayer or not targetPlayer.Character then return false end
    if not Hub:EquipGun() then return false end

    local char = LocalPlayer.Character
    if not char then return false end
    local gun = char:FindFirstChild("Gun") or char:FindFirstChild("Revolver")
    if not gun then return false end
    local shootRemote = gun:FindFirstChild("Shoot")
    if not shootRemote then return false end

    local bulletSpeed = Options.BulletSpeed and Options.BulletSpeed.Value or 2.8
    local predictedPos = Hub:PredictTargetPosition(targetPlayer, bulletSpeed)
    local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or char:FindFirstChild("HumanoidRootPart")
    local origin = hand and hand.Position or char.HumanoidRootPart.Position

    local direct = Toggles.ShootDirect and Toggles.ShootDirect.Value
    local data = if not direct
        then { CFrame.new(origin), CFrame.new(predictedPos) }
        else { CFrame.new(origin + Vector3.new(0, 1, 0)), CFrame.new(targetPlayer.Character.HumanoidRootPart.Position) }

    local token = tostring(tick()) .. "_" .. tostring(targetPlayer.UserId)
    shootRemote:FireServer(table.unpack(data))
    Hub:SpawnBulletTrail(predictedPos, origin, token)
    Hub.State.LastShotTime = tick()
    return true
end

function Hub:WallShotAtPlayer(targetPlayer: Player): boolean
    local char = LocalPlayer.Character
    local myHRP = char and char:FindFirstChild("HumanoidRootPart")
    local targetChar = targetPlayer and targetPlayer.Character
    local targetHRP = targetChar and targetChar:FindFirstChild("HumanoidRootPart")

    if not myHRP or not targetHRP then return false end

    local cam = workspace.CurrentCamera
    local oldCFrame = myHRP.CFrame
    local oldVel = myHRP.AssemblyLinearVelocity
    local oldCamCFrame = cam and cam.CFrame
    local oldCamType = cam and cam.CameraType

    if cam then
        pcall(function() cam.CameraType = Enum.CameraType.Scriptable end)
        cam.CFrame = oldCamCFrame
    end

    local ok = pcall(function()
        myHRP.CFrame = targetHRP.CFrame * CFrame.new(0, 0, 6)
        myHRP.AssemblyLinearVelocity = Vector3.zero
        RunService.Heartbeat:Wait()

        if cam and oldCamCFrame then
            cam.CFrame = oldCamCFrame
        end

        Hub:ShootAtPlayer(targetPlayer)
        myHRP.CFrame = oldCFrame
        myHRP.AssemblyLinearVelocity = oldVel
    end)

    pcall(function()
        myHRP.CFrame = oldCFrame
        myHRP.AssemblyLinearVelocity = oldVel
        if cam and oldCamType then
            cam.CameraType = oldCamType
            cam.CFrame = oldCamCFrame
        end
    end)
    return ok
end

function Hub:FlingPlayer(targetPlayer: Player)
    if Hub.State.IsFlinging or not targetPlayer or not targetPlayer.Character then return end

    local antiFlingActive = Toggles.AntiFling and Toggles.AntiFling.Value
    local touchFlingActive = Toggles.TouchFling and Toggles.TouchFling.Value

    if antiFlingActive and Toggles.AntiFling then Toggles.AntiFling:SetValue(false) end
    if touchFlingActive and Toggles.TouchFling then Toggles.TouchFling:SetValue(false) end

    Hub.State.IsFlinging = true

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = hum and hum.RootPart
    local targetChar = targetPlayer.Character
    local targetHum = targetChar and targetChar:FindFirstChildOfClass("Humanoid")
    local targetHRP = targetHum and targetHum.RootPart

    if char and hum and hrp and targetChar and targetHum and targetHRP then
        Hub.State.OldFlingPos = hrp.CFrame
        Hub.State.OriginalFPDH = workspace.FallenPartsDestroyHeight
        workspace.FallenPartsDestroyHeight = (0 / 0)

        local bv = Instance.new("BodyVelocity")
        bv.Name = "ScriptwareFlingVel"
        bv.Parent = hrp
        bv.Velocity = Vector3.new(900000000, 900000000, 900000000)
        bv.MaxForce = Vector3.new(1e999, 1e999, 1e999)
        hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)

        local startTime = tick()
        local rotAngle = 0

        while tick() - startTime < 2.5 and targetChar.Parent and targetHum.Health > 0 and Hub.State.IsFlinging do
            rotAngle = rotAngle + 100
            hrp.CFrame = CFrame.new(targetHRP.Position) * CFrame.new(0, 1.5, 0) * CFrame.Angles(math.rad(rotAngle), 0, 0)
            char:SetPrimaryPartCFrame(hrp.CFrame)
            hrp.Velocity = Vector3.new(90000000, 900000000, 90000000)
            hrp.RotVelocity = Vector3.new(900000000, 900000000, 900000000)
            task.wait()

            hrp.CFrame = CFrame.new(targetHRP.Position) * CFrame.new(0, -1.5, 0) * CFrame.Angles(math.rad(rotAngle), 0, 0)
            char:SetPrimaryPartCFrame(hrp.CFrame)
            task.wait()

            if targetHRP.Velocity.Magnitude > 300 then
                break
            end
        end

        bv:Destroy()
        hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)

        if Hub.State.OldFlingPos then
            hrp.CFrame = Hub.State.OldFlingPos * CFrame.new(0, 0.5, 0)
            char:SetPrimaryPartCFrame(Hub.State.OldFlingPos * CFrame.new(0, 0.5, 0))
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)

            for _, p in pairs(char:GetChildren()) do
                if p:IsA("BasePart") then
                    p.Velocity = Vector3.zero
                    p.RotVelocity = Vector3.zero
                end
            end
        end

        workspace.FallenPartsDestroyHeight = Hub.State.OriginalFPDH or -500
    end

    Hub.State.IsFlinging = false
    if antiFlingActive and Toggles.AntiFling then Toggles.AntiFling:SetValue(true) end
    if touchFlingActive and Toggles.TouchFling then Toggles.TouchFling:SetValue(true) end
end

function Hub:ApplySkybox(skyName: string)
    if Hub.State.CurrentSkyInstance then
        Hub.State.CurrentSkyInstance:Destroy()
        Hub.State.CurrentSkyInstance = nil
    end

    local enabled = Toggles.CustomSky and Toggles.CustomSky.Value
    if not enabled then return end

    local assetId = Hub.Assets.Skyboxes[skyName] or Hub.Assets.Skyboxes.Tropical
    local skyObj = nil

    pcall(function()
        local objs = game:GetObjects("rbxassetid://" .. tostring(assetId))
        if objs and #objs > 0 then
            for _, item in ipairs(objs) do
                if item:IsA("Sky") then
                    skyObj = item
                    break
                end
            end
        end
    end)

    if not skyObj then
        pcall(function()
            local asset = InsertService:LoadAsset(assetId)
            skyObj = asset:FindFirstChildOfClass("Sky")
        end)
    end

    if skyObj then
        skyObj.Name = "ScriptwareCustomSky"
        skyObj.Parent = Lighting
        Hub.State.CurrentSkyInstance = skyObj
    end
end

function Hub:ApplyAtmosphere()
    local enabled = Toggles.CustomAtmosphere and Toggles.CustomAtmosphere.Value
    if not enabled then
        if Hub.State.CurrentAtmosphereInstance then
            Hub.State.CurrentAtmosphereInstance:Destroy()
            Hub.State.CurrentAtmosphereInstance = nil
        end
        return
    end

    if not Hub.State.CurrentAtmosphereInstance or not Hub.State.CurrentAtmosphereInstance.Parent then
        local atmo = Instance.new("Atmosphere")
        atmo.Name = "ScriptwareAtmosphere"
        atmo.Parent = Lighting
        Hub.State.CurrentAtmosphereInstance = atmo
    end

    local skyMode = Options.SkyMode and Options.SkyMode.Value or "Tropical"
    local preset = Hub.Assets.Atmospheres[skyMode] or Hub.Assets.Atmospheres.Tropical

    local atmo = Hub.State.CurrentAtmosphereInstance
    atmo.Density = Options.AtmoDensity and Options.AtmoDensity.Value or 0.35
    atmo.Offset = Options.AtmoOffset and Options.AtmoOffset.Value or 0.25
    atmo.Haze = Options.AtmoHaze and Options.AtmoHaze.Value or 0.9
    atmo.Glare = Options.AtmoGlare and Options.AtmoGlare.Value or 0.12
    atmo.Color = preset.Color
    atmo.Decay = preset.Decay
end

function Hub:ApplyCrosshair()
    local enabled = Toggles.CustomCrosshair and Toggles.CustomCrosshair.Value
    if not enabled then
        Mouse.Icon = ""
        Hub.State.CrosshairIcon = ""
        if Hub.State.CrosshairWatcher then
            pcall(function() Hub.State.CrosshairWatcher:Disconnect() end)
            Hub.State.CrosshairWatcher = nil
        end
        return
    end

    local style = Options.CrosshairStyle and Options.CrosshairStyle.Value or "Love Cursor"
    local id = Hub.Assets.Crosshairs[style] or Hub.Assets.Crosshairs["Love Cursor"]
    local iconStr = "rbxassetid://" .. tostring(id)

    Hub.State.CrosshairIcon = iconStr
    Mouse.Icon = iconStr
    UserInputService.MouseIconEnabled = true

    if not Hub.State.CrosshairWatcher then
        Hub.State.CrosshairWatcher = Mouse:GetPropertyChangedSignal("Icon"):Connect(function()
            if Toggles.CustomCrosshair and Toggles.CustomCrosshair.Value and Mouse.Icon ~= Hub.State.CrosshairIcon then
                Mouse.Icon = Hub.State.CrosshairIcon
            end
        end)
        table.insert(Hub.Connections, Hub.State.CrosshairWatcher)
    end
end

function Hub:GetChamsColors()
    local adaptive = Toggles.ChamsAdaptive and Toggles.ChamsAdaptive.Value
    if not adaptive then
        local r = Options.ChamsR and Options.ChamsR.Value or 90
        local g = Options.ChamsG and Options.ChamsG.Value or 190
        local b = Options.ChamsB and Options.ChamsB.Value or 255
        local base = Color3.fromRGB(r, g, b)
        return base:Lerp(Color3.new(1, 1, 1), 0.45), base, 0.32
    end

    local skyMode = Options.SkyMode and Options.SkyMode.Value or "Tropical"
    local preset = Hub.Assets.Atmospheres[skyMode] or Hub.Assets.Atmospheres.Tropical
    local color = preset.Color
    local fill = Color3.new(
        math.clamp(color.R * 0.45 + 0.25, 0, 1),
        math.clamp(color.G * 0.45 + 0.25, 0, 1),
        math.clamp(color.B * 0.45 + 0.25, 0, 1)
    )

    if Toggles.RedAura and Toggles.RedAura.Value then
        color = Color3.fromRGB(255, 45, 75)
        fill = Color3.fromRGB(255, 130, 145)
    elseif Toggles.WingsAura and Toggles.WingsAura.Value then
        color = Color3.fromRGB(130, 200, 255)
        fill = Color3.fromRGB(200, 235, 255)
    elseif Toggles.StarrBallAura and Toggles.StarrBallAura.Value then
        color = Color3.fromRGB(255, 210, 70)
        fill = Color3.fromRGB(255, 240, 160)
    end

    if Toggles.JumpCircleNeon and Toggles.JumpCircleNeon.Value then
        color = color:Lerp(Color3.fromRGB(255, 110, 45), 0.35)
        fill = fill:Lerp(Color3.fromRGB(255, 190, 70), 0.25)
    elseif Toggles.JumpCircleShock and Toggles.JumpCircleShock.Value then
        color = color:Lerp(Color3.fromRGB(255, 175, 55), 0.3)
        fill = fill:Lerp(Color3.fromRGB(255, 220, 120), 0.25)
    elseif Toggles.JumpCirclePulse and Toggles.JumpCirclePulse.Value then
        color = color:Lerp(Color3.fromRGB(175, 85, 255), 0.35)
        fill = fill:Lerp(Color3.fromRGB(220, 150, 255), 0.25)
    end

    return fill, color, 0.35
end

function Hub:RestorePartMaterials()
    for part, data in pairs(Hub.State.PartBackups) do
        if part and part.Parent and data then
            pcall(function()
                part.Material = data.Material
                part.Color = data.Color
                part.Transparency = data.Transparency
            end)
        end
    end
    Hub.State.PartBackups = {}
end

function Hub:RestoreWeaponMaterials()
    for part, data in pairs(Hub.State.WeaponBackups) do
        if part and part.Parent and data then
            pcall(function()
                part.Material = data.Material
                part.Color = data.Color
                part.Transparency = data.Transparency
            end)
        end
    end
    Hub.State.WeaponBackups = {}
end

function Hub:ApplyChamsToPart(part: BasePart, primaryColor: Color3, secondaryColor: Color3, backupTable: table, ignoreHRP: boolean)
    if not part or not part:IsA("BasePart") then return end
    if ignoreHRP and part.Name == "HumanoidRootPart" then return end
    if part.Name == "LeftFoot" or part.Name == "RightFoot" then return end
    if part.Transparency >= 1 then return end
    if backupTable[part] then return end

    backupTable[part] = {
        Material = part.Material,
        Color = part.Color,
        Transparency = part.Transparency,
    }
    part.Material = Enum.Material.ForceField
    part.Color = primaryColor:Lerp(secondaryColor, 0.35)
    if part.Transparency <= 0.85 then
        part.Transparency = math.min(part.Transparency, 0.08)
    end
end

function Hub:CreateChamsHighlight(name: string, adornee: Instance, depthMode: Enum.HighlightDepthMode)
    local hl = Instance.new("Highlight")
    hl.Name = name
    hl.Adornee = adornee
    hl.DepthMode = depthMode
    hl.Enabled = true
    hl.Parent = Hub.State.PlayerChamsFolder
    return hl
end

function Hub:RefreshPlayerChams()
    if not Toggles.PlayerChams or not Toggles.PlayerChams.Value then
        Hub:RestorePartMaterials()
        for _, hl in pairs(Hub.State.ChamsHighlights) do
            if hl and hl.Parent then hl:Destroy() end
        end
        Hub.State.ChamsHighlights = {}
        return
    end

    local char = LocalPlayer.Character
    if not char then return end

    local fillColor, secondaryFillColor, fillTransparency = Hub:GetChamsColors()

    if not Hub.State.ChamsHighlights["Hidden"] then
        Hub.State.ChamsHighlights["Hidden"] = Hub:CreateChamsHighlight("ScriptwarePlayerHidden", char, Enum.HighlightDepthMode.AlwaysOnTop)
    end
    if not Hub.State.ChamsHighlights["Visible"] then
        Hub.State.ChamsHighlights["Visible"] = Hub:CreateChamsHighlight("ScriptwarePlayerVisible", char, Enum.HighlightDepthMode.Occluded)
    end

    local hidden = Hub.State.ChamsHighlights["Hidden"]
    hidden.FillColor = secondaryFillColor
    hidden.OutlineColor = secondaryFillColor:Lerp(Color3.new(1, 1, 1), 0.2)
    hidden.FillTransparency = fillTransparency
    hidden.OutlineTransparency = 0

    local visible = Hub.State.ChamsHighlights["Visible"]
    visible.FillColor = fillColor
    visible.OutlineColor = Color3.new(1, 1, 1)
    visible.FillTransparency = fillTransparency
    visible.OutlineTransparency = 0

    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and not part:FindFirstAncestorOfClass("Tool") then
            Hub:ApplyChamsToPart(part, secondaryFillColor, fillColor, Hub.State.PartBackups, true)
        end
    end
end

function Hub:RefreshWeaponChams()
    if not Toggles.WeaponChams or not Toggles.WeaponChams.Value then
        Hub:RestoreWeaponMaterials()
        for _, hl in pairs(Hub.State.WeaponHighlights) do
            if hl and hl.Parent then hl:Destroy() end
        end
        Hub.State.WeaponHighlights = {}
        return
    end

    local char = LocalPlayer.Character
    if not char then return end

    local fillColor, secondaryFillColor, fillTransparency = Hub:GetChamsColors()

    for _, item in ipairs(char:GetChildren()) do
        if item:IsA("Tool") then
            if not Hub.State.WeaponHighlights[item] then
                local hl = Hub:CreateChamsHighlight("ScriptwareWeapon_" .. item.Name, item, Enum.HighlightDepthMode.AlwaysOnTop)
                hl.FillColor = secondaryFillColor
                hl.OutlineColor = secondaryFillColor:Lerp(Color3.new(1, 1, 1), 0.2)
                hl.FillTransparency = fillTransparency
                hl.OutlineTransparency = 0
                Hub.State.WeaponHighlights[item] = hl
            end
            for _, part in ipairs(item:GetDescendants()) do
                if part:IsA("BasePart") then
                    Hub:ApplyChamsToPart(part, secondaryFillColor, fillColor, Hub.State.WeaponBackups, false)
                end
            end
        end
    end
end

function Hub:SpawnJumpCircle(circleType: string, rootPart: BasePart)
    if not rootPart then return end
    local pos = rootPart.Position - Vector3.new(0, rootPart.Size.Y * 0.5 + 0.05, 0)

    if circleType == "Neon" then
        local p = Instance.new("Part")
        p.Name = "ScriptwareJumpNeon"
        p.Shape = Enum.PartType.Cylinder
        p.Size = Vector3.new(0.08, 1.6, 1.6)
        p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
        p.Material = Enum.Material.Neon
        p.Color = Color3.fromRGB(0, 195, 255)
        p.Anchored = true
        p.CanCollide = false
        p.CanQuery = false
        p.CanTouch = false
        p.Transparency = 0.15
        p.Parent = JumpCirclesFolder

        TweenService:Create(p, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = Vector3.new(0.08, 9, 9),
            Transparency = 1,
            Color = Color3.fromRGB(120, 230, 255),
        }):Play()
        Debris:AddItem(p, 0.65)

    elseif circleType == "Shock" then
        for i = 1, 2 do
            local p = Instance.new("Part")
            p.Name = "ScriptwareJumpShock"
            p.Shape = Enum.PartType.Cylinder
            p.Size = Vector3.new(0.06, i * 0.4 + 1.2, i * 0.4 + 1.2)
            p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
            p.Material = Enum.Material.Neon
            p.Color = i == 1 and Color3.fromRGB(255, 90, 40) or Color3.fromRGB(255, 200, 60)
            p.Anchored = true
            p.CanCollide = false
            p.CanQuery = false
            p.CanTouch = false
            p.Transparency = 0.2
            p.Parent = JumpCirclesFolder

            task.delay((i - 1) * 0.06, function()
                if p.Parent then
                    TweenService:Create(p, TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
                        Size = Vector3.new(0.06, 10 + i, 10 + i),
                        Transparency = 1,
                    }):Play()
                end
            end)
            Debris:AddItem(p, 0.7)
        end

    elseif circleType == "Pulse" then
        local p = Instance.new("Part")
        p.Name = "ScriptwareJumpPulse"
        p.Shape = Enum.PartType.Cylinder
        p.Size = Vector3.new(0.1, 2, 2)
        p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
        p.Material = Enum.Material.ForceField
        p.Color = Color3.fromRGB(170, 80, 255)
        p.Anchored = true
        p.CanCollide = false
        p.CanQuery = false
        p.CanTouch = false
        p.Transparency = 0.05
        p.Parent = JumpCirclesFolder

        local mesh = Instance.new("SpecialMesh", p)
        mesh.MeshType = Enum.MeshType.Sphere
        mesh.Scale = Vector3.new(1, 0.04, 1)

        TweenService:Create(p, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
            Size = Vector3.new(0.1, 12, 12),
            Transparency = 1,
            Color = Color3.fromRGB(230, 160, 255),
        }):Play()
        Debris:AddItem(p, 0.75)
    end
end

function Hub:ApplyAura(auraName: string, enabled: boolean)
    local char = LocalPlayer.Character
    if not char then return end
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
    if not torso then return end

    local folderName = "ScriptwareAura_" .. auraName
    local oldFolder = torso:FindFirstChild(folderName)
    if oldFolder then oldFolder:Destroy() end

    if not enabled then return end

    local auraData = Hub.Assets.Auras[auraName]
    if not auraData then return end

    local folder = Instance.new("Folder")
    folder.Name = folderName
    folder.Parent = torso

    pcall(function()
        local objs = game:GetObjects("rbxassetid://" .. tostring(auraData.assetId))
        if objs and #objs > 0 then
            for _, root in ipairs(objs) do
                for _, item in ipairs(root:GetDescendants()) do
                    if item:IsA("ParticleEmitter") then
                        local att = Instance.new("Attachment", torso)
                        att.Name = "ScriptwareAuraAtt_" .. auraName
                        att.Position = item.Parent:IsA("Attachment") and item.Parent.Position or Vector3.zero

                        local clone = item:Clone()
                        clone.Rate = math.max(3, clone.Rate * 0.55)
                        clone.Parent = att
                        folder.Parent = torso
                    end
                end
            end
        end
    end)
end

function Hub:PlayEmote(emoteKey: string, emoteId: number)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end

    if Hub.State.ActiveEmoteTrack then
        pcall(function() Hub.State.ActiveEmoteTrack:Stop(0.12) end)
        pcall(function() Hub.State.ActiveEmoteTrack:Destroy() end)
        Hub.State.ActiveEmoteTrack = nil
    end

    local animator = hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 3)
    if not animator then
        animator = Instance.new("Animator", hum)
    end

    local anim = Instance.new("Animation")
    anim.AnimationId = "rbxassetid://" .. tostring(emoteId)

    local ok, track = pcall(function()
        return animator:LoadAnimation(anim)
    end)

    if ok and track then
        track.Priority = Enum.AnimationPriority.Action4
        track.Looped = true
        track:Play(0.12)
        Hub.State.ActiveEmoteTrack = track
        Hub.State.ActiveEmoteKey = emoteKey
    end
end

function Hub:StopEmote()
    if Hub.State.ActiveEmoteTrack then
        pcall(function() Hub.State.ActiveEmoteTrack:Stop(0.12) end)
        pcall(function() Hub.State.ActiveEmoteTrack:Destroy() end)
        Hub.State.ActiveEmoteTrack = nil
    end
    Hub.State.ActiveEmoteKey = nil
end

function Hub:CreateJerkOffTool()
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not char or not backpack then return end
    if backpack:FindFirstChild("Jerk Off") or char:FindFirstChild("Jerk Off") then return end

    local tool = Instance.new("Tool")
    tool.Name = "Jerk Off"
    tool.RequiresHandle = false
    tool.Parent = backpack

    local active = false
    local animTrack = nil

    tool.Equipped:Connect(function()
        active = true
        task.spawn(function()
            local hum = char:FindFirstChildOfClass("Humanoid")
            while active and task.wait() and hum and hum.Health > 0 do
                local isR15 = hum.RigType == Enum.HumanoidRigType.R15
                if not animTrack then
                    local anim = Instance.new("Animation")
                    anim.AnimationId = isR15 and "rbxassetid://698251653" or "rbxassetid://72042024"
                    animTrack = hum:LoadAnimation(anim)
                end
                animTrack:Play()
                animTrack:AdjustSpeed(isR15 and 0.7 or 0.65)
                animTrack.TimePosition = 0.6
                task.wait(0.1)
                while animTrack and animTrack.TimePosition < (isR15 and 0.7 or 0.65) and active do
                    task.wait(0.1)
                end
                if animTrack then
                    animTrack:Stop()
                    animTrack = nil
                end
            end
        end)
    end)

    tool.Unequipped:Connect(function()
        active = false
        if animTrack then animTrack:Stop(); animTrack = nil end
    end)
end

function Hub:SpawnCompanionPet(petName: string, petColor: Color3)
    if Hub.State.ActivePetModel then
        Hub.State.ActivePetModel:Destroy()
        Hub.State.ActivePetModel = nil
    end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local petModel = Instance.new("Model")
    petModel.Name = "ScriptwarePet_" .. petName

    local root = Instance.new("Part")
    root.Name = "PetRoot"
    root.Size = Vector3.new(1.2, 1.2, 1.2)
    root.Shape = Enum.PartType.Ball
    root.Material = Enum.Material.Neon
    root.Color = petColor
    root.CanCollide = false
    root.Anchored = false
    root.CFrame = hrp.CFrame * CFrame.new(2.5, 2, 2.5)
    root.Parent = petModel

    local bp = Instance.new("BodyPosition", root)
    bp.MaxForce = Vector3.new(40000, 40000, 40000)
    bp.P = 1200
    bp.D = 100

    local bg = Instance.new("BodyGyro", root)
    bg.MaxTorque = Vector3.new(40000, 40000, 40000)

    local bb = Instance.new("BillboardGui", root)
    bb.Size = UDim2.new(0, 100, 0, 25)
    bb.StudsOffset = Vector3.new(0, 1.5, 0)
    bb.AlwaysOnTop = true

    local lbl = Instance.new("TextLabel", bb)
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.SpecialElite
    lbl.TextSize = 13
    lbl.TextColor3 = petColor
    lbl.Text = petName

    petModel.PrimaryPart = root
    petModel.Parent = workspace
    Hub.State.ActivePetModel = petModel
    Hub.State.ActivePetType = petName

    task.spawn(function()
        local angle = 0
        while Hub.Running and Hub.State.ActivePetModel == petModel do
            task.wait(0.03)
            local currentHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if currentHRP and root.Parent then
                angle = angle + 2
                local rad = math.rad(angle)
                local offset = Vector3.new(math.cos(rad) * 3, 1.8 + math.sin(rad * 2) * 0.4, math.sin(rad) * 3)
                bp.Position = currentHRP.Position + offset
                bg.CFrame = CFrame.lookAt(root.Position, currentHRP.Position)
            else
                break
            end
        end
    end)
end

function Hub:RemoveCompanionPet()
    if Hub.State.ActivePetModel then
        Hub.State.ActivePetModel:Destroy()
        Hub.State.ActivePetModel = nil
        Hub.State.ActivePetType = nil
    end
end

function Hub:ToggleDeathNote(enabled: boolean)
    if not enabled then
        if Hub.State.DeathNoteGui then
            Hub.State.DeathNoteGui:Destroy()
            Hub.State.DeathNoteGui = nil
        end
        return
    end

    if Hub.State.DeathNoteGui then return end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "ScriptwareDeathNoteGui"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = GetGuiParent()

    local frame = Instance.new("Frame", screenGui)
    frame.Size = UDim2.new(0, 280, 0, 180)
    frame.Position = UDim2.new(0.5, -140, 0.4, -90)
    frame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    frame.BorderSizePixel = 0
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = Color3.fromRGB(215, 38, 61)
    stroke.Thickness = 1.5

    local title = Instance.new("TextLabel", frame)
    title.Size = UDim2.new(1, 0, 0, 30)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.SpecialElite
    title.TextSize = 16
    title.TextColor3 = Color3.fromRGB(215, 38, 61)
    title.Text = "DEATH NOTE"

    local box = Instance.new("TextBox", frame)
    box.Size = UDim2.new(1, -24, 0, 34)
    box.Position = UDim2.new(0, 12, 0, 42)
    box.BackgroundColor3 = Color3.fromRGB(25, 28, 38)
    box.Font = Enum.Font.SpecialElite
    box.TextSize = 13
    box.TextColor3 = Color3.fromRGB(230, 230, 240)
    box.PlaceholderText = "Write victim's name..."
    box.PlaceholderColor3 = Color3.fromRGB(140, 140, 150)
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)

    local killBtn = Instance.new("TextButton", frame)
    killBtn.Size = UDim2.new(1, -24, 0, 36)
    killBtn.Position = UDim2.new(0, 12, 0, 88)
    killBtn.BackgroundColor3 = Color3.fromRGB(215, 38, 61)
    killBtn.Font = Enum.Font.SpecialElite
    killBtn.TextSize = 14
    killBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    killBtn.Text = "Execute Judgment"
    Instance.new("UICorner", killBtn).CornerRadius = UDim.new(0, 4)

    local status = Instance.new("TextLabel", frame)
    status.Size = UDim2.new(1, 0, 0, 20)
    status.Position = UDim2.new(0, 0, 0, 135)
    status.BackgroundTransparency = 1
    status.Font = Enum.Font.SpecialElite
    status.TextSize = 11
    status.TextColor3 = Color3.fromRGB(180, 180, 190)
    status.Text = "Status: Standby"

    killBtn.MouseButton1Click:Connect(function()
        local name = box.Text:lower():gsub("%s+", "")
        if name == "" then return end

        local found = nil
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and (p.Name:lower():find(name, 1, true) or p.DisplayName:lower():find(name, 1, true)) then
                found = p
                break
            end
        end

        if found and found.Character and found.Character:FindFirstChild("HumanoidRootPart") then
            status.Text = "Target located: " .. found.DisplayName
            status.TextColor3 = Color3.fromRGB(46, 204, 94)
            if Hub:GetPlayerRole(LocalPlayer) == "Murderer" then
                local char = LocalPlayer.Character
                local knife = char and (char:FindFirstChild("Knife") or LocalPlayer.Backpack:FindFirstChild("Knife"))
                if knife and char:FindFirstChild("HumanoidRootPart") then
                    if knife.Parent == LocalPlayer.Backpack then
                        char.Humanoid:EquipTool(knife)
                    end
                    char.HumanoidRootPart.CFrame = found.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 1.2)
                    task.wait(0.04)
                    knife:Activate()
                end
            elseif Hub:GetPlayerRole(LocalPlayer) == "Sheriff" or Hub:GetPlayerRole(LocalPlayer) == "Hero" then
                Hub:ShootAtPlayer(found)
            else
                Hub:FlingPlayer(found)
            end
        else
            status.Text = "Target not found or dead."
            status.TextColor3 = Color3.fromRGB(255, 70, 70)
        end
    end)

    Hub.State.DeathNoteGui = screenGui
end

local HomeStatusGroup = Tabs.Home:AddGroupbox({
    Side = "Left",
    Name = "Round Status",
    IconName = "radar",
})

HomeStatusGroup:AddLabel("StatusRole", { Text = "Your role: Waiting for round...", DoesWrap = true })
HomeStatusGroup:AddLabel("StatusMurderer", { Text = "Murderer: Unknown", DoesWrap = true })
HomeStatusGroup:AddLabel("StatusSheriff", { Text = "Sheriff: Unknown", DoesWrap = true })
HomeStatusGroup:AddLabel("StatusCoins", { Text = "Coins this round: 0 / 50", DoesWrap = false })
HomeStatusGroup:AddLabel("StatusHook", { Text = "Remotes: " .. (Hub.State.RemotesHooked and "Hooked" or "Standby"), DoesWrap = false })

local HomeSystemGroup = Tabs.Home:AddGroupbox({
    Side = "Right",
    Name = "System",
    IconName = "cpu",
})

HomeSystemGroup:AddLabel(string.format("Executor: %s (%s)", ExecutorInfo.name, ExecutorInfo.platform), true)
HomeSystemGroup:AddLabel(string.format("Recommended Scale: %d%%", ExecutorInfo.guiScale), false)
HomeSystemGroup:AddLabel("<b><font color=\"#D7263D\">Scriptware</font></b> v1.0", false)

AddSupportBox(Tabs.Home)

local CombatTabbox = Tabs.Combat:AddLeftTabbox("Side")
local SheriffTab = CombatTabbox:AddTab("Sheriff", "shield")
local MurdererTab = CombatTabbox:AddTab("Murderer", "skull")

SheriffTab:AddToggle("AutoShootMurder", {
    Text = "Auto Shoot Murderer",
    Default = false,
    Tooltip = "Automatically shoots the murderer when in line of sight and within range",
}):AddKeyPicker("AutoShootKey", {
    Default = "None",
    SyncToggleState = true,
    Mode = "Toggle",
    Text = "Auto Shoot Keybind",
})

SheriffTab:AddSlider("BulletSpeed", {
    Text = "Bullet Speed",
    Default = 2.8,
    Min = 1.0,
    Max = 6.0,
    Rounding = 1,
    Suffix = " studs/f",
    Tooltip = "Prediction bullet speed constant",
})

SheriffTab:AddSlider("PingCompensation", {
    Text = "Ping Compensation",
    Default = 0,
    Min = 0,
    Max = 100,
    Rounding = 0,
    Suffix = " %",
    Tooltip = "Network ping compensation factor",
})

SheriffTab:AddToggle("AIPrediction", {
    Text = "AI Trajectory Prediction",
    Default = false,
    Tooltip = "Enables advanced trajectory prediction if available",
})

SheriffTab:AddToggle("ShootDirect", {
    Text = "Shoot Direct (No Prediction)",
    Default = false,
    Tooltip = "Shoots straight at the target HumanoidRootPart without velocity offsets",
})

SheriffTab:AddDivider("Wallshot")

SheriffTab:AddToggle("WallShotMurder", {
    Text = "WallShot Murderer",
    Default = false,
    Tooltip = "Teleports behind the murderer, shoots, and instantly returns",
}):AddKeyPicker("WallShotKey", {
    Default = "None",
    SyncToggleState = true,
    Mode = "Toggle",
    Text = "WallShot Keybind",
})

SheriffTab:AddSlider("WallShotDelay", {
    Text = "WallShot Delay",
    Default = 3.5,
    Min = 0.5,
    Max = 8.0,
    Rounding = 1,
    Suffix = " s",
    Tooltip = "Delay between consecutive wallshots",
})

SheriffTab:AddDivider("TriggerBot & Loot")

SheriffTab:AddToggle("TriggerBot", {
    Text = "TriggerBot",
    Default = false,
    Tooltip = "Automatically pulls the trigger when hovering over the murderer",
}):AddKeyPicker("TriggerBotKey", {
    Default = "None",
    SyncToggleState = true,
    Mode = "Toggle",
    Text = "TriggerBot Keybind",
})

SheriffTab:AddSlider("TriggerDelay", {
    Text = "Trigger Delay",
    Default = 80,
    Min = 0,
    Max = 800,
    Rounding = 0,
    Suffix = " ms",
    Tooltip = "Reaction delay before triggering the shot",
})

SheriffTab:AddToggle("AutoLootGun", {
    Text = "Auto Loot Dropped Gun",
    Default = false,
    Tooltip = "Instantly teleports to dropped gun when playing as Innocent",
}):AddKeyPicker("AutoLootKey", {
    Default = "None",
    SyncToggleState = true,
    Mode = "Toggle",
    Text = "Auto Loot Keybind",
})

MurdererTab:AddToggle("MurderKillAll", {
    Text = "Murderer Kill All",
    Default = false,
    Tooltip = "Continuously teleports to every living player and executes knife strikes",
}):AddKeyPicker("KillAllKey", {
    Default = "None",
    SyncToggleState = true,
    Mode = "Toggle",
    Text = "Kill All Keybind",
})

MurdererTab:AddToggle("KillOnlySheriff", {
    Text = "Kill Only Sheriff",
    Default = false,
    Tooltip = "Teleports and eliminates only the Sheriff or Hero holder",
}):AddKeyPicker("KillSheriffKey", {
    Default = "None",
    SyncToggleState = true,
    Mode = "Toggle",
    Text = "Kill Sheriff Keybind",
})

local FlingGroup = Tabs.Combat:AddGroupbox({
    Side = "Right",
    Name = "Fling",
    IconName = "tornado",
})

FlingGroup:AddToggle("TouchFling", {
    Text = "Touch Fling",
    Default = false,
    Tooltip = "Applies extreme rotational impulse to fling anyone you collide with",
}):AddKeyPicker("TouchFlingKey", {
    Default = "None",
    SyncToggleState = true,
    Mode = "Toggle",
    Text = "Touch Fling Keybind",
})

FlingGroup:AddToggle("AntiFling", {
    Text = "Anti-Fling",
    Default = false,
    Tooltip = "Disables character collisions from other players to prevent being flung",
}):AddKeyPicker("AntiFlingKey", {
    Default = "None",
    SyncToggleState = true,
    Mode = "Toggle",
    Text = "Anti-Fling Keybind",
})

local CombatLiveGroup = Tabs.Combat:AddGroupbox({
    Side = "Right",
    Name = "Live Info",
    IconName = "activity",
})

CombatLiveGroup:AddLabel("CurrentTargetLabel", { Text = "Current Target: None", DoesWrap = true })
CombatLiveGroup:AddLabel("MurdererStatusLabel", { Text = "Murderer: None", DoesWrap = true })
CombatLiveGroup:AddLabel("RedirectsLabel", { Text = "Redirects: 0", DoesWrap = false })

AddSupportBox(Tabs.Combat)

local MovementGroup = Tabs.Movement:AddGroupbox({
    Side = "Left",
    Name = "Movement",
    IconName = "wind",
})

MovementGroup:AddToggle("Fly", {
    Text = "Fly",
    Default = false,
    Tooltip = "Flight enabled via WASD, Space (Up), and LeftCtrl (Down)",
}):AddKeyPicker("FlyKey", {
    Default = "None",
    SyncToggleState = true,
    Mode = "Toggle",
    Text = "Fly Keybind",
})

MovementGroup:AddSlider("FlySpeed", {
    Text = "Fly Speed",
    Default = 50,
    Min = 10,
    Max = 200,
    Rounding = 0,
    Suffix = " studs/s",
    Tooltip = "Horizontal and vertical flight movement speed",
})

MovementGroup:AddToggle("FlyAura", {
    Text = "Flight Animation Aura",
    Default = false,
    Tooltip = "Plays dynamic superhero/flying animation while in flight",
})

MovementGroup:AddToggle("BHop", {
    Text = "Bunny Hop (BHop)",
    Default = false,
    Tooltip = "Automatically jumps and accelerates movement momentum upon hitting the ground",
}):AddKeyPicker("BHopKey", {
    Default = "None",
    SyncToggleState = true,
    Mode = "Toggle",
    Text = "BHop Keybind",
})

MovementGroup:AddSlider("BHopPower", {
    Text = "BHop Power",
    Default = 1,
    Min = 1,
    Max = 10,
    Rounding = 0,
    Tooltip = "Acceleration multiplier applied during bunny hopping",
})

MovementGroup:AddToggle("InfJump", {
    Text = "Infinite Jump",
    Default = false,
    Tooltip = "Allows continuous jumping in mid-air",
}):AddKeyPicker("InfJumpKey", {
    Default = "None",
    SyncToggleState = true,
    Mode = "Toggle",
    Text = "Inf Jump Keybind",
})

MovementGroup:AddToggle("Noclip", {
    Text = "Noclip",
    Default = false,
    Tooltip = "Disables part collisions, allowing passage through walls and barriers",
}):AddKeyPicker("NoclipKey", {
    Default = "None",
    SyncToggleState = true,
    Mode = "Toggle",
    Text = "Noclip Keybind",
})

MovementGroup:AddSlider("JumpHeight", {
    Text = "Jump Height",
    Default = 50,
    Min = 10,
    Max = 100,
    Rounding = 0,
    Suffix = " %",
    Tooltip = "Scales player jump power",
})

local SpinGroup = Tabs.Movement:AddGroupbox({
    Side = "Right",
    Name = "Spin",
    IconName = "refresh-cw",
})

SpinGroup:AddToggle("SpinBot", {
    Text = "SpinBot",
    Default = false,
    Tooltip = "Rapidly spins character to disorient attackers",
}):AddKeyPicker("SpinBotKey", {
    Default = "None",
    SyncToggleState = true,
    Mode = "Toggle",
    Text = "SpinBot Keybind",
})

SpinGroup:AddSlider("SpinSpeed", {
    Text = "Spin Speed",
    Default = 10,
    Min = 1,
    Max = 60,
    Rounding = 0,
    Suffix = " °/tick",
    Tooltip = "Rotational degrees applied per physics tick",
})

AddSupportBox(Tabs.Movement)

local RoleEspGroup = Tabs.Visuals:AddGroupbox({
    Side = "Left",
    Name = "Role ESP",
    IconName = "users",
})

RoleEspGroup:AddToggle("MurdererESP", { Text = "Murderer ESP", Default = false, Tooltip = "Highlights the Murderer with distinct color outline" })
RoleEspGroup:AddToggle("SheriffESP", { Text = "Sheriff ESP", Default = false, Tooltip = "Highlights the Sheriff / Hero with distinct color outline" })
RoleEspGroup:AddToggle("InnocentESP", { Text = "Innocent ESP", Default = false, Tooltip = "Highlights innocent players with distinct color outline" })
RoleEspGroup:AddToggle("EspBoxes", { Text = "3D ESP Boxes", Default = false, Tooltip = "Renders 3D box adornments on player bounding boxes" })
RoleEspGroup:AddToggle("NameESP", { Text = "Name & Role ESP", Default = false, Tooltip = "Displays player name and role tag over heads" })
RoleEspGroup:AddToggle("GunESP", { Text = "Dropped Gun ESP", Default = false, Tooltip = "Highlights dropped revolver on the floor with billboard text" })
RoleEspGroup:AddToggle("PlayerMenu", { Text = "Floating Player Menu (👆)", Default = false, Tooltip = "Displays interaction button above player heads (Profile, Fling, Teleport)" })

local ChamsGroup = Tabs.Visuals:AddGroupbox({
    Side = "Right",
    Name = "Chams",
    IconName = "layers",
})

ChamsGroup:AddToggle("PlayerChams", { Text = "Player Chams", Default = false, Tooltip = "Applies glowing ForceField material and dual highlights to players" })
ChamsGroup:AddToggle("WeaponChams", { Text = "Weapon Chams", Default = false, Tooltip = "Applies glowing material to held weapons and items" })
ChamsGroup:AddToggle("ChamsAdaptive", { Text = "Adaptive Atmosphere Colors", Default = false, Tooltip = "Dynamically blends chams colors with sky, atmosphere and auras" })

local ChamsR = ChamsGroup:AddSlider("ChamsR", { Text = "Chams Red", Default = 90, Min = 0, Max = 255, Rounding = 0 })
local ChamsG = ChamsGroup:AddSlider("ChamsG", { Text = "Chams Green", Default = 190, Min = 0, Max = 255, Rounding = 0 })
local ChamsB = ChamsGroup:AddSlider("ChamsB", { Text = "Chams Blue", Default = 255, Min = 0, Max = 255, Rounding = 0 })

local WorldGroup = Tabs.Visuals:AddGroupbox({
    Side = "Left",
    Name = "World",
    IconName = "cloud-moon",
})

WorldGroup:AddToggle("CustomSky", { Text = "Custom Skybox", Default = false, Tooltip = "Replaces default game skybox with aesthetic textures" })
WorldGroup:AddDropdown("SkyMode", {
    Values = { "Pink", "PinkIshak", "Night", "Sunset", "Tropical", "RedNight" },
    Default = "Tropical",
    Text = "Sky Theme",
    Tooltip = "Select skybox atmosphere style",
})

WorldGroup:AddToggle("CustomAtmosphere", { Text = "Custom Atmosphere", Default = false, Tooltip = "Injects stylized lighting atmosphere effects" })
WorldGroup:AddSlider("AtmoDensity", { Text = "Atmosphere Density", Default = 0.35, Min = 0, Max = 1, Rounding = 2 })
WorldGroup:AddSlider("AtmoHaze", { Text = "Atmosphere Haze", Default = 0.9, Min = 0, Max = 2, Rounding = 2 })
WorldGroup:AddSlider("AtmoGlare", { Text = "Atmosphere Glare", Default = 0.12, Min = 0, Max = 1, Rounding = 2 })
WorldGroup:AddSlider("AtmoOffset", { Text = "Atmosphere Offset", Default = 0.25, Min = 0, Max = 1, Rounding = 2 })

WorldGroup:AddToggle("CustomCrosshair", { Text = "Custom Mouse Cursor", Default = false, Tooltip = "Overwrites mouse pointer with custom reticle" })
WorldGroup:AddDropdown("CrosshairStyle", {
    Values = { "Love Cursor", "Anime Cursor", "Tyanka Cursor", "Anime Love Cursor", "Tyanka Cursor 2", "Pixel Cursor", "Default Dot" },
    Default = "Love Cursor",
    Text = "Cursor Style",
})

local EffectsGroup = Tabs.Visuals:AddGroupbox({
    Side = "Right",
    Name = "Effects",
    IconName = "sparkles",
})

EffectsGroup:AddToggle("BulletTracker", { Text = "Bullet Tracer Beam", Default = false, Tooltip = "Draws vivid neon tracers on gunshots" })
    :AddColorPicker("BulletColor", { Default = Color3.fromRGB(255, 200, 50), Title = "Tracer Color" })
EffectsGroup:AddSlider("BulletSize", { Text = "Tracer Thickness", Default = 15, Min = 5, Max = 40, Rounding = 0 })

EffectsGroup:AddDivider("Jump Circles")
EffectsGroup:AddToggle("JumpCircleNeon", { Text = "Neon Jump Wave", Default = false, Tooltip = "Cyan neon cylinder shockwave on jump" })
EffectsGroup:AddToggle("JumpCircleShock", { Text = "Orange Shockwave", Default = false, Tooltip = "Dual orange-gold shockwave on jump" })
EffectsGroup:AddToggle("JumpCirclePulse", { Text = "Purple Pulse Ring", Default = false, Tooltip = "Expanding purple forcefield sphere on jump" })

EffectsGroup:AddDivider("Auras")
EffectsGroup:AddToggle("WingsAura", { Text = "Angelic Wings Aura", Default = false, Tooltip = "Attaches glowing celestial wing particle emitters" })
EffectsGroup:AddToggle("StarrBallAura", { Text = "Star Ball Aura", Default = false, Tooltip = "Attaches rotating golden star particles" })
EffectsGroup:AddToggle("RedAura", { Text = "Crimson Evil Aura", Default = false, Tooltip = "Attaches menacing blood-red flame particles" })

local RoleColorsGroup = Tabs.Visuals:AddGroupbox({
    Side = "Right",
    Name = "Role Colors",
    IconName = "palette",
})

RoleColorsGroup:AddLabel("Murderer Color"):AddColorPicker("ColorMurderer", { Default = Hub.RoleColors.Murderer, Title = "Murderer Color" })
RoleColorsGroup:AddLabel("Sheriff Color"):AddColorPicker("ColorSheriff", { Default = Hub.RoleColors.Sheriff, Title = "Sheriff Color" })
RoleColorsGroup:AddLabel("Hero Color"):AddColorPicker("ColorHero", { Default = Hub.RoleColors.Hero, Title = "Hero Color" })
RoleColorsGroup:AddLabel("Innocent Color"):AddColorPicker("ColorInnocent", { Default = Hub.RoleColors.Innocent, Title = "Innocent Color" })
RoleColorsGroup:AddLabel("Dead Color"):AddColorPicker("ColorDead", { Default = Hub.RoleColors.Dead, Title = "Dead Color" })

AddSupportBox(Tabs.Visuals)

local FarmGroup = Tabs.Farm:AddGroupbox({
    Side = "Left",
    Name = "Coin Farm",
    IconName = "coins",
})

FarmGroup:AddToggle("AutoFarmCoin", {
    Text = "Auto Farm Coins",
    Default = false,
    Tooltip = "Automatically collects coins in the map with safe velocity damping",
}):AddKeyPicker("AutoFarmKey", {
    Default = "None",
    SyncToggleState = true,
    Mode = "Toggle",
    Text = "Auto Farm Keybind",
})

FarmGroup:AddDivider("Farm Tracker")
FarmGroup:AddLabel("FarmRoundLabel", { Text = "Coins this round: 0 / 50", DoesWrap = false })
FarmGroup:AddLabel("FarmSessionLabel", { Text = "Session coins: 0", DoesWrap = false })
FarmGroup:AddLabel("FarmContainersLabel", { Text = "Containers found: 0", DoesWrap = false })

FarmGroup:AddButton({
    Text = "Rescan Coin Containers",
    Func = function()
        Hub:ScanCoinContainers()
        Library:Notify({
            Title = "Scriptware",
            Description = string.format("Containers scanned: %d found.", #Hub.State.FarmContainers),
            Time = 3,
            Icon = "check",
        })
    end,
    Tooltip = "Forces a fresh scan of active CoinContainer folders in workspace",
})

AddSupportBox(Tabs.Farm)

local EmotesGroup = Tabs.Fun:AddGroupbox({
    Side = "Left",
    Name = "Emotes",
    IconName = "music",
})

EmotesGroup:AddToggle("FortniteGriddy", { Text = "Fortnite Griddy", Default = false }):AddKeyPicker("GriddyKey", { Default = "None", SyncToggleState = true, Mode = "Toggle" })
EmotesGroup:AddToggle("FortniteTrollDance", { Text = "Fortnite Troll Dance", Default = false }):AddKeyPicker("TrollDanceKey", { Default = "None", SyncToggleState = true, Mode = "Toggle" })
EmotesGroup:AddToggle("KotoNaiDance", { Text = "Koto Nai Dance", Default = false }):AddKeyPicker("KotoNaiKey", { Default = "None", SyncToggleState = true, Mode = "Toggle" })
EmotesGroup:AddToggle("TornadoEmote", { Text = "Tornado Emote", Default = false }):AddKeyPicker("TornadoKey", { Default = "None", SyncToggleState = true, Mode = "Toggle" })

local SkinsGroup = Tabs.Fun:AddGroupbox({
    Side = "Right",
    Name = "Skins",
    IconName = "user-round",
})

SkinsGroup:AddToggle("RonaldoSkin", { Text = "Ronaldo Skin", Default = false }):AddKeyPicker("RonaldoSkinKey", { Default = "None", SyncToggleState = true, Mode = "Toggle" })
SkinsGroup:AddToggle("RonaldoEmote", { Text = "Ronaldo Emote", Default = false }):AddKeyPicker("RonaldoEmoteKey", { Default = "None", SyncToggleState = true, Mode = "Toggle" })
SkinsGroup:AddToggle("ElEtoYa", { Text = "El Eto Ya", Default = false }):AddKeyPicker("ElEtoYaKey", { Default = "None", SyncToggleState = true, Mode = "Toggle" })
SkinsGroup:AddToggle("LightYagami", { Text = "Light Yagami", Default = false }):AddKeyPicker("LightYagamiKey", { Default = "None", SyncToggleState = true, Mode = "Toggle" })
SkinsGroup:AddLabel("<i>Asset lists are placeholders — fill skinAssetIds in table.</i>", true)

local ToysGroup = Tabs.Fun:AddGroupbox({
    Side = "Left",
    Name = "Toys & Gadgets",
    IconName = "gift",
})

ToysGroup:AddToggle("JerkOff", { Text = "Jerk Off Tool", Default = false, Tooltip = "Adds custom fun tool to inventory" })
ToysGroup:AddToggle("NikilisPet", { Text = "Nikilis Companion Pet", Default = false, Tooltip = "Spawns floating Nikilis pet companion following you" })
ToysGroup:AddToggle("RyukPet", { Text = "Ryuk Companion Pet", Default = false, Tooltip = "Spawns floating Shinigami Ryuk pet companion" })
ToysGroup:AddToggle("DeathNote", { Text = "Death Note Notebook", Default = false, Tooltip = "Opens interactive Death Note targeting book GUI" })
ToysGroup:AddDropdown("DeathNoteStyle", { Values = { "Rotating", "Static", "Dark Glow" }, Default = "Rotating", Text = "Book Animation Style" })

local HudGroup = Tabs.Fun:AddGroupbox({
    Side = "Right",
    Name = "HUD Elements",
    IconName = "layout-grid",
})

HudGroup:AddToggle("KeyBindList", { Text = "Active Keybinds Overlay", Default = false, Tooltip = "Shows on-screen floating table of currently toggled keybinds" })
HudGroup:AddToggle("FpsBanner", { Text = "FPS Banner", Default = false, Tooltip = "Shows on-screen top FPS indicator" })
HudGroup:AddToggle("PingBanner", { Text = "Ping Banner", Default = false, Tooltip = "Shows on-screen top network ping indicator" })

AddSupportBox(Tabs.Fun)

local MenuGroup = Tabs.Settings:AddGroupbox({
    Side = "Left",
    Name = "Menu Configuration",
    IconName = "wrench",
})

MenuGroup:AddLabel("Menu Keybind"):AddKeyPicker("MenuKeybind", { Default = "RightShift", NoUI = true, Text = "Menu Keybind" })
Library.ToggleKeybind = Options.MenuKeybind

MenuGroup:AddToggle("OpenKeybindMenu", {
    Text = "Open Keybind Menu",
    Default = Library.KeybindFrame.Visible,
    Callback = function(val)
        Library.KeybindFrame.Visible = val
    end,
})

MenuGroup:AddToggle("ShowCustomCursor", {
    Text = "Enable Custom Cursor",
    Default = true,
    Callback = function(val)
        Library.ShowCustomCursor = val
    end,
})

MenuGroup:AddLabel("Cursor Color"):AddColorPicker("CustomCursorColor", {
    Default = Color3.fromRGB(215, 38, 61),
    Title = "Cursor Color",
    Callback = function(val)
        pcall(function()
            if Library.Cursor then Library.Cursor:ChangeIconColor(val) end
        end)
    end
})

MenuGroup:AddDropdown("CursorStyleDropdown", {
    Values = { "Skull", "Crosshair", "Default" },
    Default = "Skull",
    Text = "Cursor Icon Style",
    Callback = function(val)
        pcall(function()
            if Library.Cursor then
                if val == "Skull" then
                    Library.Cursor:ChangeIcon("skull")
                elseif val == "Crosshair" then
                    Library.Cursor:ChangeIcon("crosshair")
                else
                    Library.Cursor:ResetIcon()
                end
            end
        end)
    end
})

MenuGroup:AddDropdown("NotificationSide", {
    Values = { "Left", "Right" },
    Default = "Right",
    Text = "Notification Side",
    Callback = function(val)
        Library:SetNotifySide(val)
    end
})

MenuGroup:AddDropdown("DPIScale", {
    Values = { "75%", "90%", "100%", "115%", "125%", "150%" },
    Default = "100%",
    Text = "UI Scale",
    Callback = function(val)
        val = val:gsub("%%", "")
        local dpi = tonumber(val)
        if dpi then Library:SetDPIScale(dpi) end
    end
})

MenuGroup:AddToggle("UIScaleAuto", {
    Text = "Auto Executor DPI Scale",
    Default = true,
})

MenuGroup:AddButton({
    Text = "Apply Executor DPI Scale",
    Func = function()
        Library:SetDPIScale(ExecutorInfo.guiScale)
        Library:Notify({
            Title = "Scriptware",
            Description = string.format("Applied recommended scale: %d%% for %s", ExecutorInfo.guiScale, ExecutorInfo.name),
            Time = 3,
            Icon = "check",
        })
    end,
    Tooltip = "Applies optimal DPI scale matched with your executor profile",
})

MenuGroup:AddToggle("Watermark", {
    Text = "Watermark",
    Default = true,
})

local DangerGroup = Tabs.Settings:AddGroupbox({
    Side = "Left",
    Name = "Danger Zone",
    IconName = "alert-triangle",
})

DangerGroup:AddButton({
    Text = "Unload Scriptware",
    DoubleClick = true,
    Risky = true,
    Func = function()
        Window:AddDialog("UnloadConfirmDialog", {
            Title = "Unload Scriptware?",
            Description = "All active visual esp, hooks, folders and movement binds will be removed.",
            Icon = "alert-triangle",
            TitleColor = Color3.fromRGB(255, 60, 60),
            FooterButtons = {
                {
                    Text = "Cancel",
                    Func = function() end,
                },
                {
                    Text = "Unload",
                    Risky = true,
                    WaitTime = 2,
                    Func = function()
                        Library:Unload()
                    end,
                }
            }
        })
    end,
    Tooltip = "Safely unload the script and restore all game properties",
})

ThemeManager:ApplyToTab(Tabs.Settings)
SaveManager:BuildConfigSection(Tabs.Settings)

AddSupportBox(Tabs.Settings)

local CreditsGroup = Tabs.Credits:AddGroupbox({
    Side = "Left",
    Name = "Scriptware",
    IconName = "badge-check",
})

CreditsGroup:AddLabel("<b><font color=\"#D7263D\">Made by Scriptware</font></b>", false)
CreditsGroup:AddLabel("UI Library: Obsidian", false)
CreditsGroup:AddLabel("https://docs.mspaint.cc/obsidian", true)

AddSupportBox(Tabs.Credits)

local Watermark = Library:AddDraggableLabel({
    Text = "Scriptware | Innocent | 60 fps | 0 ms",
    Icon = "skull",
    IconPosition = "Left",
})

local TopBannersGui = Instance.new("ScreenGui")
TopBannersGui.Name = "ScriptwareTopBanners"
TopBannersGui.ResetOnSpawn = false
TopBannersGui.Parent = GetGuiParent()

local FpsBannerFrame = Instance.new("Frame", TopBannersGui)
FpsBannerFrame.Name = "FpsBanner"
FpsBannerFrame.Size = UDim2.new(0, 95, 0, 28)
FpsBannerFrame.Position = UDim2.new(0.5, -100, 0, 8)
FpsBannerFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
FpsBannerFrame.BackgroundTransparency = 0.2
FpsBannerFrame.Visible = false
Instance.new("UICorner", FpsBannerFrame).CornerRadius = UDim.new(0, 4)
local fpsStroke = Instance.new("UIStroke", FpsBannerFrame)
fpsStroke.Color = Color3.fromRGB(215, 38, 61)
fpsStroke.Thickness = 1

local FpsBannerLabel = Instance.new("TextLabel", FpsBannerFrame)
FpsBannerLabel.Size = UDim2.new(1, 0, 1, 0)
FpsBannerLabel.BackgroundTransparency = 1
FpsBannerLabel.Font = Enum.Font.SpecialElite
FpsBannerLabel.TextSize = 13
FpsBannerLabel.TextColor3 = Color3.fromRGB(235, 235, 245)
FpsBannerLabel.Text = "FPS: 60"

local PingBannerFrame = Instance.new("Frame", TopBannersGui)
PingBannerFrame.Name = "PingBanner"
PingBannerFrame.Size = UDim2.new(0, 95, 0, 28)
PingBannerFrame.Position = UDim2.new(0.5, 5, 0, 8)
PingBannerFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
PingBannerFrame.BackgroundTransparency = 0.2
PingBannerFrame.Visible = false
Instance.new("UICorner", PingBannerFrame).CornerRadius = UDim.new(0, 4)
local pingStroke = Instance.new("UIStroke", PingBannerFrame)
pingStroke.Color = Color3.fromRGB(59, 130, 246)
pingStroke.Thickness = 1

local PingBannerLabel = Instance.new("TextLabel", PingBannerFrame)
PingBannerLabel.Size = UDim2.new(1, 0, 1, 0)
PingBannerLabel.BackgroundTransparency = 1
PingBannerLabel.Font = Enum.Font.SpecialElite
PingBannerLabel.TextSize = 13
PingBannerLabel.TextColor3 = Color3.fromRGB(235, 235, 245)
PingBannerLabel.Text = "Ping: 0 ms"

Hub.State.FpsBannerFrame = FpsBannerFrame
Hub.State.PingBannerFrame = PingBannerFrame

local KeybindListFrame = Instance.new("Frame", TopBannersGui)
KeybindListFrame.Name = "ScriptwareKeybindList"
KeybindListFrame.Size = UDim2.new(0, 160, 0, 0)
KeybindListFrame.Position = UDim2.new(0.85, -160, 0.35, 0)
KeybindListFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
KeybindListFrame.BackgroundTransparency = 0.2
KeybindListFrame.AutomaticSize = Enum.AutomaticSize.Y
KeybindListFrame.Visible = false
Instance.new("UICorner", KeybindListFrame).CornerRadius = UDim.new(0, 4)
local kbStroke = Instance.new("UIStroke", KeybindListFrame)
kbStroke.Color = Color3.fromRGB(46, 50, 68)

local kbLayout = Instance.new("UIListLayout", KeybindListFrame)
kbLayout.Padding = UDim.new(0, 4)
kbLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

local kbHeader = Instance.new("TextLabel", KeybindListFrame)
kbHeader.Size = UDim2.new(1, 0, 0, 24)
kbHeader.BackgroundTransparency = 1
kbHeader.Font = Enum.Font.SpecialElite
kbHeader.TextSize = 13
kbHeader.TextColor3 = Color3.fromRGB(215, 38, 61)
kbHeader.Text = "Active Binds"

local kbContainer = Instance.new("Frame", KeybindListFrame)
kbContainer.Size = UDim2.new(1, -12, 0, 0)
kbContainer.BackgroundTransparency = 1
kbContainer.AutomaticSize = Enum.AutomaticSize.Y
local kbCLayout = Instance.new("UIListLayout", kbContainer)
kbCLayout.Padding = UDim.new(0, 3)

Hub.State.KeybindListFrame = KeybindListFrame

function Hub:UpdateRoleState()
    local myRole = Hub:GetPlayerRole(LocalPlayer)
    local murderer = Hub:FindMurderer()
    local sheriff = Hub:FindSheriff()

    Hub.State.MurdererName = murderer and murderer.Name or nil
    Hub.State.SheriffName = sheriff and sheriff.Name or nil

    pcall(function()
        if Options.StatusRole then
            local col = Hub.RoleColors[myRole] or Hub.RoleColors.Innocent
            Options.StatusRole:SetText(string.format("Your role: <font color=\"#%s\">%s</font>", col:ToHex(), myRole))
        end
        if Options.StatusMurderer then
            Options.StatusMurderer:SetText("Murderer: " .. (Hub.State.MurdererName or "Unknown"))
        end
        if Options.StatusSheriff then
            Options.StatusSheriff:SetText("Sheriff: " .. (Hub.State.SheriffName or "Unknown"))
        end
        if Options.MurdererStatusLabel then
            Options.MurdererStatusLabel:SetText("Murderer: " .. (Hub.State.MurdererName or "None"))
        end
    end)
end

function Hub:UpdateFarmLabels()
    pcall(function()
        local roundText = string.format("Coins this round: %d / %d", Hub.State.FarmCoinsThisRound, Hub.State.FarmRoundMax)
        if Options.StatusCoins then Options.StatusCoins:SetText(roundText) end
        if Options.FarmRoundLabel then Options.FarmRoundLabel:SetText(roundText) end
        if Options.FarmSessionLabel then Options.FarmSessionLabel:SetText(string.format("Session coins: %d", Hub.State.FarmSessionCoins)) end
        if Options.FarmContainersLabel then Options.FarmContainersLabel:SetText(string.format("Containers found: %d", #Hub.State.FarmContainers)) end
    end)
end

function Hub:ScanCoinContainers()
    local containers = {}
    for _, child in ipairs(workspace:GetChildren()) do
        for _, item in ipairs(child:GetChildren()) do
            if item.Name == "CoinContainer" then
                table.insert(containers, item)
            end
        end
    end
    Hub.State.FarmContainers = containers
    Hub.State.LastContainerScan = tick()
end

local function SetJumpCircle(activeName: string)
    local names = { "JumpCircleNeon", "JumpCircleShock", "JumpCirclePulse" }
    for _, name in ipairs(names) do
        if name ~= activeName and Toggles[name] and Toggles[name].Value then
            Toggles[name]:SetValue(false)
        end
    end
end

Toggles.JumpCircleNeon:OnChanged(function(val) if val then SetJumpCircle("JumpCircleNeon") end end)
Toggles.JumpCircleShock:OnChanged(function(val) if val then SetJumpCircle("JumpCircleShock") end end)
Toggles.JumpCirclePulse:OnChanged(function(val) if val then SetJumpCircle("JumpCirclePulse") end end)

local function HookJump(char: Model)
    local hum = char:WaitForChild("Humanoid", 5)
    if not hum then return end

    local conn = hum.StateChanged:Connect(function(_, newState)
        if newState == Enum.HumanoidStateType.Jumping then
            if tick() - Hub.State.LastJumpCircleTime < 0.12 then return end
            Hub.State.LastJumpCircleTime = tick()

            local cType = if Toggles.JumpCircleNeon.Value then "Neon"
                elseif Toggles.JumpCircleShock.Value then "Shock"
                elseif Toggles.JumpCirclePulse.Value then "Pulse"
                else nil

            if cType then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then Hub:SpawnJumpCircle(cType, hrp) end
            end
        end
    end)
    table.insert(Hub.Connections, conn)
end

Toggles.WingsAura:OnChanged(function(val) Hub:ApplyAura("WingsAura", val) end)
Toggles.StarrBallAura:OnChanged(function(val) Hub:ApplyAura("StarrBallAura", val) end)
Toggles.RedAura:OnChanged(function(val) Hub:ApplyAura("RedAura", val) end)

Toggles.CustomSky:OnChanged(function() Hub:ApplySkybox(Options.SkyMode.Value) end)
Options.SkyMode:OnChanged(function(val) if Toggles.CustomSky.Value then Hub:ApplySkybox(val) end Hub:ApplyAtmosphere() end)
Toggles.CustomAtmosphere:OnChanged(function() Hub:ApplyAtmosphere() end)
Options.AtmoDensity:OnChanged(function() Hub:ApplyAtmosphere() end)
Options.AtmoHaze:OnChanged(function() Hub:ApplyAtmosphere() end)
Options.AtmoGlare:OnChanged(function() Hub:ApplyAtmosphere() end)
Options.AtmoOffset:OnChanged(function() Hub:ApplyAtmosphere() end)
Toggles.CustomCrosshair:OnChanged(function() Hub:ApplyCrosshair() end)
Options.CrosshairStyle:OnChanged(function() Hub:ApplyCrosshair() end)

local function SetEmote(activeKey: string)
    local keys = { "FortniteGriddy", "FortniteTrollDance", "KotoNaiDance", "TornadoEmote" }
    for _, k in ipairs(keys) do
        if k ~= activeKey and Toggles[k] and Toggles[k].Value then
            Toggles[k]:SetValue(false)
        end
    end
end

for emoteKey, data in pairs(Hub.Assets.Emotes) do
    if Toggles[emoteKey] then
        Toggles[emoteKey]:OnChanged(function(val)
            if val then
                SetEmote(emoteKey)
                Hub:PlayEmote(emoteKey, data.id)
            else
                if Hub.State.ActiveEmoteKey == emoteKey then
                    Hub:StopEmote()
                end
            end
        end)
    end
end

Toggles.JerkOff:OnChanged(function(val)
    if val then
        Hub:CreateJerkOffTool()
    else
        local bp = LocalPlayer:FindFirstChild("Backpack")
        local char = LocalPlayer.Character
        if bp and bp:FindFirstChild("Jerk Off") then bp["Jerk Off"]:Destroy() end
        if char and char:FindFirstChild("Jerk Off") then char["Jerk Off"]:Destroy() end
    end
end)

Toggles.NikilisPet:OnChanged(function(val)
    if val then
        if Toggles.RyukPet.Value then Toggles.RyukPet:SetValue(false) end
        Hub:SpawnCompanionPet("Nikilis", Color3.fromRGB(59, 130, 246))
    else
        if Hub.State.ActivePetType == "Nikilis" then Hub:RemoveCompanionPet() end
    end
end)

Toggles.RyukPet:OnChanged(function(val)
    if val then
        if Toggles.NikilisPet.Value then Toggles.NikilisPet:SetValue(false) end
        Hub:SpawnCompanionPet("Ryuk", Color3.fromRGB(215, 38, 61))
    else
        if Hub.State.ActivePetType == "Ryuk" then Hub:RemoveCompanionPet() end
    end
end)

Toggles.DeathNote:OnChanged(function(val)
    Hub:ToggleDeathNote(val)
end)

Toggles.PlayerChams:OnChanged(function() Hub:RefreshPlayerChams() end)
Toggles.WeaponChams:OnChanged(function() Hub:RefreshWeaponChams() end)
Toggles.ChamsAdaptive:OnChanged(function() Hub:RefreshPlayerChams(); Hub:RefreshWeaponChams() end)

local charConn = LocalPlayer.CharacterAdded:Connect(function(newChar)
    task.wait(0.5)
    HookJump(newChar)

    if Toggles.WingsAura.Value then Hub:ApplyAura("WingsAura", true) end
    if Toggles.StarrBallAura.Value then Hub:ApplyAura("StarrBallAura", true) end
    if Toggles.RedAura.Value then Hub:ApplyAura("RedAura", true) end

    if Toggles.JerkOff.Value then Hub:CreateJerkOffTool() end

    if Hub.State.ActiveEmoteKey and Hub.Assets.Emotes[Hub.State.ActiveEmoteKey] then
        Hub:PlayEmote(Hub.State.ActiveEmoteKey, Hub.Assets.Emotes[Hub.State.ActiveEmoteKey].id)
    end

    if Toggles.PlayerChams.Value then Hub:RefreshPlayerChams() end
    if Toggles.WeaponChams.Value then Hub:RefreshWeaponChams() end

    if Toggles.NikilisPet.Value then Hub:SpawnCompanionPet("Nikilis", Color3.fromRGB(59, 130, 246)) end
    if Toggles.RyukPet.Value then Hub:SpawnCompanionPet("Ryuk", Color3.fromRGB(215, 38, 61)) end

    local hum = newChar:FindFirstChildOfClass("Humanoid")
    if hum and Options.JumpHeight then
        hum.JumpHeight = (Options.JumpHeight.Value / 50) * 7.2
    end
end)
table.insert(Hub.Connections, charConn)

if LocalPlayer.Character then
    HookJump(LocalPlayer.Character)
end

local renderConn = RunService.RenderStepped:Connect(function()
    if not Hub.Running then return end

    Hub.State.FpsCounter = Hub.State.FpsCounter + 1
    if tick() - Hub.State.FpsLastUpdate >= 1.0 then
        Hub.State.CurrentFps = Hub.State.FpsCounter
        Hub.State.FpsCounter = 0
        Hub.State.FpsLastUpdate = tick()
        if FpsBannerLabel then FpsBannerLabel.Text = "FPS: " .. tostring(Hub.State.CurrentFps) end
    end

    local ping = math.floor(LocalPlayer:GetNetworkPing() * 1000)
    if PingBannerLabel then PingBannerLabel.Text = "Ping: " .. tostring(ping) .. " ms" end

    if Hub.State.FpsBannerFrame then Hub.State.FpsBannerFrame.Visible = Toggles.FpsBanner and Toggles.FpsBanner.Value end
    if Hub.State.PingBannerFrame then Hub.State.PingBannerFrame.Visible = Toggles.PingBanner and Toggles.PingBanner.Value end

    if Toggles.Watermark and Toggles.Watermark.Value and Watermark then
        local myRole = Hub:GetPlayerRole(LocalPlayer)
        Watermark:SetText(string.format("Scriptware | %s | %d fps | %d ms", myRole, Hub.State.CurrentFps, ping))
    end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if Toggles.Fly and Toggles.Fly.Value and hrp and hum then
        if not Hub.State.FlyBodyVelocity or not Hub.State.FlyBodyVelocity.Parent then
            local bv = Instance.new("BodyVelocity")
            bv.Name = "ScriptwareFlyBV"
            bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            bv.Parent = hrp
            Hub.State.FlyBodyVelocity = bv
        end
        if not Hub.State.FlyBodyGyro or not Hub.State.FlyBodyGyro.Parent then
            local bg = Instance.new("BodyGyro")
            bg.Name = "ScriptwareFlyBG"
            bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
            bg.P = 90000
            bg.Parent = hrp
            Hub.State.FlyBodyGyro = bg
        end

        local cam = workspace.CurrentCamera
        local moveVec = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVec = moveVec + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVec = moveVec - cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVec = moveVec - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVec = moveVec + cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVec = moveVec + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveVec = moveVec - Vector3.new(0, 1, 0) end

        local flySpeed = Options.FlySpeed and Options.FlySpeed.Value or 50
        Hub.State.FlyBodyGyro.CFrame = cam.CFrame
        Hub.State.FlyBodyVelocity.Velocity = moveVec * flySpeed
        hum.PlatformStand = true
    else
        if Hub.State.FlyBodyVelocity then Hub.State.FlyBodyVelocity:Destroy(); Hub.State.FlyBodyVelocity = nil end
        if Hub.State.FlyBodyGyro then Hub.State.FlyBodyGyro:Destroy(); Hub.State.FlyBodyGyro = nil end
        if hum and not Hub.State.IsFlinging then hum.PlatformStand = false end
    end

    if Toggles.BHop and Toggles.BHop.Value and hum and hrp then
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) and hum.FloorMaterial ~= Enum.Material.Air then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
            local power = Options.BHopPower and Options.BHopPower.Value or 1
            local moveDir = hum.MoveDirection
            if moveDir.Magnitude > 0 then
                hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity + moveDir * (power * 4.5)
            end
        end
    end

    if Toggles.SpinBot and Toggles.SpinBot.Value and hrp then
        local spinSpd = Options.SpinSpeed and Options.SpinSpeed.Value or 10
        hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(spinSpd), 0)
    end

    if Toggles.TriggerBot and Toggles.TriggerBot.Value and Hub:FindSheriff() == LocalPlayer then
        local triggerDelay = (Options.TriggerDelay and Options.TriggerDelay.Value or 80) / 1000
        if tick() - Hub.State.LastTriggerBotTime >= triggerDelay then
            local target = Mouse.Target
            if target and target.Parent then
                local targetPlayer = Players:GetPlayerFromCharacter(target.Parent) or Players:GetPlayerFromCharacter(target.Parent.Parent)
                if targetPlayer and targetPlayer ~= LocalPlayer and Hub:GetPlayerRole(targetPlayer) == "Murderer" then
                    Hub.State.LastTriggerBotTime = tick()
                    Hub:ShootAtPlayer(targetPlayer)
                end
            end
        end
    end

    if Toggles.PlayerMenu and Toggles.PlayerMenu.Value then
        for _, menuFrame in ipairs(PlayerMenusFolder:GetChildren()) do
            local targetPlayer = Players:FindFirstChild(menuFrame.Name)
            if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local pos, onScreen = workspace.CurrentCamera:WorldToViewportPoint(targetPlayer.Character.HumanoidRootPart.Position)
                if onScreen then
                    local inset = GuiService:GetGuiInset()
                    menuFrame.Position = UDim2.new(0, pos.X - inset.X + 20, 0, pos.Y - inset.Y)
                    menuFrame.Visible = true
                else
                    menuFrame.Visible = false
                end
            else
                menuFrame:Destroy()
            end
        end
    else
        for _, child in ipairs(PlayerMenusFolder:GetChildren()) do
            child:Destroy()
        end
    end
end)
table.insert(Hub.Connections, renderConn)

local jumpReqConn = UserInputService.JumpRequest:Connect(function()
    if Toggles.InfJump and Toggles.InfJump.Value then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)
table.insert(Hub.Connections, jumpReqConn)

local steppedConn = RunService.Stepped:Connect(function()
    if not Hub.Running then return end

    local char = LocalPlayer.Character
    if char and Toggles.Noclip and Toggles.Noclip.Value then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end

    if Toggles.AntiFling and Toggles.AntiFling.Value and not Hub.State.IsFlinging then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                for _, part in ipairs(player.Character:GetChildren()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end
    end
end)
table.insert(Hub.Connections, steppedConn)

task.spawn(function()
    while Hub.Running do
        task.wait(0.08)
        if Toggles.AutoShootMurder and Toggles.AutoShootMurder.Value then
            if Hub:FindSheriff() == LocalPlayer then
                local murderer = Hub:FindMurderer() or Hub:FindSheriffNotSelf()
                if murderer and murderer.Character and murderer.Character:FindFirstChild("HumanoidRootPart") then
                    pcall(function()
                        if Options.CurrentTargetLabel then
                            Options.CurrentTargetLabel:SetText("Current Target: " .. murderer.Name)
                        end
                    end)

                    local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    local targetHRP = murderer.Character.HumanoidRootPart
                    if myHRP and targetHRP then
                        local dir = (targetHRP.Position - myHRP.Position).Unit * 50
                        local rayParams = RaycastParams.new()
                        rayParams.FilterType = Enum.RaycastFilterType.Exclude
                        rayParams.FilterDescendantsInstances = { LocalPlayer.Character }

                        local rayRes = workspace:Raycast(myHRP.Position, dir, rayParams)
                        if not rayRes or rayRes.Instance.Parent == murderer.Character or rayRes.Instance:IsDescendantOf(murderer.Character) then
                            Hub:ShootAtPlayer(murderer)
                        end
                    end
                else
                    pcall(function()
                        if Options.CurrentTargetLabel then Options.CurrentTargetLabel:SetText("Current Target: None") end
                    end)
                end
            end
        end
    end
end)

task.spawn(function()
    while Hub.Running do
        task.wait(0.2)
        if Toggles.WallShotMurder and Toggles.WallShotMurder.Value and Hub:FindSheriff() == LocalPlayer then
            local murderer = Hub:FindMurderer() or Hub:FindSheriffNotSelf()
            if murderer and murderer.Character and murderer.Character:FindFirstChild("HumanoidRootPart") then
                Hub:WallShotAtPlayer(murderer)
                local delayTime = Options.WallShotDelay and Options.WallShotDelay.Value or 3.5
                task.wait(delayTime)
            end
        end
    end
end)

task.spawn(function()
    while Hub.Running do
        task.wait(0.35)
        local isMurderer = Hub:GetPlayerRole(LocalPlayer) == "Murderer"
        if (Toggles.MurderKillAll.Value or Toggles.KillOnlySheriff.Value) and isMurderer then
            local char = LocalPlayer.Character
            local knife = char and char:FindFirstChild("Knife") or LocalPlayer.Backpack:FindFirstChild("Knife")
            local myHRP = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")

            if knife and myHRP and hum then
                if knife.Parent == LocalPlayer.Backpack then
                    hum:EquipTool(knife)
                    task.wait(0.08)
                end

                for _, player in ipairs(Players:GetPlayers()) do
                    if not Toggles.MurderKillAll.Value and not Toggles.KillOnlySheriff.Value then break end
                    if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                        local role = Hub:GetPlayerRole(player)
                        if Toggles.KillOnlySheriff.Value and role ~= "Sheriff" and role ~= "Hero" then
                            continue
                        end

                        local targetHum = player.Character:FindFirstChildOfClass("Humanoid")
                        if targetHum and targetHum.Health > 0 then
                            local origCFrame = myHRP.CFrame
                            myHRP.CFrame = player.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 1.2)
                            task.wait(0.04)
                            knife:Activate()
                            pcall(function()
                                local vp = workspace.CurrentCamera.ViewportSize
                                VirtualInputManager:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, true, game, 1)
                                task.wait(0.01)
                                VirtualInputManager:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, false, game, 1)
                            end)
                            task.wait(0.1)
                        end
                    end
                end
            end
        end
    end
end)

task.spawn(function()
    while Hub.Running do
        task.wait(0.3)
        if Toggles.AutoLootGun and Toggles.AutoLootGun.Value and Hub:GetPlayerRole(LocalPlayer) == "Innocent" then
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                for gunItem, _ in pairs(Hub.State.GunEspCache) do
                    if gunItem and gunItem.Parent and not gunItem:IsDescendantOf(char) then
                        local targetPos = gunItem:IsA("Model") and gunItem:GetPivot().Position or gunItem.Position
                        hrp.CFrame = CFrame.new(targetPos)
                        task.wait(0.05)
                        local targetPart = gunItem:IsA("Model") and (gunItem.PrimaryPart or gunItem:FindFirstChildWhichIsA("BasePart")) or gunItem
                        if targetPart and firetouchinterest then
                            firetouchinterest(hrp, targetPart, 0)
                            task.wait(0.02)
                            firetouchinterest(hrp, targetPart, 1)
                        end
                        break
                    end
                end
            end
        end
    end
end)

task.spawn(function()
    while Hub.Running do
        task.wait(0.05)
        if Toggles.AutoFarmCoin and Toggles.AutoFarmCoin.Value and Hub:GetPlayerRole(LocalPlayer) == "Innocent" then
            if tick() - Hub.State.LastContainerScan >= 2.0 or #Hub.State.FarmContainers == 0 then
                Hub:ScanCoinContainers()
            end

            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")

            if hrp and hum and hum.Health > 0 then
                local nearestCoin = nil
                local shortestDist = math.huge

                for _, container in ipairs(Hub.State.FarmContainers) do
                    if container.Parent then
                        for _, visual in ipairs(container:GetChildren()) do
                            local mainCoin = visual:FindFirstChild("MainCoin", true)
                            if mainCoin and mainCoin:IsA("BasePart") and mainCoin.Transparency == 0 then
                                local dist = (mainCoin.Position - hrp.Position).Magnitude
                                if dist < shortestDist then
                                    shortestDist = dist
                                    nearestCoin = mainCoin
                                end
                            end
                        end
                    end
                end

                if nearestCoin then
                    local targetPos = nearestCoin.Position - Vector3.new(0, 0.35, 0)
                    local dir = (targetPos - hrp.Position)
                    if dir.Magnitude > 1.5 then
                        hrp.CFrame = hrp.CFrame + (dir.Unit * math.min(dir.Magnitude, 0.8))
                        hrp.AssemblyLinearVelocity = Vector3.zero
                    else
                        pcall(function()
                            if firetouchinterest then
                                firetouchinterest(hrp, nearestCoin, 0)
                                task.wait(0.01)
                                firetouchinterest(hrp, nearestCoin, 1)
                            end
                        end)
                    end
                end
            end
        end
    end
end)

local function IsDroppedGun(item: Instance): boolean
    local lower = item.Name:lower()
    if (lower == "gun" or lower == "dropgun" or lower == "gundrop" or lower == "weapon") and (item:IsA("BasePart") or item:IsA("Model")) then
        local anc = item.Parent
        while anc and anc ~= workspace do
            if anc:FindFirstChild("Humanoid") or anc:IsA("Backpack") then
                return false
            end
            anc = anc.Parent
        end
        return true
    end
    return false
end

task.spawn(function()
    while Hub.Running do
        task.wait(0.25)
        pcall(function()

            for _, item in ipairs(workspace:GetDescendants()) do
                if IsDroppedGun(item) and not item:IsDescendantOf(LocalPlayer.Character) then
                    if Toggles.GunESP.Value and not Hub.State.GunEspCache[item] then
                        local hl = Instance.new("Highlight")
                        hl.Name = "ScriptwareGunESP"
                        hl.FillColor = Color3.fromRGB(46, 204, 113)
                        hl.OutlineColor = Color3.new(1, 1, 1)
                        hl.FillTransparency = 0.5
                        hl.OutlineTransparency = 0.2
                        hl.Parent = item

                        local bg = Instance.new("BillboardGui")
                        bg.Name = "ScriptwareGunText"
                        bg.Size = UDim2.new(0, 100, 0, 25)
                        bg.StudsOffset = Vector3.new(0, 2, 0)
                        bg.AlwaysOnTop = true
                        bg.Parent = item

                        local lbl = Instance.new("TextLabel", bg)
                        lbl.Size = UDim2.new(1, 0, 1, 0)
                        lbl.BackgroundTransparency = 1
                        lbl.Font = Enum.Font.SpecialElite
                        lbl.TextSize = 12
                        lbl.TextColor3 = Color3.fromRGB(46, 204, 113)
                        lbl.Text = "[DROPPED GUN]"

                        Hub.State.GunEspCache[item] = { Highlight = hl, Billboard = bg }
                    end
                end
            end

            for item, cache in pairs(Hub.State.GunEspCache) do
                if not Toggles.GunESP.Value or not item.Parent or item:IsDescendantOf(LocalPlayer.Character) then
                    if cache.Highlight then cache.Highlight:Destroy() end
                    if cache.Billboard then cache.Billboard:Destroy() end
                    Hub.State.GunEspCache[item] = nil
                end
            end

            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer then
                    local char = player.Character
                    if char then
                        local role = Hub:GetPlayerRole(player)
                        local roleColor = Hub.RoleColors[role] or Hub.RoleColors.Innocent

                        local espEnabled = (role == "Murderer" and Toggles.MurdererESP.Value) or
                                           ((role == "Sheriff" or role == "Hero") and Toggles.SheriffESP.Value) or
                                           (role == "Innocent" and Toggles.InnocentESP.Value)

                        local hl = char:FindFirstChild("ScriptwareRoleESP")
                        if espEnabled then
                            if not hl then
                                hl = Instance.new("Highlight")
                                hl.Name = "ScriptwareRoleESP"
                                hl.OutlineColor = Color3.new(1, 1, 1)
                                hl.FillTransparency = 0.35
                                hl.OutlineTransparency = 0.35
                                hl.Parent = char
                            end
                            hl.FillColor = roleColor
                        else
                            if hl then hl:Destroy() end
                        end

                        local hrp = char:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            local box = hrp:FindFirstChild("ScriptwareBoxESP")
                            if Toggles.EspBoxes.Value then
                                if not box then
                                    box = Instance.new("BoxHandleAdornment")
                                    box.Name = "ScriptwareBoxESP"
                                    box.Size = Vector3.new(4, 5.5, 2.5)
                                    box.AlwaysOnTop = true
                                    box.ZIndex = 5
                                    box.Transparency = 0.78
                                    box.Adornee = hrp
                                    box.Parent = hrp
                                end
                                box.Color3 = roleColor
                            else
                                if box then box:Destroy() end
                            end
                        end

                        local head = char:FindFirstChild("Head")
                        if head then
                            local nameGui = head:FindFirstChild("ScriptwareNameESP")
                            if Toggles.NameESP.Value then
                                if not nameGui then
                                    nameGui = Instance.new("BillboardGui")
                                    nameGui.Name = "ScriptwareNameESP"
                                    nameGui.Size = UDim2.new(0, 150, 0, 40)
                                    nameGui.StudsOffset = Vector3.new(0, 2.5, 0)
                                    nameGui.AlwaysOnTop = true
                                    nameGui.Parent = head

                                    local nameLbl = Instance.new("TextLabel", nameGui)
                                    nameLbl.Name = "PlayerName"
                                    nameLbl.Size = UDim2.new(1, 0, 0, 18)
                                    nameLbl.BackgroundTransparency = 1
                                    nameLbl.Font = Enum.Font.SpecialElite
                                    nameLbl.TextSize = 13
                                    nameLbl.TextColor3 = Color3.new(1, 1, 1)
                                    nameLbl.Text = player.DisplayName

                                    local roleLbl = Instance.new("TextLabel", nameGui)
                                    roleLbl.Name = "PlayerRole"
                                    roleLbl.Size = UDim2.new(1, 0, 0, 14)
                                    roleLbl.Position = UDim2.new(0, 0, 0, 18)
                                    roleLbl.BackgroundTransparency = 1
                                    roleLbl.Font = Enum.Font.SpecialElite
                                    roleLbl.TextSize = 11
                                end
                                local roleLbl = nameGui:FindFirstChild("PlayerRole")
                                if roleLbl then
                                    roleLbl.Text = "[" .. string.upper(role) .. "]"
                                    roleLbl.TextColor3 = roleColor
                                end
                            else
                                if nameGui then nameGui:Destroy() end
                            end
                        end

                        if Toggles.PlayerMenu.Value then
                            if not PlayerMenusFolder:FindFirstChild(player.Name) then
                                local frame = Instance.new("Frame")
                                frame.Name = player.Name
                                frame.Size = UDim2.new(0, 30, 0, 30)
                                frame.AnchorPoint = Vector2.new(0.5, 0.5)
                                frame.BackgroundTransparency = 1
                                frame.ZIndex = 50
                                frame.Parent = PlayerMenusFolder

                                local btn = Instance.new("TextButton", frame)
                                btn.Size = UDim2.new(1, 0, 1, 0)
                                btn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
                                btn.Text = "👆"
                                btn.TextSize = 16
                                btn.ZIndex = 50
                                Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
                                local btnStroke = Instance.new("UIStroke", btn)
                                btnStroke.Color = Color3.fromRGB(215, 38, 61)

                                local popup = Instance.new("Frame", frame)
                                popup.Size = UDim2.new(0, 140, 0, 100)
                                popup.Position = UDim2.new(1, 10, 0.5, -50)
                                popup.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
                                popup.BackgroundTransparency = 0.1
                                popup.Visible = false
                                popup.ZIndex = 55
                                Instance.new("UICorner", popup).CornerRadius = UDim.new(0, 6)
                                local popStroke = Instance.new("UIStroke", popup)
                                popStroke.Color = Color3.fromRGB(215, 38, 61)

                                local avatarImg = Instance.new("ImageLabel", popup)
                                avatarImg.Size = UDim2.new(0, 30, 0, 30)
                                avatarImg.Position = UDim2.new(0, 5, 0, 5)
                                avatarImg.BackgroundTransparency = 1
                                avatarImg.ZIndex = 56
                                Instance.new("UICorner", avatarImg).CornerRadius = UDim.new(1, 0)
                                pcall(function()
                                    avatarImg.Image = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
                                end)

                                local nameLbl = Instance.new("TextLabel", popup)
                                nameLbl.Size = UDim2.new(1, -45, 0, 30)
                                nameLbl.Position = UDim2.new(0, 40, 0, 5)
                                nameLbl.BackgroundTransparency = 1
                                nameLbl.Text = player.DisplayName
                                nameLbl.TextColor3 = Color3.new(1, 1, 1)
                                nameLbl.TextSize = 11
                                nameLbl.Font = Enum.Font.SpecialElite
                                nameLbl.TextXAlignment = Enum.TextXAlignment.Left
                                nameLbl.TextScaled = true
                                nameLbl.ZIndex = 56

                                local flingBtn = Instance.new("TextButton", popup)
                                flingBtn.Size = UDim2.new(1, -10, 0, 25)
                                flingBtn.Position = UDim2.new(0, 5, 0, 40)
                                flingBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
                                flingBtn.Text = "Fling Player"
                                flingBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
                                flingBtn.Font = Enum.Font.SpecialElite
                                flingBtn.TextSize = 11
                                flingBtn.ZIndex = 57
                                Instance.new("UICorner", flingBtn).CornerRadius = UDim.new(0, 4)

                                local tpBtn = Instance.new("TextButton", popup)
                                tpBtn.Size = UDim2.new(1, -10, 0, 25)
                                tpBtn.Position = UDim2.new(0, 5, 0, 70)
                                tpBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
                                tpBtn.Text = "Teleport to Player"
                                tpBtn.TextColor3 = Color3.fromRGB(100, 255, 100)
                                tpBtn.Font = Enum.Font.SpecialElite
                                tpBtn.TextSize = 11
                                tpBtn.ZIndex = 57
                                Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 4)

                                btn.MouseButton1Click:Connect(function()
                                    popup.Visible = not popup.Visible
                                end)

                                flingBtn.MouseButton1Click:Connect(function()
                                    Hub:FlingPlayer(player)
                                    popup.Visible = false
                                end)

                                tpBtn.MouseButton1Click:Connect(function()
                                    local myH = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                                    local theirH = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                                    if myH and theirH then
                                        myH.CFrame = theirH.CFrame * CFrame.new(0, 0, 3)
                                    end
                                    popup.Visible = false
                                end)
                            end
                        end
                    end
                end
            end
        end)
    end
end)

SaveManager:LoadAutoloadConfig()

local function CleanUnload()
    if Hub.Unloaded then return end
    Hub.Unloaded = true
    Hub.Running = false

    for _, conn in ipairs(Hub.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(Hub.Connections)

    for _, folder in ipairs(Hub.Folders) do
        if folder and folder.Parent then
            pcall(function() folder:Destroy() end)
        end
    end

    if TopBannersGui and TopBannersGui.Parent then
        pcall(function() TopBannersGui:Destroy() end)
    end

    if Hub.State.DeathNoteGui and Hub.State.DeathNoteGui.Parent then
        pcall(function() Hub.State.DeathNoteGui:Destroy() end)
    end

    if Hub.State.CurrentSkyInstance then
        pcall(function() Hub.State.CurrentSkyInstance:Destroy() end)
    end
    if Hub.State.CurrentAtmosphereInstance then
        pcall(function() Hub.State.CurrentAtmosphereInstance:Destroy() end)
    end

    Hub:RestorePartMaterials()
    Hub:RestoreWeaponMaterials()
    Hub:RemoveCompanionPet()
    Hub:StopEmote()
    Mouse.Icon = ""

    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local bv = hrp:FindFirstChild("ScriptwareFlyBV")
            if bv then bv:Destroy() end
            local bg = hrp:FindFirstChild("ScriptwareFlyBG")
            if bg then bg:Destroy() end
        end
    end

    if getgenv then
        getgenv().ScriptwareRunning = false
        getgenv().ScriptwareUnload = nil
    end

    Library:Notify({
        Title = "Scriptware",
        Description = "Unloaded. Thanks for using Scriptware!",
        Time = 4,
    })

    print("[Scriptware] Unloaded completely.")
end

if getgenv then
    getgenv().ScriptwareUnload = CleanUnload
end

Library:OnUnload(CleanUnload)
