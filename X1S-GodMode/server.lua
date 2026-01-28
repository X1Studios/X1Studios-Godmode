-- ACE permission required: permagodmode.use
print("^2[X1S-GodMode]^7 Server loaded")

RegisterCommand("godmode", function(source)
    if source == 0 then return end -- block console

    if not IsPlayerAceAllowed(source, "permagodmode.use") then
        TriggerClientEvent("chat:addMessage", source, {
            args = {"SYSTEM", "You do not have permission to use this command."}
        })
        return
    end

    -- If forced mode is on, deny toggling
    if Config.ForceGodMode then
        TriggerClientEvent("chat:addMessage", source, {
            args = {"SYSTEM", "God Mode is permanently enabled by server config."}
        })
        return
    end

    -- Toggle player state
    TriggerClientEvent("permagodmode:toggle", source)
end)
