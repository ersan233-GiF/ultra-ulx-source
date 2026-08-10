local schema = {}

schema.theme = {
	bg = { 5, 7, 10, 238 },
	panel = { 8, 10, 14, 232 },
	panel2 = { 13, 16, 22, 238 },
	toolbar = { 10, 13, 19, 246 },
	border = { 76, 89, 174, 150 },
	borderStrong = { 99, 113, 226, 210 },
	accent = { 94, 106, 210, 255 },
	accentSoft = { 45, 52, 117, 210 },
	text = { 242, 244, 252, 255 },
	muted = { 155, 164, 184, 255 },
	row = { 12, 14, 19, 238 },
	rowHover = { 21, 25, 33, 245 },
	rowActive = { 24, 29, 40, 255 },
	danger = { 220, 65, 66, 240 },
}

schema.modules = {
	{ id = "commands", label = "命令", icon = "play" },
	{ id = "groups", label = "用户组", icon = "box" },
	{ id = "maps", label = "地图", icon = "grid" },
	{ id = "settings", label = "设置", icon = "cross" },
	{ id = "bans", label = "封禁", icon = "slash" },
	{ id = "items", label = "道具", icon = "stack" },
}

schema.players = {
	{ name = "b春树", group = "超级管理员" },
	{ name = "开发测试用户", group = "管理员" },
}

schema.commandCategories = {
	{
		id = "teleport",
		label = "传送",
		commands = {
			{ id = "ulx teleport", label = "传送", help = "传送到目标位置。" },
			{ id = "ulx bring", label = "拉至身边", help = "将目标玩家拉到你身边。" },
			{ id = "ulx goto", label = "前往目标", help = "传送到目标玩家附近。" },
		},
	},
	{ id = "fun", label = "娱乐", commands = {} },
	{ id = "tools", label = "工具", commands = {} },
	{ id = "vote", label = "投票", commands = {} },
	{ id = "user", label = "用户管理", commands = {} },
	{
		id = "movement",
		label = "移动",
		commands = {
			{
				id = "ulx runspeed",
				label = "奔跑速度",
				help = "设置目标玩家的奔跑速度，不加参数恢复默认",
				args = {
					{ type = "checkbox", label = "可选参数" },
					{ type = "slider", label = "速度", value = 0, min = 0, max = 1000 },
					{ type = "button", label = "奔跑速度" },
				},
			},
			{
				id = "ulx walkspeed",
				label = "行走速度",
				help = "设置目标玩家的行走速度，不加参数恢复默认",
				args = {
					{ type = "checkbox", label = "可选参数" },
					{ type = "slider", label = "速度", value = 0, min = 0, max = 1000 },
					{ type = "button", label = "行走速度" },
				},
			},
			{
				id = "ulx jumppower",
				label = "跳跃力",
				help = "设置目标玩家的跳跃力。",
				args = {
					{ type = "slider", label = "跳跃力", value = 200, min = 0, max = 1000 },
					{ type = "button", label = "跳跃力" },
				},
			},
			{ id = "ulx speed", label = "速度", help = "统一设置目标玩家速度。" },
			{ id = "ulx crouchspeed", label = "蹲走速度", help = "设置目标玩家的蹲走速度。" },
			{ id = "ulx crouchjump", label = "蹲跳力增强", help = "设置蹲下时的跳跃力倍率。" },
			{ id = "ulx uncrouchjump", label = "关闭蹲跳增强", help = "恢复原始跳跃参数。" },
		},
	},
	{ id = "admin", label = "管理", commands = {} },
	{ id = "chat", label = "聊天", commands = {} },
	{ id = "menu", label = "菜单", commands = {} },
	{ id = "remote", label = "远程控制", commands = {} },
}

return schema
