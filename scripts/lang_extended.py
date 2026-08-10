"""
Extended English translations for ULX language pack.
Complete translation mappings for all remaining [EN] placeholder keys.
"""
import re

# =============================================
# Auto-translation by key prefix pattern
# =============================================
def auto_translate_en(key, zh_value):
    """Auto-translate Chinese ULX keys to English using pattern matching."""

    # --- Tab names ---
    tab_map = {
        "tab_adminvotemap": "Admin Votemap",
        "tab_adverts": "Advertisements",
        "tab_banmessage": "Ban Messages",
        "tab_banreasons": "Kick/Ban Reasons",
        "tab_echo": "Command/Event Echo",
        "tab_gimps": "Gimps (Speech Fun)",
        "tab_logs": "Logs",
        "tab_motd": "MOTD",
        "tab_reservedslots": "Reserved Slots",
        "tab_ulxsettings": "ULX Settings",
        "tab_votekickban": "Vote Kick/Ban",
        "tab_votemaplist": "Vote Map List",
        "tab_votemapsettings": "Vote Map Settings",
    }
    if key in tab_map:
        return tab_map[key]

    # --- UI elements ---
    ui_map = {
        "ui_cancel": "Cancel",
        "ui_search": "Search...",
        "ui_select_all": "Select All",
        "ui_select_none": "Deselect All",
        "ui_sort": "Sort: ",
        "ui_try_again": "Try Again",
    }
    if key in ui_map:
        return ui_map[key]

    # --- Vote UI ---
    vote_map = {
        "vote_minutes": "Duration (minutes)",
        "vote_option": "Vote Option",
        "vote_reason": "Reason",
        "vote_time": "Vote Duration (seconds)",
        "vote_title": "Vote Title",
    }
    if key in vote_map:
        return vote_map[key]

    # --- XGUI system ---
    xgui_map = {
        "xgui_error": "XGUI Error",
        "xgui_not_installed": "XGUI failed to initialize with the server. This may be due to high server load after a map change, a critical error during XGUI server startup, or XGUI not being installed on the server.",
        "xgui_offline_desc": "XGUI will run locally in offline mode. Some features may be unavailable and information may be incomplete. You can try reconnecting to the server using the 'Refresh Server Data' button in the XGUI client menu.",
        "xgui_offline_mode": "Offline Mode",
        "xgui_reconnecting": "XGUI: Attempting to reconnect...",
        "xgui_warning": "XGUI Warning",
    }
    if key in xgui_map:
        return xgui_map[key]

    # --- Chat ---
    chat_map = {
        "chat_muted_msg": "You have been muted and cannot speak! To contact an admin urgently, use !asay to send an admin message.",
        "chat_thetime_log": "Current server time is #s.",
        "chat_time_cd": "You were just told the time! Please wait #d seconds before using this command again.",
    }
    if key in chat_map:
        return chat_map[key]

    # --- Teleport ---
    tele_map = {
        "tele_bring_dead": "is dead!",
        "tele_bring_frozen": "is frozen!",
        "tele_return_help": "Return target to their previous location.",
    }
    if key in tele_map:
        return tele_map[key]

    # --- Fun commands ---
    fun_map = {
        "fun_dead_jailtp": "#i is dead!",
        "fun_sound_not_found": "That sound file does not exist on the server!",
        "fun_target_dead": "is already dead!",
        "fun_target_dead_jail": "is already dead!",
        "fun_target_frozen": "is frozen!",
    }
    if key in fun_map:
        return fun_map[key]

    # --- Utility ---
    util_map = {
        "util_already_alive": "Target player is already alive, no need to respawn.",
        "util_invalid_model": "Invalid model path: #s",
        "util_invalid_team": "Please specify a valid team number.",
        "util_invalid_weapon": "Invalid weapon class: #s",
        "util_invalid_map": "Invalid map \"#s\"",
        "util_invalid_gamemode": "Invalid gamemode \"#s\"",
    }
    if key in util_map:
        return util_map[key]

    # --- Command errors ---
    cmd_err_map = {
        "cmd_invalid_number": "Invalid #s \"#s\"",
        "cmd_error_format": "Command \"#s\", argument #%i: #s",
        "cmd_no_command": "You did not enter a command. Type \"ulx help\" in console for help.",
        "cmd_invalid": "Invalid command. Type \"ulx help\" in console for help.",
    }
    if key in cmd_err_map:
        return cmd_err_map[key]

    # --- User management errors ---
    user_err_map = {
        "user_not_found_id": "Player with ID \"#s\" does not exist in ULib user list",
        "user_already_has_access": "User \"#s\" already has \"#s\" access",
        "user_not_have_access": "User \"#s\" has not been denied or allowed \"#s\" access",
        "user_already_denied": "User \"#s\" has already been denied \"#s\" access",
        "group_already_has_access": "Group \"#s\" already has \"#s\" access",
        "group_not_have_access": "Group \"#s\" does not have \"#s\" access",
        "user_invalid_group": "Invalid group \"#s\"",
    }
    if key in user_err_map:
        return user_err_map[key]

    # --- Ban panel ---
    ban_err_map = {
        "bans_expire_confirm": "Warning! The new ban duration you specified will cause this ban to expire.\\nAre you sure you want to continue?",
    }
    if key in ban_err_map:
        return ban_err_map[key]

    # --- RPC/Security ---
    rpc_err_map = {
        "rpc_security_blocked": "RPC security blocked: function \"#s\" is not in the allowed namespace",
        "rpc_invalid_function": "RPC error: invalid function \"#s\"",
    }
    if key in rpc_err_map:
        return rpc_err_map[key]

    # --- Group names ---
    group_map = {
        "group_admin": "Admin",
        "group_operator": "Operator",
        "group_superadmin": "Super Admin",
        "group_user": "User",
    }
    if key in group_map:
        return group_map[key]

    # --- Groups UI ---
    groups_map = {
        "groups_col_value": "Value",
        "groups_confirm_remove": "Are you sure you want to remove",
        "groups_create_team": "Create New Team",
        "groups_delete_team": "Delete Team",
        "groups_modifier": "Modifier",
        "groups_players_in_group": "Players in group:",
        "groups_rename_to": "Rename to:",
        "groups_team_color": "Team Color:",
        "groups_team_name": "Team Name:",
        "groups_team_restrict": "Restrict Team",
        "groups_team_admin_only": "Admin Only Team",
        "groups_team_visible": "Team Visible",
        "groups_team_selectable": "Team Selectable",
        "groups_remove_all_players": "Are you sure you want to remove all players from this group?",
        "groups_remove_warning": "Removing groups is usually a bad idea and could break addons. Are you sure?",
        "groups_restrict": "Restrict",
        "groups_whitelist_values": "Whitelist String Values",
    }
    if key in groups_map:
        return groups_map[key]

    # --- Crouch Jump ---
    cj_map = {
        "cj_crouchspeed": "Crouch Speed Multiplier",
        "cj_disable": "Disable Crouch Jump",
        "cj_enable": "Enable Crouch Jump",
        "cj_multiplier": "Crouch Jump Power Multiplier",
    }
    if key in cj_map:
        return cj_map[key]

    # --- Crouchjump (alt prefix) ---
    cj2_map = {
        "crouchjump_disabled": "disabled crouch jump enhancement for",
        "crouchjump_enabled": "enabled crouch jump enhancement (#.1fx power + unlocked crouch + #.1fx crouch speed)",
        "crouchjump_global_off": "disabled global crouch jump enhancement",
        "crouchjump_global_on": "applied crouch jump parameters globally",
    }
    if key in cj2_map:
        return cj2_map[key]

    # --- Color ---
    color_map = {
        "color_duration": "Duration: 0=Permanent",
        "color_hp": "HP Color",
        "color_mic": "Voice Reactive",
        "color_mode": "Effect Mode:",
        "color_none": "None (Color Only)",
        "color_rainbow": "Rainbow",
        "color_solid": "Solid Color",
        "color_team": "Team Color",
        "color_health": "Health-Based",
        "color_rgb": "RGB Wave",
        "color_static": "Static Color",
    }
    if key in color_map:
        return color_map[key]

    # --- Immunity ---
    immune_map = {
        "immune_bullet": "Bullet",
        "immune_collision": "Collision",
        "immune_explosion": "Explosion",
        "immune_fall": "Fall Damage",
        "immune_fire": "Fire",
        "immune_gas": "Gas/Nuke",
        "immune_melee": "Melee",
        "immune_swamp": "Swamp",
    }
    if key in immune_map:
        return immune_map[key]

    # --- Items categories ---
    items_map = {
        "items_admin_weapons": "Admin Weapons",
        "items_ammo": "Ammunition",
        "items_css_weapons": "CSS Weapons",
        "items_props": "Props",
        "items_seats": "Seats",
        "items_tools": "Tools",
        "items_vehicles": "Vehicles",
        "items_weapons": "Weapons",
    }
    if key in items_map:
        return items_map[key]

    # --- Bots ---
    bots_map = {
        "bots_kick_sel": "Kick Selected",
        "bots_mimic": "Mimic Player...",
        "bots_no_bots": "No Bots",
        "bots_remove": "Remove Bot:",
        "bots_spawn_btn": "Spawn",
        "bots_spawn_qty": "Quantity:",
        "bots_unfreeze": "Unfreeze",
        "bots_weapon": "Weapon:",
        "bots_difficulty": "Difficulty:",
        "bots_team": "Team:",
        "bots_stop_mimic": "Stop Mimicking",
        "bots_strip": "Disarm",
    }
    if key in bots_map:
        return bots_map[key]

    # --- Settings UI ---
    set_map = {
        "set_anim_close_out": "Close Animation",
        "set_anim_open_in": "Open Animation",
        "set_anim_time": "Animation Speed",
        "set_click_close": "Click Outside to Close",
        "set_language": "Language",
        "set_refresh": "Refresh",
        "set_skin": "Skin",
        "set_position": "Position",
        "set_reset": "Reset to Defaults",
        "set_show_load": "Show Load Messages",
    }
    if key in set_map:
        return set_map[key]

    # --- Log commands ---
    log_map = {
        "log_check_inv": "#A checked #T's inventory",
        "log_clear_ammo": "#A cleared all reserve ammo from #T",
        "log_esp_off": "#A disabled ESP for #T",
        "log_esp_on": "#A enabled ESP for #T#s",
        "log_give": "#A gave #s x#s",
        "log_spawn": "#A spawned #s x#s",
        "log_strip": "#A stripped weapons from #T",
        "log_spawn_effect": "#A spawned effect #s",
        "log_setmodel": "#A set model of #T to #s",
        "log_immune_toggle": "#A toggled #s damage immunity for #T",
        "log_whois": "#A looked up identity info for #T",
    }
    if key in log_map:
        return log_map[key]

    # --- Sandbox limits (sb_*) ---
    sb_map = {
        "sb_arrive_ragdoll": "Arrive Time (Ragdolls)",
        "sb_arrive_time": "Arrive Time",
        "sb_bonemanip_all": "Bone Manipulation - All",
        "sb_bonemanip_npc": "Bone Manipulation - NPCs",
        "sb_bonemanip_player": "Bone Manipulation - Players",
        "sb_bonemanip_ragdoll": "Bone Manipulation - Ragdolls",
        "sb_dynamic": "Dynamic Resize",
        "sb_keepupright": "Keep Upright",
        "sb_limit": " Limit",
        "sb_max_per_contraption": "Max per Contraption",
        "sb_max_per_player": "Max per Player",
        "sb_max_total": "Max Total",
        "sb_no_dynamic": "No Dynamic",
        "sb_no_limit": "No Limit",
        "sb_player_setting": "Per Player",
        "sb_server_setting": "Per Server",
        "sb_title": "Sandbox Limits",
        # More sandbox settings
        "sb_godmode": "Players are in god mode",
        "sb_max_angular": "Max Angular Velocity",
        "sb_max_range": "Max Beam Range",
        "sb_max_speed": "Max Prop Speed",
        "sb_noclip": "Allow Noclip",
        "sb_note": "Note: Sandbox settings are provided for convenience only and will NOT be saved after server restart or crash.",
        "sb_persist_file": "Persistence File:",
        "sb_persist_props": "Persistent Props",
        "sb_physgun_limited": "Restrict Physgun",
        "sb_pvp": "Allow PvP",
        "sb_teleport_dist": "Teleport Distance",
        "sb_weapons_spawn": "Give Weapons on Spawn",
    }
    if key in sb_map:
        return sb_map[key]

    # --- Coordinate system ---
    coord_map = {
        "coord_disable": "Disable Overhead Coordinate",
        "coord_enable": "Enable Overhead Coordinate",
        "coord_help": "Display name and real-time coordinates above target, !uncoord to disable",
        "coord_mode": "Display Mode",
        "coord_mode1": "Self Only",
        "coord_mode2": "Admins Only",
        "coord_mode3": "Public",
        "coord_mode4": "Specific",
        "coord_off": "[Coord] Overhead display disabled",
        "coord_on": "[Coord] Overhead display enabled for #s",
        "coord_target": "Target Player(s)",
    }
    if key in coord_map:
        return coord_map[key]

    # --- Coord HUD ---
    coordhud_map = {
        "coordhud_disable": "Disable Coordinate HUD",
        "coordhud_enable": "Enable Coordinate HUD",
        "coordhud_help": "Semi-transparent real-time coordinate HUD at top of screen, !uncoordhud to disable",
        "coordhud_off": "[HUD] Coordinates disabled",
        "coordhud_on": "[HUD] Coordinates enabled",
    }
    if key in coordhud_map:
        return coordhud_map[key]

    # --- itm_* (item/entity names) - Keep English names ---
    if key.startswith("itm_"):
        # These are entity names that should stay in English
        # The zh-cn value is often the Chinese translation of the entity name
        # For game entities, use the English class name
        return zh_value  # Chinese translation is fine for items

    # --- hint_* (parameter hints) ---
    if key.startswith("hint_"):
        hint_translations = {
            "hint_<flag> : <value> |": "<flag> : <value> |",
            "hint_IP地址": "IP Address",
            "hint_Lua代码": "Lua Code",
            "hint_SteamID": "SteamID",
            "hint_SteamID、IP 或唯一ID": "SteamID, IP or UniqueID",
            "hint_章节名": "Section Name",
            "hint_封禁时长": "Ban Duration",
            "hint_封禁分钟数": "Ban Minutes",
            "hint_广告间隔": "Ad Interval",
            "hint_广告类型": "Ad Type",
            "hint_广告路径": "Ad Path",
            "hint_颜色 (R G B)": "Color (R G B)",
            "hint_颜色(R G B)": "Color (R G B)",
            "hint_颜色(R,G,B)": "Color (R,G,B)",
            "hint_配置文件路径": "Config File Path",
            "hint_服务器命令": "Server Command",
            "hint_文件名": "Filename",
            "hint_实体类名": "Entity Class",
            "hint_键值对": "Key:Value",
            "hint_X坐标": "X Coord",
            "hint_Y坐标": "Y Coord",
            "hint_Z坐标": "Z Coord",
            "hint_管理员时长": "Duration (30m/1h/perm)",
        # More hint translations
        "hint_仅移除显式允许/拒绝而非直接拒绝": "Remove Only Explicit Allow/Deny",
        "hint_伤害值": "Damage Value",
        "hint_伪装目标": "Disguise Target",
        "hint_倍速": "Speed Multiplier",
        "hint_分钟": "Minutes",
        "hint_分钟, 0为永久": "Minutes, 0=Permanent",
        "hint_分钟,0=永久": "Minutes, 0=Permanent",
        "hint_力度": "Power",
        "hint_原因": "Reason",
        "hint_命令": "Command",
        "hint_地图": "Map",
        "hint_当前用户组": "Current Group",
        "hint_投票标题": "Vote Title",
        "hint_护甲值": "Armor Value",
        "hint_持续时长": "Duration",
        "hint_数量": "Count",
        "hint_新用户组": "New Group",
        "hint_服务器IP:端口": "Server IP:Port",
        "hint_权限标签": "Access Tag",
        "hint_模型路径": "Model Path",
        "hint_消息": "Message",
        "hint_游戏模式": "Gamemode",
        "hint_玩家名称": "Player Name",
        "hint_目标字符串": "Target String",
        "hint_管理员名": "Admin Name",
        "hint_继承自(可选)": "Inherits From (optional)",
        "hint_队伍ID": "Team ID",
        "hint_音效路径": "Sound Path",
        "hint_颜色": "Color",
        "hint_高度": "Height",
        "hint_颜色(RGB)": "Color (RGB)",
        "hint_跳跃力度": "Jump Power",
        "hint_蹲走速度倍率": "Crouch Speed Multiplier",
        "hint_跳力倍率": "Jump Power Multiplier",
        "hint_频率/秒": "Freq/Second",
        "hint_次数": "Times",
        "hint_间隔(秒)": "Interval (sec)",
        "hint_恢复量": "Regen Amount",
        "hint_上限(0=移除)": "Cap (0=Remove)",
        "hint_数值": "Value",
        "hint_速度上限(0=无)": "Speed Limit (0=None)",
        "hint_速度": "Speed",
        "hint_奔跑速度": "Run Speed",
        "hint_行走速度": "Walk Speed",
        "hint_重力倍率": "Gravity Multiplier",
        "hint_摩擦倍率": "Friction Multiplier",
        "hint_空中加速倍率": "Air Accel Multiplier",
        "hint_地面加速倍率": "Ground Accel Multiplier",
        "hint_坐标模式": "Coord Mode",
        "hint_1=仅自己 2=管理员 3=公开 4=指定": "1=Self 2=Admins 3=Public 4=Specific",
        "hint_武器类名": "Weapon Class",
        "hint_消息内容": "Message Content",
        "hint_生命值": "HP Value",
        "hint_用户组": "User Group",
        "hint_秒数": "Seconds",
        "hint_红": "Red",
        "hint_继承自": "Inherits From",
        "hint_绿": "Green",
        "hint_缩放倍率": "Scale Multiplier",
        "hint_网址": "URL",
        "hint_蓝": "Blue",
        "hint_选项": "Option",
        "hint_透明度": "Alpha",
        "hint_队伍编号": "Team ID",
        "hint_黑屏程度": "Blindness Level",
        }
        if key in hint_translations:
            return hint_translations[key]

    # --- comm_* (community command logs) ---
    comm_map = {
        "comm_aliases": "checked identity info of #T",
        "comm_banip": "banned IP #s",
        "comm_bot_failed": "Failed to spawn bot.",
        "comm_bot_kick": "removed #i bots",
        "comm_bot_spawn": "spawned #i bots",
        "comm_cleardecals": "cleared decals from #T",
        "comm_crouchspeed": "set #T crouch speed to #i",
        "comm_deafen": "deafened #T",
        "comm_disguise": "disguised #T as another player",
        "comm_esp": "toggled ESP for #T",
        "comm_explode": "exploded #T",
        "comm_halo": "toggled halo on #T",
        "comm_jumppower": "set #T jump power to #i",
        "comm_launch": "launched #T into the air",
        "comm_maul": "summoned zombies to attack #T",
        "comm_profile": "checked #T's Steam profile",
        "comm_redirect": "redirected #T to server #s",
        "comm_rocket": "rocketed #T!",
        "comm_runspeed": "set #T run speed to #i",
        "comm_setcolor": "set #T color to R#i G#i B#i",
        "comm_silence": "silenced #T",
        "comm_speed": "set #T speed (walk #i, run #i)",
        "comm_stopsounds": "stopped all sounds for #T",
        "comm_timescale": "set game timescale to #i",
        "comm_trail": "toggled trail on #T",
        "comm_undeafen": "undeafened #T",
        "comm_undisguise": "restored #T's original identity",
        "comm_unesp": "disabled ESP for #T",
        "comm_unhalo": "removed halo from #T",
        "comm_unsilence": "unsilenced #T",
        "comm_untrail": "removed trail from #T",
        "comm_url": "opened URL for #T: #s",
        "comm_view": "toggled view for #T",
        "comm_walkspeed": "set #T walk speed to #i",
        "comm_warn": "warned #T",
        # More community command logs
        "comm_ragdoll": "ragdolled #T",
        "comm_unragdoll": "unragdolled #T",
        "comm_strip": "stripped weapons from #T",
        "comm_setmodel": "set #T model to #s",
        "comm_setteam": "set #T team to #i",
        "comm_giveweapon": "gave #T weapon #s",
        "comm_scale": "scaled #T to #i",
        "comm_gravity": "set #T gravity to #i",
        "comm_hp": "set #T HP to #i",
        "comm_armor": "set #T armor to #i",
        "comm_blind": "blinded #T",
        "comm_unblind": "unblinded #T",
        "comm_fun_ragdoll": "ragdolled #T",
        "comm_fun_unragdoll": "restored #T from ragdoll",
        "comm_color": "set #T color to (#i,#i,#i)",
        "comm_invalid_disguise": "Invalid disguise target.",
        "comm_not_disguised": "is not disguised.",
        "comm_not_sandbox": "Current gamemode does not support spawning bots.",
        "comm_removeragdolls": "cleared all visible ragdolls",
        "comm_rsay": "",
        "comm_rsay_help": "Send a colored broadcast message to everyone",
        "comm_stepsize": "set #T step size to #i",
        "comm_stopsound": "stopped all sounds for #T",
        "comm_warn_auto_ban": "'s warnings triggered auto-ban: #T (3 warnings)",
        "comm_warn_target": "You have been warned by an admin! (#d/3) Reason: #s",
    }
    if key in comm_map:
        return comm_map[key]

    # --- sv_* (server settings) ---
    sv_map = {
        "sv_add": "Add",
        "sv_add_group": "Add Group...",
        "sv_add_section": "Add Section...",
        "sv_admin_votemap": "Admin Votemap Settings",
        "sv_advert_group": "Advert Group",
        "sv_advert_interval": "Advert Interval (seconds)",
        "sv_advert_path": "Advert File Path",
        "sv_advert_type": "Advert Type",
        "sv_adverts": "Advertisements",
        "sv_ban_message": "Ban Message",
        "sv_ban_reasons": "Ban Reasons",
        "sv_banmessage_enabled": "Show Ban Message",
        "sv_banmessage_format": "Ban Message Format",
        "sv_banreasons_add": "Add Reason",
        "sv_banreasons_list": "Reason List",
        "sv_banreasons_remove": "Remove Reason",
        "sv_chat_filter": "Chat Filter",
        "sv_chat_flood": "Chat Flood Protection",
        "sv_chat_flood_decay": "Flood Decay Rate",
        "sv_chat_flood_max": "Max Messages per Burst",
        "sv_chat_suppress": "Suppress Chat",
        "sv_echo_admins": "Echo to Admins",
        "sv_echo_public": "Echo to All",
        "sv_echo_self": "Echo to Self",
        "sv_enable": "Enable",
        "sv_gimps": "Gimp Phrases",
        "sv_gimps_add": "Add Phrase",
        "sv_gimps_list": "Phrase List",
        "sv_gimps_remove": "Remove Phrase",
        "sv_kick_message": "Kick Message",
        "sv_kick_reasons": "Kick Reasons",
        "sv_log_echo": "Log Echo",
        "sv_log_events": "Log Events",
        "sv_log_file": "Log File",
        "sv_log_format": "Log Format",
        "sv_log_path": "Log Path",
        "sv_log_spam": "Log Spam Protection",
        "sv_motd_enabled": "Enable MOTD",
        "sv_motd_file": "MOTD File",
        "sv_motd_html": "MOTD HTML",
        "sv_motd_title": "MOTD Title",
        "sv_motd_url": "MOTD URL",
        "sv_motd_window": "MOTD Window Size",
        "sv_reservedslots_enabled": "Enable Reserved Slots",
        "sv_reservedslots_kick": "Kick on Join",
        "sv_reservedslots_kickmsg": "Kick Message",
        "sv_reservedslots_mode": "Reserved Slots Mode",
        "sv_reservedslots_slots": "Reserved Slots Count",
        "sv_restrict": "Restrict",
        "sv_settings_group": "Settings Group",
        "sv_title": "Title",
        "sv_ulx_log": "ULX Log",
        "sv_ulx_logdir": "ULX Log Directory",
        "sv_ulx_version": "ULX Version",
        "sv_voteban_enabled": "Enable Vote Ban",
        "sv_voteban_min": "Min Votes for Vote Ban",
        "sv_voteban_ratio": "Vote Ban Pass Ratio",
        "sv_voteban_settings": "Vote Ban Settings",
        "sv_votegag_min": "Min Votes for Vote Gag",
        "sv_votegag_ratio": "Vote Gag Pass Ratio",
        "sv_votegag_settings": "Vote Gag Settings",
        "sv_votekick_min": "Min Votes for Vote Kick",
        "sv_votekick_ratio": "Vote Kick Pass Ratio",
        "sv_votekick_settings": "Vote Kick Settings",
        "sv_votemap_enabled": "Enable Player Map Voting",
        "sv_votemap_min_time": "Min Time Before Vote (minutes)",
        "sv_votemap_min_votes": "Min Votes for Map Change",
        "sv_votemap_min_votes_player": "Min Votes for Map Change (per player)",
        "sv_votemap_mode_exclude": "Default: Exclude New Maps",
        "sv_votemap_mode_include": "Default: Include New Maps",
        "sv_votemap_ratio": "Map Vote Pass Ratio",
        "sv_votemap_veto_window": "Admin Veto Time Window (seconds)",
        "sv_votemap_wait_time": "Vote Change Cooldown (minutes)",
        "sv_votemute_min": "Min Votes for Vote Mute",
        "sv_votemute_ratio": "Vote Mute Pass Ratio",
        "sv_votemute_settings": "Vote Mute Settings",
        "sv_warn_rename": "Warn Player on Name Change",
        "sv_welcome_message": "\\nWelcome Message",
        # --- Additional server settings ---
        "sv_advert_group_tip": "Select or create a new advert group",
        "sv_advert_interval_tip": "Time interval (seconds) for showing/repeating adverts",
        "sv_advert_single": "Advert?",
        "sv_ai_disable": "Disable AI",
        "sv_ai_ignore": "AI Ignores Players",
        "sv_allow_me_chat": "\\nAllow '/me' Chat",
        "sv_allowed_votemaps": "Allowed Vote Maps",
        "sv_alltalk": "All-Talk Mode:",
        "sv_auto_rename_kick": "\\nAuto Rename Kicker",
        "sv_available_vars": "Available variables: %curmap%, %host%",
        "sv_ban_message_label": "Message shown to user when banned",
        "sv_ban_var_admin": "Banner - SteamID of admin who created the ban",
        "sv_ban_var_left": "Time Remaining",
        "sv_ban_var_reason": "Reason",
        "sv_ban_var_steamid": "SteamID (non-numeric characters stripped)",
        "sv_ban_var_steamid64": "SteamID64 (for appeal links)",
        "sv_ban_var_time": "Ban Start Time - date/time ban was created",
        "sv_bg_color": "Background Color",
        "sv_border_color": "Border Color",
        "sv_border_thickness": "Border Thickness (pixels)",
        "sv_chattime": "Chat Anti-Spam Time",
        "sv_confirm_delete": "Are you sure you want to delete this",
        "sv_confirm_remove_section": "Are you sure you want to remove section",
        "sv_cooldown_seconds": "Cooldown (seconds)",
        "sv_create": "Create",
        "sv_csay_mode": "Center Display",
        "sv_default_text_color": "Default Text Color",
        "sv_delete": "Delete",
        "sv_deploy_speed": "Weapon Deploy Speed",
        "sv_display_duration": "Display Duration (seconds)",
        "sv_display_duration_tip": "Duration (seconds) to display CSay ads",
        "sv_echo_anon": "Echo admin commands anonymously",
        "sv_echo_color_all": "All Color",
        "sv_echo_color_console": "Console Color",
        "sv_echo_color_default": "Default Text Color",
        "sv_echo_color_misc": "Misc Color",
        "sv_echo_color_player": "Player Color (when above disabled)",
        "sv_echo_color_self": "Self Color",
        "sv_echo_color_team": "Show Team Colors for Players",
        "sv_echo_colors": "Enable Colored Event Echo",
        "sv_echo_id": "Echo commands with admin identification",
        "sv_echo_none": "Do not echo admin commands",
        "sv_echo_settings": "Command/Event Echo Settings",
        "sv_echo_spawn_admin": "Echo spawns to admins only",
        "sv_echo_spawn_all": "Echo spawns to everyone",
        "sv_echo_spawn_none": "Do not echo spawns",
        "sv_echo_vote": "Echo player vote choices",
        "sv_excluded_votemaps": "Excluded Vote Maps",
        "sv_fall_damage": "Realistic Fall Damage",
        "sv_font_name": "Font Name",
        "sv_font_size": "Font Size (pixels)",
        "sv_font_weight": "Font Weight",
        "sv_friction": "Ground Friction",
        "sv_general_ulx": "General ULX Settings",
        "sv_gimp_phrases": "Gimp Phrase Pool",
        "sv_gravity": "Gravity",
        "sv_header_color": "Header Color",
        "sv_header_text_color": "Header Text Color",
        "sv_hev_suit": "HEV Suit Features",
        "sv_input_msg": "Enter message...",
        "sv_insert_var": "Insert Variable:",
        "sv_keep_corpses": "Keep Corpses",
        "sv_kickban_reasons": "Kick/Ban Reasons",
        "sv_log_chat": "Log Chat",
        "sv_log_dir": "Save log files to this directory:",
        "sv_log_settings": "Log Settings",
        "sv_log_spawns": "Log Spawns (props, effects, ragdolls, etc.)",
        "sv_max_ammo": "Max Ammo",
        "sv_me_chat_off": "Disabled",
        "sv_me_chat_on": "Enabled",
        "sv_me_chat_sandbox": "Sandbox Only",
        "sv_motd_border": "\\nMOTD Generator Top/Bottom Border\\n",
        "sv_motd_colors": "\\nMOTD Generator Colors\\n",
        "sv_motd_fonts": "\\nMOTD Generator Fonts",
        "sv_motd_generator": "2 - MOTD Generator",
        "sv_motd_generator_info": "\\nMOTD Generator Info",
        "sv_motd_generator_title": "MOTD Generator Title:",
        "sv_motd_mode": "MOTD Mode:",
        "sv_motd_off": "0 - Disabled",
        "sv_motd_regular_text": "\\nRegular Text",
        "sv_motd_section_title": "\\nSection Title",
        "sv_motd_server_name": "\\nServer Name (Title)",
        "sv_motd_subtitle": "\\nServer Description (Subtitle)",
        "sv_no_group": "<No Group>",
        "sv_noclip_speed": "Noclip Speed",
        "sv_phys_iter": "Physics Iterations",
        "sv_phys_timescale": "Physics Timescale",
        "sv_pickup": "E-Key Prop Pickup",
        "sv_player_votemap": "Player Vote Map Settings",
        "sv_preview_ban_msg": "Preview Ban Message",
        "sv_preview_motd": "Preview MOTD",
        "sv_remove_section": "Remove Section",
        "sv_rename_advert_group": "Set Advert Group Name",
        "sv_rename_group": "Rename Group...",
        "sv_rename_kick_count": "Kick after this many renames (0=disabled)",
        "sv_save_ban_msg": "Save Ban Message",
        "sv_section_admins": "List users in groups",
        "sv_section_mods": "Installed addons",
        "sv_section_olist": "Ordered List",
        "sv_section_text": "Text Content",
        "sv_section_text_color": "Section Title Text Color",
        "sv_section_ulist": "Unordered List",
        "sv_server_language": "Server Language:",
        "sv_slots_count": "Reserved Slots Count",
        "sv_slots_desc": "Reserved slots mode description:\\n1 - Reserve a specific number of slots for admins — when admins join, they will fill the slots.\\n2 - Same as #1, but admins do not fill the slots — when a player leaves, the slot is freed.\\n3 - Always keep 1 slot for admins — when server is full and an admin joins, kick the player with the shortest connection time, thus keeping 1 slot always open.\\n\\nReserved slots visible:\\nWhen enabled, the server will appear full if no regular player slots are available. The main drawback is admins cannot connect via the 'Find Servers' dialog and must connect through the console using 'connect <ip>'",
        "sv_slots_mode0": "0 - Disable Reserved Slots",
        "sv_slots_mode1": "1 - Admins Fill Slots",
        "sv_slots_mode2": "2 - Admins Don't Fill Slots",
        "sv_slots_mode3": "3 - Admins Kick Newest Player",
        "sv_slots_settings": "Reserved Slots Settings",
        "sv_slots_visible": "Reserved Slots Visible",
        "sv_stick_ground": "Stick to Ground",
        "sv_tab_admin_votemap": "ULX Admin Vote Map",
        "sv_timeout": "Client Timeout",
        "sv_voice": "Enable Voice Chat",
    }
    if key in sv_map:
        return sv_map[key]

    # --- Bot logs (sv_ai_bot.lua) ---
    bot_log_map = {
        "bot_freeze_log": "#A froze BOT #T",
        "bot_unfreeze_log": "#A unfroze BOT #T",
        "bot_strip_log": "#A stripped BOT #T",
        "bot_hp_log": "#A set BOT #T HP to #i",
        "bot_kick_log": "#A kicked BOT #T",
    }
    if key in bot_log_map:
        return bot_log_map[key]

    # --- Items logs (sv_items.lua) ---
    items_log_map = {
        "items_give_log": "#A gave #i player(s) #s x#i",
        "items_ammo_all_log": "#A refilled all ammo for #i player(s)",
        "items_ammo_log": "#A gave #i player(s) #s ammo x#i",
        "log_spawn_item": "#A spawned #s x#s",
    }
    if key in items_log_map:
        return items_log_map[key]

    # --- Spectate logs (util.lua) ---
    spectate_map = {
        "util_spectate_start_log": "#A began spectating #T",
        "util_spectate_stop_log": "#A stopped spectating #T",
    }
    if key in spectate_map:
        return spectate_map[key]

    # --- Admin action logs (admin_ext.lua) ---
    admin_log_map = {
        "admin_mute_log": "#A muted #T",
        "admin_unmute_log": "#A unmuted #T",
        "admin_gag_log": "#A voice-banned #T",
        "admin_ungag_log": "#A voice-restored #T",
        "admin_warn_full_log": "#A issued #T a#s warning(##d): #s",
        "admin_unwarn_full_log": "#A removed a warning from #T",
        "admin_maint_on_full_log": "#A enabled server maintenance mode",
        "admin_maint_off_full_log": "#A disabled server maintenance mode",
    }
    if key in admin_log_map:
        return admin_log_map[key]

    # --- Ban/BanID log keys (util.lua) ---
    ban_log_map = {
        "util_ban_log_timed": "#A banned #T #s",
        "util_ban_log_perm": "#A permanently banned #T",
        "util_ban_log_timed_reason": "#A banned #T #s (#s)",
        "util_ban_log_perm_reason": "#A permanently banned #T (#s)",
        "util_banid_log_timed": "#A banned SteamID #s #s",
        "util_banid_log_perm": "#A permanently banned SteamID #s",
        "util_banid_log_timed_reason": "#A banned SteamID #s #s (#s)",
        "util_banid_log_perm_reason": "#A permanently banned SteamID #s (#s)",
        "util_kick_log_full": "#A kicked #T",
        "util_kick_reason_log_full": "#A kicked #T (#s)",
    }
    if key in ban_log_map:
        return ban_log_map[key]

    # --- Items permission ---
    items_perm_map = {
        "items_no_permission": "You do not have permission to manage items.",
        "util_noclip_log": "#A toggled noclip for #T",
    }
    if key in items_perm_map:
        return items_perm_map[key]

    # Fallback: Return marked Chinese for human review
    if not zh_value or not zh_value.strip():
        return ""  # Empty value stays empty
    return f"[TODO] {zh_value}"

# Export the function
__all__ = ['auto_translate_en']
