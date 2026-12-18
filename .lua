-- >>> PARTE 1/7 <<<
--==================================================
-- Jean Hub PRIV v1 (WINDUI) - Completo y corregido
-- UI: WindUI | Créditos: Jean
-- Pega las 7 partes EN ORDEN, una debajo de otra, en un solo archivo.
--==================================================

local env = (getgenv and getgenv()) or _G
if env.JeanHubDestroy then pcall(env.JeanHubDestroy) end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local VU = game:GetService("VirtualUser")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer

-- === JUEGO ===
local MUSCLE_LEGENDS_PLACE_ID = 3623096087
if game.PlaceId ~= MUSCLE_LEGENDS_PLACE_ID then
    return warn("[Hub] Solo funciona en Muscle Legends.")
end

-- === ESTADO ===
local State = {
    Alive = true,
    AutoRepFarm = false, RepMode = "normal",
    AutoSell = { Enabled = false, SelectedPets = {}, KeepOnePerType = false },
    AutoEvo = { Enabled = false, SelectedPets = {}, KeepOneBase = false },
    AutoFarmBoss = false,
    BossSelection = {
        Boss1 = true, Boss2 = true, Boss3 = true, Boss4 = true, Boss5 = true, RainbowBoss = true,
    },
    AutoFarmingNormal = false, AutoFarmingRebirth = false, FastRebirth = false,
    AutoKill = false, AutoWhitelistFriends = true,
    AutoKillWhitelist = {},
    FastPunch = false, SpamPack = false, SpamPackType = "dano", ShowHealth = false,
    RebirthBoost = true, BoostTerms = {}, AntiLag = false,
    ShowOwnHP = true, ShowBossHP = false,
    KillTarget = nil, KillTargetEnabled = false,
    AutoSpinWheel = false, AntiAFK = true,
    Noclip = false, InfJump = false,
    AutoChristmasBoss = false, AutoChristmasSpots = false,
    AutoEquipWeight = false, ReequipWeightAfterRebirth = true,
    WalkSpeed = nil, JumpPower = nil, LowGraphics = false,
    BossBehind = false, BossHitbox = 12,
    PunchTurbo = false, PunchBurst = nil, PunchFreeze = false, TwistGuard = false, KillTurbo = false,
    RepBatch = 60, RepDelay = 0.03,
    RebirthTargetEnabled = false, RebirthTargetValue = 0,
    FpsBoost = false, OledSaver = false, FogRemoved = false, PopupShield = false,
    Fly = false, FlySpeed = 80, WaterWalk = false, AntiRagdoll = false, AntiFling = false,
    BodySize = nil, Headless = false, HideLeg = false, HideName = false,
    ToolName = "Weight", FastAttackTime = true, AttackTimeMs = 0, PunchAuto = true,
    InstantReps = false, FreeGifts = false, AutoCrystal = false, CrystalName = nil,
    BestPerk = nil, BestCount = 12,
    -- Navidad
    XmasEvade = false, XmasBehind = false, XmasHitbox = 14,
    -- Teleport
    _coords = nil, _wlInput = nil,
}

local Connections = {}
local function Track(c) table.insert(Connections, c); return c end

-- === CARGAR WINDUI ===
local WindUI
do
    local ok, lib = pcall(function()
        return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
    end)
    if ok and lib then WindUI = lib end
end
if not WindUI then
    return warn("[Hub] No se pudo cargar WindUI.")
end

local function Notify(titulo, texto)
    pcall(function()
        StarterGui:SetCore("SendNotification", { Title = titulo, Text = texto, Duration = 4 })
    end)
end

-- === UTILIDADES (con caché) ===
local cache = { hrp = nil, hum = nil }

local function GetCharacter() return player.Character end

local function GetHRP()
    local c = player.Character
    if not c then return nil end
    local h = cache.hrp
    if h and h.Parent == c then return h end
    h = c:FindFirstChild("HumanoidRootPart")
    cache.hrp = h
    return h
end

local function GetHum()
    local c = player.Character
    if not c then return nil end
    local h = cache.hum
    if h and h.Parent == c then return h end
    h = c:FindFirstChildOfClass("Humanoid")
    cache.hum = h
    return h
end

local function ApplyMovement()
    local h = GetHum()
    if not h then return end
    if State.WalkSpeed then h.WalkSpeed = State.WalkSpeed end
    if State.JumpPower then h.UseJumpPower = true; h.JumpPower = State.JumpPower end
end

Track(player.CharacterAdded:Connect(function(char)
    char:WaitForChild("Humanoid", 5)
    task.wait(0.2)
    ApplyMovement()
end))

-- === NÚMEROS (K ... Dc) ===
local SUFFIX = {
    K = 1e3, M = 1e6, B = 1e9, T = 1e12,
    QA = 1e15, QI = 1e18, SX = 1e21, SP = 1e24,
    OC = 1e27, NO = 1e30, DC = 1e33,
}
local NUM_STEPS = {
    { 1e33, "Dc" }, { 1e30, "No" }, { 1e27, "Oc" }, { 1e24, "Sp" },
    { 1e21, "Sx" }, { 1e18, "Qi" }, { 1e15, "Qa" }, { 1e12, "T" },
    { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" },
}

local function ToNum(v)
    if type(v) == "number" then return v end
    if type(v) ~= "string" then return tonumber(v) or 0 end
    local clean = v:gsub(",", "")
    local n = tonumber(clean)
    if n then return n end
    local num, suf = clean:match("^([%d%.]+)%s*(%a+)$")
    local mult = suf and SUFFIX[suf:upper()]
    if num and mult then return (tonumber(num) or 0) * mult end
    return 0
end

local function FormatNum(n)
    if type(n) ~= "number" or n ~= n then return "0" end
    if n == math.huge then return "inf" end
    local neg = n < 0
    if neg then n = -n end
    local sign = neg and "-" or ""
    if n < 1000 then return sign .. tostring(math.floor(n + 0.5)) end
    for i, base in ipairs(NUM_STEPS) do
        if n >= base[1] then
            local st = base
            local v = n / st[1]
            if v >= 999.5 and i > 1 then
                st = NUM_STEPS[i - 1]
                v = n / st[1]
            end
            local s = string.format(v >= 100 and "%.0f" or (v >= 10 and "%.1f" or "%.2f"), v)
            if s:find("%.") then
                s = s:gsub("0+$", "")
                s = s:gsub("%.$", "")
            end
            return sign .. s .. st[2]
        end
    end
    return sign .. tostring(math.floor(n))
end

local function GetStats()
    local ls = player:FindFirstChild("leaderstats")
    if not ls then return 0, 0 end
    local s, r = ls:FindFirstChild("Strength"), ls:FindFirstChild("Rebirths")
    return s and ToNum(s.Value) or 0, r and ToNum(r.Value) or 0
end

local function GetRequiredStrength(reb) return math.floor(5000 + 2500 * reb) end

-- === REMOTES EN CACHÉ ===
local RemoteCache = {}
local function FindRemote(key, folders, names)
    local r = RemoteCache[key]
    if r and r.Parent then return r end
    for _, fname in ipairs(folders) do
        local f = RS:FindFirstChild(fname)
        if f then
            for _, n in ipairs(names) do
                local o = f:FindFirstChild(n)
                if o and (o:IsA("RemoteEvent") or o:IsA("RemoteFunction")) then
                    RemoteCache[key] = o
                    return o
                end
            end
        end
    end
    return nil
end

local function GetMuscleEvent()
    local e = RemoteCache.muscle
    if e and e.Parent then return e end
    e = player:FindFirstChild("muscleEvent")
    RemoteCache.muscle = e
    return e
end

local function FirePunch()
    local ev = GetMuscleEvent()
    if ev then pcall(function() ev:FireServer("punch", "leftHand"); ev:FireServer("punch", "rightHand") end) end
end

local function FireRep(n)
    local ev = GetMuscleEvent()
    if not ev then return end
    pcall(function() for _ = 1, n or 1 do ev:FireServer("rep") end end)
end

local function CallRemote(remote, action, arg)
    return pcall(function()
        if remote:IsA("RemoteFunction") then remote:InvokeServer(action, arg)
        else remote:FireServer(action, arg) end
    end)
end

-- === MEJOR HERRAMIENTA DE EJERCICIO ===
local function BestExerciseName()
    local strength = GetStats()
    local best, bestScore = nil, -1
    for _, holder in ipairs({ player:FindFirstChild("Backpack"), player.Character }) do
        if holder then
            for _, t in ipairs(holder:GetChildren()) do
                local sg = t:IsA("Tool") and t:FindFirstChild("strengthGain")
                if sg then
                    local req = t:FindFirstChild("requiredAmount")
                    if not req or ToNum(req.Value) <= strength then
                        local score = ToNum(sg.Value)
                        for _, n in ipairs({ "durabilityGain", "agilityGain" }) do
                            local v = t:FindFirstChild(n)
                            if v then score = score + ToNum(v.Value) end
                        end
                        if score > bestScore then best, bestScore = t.Name, score end
                    end
                end
            end
        end
    end
    return best
end

local function EquipWeightOnce()
    local bp = player:FindFirstChild("Backpack")
    local char = player.Character
    if not bp or not char then return end
    local want = string.lower(State.ToolName or "Weight")
    if want == "auto" then want = string.lower(BestExerciseName() or "weight") end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and string.find(string.lower(t.Name), want, 1, true) then
            t.Parent = char
        end
    end
end

local function ParseNames(text)
    local set = {}
    for name in string.gmatch(text or "", "[^,]+") do
        local clean = string.lower((name:gsub("^%s+", ""):gsub("%s+$", "")))
        if clean ~= "" then set[clean] = true end
    end
    return set
end

-- === RENDIMIENTO ===
local Perf = { Ping = nil, Fps = 0, Lag = false }
local pingItem
local function ReadPing()
    if not pingItem then
        pcall(function() pingItem = Stats.Network.ServerStatsItem["Data Ping"] end)
    end
    if pingItem then
        local ok, v = pcall(pingItem.GetValue, pingItem)
        if ok and type(v) == "number" then return v end
    end
    return nil
end

local frames = 0
Track(RunService.Heartbeat:Connect(function() frames = frames + 1 end))

-- === AUTO REP ===
local REP_MODES = {
    normal = { batch = 55,  delay = 0.05 },
    fast   = { batch = 100, delay = 0.05 },
    ultra  = { batch = 100, delay = 0.01 },
}

local repThread = nil
local function StopAutoRep()
    State.AutoRepFarm = false
    Perf.Lag = false
    if repThread then
        pcall(task.cancel, repThread)
        repThread = nil
    end
end

local function StartAutoRep()
    if repThread then pcall(task.cancel, repThread); repThread = nil end
    State.AutoRepFarm = true
    repThread = task.spawn(function()
        local nextPing, lag = 0, false
        while State.Alive and State.AutoRepFarm do
            local now = os.clock()
            if now >= nextPing then
                nextPing = now + 0.5
                local p = ReadPing() or 0
                if p > 5000 then lag = true elseif p <= 500 then lag = false end
                Perf.Lag = lag
            end
            if lag then
                task.wait(0.2)
            else
                local m = (State.RepMode == "custom") and { batch = State.RepBatch, delay = State.RepDelay }
                    or REP_MODES[State.RepMode] or REP_MODES.normal
                FireRep(m.batch)
                task.wait(m.delay)
            end
        end
    end)
end

-- >>> FIN PARTE 1 (sigue la Parte 2) <<<
-- >>> PARTE 2/7 <<<
-- === PETS ===
local function GetAllPets()
    local out = {}
    local f = player:FindFirstChild("petsFolder")
    if not f then return out end
    for _, s in ipairs(f:GetChildren()) do
        if not string.find(string.lower(s.Name), "aura", 1, true) then
            if s:IsA("Folder") then
                for _, p in ipairs(s:GetChildren()) do out[#out + 1] = p end
            else
                out[#out + 1] = s
            end
        end
    end
    return out
end

local function GetEquippedSet()
    local set = {}
    local eq = player:FindFirstChild("equippedPets")
    if not eq then return set end
    for _, h in ipairs(eq:GetChildren()) do
        set[h] = true
        for _, d in ipairs(h:GetDescendants()) do
            if d:IsA("ObjectValue") and d.Value then set[d.Value] = true end
        end
    end
    return set
end

local SELL_NAMES = { "sellPetEvent", "sellPetRemote", "sellPet", "sellPetsEvent", "sellPetFunction" }
local EVO_NAMES = { "petEvolveEvent", "evolvePetEvent", "evolvePetRemote", "evoPetEvent", "evoPetRemote", "petEvolutionEvent" }
local EQUIP_NAMES = { "equipPetEvent", "equipPetRemote", "equipPet", "EquipPet", "equipPetsEvent", "EquipPetEvent" }

local function GetSellRemote() return FindRemote("sell", { "rEvents" }, SELL_NAMES) end
local function GetEvoRemote() return FindRemote("evo", { "rEvents" }, EVO_NAMES) end
local function GetEquipRemote() return FindRemote("equip", { "rEvents", "Remotes" }, EQUIP_NAMES) end

local function StartAutoSell()
    if State.AutoSell.Enabled then return end
    State.AutoSell.Enabled = true
    task.spawn(function()
        local remote = GetSellRemote()
        if not remote then
            State.AutoSell.Enabled = false
            return Notify("Auto Sell", "Remote de venta no encontrado.")
        end
        while State.Alive and State.AutoSell.Enabled do
            local selected = State.AutoSell.SelectedPets
            if next(selected) then
                local equipped = GetEquippedSet()
                local groups = {}
                for _, p in ipairs(GetAllPets()) do
                    if selected[string.lower(p.Name)] and not equipped[p] then
                        local g = groups[p.Name]
                        if not g then g = {}; groups[p.Name] = g end
                        g[#g + 1] = p
                    end
                end
                for _, list in pairs(groups) do
                    local limit = State.AutoSell.KeepOnePerType and (#list - 1) or #list
                    for i = 1, math.max(0, limit) do
                        if not State.AutoSell.Enabled then break end
                        if list[i] and list[i].Parent then CallRemote(remote, "sellPet", list[i]) end
                        task.wait(0.03)
                    end
                end
            end
            task.wait(0.5)
        end
    end)
end

local function StartAutoEvo()
    if State.AutoEvo.Enabled then return end
    State.AutoEvo.Enabled = true
    task.spawn(function()
        local remote = GetEvoRemote()
        if not remote then
            State.AutoEvo.Enabled = false
            return Notify("Auto Evo", "Remote de evolución no encontrado.")
        end
        while State.Alive and State.AutoEvo.Enabled do
            local selected = State.AutoEvo.SelectedPets
            if next(selected) then
                local groups = {}
                for _, p in ipairs(GetAllPets()) do
                    if selected[string.lower(p.Name)] then
                        local g = groups[p.Name]
                        if not g then g = {}; groups[p.Name] = g end
                        g[#g + 1] = p
                    end
                end
                for _, list in pairs(groups) do
                    local keep = State.AutoEvo.KeepOneBase and 1 or 0
                    for i = 1, #list - keep do
                        if not State.AutoEvo.Enabled then break end
                        if list[i] and list[i].Parent then CallRemote(remote, "evolvePet", list[i]) end
                        task.wait(0.08)
                    end
                end
            end
            task.wait(0.6)
        end
    end)
end

-- === EQUIPAR MASCOTAS POR NOMBRE ===
local function EquipPetsByName(names, count)
    local folder = player:FindFirstChild("petsFolder")
    local eq = GetEquipRemote()
    if not folder or not eq then return end
    local equipped = GetEquippedSet()
    local n = 0
    local function try(pet)
        if not equipped[pet] then CallRemote(eq, "equipPet", pet) end
        n = n + 1
        return n >= count
    end
    for _, want in ipairs(names) do
        for _, sub in ipairs(folder:GetChildren()) do
            if sub:IsA("Folder") then
                for _, pet in ipairs(sub:GetChildren()) do
                    if pet.Name == want and try(pet) then return end
                end
            elseif sub.Name == want and try(sub) then
                return
            end
        end
    end
end

-- === CHAOS PACK ===
local CHAOS_HEALTH = { "Mighty Monster" }
local CHAOS_DAMAGE = { "Wild Wizard" }

local function EquipChaosPack(tipo)
    if tipo == "vida" then EquipPetsByName(CHAOS_HEALTH, 12)
    elseif tipo == "dano" then EquipPetsByName(CHAOS_DAMAGE, 12) end
end

-- === MEJORES MASCOTAS / AURAS POR PERK ===
local BEST = {
    labels = { "% ganancia de fuerza", "% velocidad de reps", "fuerza (flat)", "durabilidad (flat)",
        "agilidad (flat)", "daño", "% daño a bosses", "% XP de mascotas" },
    map = {
        ["% ganancia de fuerza"] = "strengthGainPercent", ["% velocidad de reps"] = "repTimeBoostPercent",
        ["fuerza (flat)"] = "strength", ["durabilidad (flat)"] = "durability", ["agilidad (flat)"] = "agility",
        ["daño"] = "damage", ["% daño a bosses"] = "bossDamagePercent", ["% XP de mascotas"] = "petXpGainPercent",
    },
    auraWarned = false,
}

function BEST.Perk(item, perk)
    local pf = item:FindFirstChild("perksFolder")
    local v = pf and pf:FindFirstChild(perk)
    return v and ToNum(v.Value) or 0
end

function BEST.EquipPets(perk, count, silent)
    local eq = GetEquipRemote()
    if not eq then
        if not silent then Notify("Mascotas", "Remote de equipar no encontrado.") end
        return 0
    end
    local pets = GetAllPets()
    table.sort(pets, function(a, b)
        local va, vb = BEST.Perk(a, perk), BEST.Perk(b, perk)
        if va ~= vb then return va > vb end
        return BEST.Perk(a, "strength") > BEST.Perk(b, "strength")
    end)
    local equipped, n = GetEquippedSet(), 0
    for _, p in ipairs(pets) do
        if n >= count then break end
        if BEST.Perk(p, perk) > 0 then
            if not equipped[p] then
                CallRemote(eq, "equipPet", p)
                task.wait(0.05)
            end
            n = n + 1
        end
    end
    if not silent then
        Notify("Mascotas", n > 0 and ("Equipando " .. n .. " por «" .. perk .. "»") or "No hay mascotas con ese perk.")
    end
    return n
end

function BEST.EquipAura(perk, silent)
    local folder = player:FindFirstChild("powerUpsFolder")
    local ev = player:FindFirstChild("equipPowerUpEvent")
    if not folder or not ev then return false end
    local best, bestV = nil, 0
    local function consider(a)
        local v = BEST.Perk(a, perk)
        if v > bestV then best, bestV = a, v end
    end
    for _, c in ipairs(folder:GetChildren()) do
        if c:IsA("Folder") then
            for _, a in ipairs(c:GetChildren()) do consider(a) end
        else
            consider(c)
        end
    end
    if not best then
        if not silent then Notify("Aura", "No hay auras con ese perk.") end
        return false
    end
    local cur = player:FindFirstChild("equippedPowerUp")
    if cur and cur.Value == best then return true end
    pcall(function() ev:FireServer("equipPowerUp", best) end)
    task.wait(0.3)
    if cur and cur.Value ~= best then
        if not BEST.auraWarned then
            BEST.auraWarned = true
            Notify("Aura", "Envié «" .. best.Name .. "» pero el juego no la equipó (formato sin confirmar).")
        end
    elseif not silent then
        Notify("Aura", "Aura equipada: " .. best.Name)
    end
    return true
end

-- === PET/AURA 2x RENACIMIENTOS ===
local boostWarned = false

local function EquipOwned(matchFn, count)
    local folder = player:FindFirstChild("petsFolder")
    local eq = GetEquipRemote()
    if not folder or not eq then return 0 end
    local equipped = GetEquippedSet()
    local n, targets = 0, {}
    local function visit(item)
        if n < count and matchFn(string.lower(item.Name), item) then
            if not equipped[item] then CallRemote(eq, "equipPet", item) end
            n = n + 1
            targets[#targets + 1] = item
        end
    end
    for _, sub in ipairs(folder:GetChildren()) do
        visit(sub)
        if sub:IsA("Folder") then
            for _, it in ipairs(sub:GetChildren()) do visit(it) end
        end
    end
    return n, targets
end

local function AnyEquipped(list)
    local set = GetEquippedSet()
    for _, p in ipairs(list) do
        if set[p] then return true end
    end
    return false
end

local function IsRebirthItem(name, item)
    if string.find(name, "rebirth", 1, true) or string.find(name, "renac", 1, true) then return true end
    local pf = item and item:FindFirstChild("perksFolder")
    if pf then
        for _, c in ipairs(pf:GetChildren()) do
            if string.find(string.lower(c.Name), "rebirth", 1, true) then return true end
        end
    end
    return false
end

local auraWarned = false
local function EquipRebirthAura()
    local folder = player:FindFirstChild("powerUpsFolder")
    local ev = player:FindFirstChild("equipPowerUpEvent")
    if not folder or not ev then return false end
    local current = player:FindFirstChild("equippedPowerUp")
    local function try(aura)
        if not IsRebirthItem(string.lower(aura.Name), aura) then return false end
        if current and current.Value == aura then return true end
        pcall(function() ev:FireServer("equipPowerUp", aura) end)
        task.wait(0.3)
        if current and current.Value ~= aura and not auraWarned then
            auraWarned = true
            Notify("Rebirth", "Encontré un aura de renacimientos pero el juego no la equipó (formato del remote sin confirmar).")
        end
        return true
    end
    for _, child in ipairs(folder:GetChildren()) do
        if child:IsA("Folder") then
            for _, aura in ipairs(child:GetChildren()) do
                if try(aura) then return true end
            end
        elseif try(child) then
            return true
        end
    end
    return false
end

local function EquipRebirthBoost()
    local found = 0
    for _ = 1, 3 do
        local n, targets = EquipOwned(IsRebirthItem, 12)
        found = n
        if n == 0 or AnyEquipped(targets) then break end
        task.wait(0.25)
        if AnyEquipped(targets) then break end
    end
    local auraOk = false
    pcall(function() auraOk = EquipRebirthAura() end)
    if found == 0 and not auraOk then
        if not boostWarned then
            boostWarned = true
            Notify("Rebirth", "No hay perks de renacimientos: se usan los mejores perks de farmeo.")
        end
        pcall(BEST.EquipPets, "strengthGainPercent", 12, true)
        pcall(BEST.EquipPets, "repTimeBoostPercent", 12, true)
        pcall(BEST.EquipAura, "momentumGainPercent", true)
    end
    return found
end

-- === FAST PUNCH / TURBO ===
local FP = { orig = setmetatable({}, { __mode = "k" }), frame = 0, burst = nil, nextAdj = 0 }

local function PunchBurst(n)
    local ev = GetMuscleEvent()
    if not ev then return end
    pcall(function()
        for _ = 1, n do
            ev:FireServer("punch", "leftHand")
            ev:FireServer("punch", "rightHand")
        end
    end)
end

function FP.Tweak(tool, valueName, target, on)
    local v = tool and tool:FindFirstChild(valueName)
    if not (v and v:IsA("ValueBase")) then return end
    if on then
        if FP.orig[v] == nil then FP.orig[v] = v.Value end
        if v.Value ~= target then v.Value = target end
    elseif FP.orig[v] ~= nil then
        v.Value = FP.orig[v]
        FP.orig[v] = nil
    end
end

function FP.SetPunchTime(on)
    local target = (State.AttackTimeMs or 0) / 1000
    local bp, ch = player:FindFirstChild("Backpack"), player.Character
    FP.Tweak(bp and bp:FindFirstChild("Punch"), "attackTime", target, on)
    FP.Tweak(ch and ch:FindFirstChild("Punch"), "attackTime", target, on)
end

FP.repTools = { "Weight", "Pushups", "Situps", "Handstands" }
function FP.SetRepTime(on)
    for _, holder in ipairs({ player:FindFirstChild("Backpack"), player.Character }) do
        if holder then
            for _, n in ipairs(FP.repTools) do
                FP.Tweak(holder:FindFirstChild(n), "repTime", 0, on)
            end
        end
    end
end

local punchConns = {}

local function StopFastPunch()
    for i = #punchConns, 1, -1 do
        pcall(function() punchConns[i]:Disconnect() end)
        punchConns[i] = nil
    end
    FP.burst = nil
    pcall(FP.SetPunchTime, false)
end

local function PunchStep()
    if not State.Alive or not State.FastPunch then
        return StopFastPunch()
    end
    local ping = Perf.Ping or 0
    if ping > 600 then return end
    local cap = (State.PunchBurst or 24) * (State.PunchTurbo and 2.5 or 1)
    local n = cap
    if State.PunchAuto then
        local now = os.clock()
        if now >= FP.nextAdj then
            FP.nextAdj = now + 0.5
            local cur = FP.burst or math.min(8, cap)
            if ping < 150 then cur = cur * 1.25 + 1
            elseif ping > 350 then cur = cur * 0.6 end
            FP.burst = math.clamp(cur, math.min(2, cap), cap)
        end
        n = math.min(FP.burst or 8, cap)
    end
    PunchBurst(math.floor(n))

    FP.frame = FP.frame + 1
    if State.FastAttackTime and FP.frame % 30 == 0 then FP.SetPunchTime(true) end
    local char, hum = player.Character, GetHum()
    if char and hum and hum.Health > 0 then
        local punch = char:FindFirstChild("Punch")
        if not punch then
            local bp = player:FindFirstChild("Backpack")
            punch = bp and bp:FindFirstChild("Punch")
            if punch then
                if State.FastAttackTime then FP.SetPunchTime(true) end
                pcall(function() hum:EquipTool(punch) end)
            end
        else
            pcall(function() punch:Activate() end)
        end
    end
end

local function StartFastPunch()
    if #punchConns > 0 then return end
    if State.FastAttackTime then FP.SetPunchTime(true) end
    punchConns[1] = Track(RunService.Heartbeat:Connect(PunchStep))
    punchConns[2] = Track(RunService.Stepped:Connect(PunchStep))
end

local function StartInstantReps()
    if FP.repThread then return end
    FP.repThread = task.spawn(function()
        while State.Alive and State.InstantReps do
            pcall(FP.SetRepTime, true)
            task.wait(1)
        end
        pcall(FP.SetRepTime, false)
        FP.repThread = nil
    end)
end

local spamPackRunning = false
local function StartSpamPack()
    if spamPackRunning then return end
    spamPackRunning = true
    task.spawn(function()
        while State.Alive and State.SpamPack do
            pcall(EquipChaosPack, State.SpamPackType or "dano")
            task.wait(2)
        end
        spamPackRunning = false
    end)
end

-- >>> FIN PARTE 2 (sigue la Parte 3) <<<
-- >>> PARTE 3/7 <<<
-- === POSICIONES / TAGS ===
local function PosOf(inst)
    if not inst then return nil end
    if inst:IsA("ProximityPrompt") then return PosOf(inst.Parent) end
    if inst:IsA("BasePart") then return inst.Position end
    if inst:IsA("Attachment") then return inst.WorldPosition end
    if inst:IsA("Model") then
        local ok, cf = pcall(function() return inst:GetPivot() end)
        if ok and cf then return cf.Position end
        local pp = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)
        return pp and pp.Position or nil
    end
    return nil
end

local function GetBossList()
    local list, seen = {}, {}
    local function add(c)
        if not seen[c] and State.BossSelection[c.Name] then
            seen[c] = true
            table.insert(list, c)
        end
    end
    local ev = Workspace:FindFirstChild("Events")
    local arena = ev and ev:FindFirstChild("BossArena")
    if arena then
        for _, c in ipairs(arena:GetChildren()) do
            if c:IsA("Model") then add(c) end
        end
    end
    for _, c in ipairs(CollectionService:GetTagged("BossEventBoss")) do add(c) end
    return list
end

local function GetBossHealth(boss)
    local s = boss:FindFirstChild("stats")
    local hp = s and s:FindFirstChild("Health")
    if hp and hp:IsA("ValueBase") and type(hp.Value) == "number" then return hp.Value end
    local hum = boss:FindFirstChildOfClass("Humanoid")
    if hum then return hum.Health end
end

local function MakeHitbox(boss)
    if not boss then return nil end
    local size = State.BossHitbox or 12
    local e = boss:FindFirstChild("Hitbox")
    if e and e:IsA("BasePart") then
        e.Size = Vector3.new(size, size, size)
        return e
    end
    local base = boss:FindFirstChild("BossDamageHitbox", true) or boss:FindFirstChild("HumanoidRootPart", true) or boss.PrimaryPart or boss:FindFirstChildWhichIsA("BasePart")
    if not base then return nil end
    local hb = Instance.new("Part")
    hb.Name = "Hitbox"; hb.Size = Vector3.new(size, size, size); hb.Transparency = 1; hb.CanCollide = false; hb.CanTouch = true
    hb.Massless = true; hb.Anchored = false; hb.CFrame = base.CFrame
    local w = Instance.new("WeldConstraint"); w.Part0 = base; w.Part1 = hb; w.Parent = hb
    hb.Parent = boss
    return hb
end

-- === ATAQUE / BOSSES ===
local function AttackTarget(target, hitbox)
    local char = GetCharacter()
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end
    local bp = player:FindFirstChild("Backpack")
    local punch = char:FindFirstChild("Punch") or (bp and bp:FindFirstChild("Punch"))
    if punch and punch.Parent == bp then hum:EquipTool(punch) end
    local head = target:FindFirstChild("Head", true)
    local pos = head and head.Position or (hitbox.Position + Vector3.new(0, hitbox.Size.Y * 0.35, 0))
    local dest = pos + Vector3.new(0, 8, 0)
    if State.BossBehind then
        local root = target:FindFirstChild("HumanoidRootPart", true) or hitbox
        dest = pos - root.CFrame.LookVector * 6 + Vector3.new(0, 2, 0)
    end
    hrp.CFrame = CFrame.lookAt(dest, pos)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    local lh, rh = char:FindFirstChild("LeftHand"), char:FindFirstChild("RightHand")
    if lh and rh then
        pcall(function()
            firetouchinterest(hitbox, rh, 0); firetouchinterest(hitbox, rh, 1)
            firetouchinterest(hitbox, lh, 0); firetouchinterest(hitbox, lh, 1)
        end)
    end
    PunchBurst(State.PunchTurbo and 20 or 3)
    if punch and punch.Parent == char then pcall(function() punch:Activate() end) end
end

local ChestSeen = setmetatable({}, { __mode = "k" })

local function FindChest()
    for _, c in ipairs(CollectionService:GetTagged("BossEventChest")) do
        if c:IsDescendantOf(Workspace) and not ChestSeen[c]
            and not CollectionService:HasTag(c, "ChristmasBossChestSpot")
            and not CollectionService:HasTag(c, "ChristmasHouseChestSpot") then
            local p = c:FindFirstChild("bossChestPrompt", true)
            local part = p and p.Parent or c:FindFirstChildWhichIsA("BasePart", true)
            if part and part:IsA("BasePart") then return c, p, part end
        end
    end
end

local function StandNear(pos, prompt)
    local hrp = GetHRP()
    if not hrp or not pos then return end
    local reach = (prompt and prompt.MaxActivationDistance) or 10
    local dist = math.clamp(reach * 0.5, 3, 6)
    local away = hrp.Position - pos
    away = Vector3.new(away.X, 0, away.Z)
    if away.Magnitude < 1 then away = Vector3.new(1, 0, 0) end
    local target = pos + away.Unit * dist + Vector3.new(0, 3, 0)
    hrp.CFrame = CFrame.lookAt(target, Vector3.new(pos.X, target.Y, pos.Z))
    hrp.AssemblyLinearVelocity = Vector3.zero
end

local function ClaimChest(boss, prompt, part)
    ChestSeen[boss] = true
    task.wait(0.3)
    StandNear(part.Position, prompt)
    task.wait(0.2)
    for _ = 1, 6 do
        if not State.AutoFarmBoss or not boss.Parent then break end
        local ok = false
        if prompt and prompt.Parent and type(fireproximityprompt) == "function" then ok = pcall(fireproximityprompt, prompt) end
        if not ok then
            pcall(function()
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                task.wait(0.1)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
            end)
        end
        task.wait(0.5)
    end
end

local function StartBossFarm()
    if State.AutoFarmBoss then return end
    State.AutoFarmBoss = true
    task.spawn(function()
        while State.Alive and State.AutoFarmBoss do
            pcall(function()
                local chest, prompt, part = FindChest()
                if chest and part then ClaimChest(chest, prompt, part); return end
                local hrp = GetHRP()
                local best, bestD = nil, math.huge
                for _, b in ipairs(GetBossList()) do
                    local hp = GetBossHealth(b)
                    if hp == nil or hp > 0 then
                        local base = b:FindFirstChild("BossDamageHitbox", true) or b.PrimaryPart or b:FindFirstChildWhichIsA("BasePart", true)
                        local d = (hrp and base) and (hrp.Position - base.Position).Magnitude or 0
                        if d < bestD then best = b; bestD = d end
                    end
                end
                if not best then return end
                local hb = best:FindFirstChild("BossDamageHitbox", true)
                if not (hb and hb:IsA("BasePart")) then hb = MakeHitbox(best) end
                if hb then AttackTarget(best, hb) end
            end)
            task.wait(0.02)
        end
    end)
end

-- === REBIRTH ===
local REBIRTH_PACK_PETS = {"Swift Samurai","Omega Overlord","Mythic Boss Pet","Legendary Boss Pet","Rainbow Boss Pet","Zeus Spark","Epic Boss Pet"}

local function DoRebirthLoop(flagKey, usePacks, fast)
    task.spawn(function()
        while State.Alive and State[flagKey] do
            local _, curReb = GetStats()
            if State.RebirthTargetEnabled and State.RebirthTargetValue > 0 and curReb >= State.RebirthTargetValue then
                State[flagKey] = false
                Notify("Rebirth", "Meta alcanzada: " .. FormatNum(curReb))
                break
            end
            if usePacks then pcall(function() EquipPetsByName(REBIRTH_PACK_PETS, 12) end) end
            if State.RebirthBoost then pcall(EquipRebirthBoost) end
            task.wait(fast and 0.1 or 0.5)
            local need = GetRequiredStrength(select(2, GetStats()))
            while GetStats() < need and State[flagKey] do
                FireRep(fast and 100 or 31)
                task.wait(fast and 0.01 or 0.05)
            end
            if not State[flagKey] then break end
            local _, before = GetStats()
            local rEvents = RS:FindFirstChild("rEvents")
            local rr = rEvents and rEvents:FindFirstChild("rebirthRemote")
            if not rr then break end
            local attempts = 0
            repeat
                pcall(function() rr:InvokeServer("rebirthRequest") end)
                task.wait(fast and 0.1 or 0.3)
                attempts = attempts + 1
            until select(2, GetStats()) > before or not State[flagKey] or attempts > 20
            if State.ReequipWeightAfterRebirth then
                task.wait(0.5)
                pcall(EquipWeightOnce)
            end
            task.wait(fast and 0.3 or 1)
        end
    end)
end

-- === CONTADOR DE RENAS ===
local RebirthCounter = { Start = nil, Last = nil, Reb = nil, First = nil }
local function UpdateRebirthCounter()
    local _, reb = GetStats()
    if RebirthCounter.Reb == nil then
        RebirthCounter.Reb = reb
        RebirthCounter.First = reb
        RebirthCounter.Start = tick()
        RebirthCounter.Last = tick()
    elseif reb > RebirthCounter.Reb then
        RebirthCounter.Reb = reb
        RebirthCounter.Last = tick()
    end
end

-- === JUGADORES / KILL ===
local friendCache = {}
local function IsFriend(plr)
    local c = friendCache[plr.UserId]
    if c == nil then
        friendCache[plr.UserId] = "pending"
        task.spawn(function()
            local ok, res = pcall(function() return player:IsFriendsWith(plr.UserId) end)
            friendCache[plr.UserId] = (ok and res) and true or false
        end)
        return true
    end
    return c == true or c == "pending"
end

local function IsWhitelisted(plr)
    if State.AutoWhitelistFriends and IsFriend(plr) then return true end
    return State.AutoKillWhitelist[plr.UserId] == true
end

local function KillPunch()
    PunchBurst(State.KillTurbo and 30 or 4)
end

local function KillRoot(plr)
    local ch = plr.Character
    local h = ch and ch:FindFirstChildOfClass("Humanoid")
    local r = ch and ch:FindFirstChild("HumanoidRootPart")
    if h and r and h.Health > 0 then return r end
end

local function PickKillTarget()
    if State.KillTargetEnabled and State.KillTarget then
        local p = Players:FindFirstChild(State.KillTarget)
        if p and p ~= player then
            local r = KillRoot(p)
            if r then return r end
        end
    end
    if State.AutoKill then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= player and not IsWhitelisted(plr) then
                local r = KillRoot(plr)
                if r then return r end
            end
        end
    end
end

local killConn = nil
local function StartAutoKill()
    if killConn then return end
    local frame = 0
    killConn = Track(RunService.Heartbeat:Connect(function()
        if not State.Alive or not (State.AutoKill or State.KillTargetEnabled) then
            if killConn then killConn:Disconnect(); killConn = nil end
            return
        end
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local myHum = GetHum()
        if not hrp or not myHum or myHum.Health <= 0 then return end
        local troot = PickKillTarget()
        if not troot then return end
        hrp.CFrame = troot.CFrame * CFrame.new(0, 0, 2)
        hrp.AssemblyLinearVelocity = Vector3.zero
        KillPunch()
        frame = frame + 1
        if State.KillTurbo and frame % 30 == 1 then FP.SetPunchTime(true) end
        if State.KillTurbo or frame % 3 == 0 then
            local punch = char:FindFirstChild("Punch")
            if punch then pcall(function() punch:Activate() end) end
        end
    end))
end

-- === NAVIDAD (base, se amplía en la Parte 7) ===
local XMAS = {
    bosses = { "Cookie Crusher", "Frostfang Yeti", "Peppermint Commander", "Krampus Warlord", "North Star Titan" },
    boss = "Cookie Crusher",
    bossOn = false, chestOn = false, adventOn = false,
    visited = setmetatable({}, { __mode = "k" }),
    chestCooldown = 20, adventCooldown = 60,
    gen = 0, running = false,
}

function XMAS.FindBoss()
    for _, c in ipairs(CollectionService:GetTagged("ChristmasBoss")) do
        if c:IsA("Model") and c.Name == XMAS.boss and c:IsDescendantOf(Workspace) then return c end
    end
end

function XMAS.PromptOf(o)
    if o:IsA("ProximityPrompt") then return o end
    local p = o:FindFirstChildWhichIsA("ProximityPrompt", true)
    if p then return p end
    if o.Parent and o.Parent ~= Workspace then
        p = o.Parent:FindFirstChildWhichIsA("ProximityPrompt", true)
        if p then return p end
    end
    local model = o:FindFirstAncestorOfClass("Model")
    return model and model:FindFirstChildWhichIsA("ProximityPrompt", true) or nil
end

function XMAS.Pick(tag, matchBoss)
    local hrp = GetHRP()
    if not hrp then return nil end
    local now = os.clock()
    local key = string.lower(XMAS.boss):gsub("%s", "")
    local first = string.lower(XMAS.boss):match("^(%S+)")
    local all, matched = {}, {}
    for _, o in ipairs(CollectionService:GetTagged(tag)) do
        if o:IsDescendantOf(Workspace) and (XMAS.visited[o] or 0) <= now then
            local prompt = XMAS.PromptOf(o)
            local pos = PosOf(o)
            if prompt and prompt.Enabled and pos then
                local e = { o = o, prompt = prompt, pos = pos, d = (hrp.Position - pos).Magnitude }
                all[#all + 1] = e
                if matchBoss then
                    local cur = o
                    while cur and cur ~= Workspace do
                        local n = string.lower(cur.Name):gsub("%s", "")
                        if string.find(n, key, 1, true) or (first and string.find(n, first, 1, true)) then
                            matched[#matched + 1] = e
                            break
                        end
                        cur = cur.Parent
                    end
                end
            end
        end
    end
    local list = (#matched > 0) and matched or all
    local best
    for _, e in ipairs(list) do
        if not best or e.d < best.d then best = e end
    end
    return best
end

function XMAS.Claim(e, cooldown)
    XMAS.visited[e.o] = os.clock() + cooldown
    StandNear(e.pos, e.prompt)
    task.wait(0.25)
    for _ = 1, 4 do
        local prompt = e.prompt
        if not (prompt and prompt.Parent) then break end
        pcall(function() prompt.HoldDuration = 0 end)
        if type(fireproximityprompt) == "function" then
            pcall(fireproximityprompt, prompt)
        else
            pcall(function()
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                task.wait(0.1)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
            end)
        end
        task.wait(0.3)
    end
end

function XMAS.Step()
    local boss, bossAlive = nil, false
    if XMAS.bossOn then
        boss = XMAS.FindBoss()
        if boss then
            local hp = GetBossHealth(boss)
            bossAlive = (hp == nil or hp > 0)
        end
    end
    if XMAS.adventOn then
        local e = XMAS.Pick("AdventCalendarPrompt", false)
        if e then return XMAS.Claim(e, XMAS.adventCooldown) end
    end
    if XMAS.chestOn and not bossAlive then
        local e = XMAS.Pick("ChristmasBossChestSpot", true)
        if e then return XMAS.Claim(e, XMAS.chestCooldown) end
    end
    if bossAlive then
        local hb = boss:FindFirstChild("BossDamageHitbox", true)
        if not (hb and hb:IsA("BasePart")) then hb = MakeHitbox(boss) end
        if hb then AttackTarget(boss, hb) end
    end
end

function XMAS.Refresh()
    State.AutoChristmasBoss = XMAS.bossOn
    State.AutoChristmasSpots = XMAS.chestOn or XMAS.adventOn
    if not (XMAS.bossOn or XMAS.chestOn or XMAS.adventOn) then
        XMAS.gen = XMAS.gen + 1
        XMAS.running = false
        return
    end
    if XMAS.running then return end
    XMAS.running = true
    local gen = XMAS.gen
    task.spawn(function()
        while State.Alive and gen == XMAS.gen do
            pcall(XMAS.Step)
            task.wait(0.05)
        end
        if gen == XMAS.gen then XMAS.running = false end
    end)
end

function XMAS.StopAll()
    XMAS.bossOn, XMAS.chestOn, XMAS.adventOn = false, false, false
    XMAS.Refresh()
end

-- >>> FIN PARTE 3 (sigue la Parte 4) <<<
-- >>> PARTE 4/7 <<<
-- === BARRAS DE VIDA ===
local healthGui = Instance.new("ScreenGui")
healthGui.Name = "JeanHealthBars"
healthGui.ResetOnSpawn = false
healthGui.Parent = player:WaitForChild("PlayerGui")

local HP = { bars = {}, boss = {}, acc = 0 }

local function HPDestroy(tbl, key)
    local d = tbl[key]
    if d and d.gui then pcall(function() d.gui:Destroy() end) end
    tbl[key] = nil
end

local function HPClear(tbl)
    for k in pairs(tbl) do HPDestroy(tbl, k) end
end

local function HPMake(adornee, width, offsetY)
    local gui = Instance.new("BillboardGui")
    gui.Name = "HPBar"
    gui.Adornee = adornee
    gui.AlwaysOnTop = true
    gui.Size = UDim2.fromOffset(width or 150, 18)
    gui.StudsOffset = Vector3.new(0, offsetY or 2.6, 0)
    gui.MaxDistance = 500
    gui.Parent = healthGui

    local bg = Instance.new("Frame")
    bg.Size = UDim2.fromScale(1, 1)
    bg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    bg.BorderSizePixel = 0
    bg.Parent = gui

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale(1, 1)
    fill.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
    fill.BorderSizePixel = 0
    fill.Parent = bg

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextStrokeTransparency = 0.4
    label.TextSize = 11
    label.Font = Enum.Font.GothamBold
    label.Text = ""
    label.Parent = bg

    return { gui = gui, fill = fill, label = label, max = 0 }
end

local function ReadHP(model)
    local stats = model:FindFirstChild("stats")
    local hv = stats and stats:FindFirstChild("Health")
    if hv and hv:IsA("ValueBase") and type(hv.Value) == "number" then
        local mv = stats:FindFirstChild("MaxHealth")
        return hv.Value, (mv and type(mv.Value) == "number") and mv.Value or nil
    end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum then return hum.Health, hum.MaxHealth end
end

local function HPSet(d, name, cur, max)
    cur = cur or 0
    if max and (max ~= max or max == math.huge) then max = nil end
    d.max = max or math.max(d.max or 0, cur)
    local ratio = d.max > 0 and math.clamp(cur / d.max, 0, 1) or 0
    d.fill.Size = UDim2.fromScale(ratio, 1)
    d.fill.BackgroundColor3 = Color3.fromRGB(255 * (1 - ratio), 200 * ratio, 0)
    d.label.Text = string.format("%s  %s / %s", name, FormatNum(cur), FormatNum(d.max))
    d.gui.Enabled = cur > 0
end

local function HPSync()
    local live = {}
    if State.ShowHealth then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= player or State.ShowOwnHP then
                local char = plr.Character
                local head = char and char:FindFirstChild("Head")
                if head then
                    live[plr] = true
                    local d = HP.bars[plr]
                    if not d or not d.gui.Parent or d.gui.Adornee ~= head then
                        HPDestroy(HP.bars, plr)
                        d = HPMake(head, 150, 2.6)
                        HP.bars[plr] = d
                    end
                    local cur, max = ReadHP(char)
                    HPSet(d, plr.Name, cur, max)
                end
            end
        end
    end
    for plr in pairs(HP.bars) do
        if not live[plr] then HPDestroy(HP.bars, plr) end
    end

    local liveB = {}
    if State.ShowBossHP then
        for _, b in ipairs(GetBossList()) do
            local base = b:FindFirstChild("BossDamageHitbox", true) or b.PrimaryPart or b:FindFirstChildWhichIsA("BasePart", true)
            if base then
                liveB[b] = true
                local d = HP.boss[b]
                if not d or not d.gui.Parent or d.gui.Adornee ~= base then
                    HPDestroy(HP.boss, b)
                    d = HPMake(base, 210, 8)
                    HP.boss[b] = d
                end
                local cur, max = ReadHP(b)
                HPSet(d, b.Name, cur, max)
            end
        end
    end
    for b in pairs(HP.boss) do
        if not liveB[b] then HPDestroy(HP.boss, b) end
    end
end

Track(RunService.Heartbeat:Connect(function(dt)
    HP.acc = HP.acc + dt
    if HP.acc < 0.1 then return end
    HP.acc = 0
    if State.ShowHealth or State.ShowBossHP or next(HP.bars) or next(HP.boss) then
        pcall(HPSync)
    end
end))

-- === FUNCIONES EXTRA ===
local function FindPlayerByName(text)
    text = string.lower(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if text == "" then return nil end
    for _, p in ipairs(Players:GetPlayers()) do
        if string.lower(p.Name) == text or string.lower(p.DisplayName) == text then return p end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if string.find(string.lower(p.Name), text, 1, true) or string.find(string.lower(p.DisplayName), text, 1, true) then
            return p
        end
    end
end

local function WhitelistPlayer(text, add)
    local plr = FindPlayerByName(text)
    if not plr or plr == player then return Notify("Whitelist", "Jugador no encontrado.") end
    State.AutoKillWhitelist[plr.UserId] = add and true or nil
    Notify("Whitelist", plr.Name .. (add and " agregado." or " quitado."))
end

local function StopBossFarm() State.AutoFarmBoss = false end

local function RebirthReport()
    local _, reb = GetStats()
    local C = RebirthCounter
    if not C.Start then return Notify("Renas", "Aún sin datos.") end
    local gained = reb - (C.First or reb)
    local hours = math.max((tick() - C.Start) / 3600, 1 / 3600)
    Notify("Renas", string.format("Total: %s | Ganadas: %s | %s/hora | Ping: %s ms | FPS: %d",
        FormatNum(reb), FormatNum(gained), FormatNum(gained / hours), tostring(math.floor(Perf.Ping or 0)), Perf.Fps))
end

-- === CALCULADORA ===
local CALC = { t0 = nil, last = {}, gain = { str = 0, dur = 0, reb = 0 }, paragraph = nil, lastUi = 0 }
local CALC_PERIODS = { { "Hora", 3600 }, { "Día", 86400 }, { "Semana", 604800 }, { "Mes", 2592000 } }

local function FindStatValue(name)
    local holders = { player:FindFirstChild("leaderstats"), player }
    for _, holder in ipairs(holders) do
        local v = holder and holder:FindFirstChild(name)
        if v and v:IsA("ValueBase") then return ToNum(v.Value) end
    end
    local low = string.lower(name)
    for _, holder in ipairs(holders) do
        if holder then
            for _, c in ipairs(holder:GetChildren()) do
                if c:IsA("ValueBase") and string.find(string.lower(c.Name), low, 1, true) then
                    return ToNum(c.Value)
                end
            end
        end
    end
    return nil
end

local function CalcFmt(v)
    if v >= 1000 then return FormatNum(v) end
    local s = string.format("%.1f", v)
    if s:sub(-2) == ".0" then s = s:sub(1, -3) end
    return s
end

local function CalcTime(sec)
    sec = math.floor(sec)
    return string.format("%dh %02dm %02ds", math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60)
end

local function CalcUpdate()
    local s, d, r = FindStatValue("Strength"), FindStatValue("Durability"), FindStatValue("Rebirths")
    local L = CALC.last
    if not CALC.t0 then
        CALC.t0 = tick()
    else
        if s and L.str and s > L.str then CALC.gain.str = CALC.gain.str + (s - L.str) end
        if d and L.dur and d > L.dur then CALC.gain.dur = CALC.gain.dur + (d - L.dur) end
        if r and L.reb and r > L.reb then CALC.gain.reb = CALC.gain.reb + (r - L.reb) end
    end
    L.str, L.dur, L.reb = s, d, r
end

local function CalcReset()
    CALC.t0 = nil
    CALC.last = {}
    CALC.gain = { str = 0, dur = 0, reb = 0 }
    CalcUpdate()
    Notify("Calculadora", "Medición reiniciada.")
end

local function CalcRows()
    local elapsed = CALC.t0 and (tick() - CALC.t0) or 0
    if elapsed < 10 then return nil, elapsed end
    local rows = {}
    local function add(name, gain, found)
        if not found then
            rows[#rows + 1] = { name, nil, "no encontrada en este juego" }
            return
        end
        local rate = gain / elapsed
        local parts = {}
        for _, p in ipairs(CALC_PERIODS) do
            parts[#parts + 1] = p[1] .. ": " .. CalcFmt(rate * p[2])
        end
        rows[#rows + 1] = { name, gain, table.concat(parts, " | ") }
    end
    add("Fuerza", CALC.gain.str, CALC.last.str ~= nil)
    add("Durabilidad", CALC.gain.dur, CALC.last.dur ~= nil)
    add("Renacimientos", CALC.gain.reb, CALC.last.reb ~= nil)
    return rows, elapsed
end

local function CalcText()
    local rows, elapsed = CalcRows()
    if not rows then return "Midiendo... espera unos segundos." end
    local lines = { "Tiempo medido: " .. CalcTime(elapsed) }
    for _, r in ipairs(rows) do
        lines[#lines + 1] = r[2] and string.format("%s (ganado: %s)", r[1], CalcFmt(r[2])) or r[1]
        lines[#lines + 1] = "  " .. r[3]
    end
    return table.concat(lines, "\n")
end

local function CalcNotify()
    local rows = CalcRows()
    if not rows then return Notify("Calculadora", "Midiendo... espera unos segundos.") end
    for _, r in ipairs(rows) do
        Notify(r[1], (r[2] and ("Ganado: " .. CalcFmt(r[2]) .. "\n") or "") .. (r[3]:gsub(" | ", "\n")))
    end
end

local function CalcTick()
    CalcUpdate()
    local now = tick()
    if CALC.paragraph and now - CALC.lastUi >= 2 then
        CALC.lastUi = now
        local text = CalcText()
        pcall(function() CALC.paragraph:SetDesc(text) end)
    end
end

-- === RENDIMIENTO ===
local EX = {
    perf = { dts = {}, n = 0, peak = 0, pings = {}, lastUi = 0 },
    orig = {}, fog = nil, c0 = {}, paragraph = nil, scanParagraph = nil,
    shieldWords = { "strength", "durab", "agil" },
}
setmetatable(EX.orig, { __mode = "k" })
EX.shielded = setmetatable({}, { __mode = "k" })

function EX.PerfSample(dt)
    local P = EX.perf
    if dt <= 0 or dt > 1 then return end
    P.n = (P.n % 600) + 1
    P.dts[P.n] = dt
    local fps = 1 / dt
    if fps < 1000 and fps > P.peak then P.peak = fps end
end

function EX.PerfStats()
    local P = EX.perf
    local count = #P.dts
    if count < 10 then return nil end
    local list, sum = {}, 0
    for i = 1, count do list[i] = P.dts[i]; sum = sum + P.dts[i] end
    table.sort(list, function(a, b) return a > b end)
    local k = math.max(1, math.floor(count * 0.01))
    local worst = 0
    for i = 1, k do worst = worst + list[i] end
    return count / sum, k / worst, P.peak
end

function EX.PingSample()
    local p = ReadPing()
    if not p then return end
    local t = EX.perf.pings
    t[#t + 1] = p
    if #t > 30 then table.remove(t, 1) end
end

function EX.PingStats()
    local t = EX.perf.pings
    if #t == 0 then return nil end
    local jitter = 0
    for i = 2, #t do jitter = jitter + math.abs(t[i] - t[i - 1]) end
    return t[#t], (#t > 1) and (jitter / (#t - 1)) or 0
end

function EX.PerfText()
    local lines = {}
    local avg, low, peak = EX.PerfStats()
    if avg then
        lines[#lines + 1] = string.format("FPS: %d | 1%% low: %d | Pico: %d",
            math.floor(avg + 0.5), math.floor(low + 0.5), math.floor(peak + 0.5))
    else
        lines[#lines + 1] = "FPS: midiendo..."
    end
    local ping, jit = EX.PingStats()
    lines[#lines + 1] = ping and string.format("Ping: %d ms | Jitter: %.1f ms", math.floor(ping + 0.5), jit) or "Ping: n/d"
    local rx, tx = 0, 0
    pcall(function() rx = Stats.DataReceiveKbps; tx = Stats.DataSendKbps end)
    lines[#lines + 1] = string.format("Red: bajada %.1f KB/s | subida %.1f KB/s", tonumber(rx) or 0, tonumber(tx) or 0)
    local mem, heap = 0, 0
    pcall(function() mem = Stats:GetTotalMemoryUsageMb() end)
    pcall(function() heap = collectgarbage("count") / 1024 end)
    lines[#lines + 1] = string.format("Memoria: %d MB | Heap Lua: %.1f MB", math.floor((tonumber(mem) or 0) + 0.5), tonumber(heap) or 0)
    return table.concat(lines, "\n")
end

function EX.PerfTick()
    EX.PingSample()
    local now = tick()
    if EX.paragraph and now - EX.perf.lastUi >= 2 then
        EX.perf.lastUi = now
        local text = EX.PerfText()
        pcall(function() EX.paragraph:SetDesc(text) end)
    end
end

function EX.Purge()
    pcall(function() collectgarbage("collect") end)
    Notify("Memoria", "Recolector de basura ejecutado.")
end

function EX.SetFpsCap(n)
    if type(setfpscap) == "function" then
        pcall(setfpscap, n)
        Notify("FPS", n == 0 and "Sin límite de FPS." or ("Límite: " .. n .. " FPS."))
    else
        Notify("FPS", "Tu executor no soporta setfpscap.")
    end
end

-- === RECURSOS Y MISIONES ===
local RES = { paragraph = nil, qparagraph = nil, lastUi = 0 }

local function RVal(container, name)
    local v = container and container:FindFirstChild(name)
    if v and v:IsA("ValueBase") then return ToNum(v.Value) end
end

function RES.Text()
    local ls = player:FindFirstChild("leaderstats")
    local gc = player:FindFirstChild("GymCurrencies")
    local lines = {}
    local function add(label, v, fmt)
        if v ~= nil then lines[#lines + 1] = label .. ": " .. (fmt and fmt(v) or FormatNum(v)) end
    end
    add("Fuerza", RVal(ls, "Strength"))
    add("Durabilidad", RVal(player, "Durability"))
    add("Agilidad", RVal(player, "Agility"))
    add("Renacimientos", RVal(ls, "Rebirths"))
    add("Multiplicador de renas", RVal(player, "rebirthMultiplier"))
    add("Tokens de renacer", RVal(player, "RebirthTokens"))
    add("Kills", RVal(ls, "Kills"))
    add("Brawls", RVal(ls, "Brawls"))
    add("Gemas", RVal(player, "Gems"))
    add("Fragmentos Overcharged", RVal(player, "OverchargedShards"))
    add("Caramelos (Candy Corn)", RVal(player, "CandyCorn"))
    add("Copos de nieve", RVal(gc, "Snowflakes"))
    add("Bastones de caramelo", RVal(gc, "CandyCanes"))
    add("Fichas alien", RVal(gc, "AlienTokens"))
    add("Almas", RVal(player, "Souls"))
    add("Medallas", RVal(player, "Medals"))
    add("Tokens de intercambio", RVal(player, "TradeTokens"))
    add("Puntos de clan", RVal(player, "ClanPoints"))
    add("Karma bueno / malo", RVal(player, "goodKarma"), function(g)
        return FormatNum(g) .. " / " .. FormatNum(RVal(player, "evilKarma") or 0)
    end)
    local cap = RVal(player, "maxPetCapacity")
    if cap then lines[#lines + 1] = string.format("Mascotas: %d / %d", #GetAllPets(), cap) end
    local ap = player:FindFirstChild("equippedPowerUp")
    if ap and ap:IsA("ObjectValue") and ap.Value then lines[#lines + 1] = "Aura equipada: " .. ap.Value.Name end
    local bt = player:FindFirstChild("boostTimersFolder")
    if bt then
        for _, b in ipairs(bt:GetChildren()) do
            if b:IsA("ValueBase") then
                local sec = math.max(0, math.floor(ToNum(b.Value)))
                lines[#lines + 1] = string.format("Boost %s: %02d:%02d:%02d",
                    b.Name, math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60)
            end
        end
    end
    return #lines > 0 and table.concat(lines, "\n") or "Sin datos todavía."
end

function RES.QuestText()
    local q = player:FindFirstChild("Quests")
    if not q then return "Sin misiones." end
    local lines = {}
    for _, group in ipairs(q:GetChildren()) do
        lines[#lines + 1] = "== " .. group.Name .. " =="
        for _, quest in ipairs(group:GetChildren()) do
            local req = quest:FindFirstChild("requirements")
            local rv = req and req:GetChildren()[1]
            if rv and rv:IsA("ValueBase") then
                local goal = ToNum(rv.Value)
                local prog = rv:FindFirstChild("progress")
                local p = prog and ToNum(prog.Value) or 0
                lines[#lines + 1] = string.format("%s %s  %s/%s (%s)",
                    p >= goal and "[x]" or "[ ]", quest.Name, FormatNum(p), FormatNum(goal), rv.Name)
            end
        end
    end
    return #lines > 0 and table.concat(lines, "\n") or "Sin misiones."
end

function RES.Tick()
    local now = tick()
    if now - RES.lastUi < 3 then return end
    RES.lastUi = now
    if RES.paragraph then
        local t = RES.Text()
        pcall(function() RES.paragraph:SetDesc(t) end)
    end
    if RES.qparagraph then
        local t = RES.QuestText()
        pcall(function() RES.qparagraph:SetDesc(t) end)
    end
end

-- === REGALOS GRATIS ===
local freeGiftThread = nil
local function StartFreeGifts()
    if freeGiftThread then return end
    freeGiftThread = task.spawn(function()
        while State.Alive and State.FreeGifts do
            local r = RS:FindFirstChild("rEvents")
            local rf = r and r:FindFirstChild("freeGiftClaimRemote")
            if rf then
                for i = 1, 8 do
                    if not State.FreeGifts then break end
                    pcall(function() rf:InvokeServer("claimGift", i) end)
                    task.wait(0.3)
                end
            end
            for _ = 1, 60 do
                if not (State.Alive and State.FreeGifts) then break end
                task.wait(1)
            end
        end
        freeGiftThread = nil
    end)
end

-- >>> FIN PARTE 4 (sigue la Parte 5) <<<
-- >>> PARTE 5/7 <<<
-- === DESTINOS DE TELETRANSPORTE ===
local DEST = { inst = {}, names = {}, sel = nil, plr = nil }

function DEST.Pos(inst)
    if not inst then return nil end
    local p = PosOf(inst)
    if p then return p end
    local bp = inst:FindFirstChildWhichIsA("BasePart", true)
    return bp and bp.Position or nil
end

function DEST.Refresh()
    DEST.inst, DEST.names = {}, {}
    local function add(label, inst)
        if inst and DEST.Pos(inst) then
            DEST.inst[label] = inst
            DEST.names[#DEST.names + 1] = label
        end
    end
    -- Zero Degrees y sus puntos
    local zg = Workspace:FindFirstChild("ZeroDegreesGym")
    add("Zero Degrees Gym", zg)
    if zg then
        local ice = zg:FindFirstChild("IceUpgrades")
        add("Zero Degrees: mejoras de hielo", ice)
        add("Zero Degrees: vendedor", ice and ice:FindFirstChild("IceUpgrades_Shopkeeper_Group"))
        add("Zero Degrees: portal de regreso", zg:FindFirstChild("ZD_FrostReturnPortal"))
        local map = zg:FindFirstChild("Map")
        add("Zero Degrees: centro", map and map:FindFirstChild("CenterPiece"))
        add("Zero Degrees: gigante de hielo", map and map:FindFirstChild("FrostGiantInIce"))
    end
    -- Cristales del mapa (uno por zona)
    local mc = Workspace:FindFirstChild("mapCrystalsFolder")
    if mc then
        for _, c in ipairs(mc:GetChildren()) do
            add("Cristal: " .. c.Name, c)
        end
    end
    -- Portales (tag "Portal")
    for i, p in ipairs(CollectionService:GetTagged("Portal")) do
        local name = p.Name ~= "" and p.Name or ("Portal " .. i)
        add("Portal: " .. name, p)
    end
    -- Eventos de unión (tag "JoinEvent")
    for i, p in ipairs(CollectionService:GetTagged("JoinEvent")) do
        local name = p.Name ~= "" and p.Name or ("Evento " .. i)
        add("Evento: " .. name, p)
    end
    -- Gym principal y mejoras
    local gym = Workspace:FindFirstChild("Gym")
    if gym then
        add("Gym principal", gym)
        for _, c in ipairs(gym:GetChildren()) do
            if c:IsA("Model") and (string.find(string.lower(c.Name), "shop", 1, true)
                or string.find(string.lower(c.Name), "upgrade", 1, true)) then
                add("Gym: " .. c.Name, c)
            end
        end
    end
    -- Boss Arena
    local ev = Workspace:FindFirstChild("Events")
    local arena = ev and ev:FindFirstChild("BossArena")
    if arena then
        add("Boss Arena", arena)
    end
    -- Mapa principal
    local mainMap = Workspace:FindFirstChild("Map") or Workspace:FindFirstChild("World")
    if mainMap then
        add("Mapa principal", mainMap)
    end
end

-- >>> FIN PARTE 5 (sigue la Parte 6) <<<
-- >>> PARTE 6/7 <<<
--==================================================
-- UI WindUI completa: todos los tabs conectados a las funciones de las Partes 1-5
--==================================================

local Window
do
    local ok, win = pcall(function()
        return WindUI:CreateWindow({
            Title = "Jean Hub PRIV v1",
            Icon = "rbxassetid://10734950309",
            Author = "Jean",
            Folder = "JeanHub",
            Size = UDim2.fromOffset(580, 460),
            Transparent = true,
            Theme = "Dark",
            SideBarWidth = 180,
            HasOutline = true,
            KeySystem = false,
        })
    end)
    if ok and win then Window = win end
end

if not Window then
    return warn("[Hub] No se pudo crear la ventana WindUI.")
end

local function WNotify(title, text)
    pcall(function()
        Window:Notify({ Title = title, Content = text, Duration = 4 })
    end)
end

-- ============================================================
-- TAB: FARM
-- ============================================================
local FarmTab = Window:Tab({ Title = "Farm", Icon = "rbxassetid://10734950309" })

local FarmSection = FarmTab:Section({ Title = "Auto Rep" })

FarmSection:Toggle({
    Title = "Auto Rep",
    Desc = "Farmea repeticiones automáticamente",
    Value = false,
    Callback = function(v)
        if v then StartAutoRep() else StopAutoRep() end
    end,
})

FarmSection:Dropdown({
    Title = "Modo de Rep",
    Values = { "normal", "fast", "ultra", "custom" },
    Value = "normal",
    Callback = function(v) State.RepMode = v end,
})

FarmSection:Slider({
    Title = "Batch (custom)",
    Min = 1, Max = 200, Value = State.RepBatch,
    Callback = function(v) State.RepBatch = v end,
})

FarmSection:Slider({
    Title = "Delay (custom)",
    Min = 0.01, Max = 0.5, Value = State.RepDelay,
    Callback = function(v) State.RepDelay = v end,
})

FarmSection:Toggle({
    Title = "Reps Instantáneos",
    Desc = "Pone repTime = 0 en las herramientas",
    Value = false,
    Callback = function(v)
        State.InstantReps = v
        if v then StartInstantReps() end
    end,
})

FarmSection:Toggle({
    Title = "Auto Equip Weight",
    Desc = "Equipa la mejor herramienta de ejercicio",
    Value = false,
    Callback = function(v) State.AutoEquipWeight = v; if v then EquipWeightOnce() end end
        State.AutoEquipWeight = v
        if v then
            task.spawn(function()
                while State.Alive and State.AutoEquipWeight do
                    pcall(EquipWeightOnce)
                    task.wait(2)
                end
            end)
        end
    end,
})

FarmSection:Input({
    Title = "Herramienta (Weight/Auto/...)",
    Value = "Weight",
    Callback = function(v) State.ToolName = v end,
})

local RebirthSection = FarmTab:Section({ Title = "Rebirth" })

RebirthSection:Toggle({
    Title = "Auto Farming (Normal)",
    Value = false,
    Callback = function(v)
        State.AutoFarmingNormal = v
        if v then DoRebirthLoop("AutoFarmingNormal", false, false) end
    end,
})

RebirthSection:Toggle({
    Title = "Auto Farming (Rebirth)",
    Value = false,
    Callback = function(v)
        State.AutoFarmingRebirth = v
        if v then DoRebirthLoop("AutoFarmingRebirth", true, false) end
    end,
})

RebirthSection:Toggle({
    Title = "Fast Rebirth",
    Value = false,
    Callback = function(v)
        State.FastRebirth = v
        if v then DoRebirthLoop("FastRebirth", true, true) end
    end,
})

RebirthSection:Toggle({
    Title = "Rebirth Boost (perks/aura)",
    Value = true,
    Callback = function(v) State.RebirthBoost = v end,
})

RebirthSection:Toggle({
    Title = "Meta de Renacimientos",
    Value = false,
    Callback = function(v) State.RebirthTargetEnabled = v end,
})

RebirthSection:Slider({
    Title = "Meta (cantidad)",
    Min = 1, Max = 5000, Value = 10,
    Callback = function(v) State.RebirthTargetValue = v end,
})

RebirthSection:Toggle({
    Title = "Reequipar Weight tras renacer",
    Value = true,
    Callback = function(v) State.ReequipWeightAfterRebirth = v end,
})

-- ============================================================
-- TAB: BOSSES
-- ============================================================
local BossTab = Window:Tab({ Title = "Bosses", Icon = "rbxassetid://10734950309" })

local BossSection = BossTab:Section({ Title = "Boss Farm" })

BossSection:Toggle({
    Title = "Auto Farm Boss",
    Value = false,
    Callback = function(v)
        if v then StartBossFarm() else StopBossFarm() end
    end,
})

BossSection:Toggle({ Title = "Boss 1", Value = true, Callback = function(v) State.BossSelection.Boss1 = v end })
BossSection:Toggle({ Title = "Boss 2", Value = true, Callback = function(v) State.BossSelection.Boss2 = v end })
BossSection:Toggle({ Title = "Boss 3", Value = true, Callback = function(v) State.BossSelection.Boss3 = v end })
BossSection:Toggle({ Title = "Boss 4", Value = true, Callback = function(v) State.BossSelection.Boss4 = v end })
BossSection:Toggle({ Title = "Boss 5", Value = true, Callback = function(v) State.BossSelection.Boss5 = v end })
BossSection:Toggle({ Title = "Rainbow Boss", Value = true, Callback = function(v) State.BossSelection.RainbowBoss = v end })

BossSection:Toggle({ Title = "Atacar por detrás", Value = false, Callback = function(v) State.BossBehind = v end })
BossSection:Slider({ Title = "Hitbox (studs)", Min = 4, Max = 30, Value = 12, Callback = function(v) State.BossHitbox = v end })
BossSection:Toggle({ Title = "Mostrar HP de Bosses", Value = false, Callback = function(v) State.ShowBossHP = v end })
BossSection:Toggle({ Title = "Mostrar HP propio", Value = true, Callback = function(v) State.ShowOwnHP = v end })
BossSection:Toggle({ Title = "Mostrar HP de jugadores", Value = false, Callback = function(v) State.ShowHealth = v end })

-- ============================================================
-- TAB: NAVIDAD
-- ============================================================
local XmasTab = Window:Tab({ Title = "Navidad", Icon = "rbxassetid://10734950309" })

local XmasSection = XmasTab:Section({ Title = "Boss de Navidad" })

XmasSection:Dropdown({
    Title = "Boss seleccionado",
    Values = XMAS.bosses,
    Value = "Cookie Crusher",
    Callback = function(v) XMAS.boss = v end,
})

XmasSection:Toggle({
    Title = "Auto Kill Boss de Navidad",
    Desc = "Mata solo el boss seleccionado",
    Value = false,
    Callback = function(v) XMAS.bossOn = v; XMAS.Refresh() end,
})

XmasSection:Toggle({
    Title = "Auto Cofre del Boss",
    Desc = "Reclama el cofre solo del boss de Navidad",
    Value = false,
    Callback = function(v) XMAS.chestOn = v; XMAS.Refresh() end,
})

XmasSection:Toggle({
    Title = "Auto Calendario de Adviento",
    Value = false,
    Callback = function(v) XMAS.adventOn = v; XMAS.Refresh() end,
})

XmasSection:Toggle({
    Title = "Evitar Ultimate Amarilla",
    Desc = "Esquiva el AOE <1s antes del impacto",
    Value = false,
    Callback = function(v) State.XmasEvade = v end,
})

XmasSection:Toggle({
    Title = "Teleport detrás de la cabeza",
    Value = false,
    Callback = function(v) State.XmasBehind = v end,
})

XmasSection:Slider({
    Title = "Hitbox Navidad (studs)",
    Min = 4, Max = 30, Value = 14,
    Callback = function(v) State.XmasHitbox = v end,
})

XmasSection:Slider({
    Title = "Cooldown Cofre (s)",
    Min = 5, Max = 60, Value = 20,
    Callback = function(v) XMAS.chestCooldown = v end,
})

XmasSection:Slider({
    Title = "Cooldown Adviento (s)",
    Min = 10, Max = 120, Value = 60,
    Callback = function(v) XMAS.adventCooldown = v end,
})

XmasSection:Button({
    Title = "Detener todo Navidad",
    Callback = function()
        XMAS.StopAll()
        WNotify("Navidad", "Todo detenido.")
    end,
})

-- ============================================================
-- TAB: PETS
-- ============================================================
local PetsTab = Window:Tab({ Title = "Pets", Icon = "rbxassetid://10734950309" })

local SellSection = PetsTab:Section({ Title = "Auto Sell" })

SellSection:Toggle({
    Title = "Auto Sell",
    Value = false,
    Callback = function(v)
        State.AutoSell.Enabled = v
        if v then StartAutoSell() end
    end,
})

SellSection:Toggle({
    Title = "Mantener 1 por tipo",
    Value = false,
    Callback = function(v) State.AutoSell.KeepOnePerType = v end,
})

SellSection:Input({
    Title = "Mascotas a vender (coma)",
    Value = "",
    Callback = function(v) State.AutoSell.SelectedPets = ParseNames(v) end,
})

local EvoSection = PetsTab:Section({ Title = "Auto Evo" })

EvoSection:Toggle({
    Title = "Auto Evo",
    Value = false,
    Callback = function(v)
        State.AutoEvo.Enabled = v
        if v then StartAutoEvo() end
    end,
})

EvoSection:Toggle({
    Title = "Mantener 1 base",
    Value = false,
    Callback = function(v) State.AutoEvo.KeepOneBase = v end,
})

EvoSection:Input({
    Title = "Mascotas a evolucionar (coma)",
    Value = "",
    Callback = function(v) State.AutoEvo.SelectedPets = ParseNames(v) end,
})

local BestSection = PetsTab:Section({ Title = "Mejores Mascotas / Auras" })

BestSection:Dropdown({
    Title = "Perk",
    Values = BEST.labels,
    Value = BEST.labels[1],
    Callback = function(v) State.BestPerk = BEST.map[v] end,
})

BestSection:Slider({
    Title = "Cantidad",
    Min = 1, Max = 12, Value = 12,
    Callback = function(v) State.BestCount = v end,
})

BestSection:Button({
    Title = "Equipar mejores mascotas",
    Callback = function()
        local perk = State.BestPerk or "strengthGainPercent"
        BEST.EquipPets(perk, State.BestCount, false)
    end,
})

BestSection:Button({
    Title = "Equipar mejor aura",
    Callback = function()
        local perk = State.BestPerk or "strengthGainPercent"
        BEST.EquipAura(perk, false)
    end,
})

local ChaosSection = PetsTab:Section({ Title = "Chaos Pack" })

ChaosSection:Toggle({
    Title = "Spam Pack",
    Value = false,
    Callback = function(v)
        State.SpamPack = v
        if v then StartSpamPack() end
    end,
})

ChaosSection:Dropdown({
    Title = "Tipo",
    Values = { "dano", "vida" },
    Value = "dano",
    Callback = function(v) State.SpamPackType = v end,
})

ChaosSection:Button({
    Title = "Equipar Chaos Pack ahora",
    Callback = function()
        EquipChaosPack(State.SpamPackType or "dano")
        WNotify("Pets", "Chaos Pack equipado.")
    end,
})

-- ============================================================
-- TAB: KILL
-- ============================================================
local KillTab = Window:Tab({ Title = "Kill", Icon = "rbxassetid://10734950309" })

local KillSection = KillTab:Section({ Title = "Auto Kill" })

KillSection:Toggle({
    Title = "Auto Kill",
    Value = false,
    Callback = function(v)
        State.AutoKill = v
        if v then StartAutoKill() end
    end,
})

KillSection:Toggle({
    Title = "Whitelist amigos",
    Value = true,
    Callback = function(v) State.AutoWhitelistFriends = v end,
})

KillSection:Toggle({
    Title = "Kill Turbo",
    Value = false,
    Callback = function(v) State.KillTurbo = v end,
})

KillSection:Input({
    Title = "Objetivo (nombre)",
    Value = "",
    Callback = function(v) State.KillTarget = v ~= "" and v or nil end,
})

KillSection:Toggle({
    Title = "Atacar objetivo",
    Value = false,
    Callback = function(v)
        State.KillTargetEnabled = v
        if v then StartAutoKill() end
    end,
})

KillSection:Input({
    Title = "Whitelist (nombre)",
    Value = "",
    Callback = function(v) State._wlInput = v end,
})

KillSection:Button({
    Title = "Agregar a whitelist",
    Callback = function()
        local plr = FindPlayerByName(State._wlInput or "")
        if plr then WhitelistPlayer(plr.Name, true)
        else WNotify("Whitelist", "Jugador no encontrado.") end
    end,
})

-- ============================================================
-- TAB: EXTRAS
-- ============================================================
local ExtrasTab = Window:Tab({ Title = "Extras", Icon = "rbxassetid://10734950309" })

local MoveSection = ExtrasTab:Section({ Title = "Movimiento" })

MoveSection:Toggle({
    Title = "Noclip",
    Value = false,
    Callback = function(v)
        State.Noclip = v
        task.spawn(function()
            while State.Alive and State.Noclip do
                local char = player.Character
                if char then
                    for _, p in ipairs(char:GetDescendants()) do
                        if p:IsA("BasePart") then p.CanCollide = false end
                    end
                end
                task.wait(0.1)
            end
        end)
    end,
})

MoveSection:Toggle({ Title = "Inf Jump", Value = false, Callback = function(v) State.InfJump = v end })

MoveSection:Slider({
    Title = "WalkSpeed",
    Min = 16, Max = 200, Value = 16,
    Callback = function(v) State.WalkSpeed = v; ApplyMovement() end,
})

MoveSection:Slider({
    Title = "JumpPower",
    Min = 50, Max = 300, Value = 50,
    Callback = function(v) State.JumpPower = v; ApplyMovement() end,
})

MoveSection:Toggle({
    Title = "Fly",
    Value = false,
    Callback = function(v)
        State.Fly = v
        if v then
            task.spawn(function()
                local hrp = GetHRP()
                local bg = Instance.new("BodyVelocity")
                bg.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                bg.Velocity = Vector3.zero
                if hrp then bg.Parent = hrp end
                while State.Alive and State.Fly do
                    hrp = GetHRP()
                    if hrp and not bg.Parent then bg.Parent = hrp end
                    task.wait(0.1)
                end
                pcall(function() bg:Destroy() end)
            end)
        end
    end,
})

MoveSection:Slider({
    Title = "Fly Speed",
    Min = 20, Max = 300, Value = 80,
    Callback = function(v) State.FlySpeed = v end,
})

local VisualSection = ExtrasTab:Section({ Title = "Visuales" })

VisualSection:Toggle({
    Title = "Baja Calidad / Anti Lag",
    Value = false,
    Callback = function(v)
        State.LowGraphics = v
        if v then
            pcall(function()
                Lighting.GlobalShadows = false
                Lighting.FogEnd = 9e9
                for _, d in ipairs(Lighting:GetDescendants()) do
                    if d:IsA("PostEffect") then d.Enabled = false end
                end
            end)
        else
            pcall(function()
                Lighting.GlobalShadows = true
                for _, d in ipairs(Lighting:GetDescendants()) do
                    if d:IsA("PostEffect") then d.Enabled = true end
                end
            end)
        end
    end,
})

VisualSection:Toggle({ Title = "FPS Boost", Value = false, Callback = function(v) State.FpsBoost = v end })
VisualSection:Toggle({ Title = "OLED Saver", Value = false, Callback = function(v) State.OledSaver = v end })
VisualSection:Toggle({
    Title = "Quitar Niebla",
    Value = false,
    Callback = function(v)
        State.FogRemoved = v
        pcall(function() Lighting.FogEnd = v and 9e9 or 100000 end)
    end,
})

local AntiSection = ExtrasTab:Section({ Title = "Anti" })

AntiSection:Toggle({ Title = "Anti AFK", Value = true, Callback = function(v) State.AntiAFK = v end })
AntiSection:Toggle({ Title = "Anti Ragdoll", Value = false, Callback = function(v) State.AntiRagdoll = v end })
AntiSection:Toggle({ Title = "Anti Fling", Value = false, Callback = function(v) State.AntiFling = v end })
AntiSection:Toggle({ Title = "Popup Shield", Value = false, Callback = function(v) State.PopupShield = v end })

-- ============================================================
-- TAB: PERF
-- ============================================================
local PerfTab = Window:Tab({ Title = "Perf", Icon = "rbxassetid://10734950309" })

local PerfSection = PerfTab:Section({ Title = "Estadísticas en vivo" })

local perfParagraph = PerfSection:Paragraph({
    Title = "Perf",
    Content = "Midiendo...",
})
EX.paragraph = perfParagraph

PerfSection:Button({ Title = "Purgar GC", Callback = function() EX.Purge() end })
PerfSection:Button({ Title = "FPS sin límite", Callback = function() EX.SetFpsCap(0) end })
PerfSection:Button({ Title = "FPS 60", Callback = function() EX.SetFpsCap(60) end })
PerfSection:Button({ Title = "FPS 30", Callback = function() EX.SetFpsCap(30) end })

-- ============================================================
-- TAB: CALCULADORA
-- ============================================================
local CalcTab = Window:Tab({ Title = "Calculadora", Icon = "rbxassetid://10734950309" })

local CalcSection = CalcTab:Section({ Title = "Calculadora de ganancias" })

local calcParagraph = CalcSection:Paragraph({
    Title = "Ganancias",
    Content = "Midiendo...",
})
CALC.paragraph = calcParagraph

CalcSection:Button({ Title = "Reiniciar medición", Callback = function() CalcReset() end })
CalcSection:Button({ Title = "Mostrar resumen", Callback = function() CalcNotify() end })

-- ============================================================
-- TAB: RECURSOS
-- ============================================================
local ResTab = Window:Tab({ Title = "Recursos", Icon = "rbxassetid://10734950309" })

local ResSection = ResTab:Section({ Title = "Recursos" })

local resParagraph = ResSection:Paragraph({
    Title = "Recursos",
    Content = "Cargando...",
})
RES.paragraph = resParagraph

local QuestSection = ResTab:Section({ Title = "Misiones" })

local questParagraph = QuestSection:Paragraph({
    Title = "Misiones",
    Content = "Cargando...",
})
RES.qparagraph = questParagraph

ResSection:Toggle({
    Title = "Regalos gratis",
    Value = false,
    Callback = function(v)
        State.FreeGifts = v
        if v then StartFreeGifts() end
    end,
})

-- ============================================================
-- TAB: DESTINOS
-- ============================================================
local DestTab = Window:Tab({ Title = "Destinos", Icon = "rbxassetid://10734950309" })

local DestSection = DestTab:Section({ Title = "Teletransporte" })

DestSection:Button({
    Title = "Refrescar destinos",
    Callback = function()
        DEST.Refresh()
        WNotify("Destinos", "Lista actualizada: " .. #DEST.names .. " destinos.")
    end,
})

DestSection:Dropdown({
    Title = "Destino",
    Values = {},
    Value = nil,
    Callback = function(v) DEST.sel = v end,
})

DestSection:Button({
    Title = "Teletransportar",
    Callback = function()
        local inst = DEST.sel and DEST.inst[DEST.sel]
        local pos = inst and DEST.Pos(inst)
        local hrp = GetHRP()
        if pos and hrp then
            hrp.CFrame = CFrame.new(pos + Vector3.new(0, 5, 0))
            WNotify("Destinos", "TP a " .. DEST.sel)
        else
            WNotify("Destinos", "Destino no válido.")
        end
    end,
})

DestSection:Input({
    Title = "Jugador (para TP)",
    Value = "",
    Callback = function(v) DEST.plr = v end,
})

DestSection:Button({
    Title = "TP a jugador",
    Callback = function()
        local p = FindPlayerByName(DEST.plr or "")
        if p and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local myHrp = GetHRP()
            if hrp and myHrp then
                myHrp.CFrame = hrp.CFrame * CFrame.new(0, 0, 3)
                WNotify("Destinos", "TP a " .. p.Name)
            end
        else
            WNotify("Destinos", "Jugador no encontrado.")
        end
    end,
})

-- ============================================================
-- TAB: PUNCH
-- ============================================================
local PunchTab = Window:Tab({ Title = "Punch", Icon = "rbxassetid://10734950309" })

local PunchSection = PunchTab:Section({ Title = "Fast Punch" })

PunchSection:Toggle({
    Title = "Fast Punch",
    Value = false,
    Callback = function(v)
        State.FastPunch = v
        if v then StartFastPunch() else StopFastPunch() end
    end,
})

PunchSection:Toggle({
    Title = "Fast Attack Time",
    Value = true,
    Callback = function(v)
        State.FastAttackTime = v
        pcall(FP.SetPunchTime, v)
    end,
})

PunchSection:Toggle({ Title = "Punch Turbo", Value = false, Callback = function(v) State.PunchTurbo = v end })
PunchSection:Slider({ Title = "Punch Burst", Min = 4, Max = 40, Value = 24, Callback = function(v) State.PunchBurst = v end })
PunchSection:Toggle({ Title = "Punch Auto", Value = true, Callback = function(v) State.PunchAuto = v end })
PunchSection:Slider({ Title = "AttackTime (ms)", Min = 0, Max = 350, Value = 0, Callback = function(v) State.AttackTimeMs = v end })

-- ============================================================
-- TAB: TELEPORT
-- ============================================================
local TeleTab = Window:Tab({ Title = "Teleport", Icon = "rbxassetid://10734950309" })
local TeleSection = TeleTab:Section({ Title = "Teletransporte rápido" })

TeleSection:Input({
    Title = "Coordenadas (x,y,z)",
    Value = "",
    Callback = function(v) State._coords = v end,
})

TeleSection:Button({
    Title = "TP a coordenadas",
    Callback = function()
        local x, y, z = (State._coords or ""):match("([%d%-%.]+),([%d%-%.]+),([%d%-%.]+)")
        local hrp = GetHRP()
        if x and hrp then
            hrp.CFrame = CFrame.new(tonumber(x), tonumber(y), tonumber(z))
            WNotify("Teleport", "TP a (" .. x .. "," .. y .. "," .. z .. ")")
        else
            WNotify("Teleport", "Formato: x,y,z")
        end
    end,
})

TeleSection:Button({
    Title = "TP a Zero Degrees",
    Callback = function()
        DEST.Refresh()
        local inst = DEST.inst["Zero Degrees Gym"]
        local pos = inst and DEST.Pos(inst)
        local hrp = GetHRP()
        if pos and hrp then
            hrp.CFrame = CFrame.new(pos + Vector3.new(0, 5, 0))
            WNotify("Teleport", "TP a Zero Degrees")
        end
    end,
})

-- ============================================================
-- TAB: INFO
-- ============================================================
local InfoTab = Window:Tab({ Title = "Info", Icon = "rbxassetid://10734950309" })
local InfoSection = InfoTab:Section({ Title = "Estado" })

InfoSection:Paragraph({
    Title = "Jean Hub PRIV v1",
    Content = "Place ID: " .. game.PlaceId .. "\nJugador: " .. player.Name .. "\nEstado: Activo",
})

InfoSection:Button({
    Title = "Notificar estado",
    Callback = function()
        local s, r = GetStats()
        Notify("Jean Hub", string.format("Fuerza: %s | Renas: %s | Ping: %s ms",
            FormatNum(s), FormatNum(r), tostring(math.floor(Perf.Ping or 0))))
    end,
})

InfoSection:Button({
    Title = "Cerrar Hub",
    Callback = function()
        pcall(env.JeanHubDestroy)
    end,
})

-- ============================================================
-- Cleanup guardado
-- ============================================================
env.JeanHubDestroy = function()
    State.Alive = false
    StopAutoRep()
    StopFastPunch()
    XMAS.StopAll()
    for _, c in ipairs(Connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(Connections)
    pcall(function() healthGui:Destroy() end)
    pcall(function() Window:Destroy() end)
end

-- >>> FIN PARTE 6 (sigue la Parte 7) <<<
-- >>> PARTE 7/7 <<<
--==================================================
-- Loop principal, Navidad ampliada, anti-AFK, fly, etc.
--==================================================

-- === NAVIDAD AMPLIADA ===
local XMAS2 = {
    evadeCooldown = 0,
    evadeRange = 40,
    lastEvade = 0,
    bossHP = {},
}

local function DetectYellowUltimate(boss)
    if not boss then return false, nil end
    local hrp = GetHRP()
    if not hrp then return false, nil end
    local bpos = PosOf(boss)
    if not bpos then return false, nil end
    local dist = (hrp.Position - bpos).Magnitude
    if dist > XMAS2.evadeRange then return false, nil end
    local aoe = boss:FindFirstChild("YellowUltimate", true)
        or boss:FindFirstChild("AOE", true)
        or boss:FindFirstChild("Ultimate", true)
    if aoe and aoe:IsA("BasePart") then
        local progress = 0
        local pv = aoe:FindFirstChild("Progress") or aoe:FindFirstChild("Charge")
        if pv and pv:IsA("ValueBase") then progress = ToNum(pv.Value) end
        if progress >= 0.72 then return true, aoe end
    end
    return false, nil
end

local function EvadeYellowUltimate(boss, aoe)
    local now = os.clock()
    if now - XMAS2.lastEvade < 1 then return end
    XMAS2.lastEvade = now
    local hrp = GetHRP()
    if not hrp then return end
    local bpos = PosOf(boss) or hrp.Position
    local away = hrp.Position - bpos
    away = Vector3.new(away.X, 0, away.Z)
    if away.Magnitude < 1 then away = Vector3.new(1, 0, 0) end
    local dest = hrp.Position + away.Unit * 30 + Vector3.new(0, 5, 0)
    hrp.CFrame = CFrame.new(dest)
    hrp.AssemblyLinearVelocity = Vector3.zero
    pcall(function() WNotify("Navidad", "Evadiendo ultimate amarilla") end)
end

local function TPBehindHead(boss)
    local hrp = GetHRP()
    if not hrp or not boss then return end
    local head = boss:FindFirstChild("Head", true) or boss.PrimaryPart or boss:FindFirstChildWhichIsA("BasePart", true)
    if not head then return end
    local hpos = head.Position
    local look = head.CFrame.LookVector
    local dest = hpos - look * 6 + Vector3.new(0, 2, 0)
    hrp.CFrame = CFrame.lookAt(dest, hpos)
    hrp.AssemblyLinearVelocity = Vector3.zero
end

local function MakeXmasHitbox(boss)
    if not boss then return nil end
    local size = State.XmasHitbox or 14
    local e = boss:FindFirstChild("XmasHitbox")
    if e and e:IsA("BasePart") then
        e.Size = Vector3.new(size, size, size)
        return e
    end
    local base = boss:FindFirstChild("BossDamageHitbox", true)
        or boss:FindFirstChild("HumanoidRootPart", true)
        or boss.PrimaryPart
        or boss:FindFirstChildWhichIsA("BasePart")
    if not base then return nil end
    local hb = Instance.new("Part")
    hb.Name = "XmasHitbox"
    hb.Size = Vector3.new(size, size, size)
    hb.Transparency = 1
    hb.CanCollide = false
    hb.CanTouch = true
    hb.Massless = true
    hb.Anchored = false
    hb.CFrame = base.CFrame
    local w = Instance.new("WeldConstraint")
    w.Part0 = base; w.Part1 = hb; w.Parent = hb
    hb.Parent = boss
    return hb
end

local function IsXmasBossChest(chest)
    if not chest then return false end
    if CollectionService:HasTag(chest, "ChristmasBossChestSpot") then return true end
    local parent = chest.Parent
    while parent and parent ~= Workspace do
        if string.find(string.lower(parent.Name), "christmas", 1, true)
            or string.find(string.lower(parent.Name), "xmas", 1, true)
            or string.find(string.lower(parent.Name), "navidad", 1, true) then
            return true
        end
        parent = parent.Parent
    end
    return false
end

-- === LOOP PRINCIPAL ===

-- 1) Loop de Navidad ampliada
task.spawn(function()
    while State.Alive do
        local boss = nil
        if XMAS.bossOn then boss = XMAS.FindBoss() end
        if boss then
            local hp = GetBossHealth(boss)
            local alive = (hp == nil or hp > 0)
            if alive then
                if State.XmasEvade then
                    local needEvade, aoe = DetectYellowUltimate(boss)
                    if needEvade then EvadeYellowUltimate(boss, aoe) end
                end
                if State.XmasBehind then TPBehindHead(boss) end
                local hb = MakeXmasHitbox(boss)
                if hb then AttackTarget(boss, hb) end
            end
        end
        task.wait(0.05)
    end
end)

-- 2) Auto Cofre de Navidad (verifica que sea del boss)
task.spawn(function()
    while State.Alive do
        if XMAS.chestOn then
            for _, c in ipairs(CollectionService:GetTagged("BossEventChest")) do
                if c:IsDescendantOf(Workspace) and IsXmasBossChest(c) then
                    local prompt = c:FindFirstChildWhichIsA("ProximityPrompt", true)
                    local part = c:FindFirstChildWhichIsA("BasePart", true)
                    if prompt and part then
                        StandNear(part.Position, prompt)
                        task.wait(0.2)
                        pcall(function() prompt.HoldDuration = 0 end)
                        if type(fireproximityprompt) == "function" then
                            pcall(fireproximityprompt, prompt)
                        end
                        task.wait(XMAS.chestCooldown or 20)
                    end
                end
            end
        end
        task.wait(1)
    end
end)

-- 3) Auto Calendario de Adviento
task.spawn(function()
    while State.Alive do
        if XMAS.adventOn then
            local e = XMAS.Pick("AdventCalendarPrompt", false)
            if e then XMAS.Claim(e, XMAS.adventCooldown or 60) end
        end
        task.wait(2)
    end
end)

-- 4) Loop de cálculo de ganancias
task.spawn(function()
    while State.Alive do
        pcall(CalcTick)
        task.wait(1)
    end
end)

-- 5) Loop de rendimiento
task.spawn(function()
    while State.Alive do
        pcall(EX.PerfTick)
        task.wait(1)
    end
end)

-- 6) Loop de recursos y misiones
task.spawn(function()
    while State.Alive do
        pcall(RES.Tick)
        task.wait(1)
    end
end)

-- 7) Loop de contador de renacimientos
task.spawn(function()
    while State.Alive do
        pcall(UpdateRebirthCounter)
        task.wait(2)
    end
end)

-- 8) Anti-AFK
Track(player.Idled:Connect(function()
    if State.AntiAFK then
        pcall(function()
            VU:CaptureController()
            VU:ClickButton2(Vector2.new())
        end)
    end
end))

-- 9) Inf Jump
Track(UIS.JumpRequest:Connect(function()
    if State.InfJump then
        local hum = GetHum()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

-- 10) Anti-Ragdoll
Track(RunService.Heartbeat:Connect(function()
    if State.AntiRagdoll then
        local hum = GetHum()
        if hum then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
    end
end))

-- 11) Anti-Fling
Track(RunService.Heartbeat:Connect(function()
    if State.AntiFling then
        local hrp = GetHRP()
        if hrp and hrp.AssemblyLinearVelocity.Magnitude > 500 then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
    end
end))

-- 12) Popup Shield
task.spawn(function()
    while State.Alive do
        if State.PopupShield then
            pcall(function()
                local pg = player:FindFirstChild("PlayerGui")
                if pg then
                    for _, g in ipairs(pg:GetChildren()) do
                        if g:IsA("ScreenGui") and (g.Name:lower():find("popup") or g.Name:lower():find("promo") or g.Name:lower():find("ad")) then
                            g.Enabled = false
                        end
                    end
                end
            end)
        end
        task.wait(3)
    end
end)

-- 13) FPS Boost
task.spawn(function()
    while State.Alive do
        if State.FpsBoost then
            pcall(function()
                for _, d in ipairs(Lighting:GetDescendants()) do
                    if d:IsA("PostEffect") then d.Enabled = false end
                end
                for _, d in ipairs(Workspace:GetDescendants()) do
                    if d:IsA("ParticleEmitter") then d.Enabled = false end
                    if d:IsA("Smoke") then d.Enabled = false end
                    if d:IsA("Fire") then d.Enabled = false end
                end
            end)
        end
        task.wait(5)
    end
end)

-- 14) OLED Saver
task.spawn(function()
    while State.Alive do
        if State.OledSaver then
            pcall(function()
                local gui = player.PlayerGui:FindFirstChild("JeanHealthBars")
                if gui then
                    for _, d in ipairs(gui:GetDescendants()) do
                        if d:IsA("Frame") then d.BackgroundColor3 = Color3.new(0, 0, 0) end
                    end
                end
            end)
        end
        task.wait(5)
    end
end)

-- 15) Auto Renacer (meta)
task.spawn(function()
    while State.Alive do
        if State.RebirthTargetEnabled then
            local _, reb = GetStats()
            if reb >= State.RebirthTargetValue then
                State.RebirthTargetEnabled = false
                State.AutoFarmingNormal = false
                State.AutoFarmingRebirth = false
                State.FastRebirth = false
                Notify("Rebirth", "Meta alcanzada: " .. FormatNum(reb))
            end
        end
        task.wait(2)
    end
end)

-- === INICIO ===
Notify("Jean Hub PRIV v1", "Cargado en " .. player.Name .. ". Place: " .. game.PlaceId)
pcall(function() collectgarbage("collect") end)

-- >>> FIN PARTE 7/7 <<<
