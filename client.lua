-- Open admin CK menu
RegisterNetEvent('caleb-ck:openMenu')
AddEventHandler('caleb-ck:openMenu', function()
    local players = {}
    for _, id in ipairs(GetActivePlayers()) do
        table.insert(players, {label = GetPlayerName(id).." [ID: "..id.."]", value = id})
    end

    -- Preset reasons
    local reasonOptions = {}
    for _, r in pairs(CalebCK.PresetReasons) do table.insert(reasonOptions, {label=r, value=r}) end

    lib.registerContext({
        id = 'caleb_ck_menu',
        title = 'Ultimate CK Menu',
        options = {
            {label = 'Character Kill Player', value = 'ck'},
            {label = 'Revert CK Player', value = 'revert'}
        }
    })

    lib.showContext('caleb_ck_menu')

    lib.callback('caleb_ck_menu:select', function(selectedOption)
        if selectedOption == 'ck' then
            lib.inputDialog('CK Player', {
                {type='select', label='Select Player', options=players, searchable=true},
                {type='select', label='Reason', options=reasonOptions},
                {type='input', label='Custom Reason (optional)'}
            }, function(values)
                local targetId = values[1]
                local reason = values[3] ~= '' and values[3] or values[2]
                if targetId and reason and reason ~= '' then
                    lib.confirmDialog({
                        title='Confirm CK',
                        description='Are you sure you want to CK '..GetPlayerName(targetId)..'?\nReason: '..reason,
                        yes=function() TriggerServerEvent('caleb-ck:executeCK', tonumber(targetId), reason) end,
                        no=function() lib.notify({type='error', description='CK canceled.'}) end
                    })
                else
                    lib.notify({type='error', description='Invalid selection or reason.'})
                end
            end)
        elseif selectedOption == 'revert' then
            lib.inputDialog('Revert CK Player', {
                {type='select', label='Select Player', options=players, searchable=true},
                {type='checkbox', label='Restore Money', value=true},
                {type='checkbox', label='Restore Bank', value=true},
                {type='checkbox', label='Restore Inventory', value=true},
                {type='checkbox', label='Restore Job', value=true},
                {type='checkbox', label='Restore Weapons', value=true},
                {type='checkbox', label='Restore Vehicle', value=true}
            }, function(values)
                local targetId = values[1]
                if targetId then
                    TriggerServerEvent('caleb-ck:revertCK', tonumber(targetId), {
                        money = values[2],
                        bank = values[3],
                        inventory = values[4],
                        job = values[5],
                        weapons = values[6],
                        vehicle = values[7]
                    })
                else
                    lib.notify({type='error', description='Invalid selection.'})
                end
            end)
        end
    end)
end)

-- Backup weapons & vehicle
RegisterNetEvent('caleb-ck:backupPlayerData')
AddEventHandler('caleb-ck:backupPlayerData', function()
    local ped = PlayerPedId()
    local weapons = {}
    for i=0,45 do
        local w = GetPedWeapon(ped, i)
        if w ~= `WEAPON_UNARMED` then table.insert(weapons, w) end
    end
    local veh = GetVehiclePedIsIn(ped, false)
    TriggerServerEvent('caleb-ck:storeClientData', weapons, veh)
end)

-- Remove weapons
RegisterNetEvent('caleb-ck:removeWeapons')
AddEventHandler('caleb-ck:removeWeapons', function()
    RemoveAllPedWeapons(PlayerPedId(), true)
end)

-- Delete vehicle
RegisterNetEvent('caleb-ck:deleteVehicles')
AddEventHandler('caleb-ck:deleteVehicles', function()
    local veh = GetVehiclePedIsIn(PlayerPedId(), false)
    if veh ~= 0 then
        SetEntityAsMissionEntity(veh, true, true)
        DeleteVehicle(veh)
    end
end)

-- Restore weapons & vehicle
RegisterNetEvent('caleb-ck:restorePlayerData')
AddEventHandler('caleb-ck:restorePlayerData', function(weapons, vehicle)
    local ped = PlayerPedId()
    for _, w in pairs(weapons) do GiveWeaponToPed(ped, w, 250, false, false) end
    if vehicle and vehicle ~= 0 then
        local model = GetEntityModel(vehicle)
        RequestModel(model)
        while not HasModelLoaded(model) do Wait(0) end
        local spawnedVeh = CreateVehicle(model, GetEntityCoords(ped), GetEntityHeading(ped), true, true)
        TaskWarpPedIntoVehicle(ped, spawnedVeh, -1)
    end
end)