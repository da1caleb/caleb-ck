ESX = nil
TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

local ckBackup = {}

-- Backup and CK function
function performCK(adminId, playerId, reason)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer then return end

    -- Backup player data
    ckBackup[playerId] = {
        money = xPlayer.getMoney(),
        bank = xPlayer.getAccount('bank').money,
        inventory = xPlayer.getInventory(),
        job = xPlayer.getJob(),
        weapons = {},
        vehicle = nil
    }

    -- Request client backup
    TriggerClientEvent('caleb-ck:backupPlayerData', playerId)

    -- Remove all items, money, weapons, job, vehicle
    xPlayer.setMoney(0)
    xPlayer.setAccountMoney('bank', 0)
    for k,v in pairs(xPlayer.getInventory()) do xPlayer.removeInventoryItem(v.name, v.count) end
    xPlayer.setJob('unemployed', 0)
    TriggerClientEvent('caleb-ck:removeWeapons', playerId)
    TriggerClientEvent('caleb-ck:deleteVehicles', playerId)

    -- Notify player
    TriggerClientEvent('ox_lib:notify', playerId, {type='error', description='You have been character killed!'})

    -- Notify admin
    TriggerClientEvent('ox_lib:notify', adminId, {type='success', description='Player CK executed.'})

    -- Server-wide message
    TriggerClientEvent('chat:addMessage', -1, {
        args = {'^3[SYSTEM Caleb-CK]', GetPlayerName(playerId)..' has been CKed by '..GetPlayerName(adminId)..'. Reason: '..reason}
    })

    -- Discord webhook
    if CalebCK.DiscordWebhook ~= "" then
        PerformHttpRequest(CalebCK.DiscordWebhook, function() end, 'POST',
            json.encode({
                username = "Caleb-CK",
                embeds = {{
                    title = CalebCK.DiscordEmbed.title,
                    color = CalebCK.DiscordEmbed.color,
                    fields = {
                        {name = "Admin", value = GetPlayerName(adminId), inline = true},
                        {name = "Player", value = GetPlayerName(playerId).." [ID: "..playerId.."]", inline = true},
                        {name = "Reason", value = reason, inline = false},
                        {name = "Time", value = os.date("%Y-%m-%d %H:%M:%S"), inline = false}
                    }
                }}
            }),
            { ['Content-Type'] = 'application/json' }
        )
    end

    -- Audit webhook optional
    if CalebCK.AuditWebhook ~= "" then
        PerformHttpRequest(CalebCK.AuditWebhook, function() end, 'POST',
            json.encode({content = GetPlayerName(adminId).." CKed "..GetPlayerName(playerId).." for "..reason}),
            { ['Content-Type'] = 'application/json' }
        )
    end
end

-- Execute CK from menu
RegisterNetEvent('caleb-ck:executeCK')
AddEventHandler('caleb-ck:executeCK', function(playerId, reason)
    local adminId = source
    if IsPlayerAceAllowed(adminId, "command.calebck.admin") then
        performCK(adminId, playerId, reason)
    end
end)

-- Revert CK
RegisterNetEvent('caleb-ck:revertCK')
AddEventHandler('caleb-ck:revertCK', function(playerId, revertOptions)
    local adminId = source
    if not IsPlayerAceAllowed(adminId, "command.calebck.admin") then return end
    local xPlayer = ESX.GetPlayerFromId(playerId)
    local backup = ckBackup[playerId]
    if not xPlayer or not backup then return end

    -- Restore selected options
    if revertOptions.money then xPlayer.setMoney(backup.money) end
    if revertOptions.bank then xPlayer.setAccountMoney('bank', backup.bank) end
    if revertOptions.inventory then
        for k,v in pairs(backup.inventory) do xPlayer.addInventoryItem(v.name, v.count) end
    end
    if revertOptions.job then xPlayer.setJob(backup.job.name, backup.job.grade) end

    -- Restore weapons & vehicle if selected
    if revertOptions.weapons or revertOptions.vehicle then
        TriggerClientEvent('caleb-ck:restorePlayerData', playerId, revertOptions.weapons and backup.weapons or {}, revertOptions.vehicle and backup.vehicle or nil)
    end

    -- Notify player
    TriggerClientEvent('ox_lib:notify', playerId, {type='success', description='CK has been reverted!'})

    -- Discord webhook
    if CalebCK.DiscordWebhook ~= "" then
        PerformHttpRequest(CalebCK.DiscordWebhook, function() end, 'POST',
            json.encode({
                username = "Caleb-CK",
                embeds = {{
                    title = CalebCK.DiscordRevertEmbed.title,
                    color = CalebCK.DiscordRevertEmbed.color,
                    fields = {
                        {name = "Admin", value = GetPlayerName(adminId), inline = true},
                        {name = "Player", value = GetPlayerName(playerId).." [ID: "..playerId.."]", inline = true},
                        {name = "Time", value = os.date("%Y-%m-%d %H:%M:%S"), inline = false}
                    }
                }}
            }),
            { ['Content-Type'] = 'application/json' }
        )
    end

    ckBackup[playerId] = nil
end)

-- Store client weapons & vehicle
RegisterNetEvent('caleb-ck:storeClientData')
AddEventHandler('caleb-ck:storeClientData', function(weapons, vehicle)
    local src = source
    if ckBackup[src] then
        ckBackup[src].weapons = weapons
        ckBackup[src].vehicle = vehicle
    end
end)