--[[
        _                        _____           
       | |                      / ____|          
 __   _| |     ___   __ _ ___  | (___  _   _ ___ 
 \ \ / / |    / _ \ / _` / __|  \___ \| | | / __|
  \ V /| |___| (_) | (_| \__ \  ____) | |_| \__ \
   \_/ |______\___/ \__, |___/ |_____/ \__, |___/
                     __/ |              __/ |    
                    |___/              |___/     

                Config for vLogs Sys
          Configuration des logs base Voltre
        
]]

Config.LogsSys = {
    --[[
        Types disponibles:
        - "discord"  : Envoie les logs vers Discord via webhooks
        - "database" : Enregistre les logs dans la table `vlogs`
        - "both"     : Envoie vers Discord ET la base de données
    ]]
    type = "both",
}

Config.Logs = { -- Si logstype: discord alors veuillez configurer ceci
    ["all"] = "",
    ["resources"] = "",

    ["connexion"] = "",
    ["deconnexion"] = "",
    ["mort"] = "",
    ["kill"] = "",
    
    ["kick"] = "",
    ["warn"] = "",
    ["ban"] = "",
    ["unban"] = "",
    ["prise-service"] = "",
    ["quitte-service"] = "",
    ["jail"] = "",
    ["unjail"] = "",
    
    ["boutique_caisse"] = "",
    ["boutique_vehicle"] = "",
    ["boutique_weapon"] = "",
    ["boutique_weaponcustom"] = "",
    
    ["use-item"] = "", 
    ["transaction-item"] = "",
    ["transaction-weapon"] = "",
    ["transaction-account"] = "",
    ["drop-item"] = "",
    ["drop-weapon"] = "",
    ["drop-account"] = "",
    ["give-item"] = "",
    ["give-weapon"] = "",
    ["give-vehicle"] = "",
    ["give-account"] = "",
    ["remove-item"] = "",
    ["remove-weapon"] = "",
    ["remove-vehicle"] = "",
    ["remove-account"] = "",
    
    ["screenshot"] = "",
    ["society"] = "",
    ["mecano"] = "",
    ["concess"] = "",

    ["create-illegal-group"] = "",
    ["edit-illegal-group"] = "",
    ["gestion-illegal-group"] = "",
    

    ["create-report"] = "",
    ["close-report"] = "",
    ["take-report"] = "",

    ["setjob"] = "",
    ["setjob2"] = "",
    ["give-weapon-component"] = "",
    ["clear-chat"] = "",
    ["clear-inventory"] = "",
    ["clear-loadout"] = "",
    ["car"] = "",
    ["dv"] = "",
    ["weather"] = "",
    ["time"] = "",
    ["register"] = "",
    ["wipe"] = "",
    ["tppc"] = "",
    ["goto"] = "",
    ["bring"] = "",
    ["heal"] = "",
    ["revive"] = "",
    ["freeze"] = "",
    ["msgstaff"] = "",
    ["rs-staff"] = "",
    ["annonce"] = "",
    ["annoncestaff"] = "",

    -- Admin Menu
    ["addstaff"] = "",
    ["rankstaff"] = "",
    ["demotestaff"] = "",

    ["GIVE_LICENCE"] = "",
    ["WARN"] = "",
    ["CLEAR_INV"] = "",
    ["CLEAR_WEAPON"] = "",
    ["CLEAR_VEHICULE"] = "",
    ["WIPE"] = "",
    ["SET_RANK"] = "",
    ["SKIN_MENU"] = "",

    ["twitchRequest"] = "",
    ["superette-changename"] = "",
}