local godModeActive = false

local function ApplyProtections()
    local ped = PlayerPedId()

    SetEntityInvincible(ped, true)
    SetPlayerInvincible(PlayerId(), true)
    SetEntityProofs(ped, true, true, true, true, true, true, true, true)

    SetPedCanRagdoll(ped, false)
    SetPedCanRagdollFromPlayerImpact(ped, false)
    SetPedDiesWhenInjured(ped, false)
end

local function RemoveProtections()
    local ped = PlayerPedId()

    SetEntityInvincible(ped, false)
    SetPlayerInvincible(PlayerId(), false)
    SetEntityProofs(ped, false, false, false, false, false, false, false, false)

    SetPedCanRagdoll(ped, true)
    SetPedDiesWhenInjured(ped, true)
end

-- Enable
local function EnableGodMode()
    godModeActive = true
    ApplyProtections()
end

-- Disable
local function DisableGodMode()
    godModeActive = false
    RemoveProtections()
end

-- SERVER TOGGLE
RegisterNetEvent("permagodmode:toggle", function()
    if godModeActive then
        DisableGodMode()
        TriggerEvent("chat:addMessage", { args = {"SYSTEM", "God Mode Disabled"} })
    else
        EnableGodMode()
        TriggerEvent("chat:addMessage", { args = {"SYSTEM", "God Mode Enabled"} })
    end
end)

-- MAIN ENFORCEMENT LOOP (THIS IS THE FIX)
CreateThread(function()
    while true do
        Wait(0)

        if Config.ForceGodMode or godModeActive then
            local ped = PlayerPedId()

            ApplyProtections()

            -- Keep stats maxed
            SetEntityHealth(ped, GetEntityMaxHealth(ped))
            SetPedArmour(ped, 100)
            RestorePlayerStamina(PlayerId())
            ClearPedBloodDamage(ped)

            -- 🚑 DEATH STATE FIX
            if IsEntityDead(ped) or IsPedDeadOrDying(ped, true) then
                local coords = GetEntityCoords(ped)
                local heading = GetEntityHeading(ped)

                NetworkResurrectLocalPlayer(coords.x, coords.y, coords.z, heading, true, false)
                ClearPedTasksImmediately(ped)
                ApplyProtections()
            end

            -- 🎯 WEAPON WHEEL FIX (re-enable controls)
            EnableControlAction(0, 37, true) -- weapon wheel
            EnableControlAction(0, 16, true)
            EnableControlAction(0, 17, true)
        end
    end
end)

-- Respawn handler
AddEventHandler('playerSpawned', function()
    Wait(1000)
    if Config.ForceGodMode or godModeActive then
        EnableGodMode()
    end
end)

-- UI TEXT WITH BLACK BOX + RED OUTLINE
CreateThread(function()
    while true do
        Wait(0)

        if Config.ForceGodMode or godModeActive then
            local text = Config.DisplayText
            local x = Config.TextPosition.x
            local y = Config.TextPosition.y

            -- === TEXT SETUP ===
            SetTextFont(4)
            SetTextColour(255, 50, 50, 255)
            SetTextScale(Config.TextScale, Config.TextScale)
            SetTextCentre(true)
            SetTextOutline()

            -- Get text width for box sizing
            BeginTextCommandWidth("STRING")
            AddTextComponentSubstringPlayerName(text)
            local width = EndTextCommandGetWidth(0)

            local height = 0.03
            local padding = 0.008

            -- === OUTER RED BORDER ===
            DrawRect(x, y + 0.012, width + padding * 2, height + padding * 2, 255, 0, 0, 200)

            -- === INNER BLACK BOX ===
            DrawRect(x, y + 0.012, width + padding, height, 0, 0, 0, 180)

            -- === DRAW TEXT ===
            BeginTextCommandDisplayText("STRING")
            AddTextComponentSubstringPlayerName(text)
            EndTextCommandDisplayText(x, y)
        end
    end
end)
