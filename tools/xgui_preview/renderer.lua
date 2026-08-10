local renderer = {}

local function color(c, alphaScale)
	alphaScale = alphaScale or 1
	love.graphics.setColor(c[1] / 255, c[2] / 255, c[3] / 255, (c[4] or 255) / 255 * alphaScale)
end

local function contains(r, x, y)
	return x >= r.x and y >= r.y and x <= r.x + r.w and y <= r.y + r.h
end

function renderer.newFonts()
	local candidates = {
		"C:/Windows/Fonts/msyh.ttc",
		"C:/Windows/Fonts/simhei.ttf",
		"C:/Windows/Fonts/arial.ttf",
	}
	local function make(size)
		for _, path in ipairs(candidates) do
			local ok, font = pcall(love.graphics.newFont, path, size)
			if ok and font then return font end
		end
		return love.graphics.newFont(size)
	end
	return {
		title = make(20),
		text = make(18),
		small = make(14),
		mono = make(13),
	}
end

function renderer.pushHit(state, rect, meta)
	rect.meta = meta
	table.insert(state.hits, rect)
	return rect
end

function renderer.drawBox(theme, x, y, w, h, fill, border, radius)
	color(fill)
	love.graphics.rectangle("fill", x, y, w, h, radius or 2, radius or 2)
	if border then
		color(border)
		love.graphics.rectangle("line", x + 0.5, y + 0.5, w - 1, h - 1, radius or 2, radius or 2)
	end
end

function renderer.centerText(font, text, x, y, w, h, c)
	love.graphics.setFont(font)
	color(c)
	local tw = font:getWidth(text)
	local th = font:getHeight()
	love.graphics.print(text, math.floor(x + (w - tw) * 0.5), math.floor(y + (h - th) * 0.5))
end

function renderer.leftText(font, text, x, y, w, h, c)
	love.graphics.setFont(font)
	color(c)
	local th = font:getHeight()
	love.graphics.print(text, math.floor(x), math.floor(y + (h - th) * 0.5))
end

local function drawIcon(kind, x, y, size, theme)
	color(theme.accent)
	local cx, cy = x + size * 0.5, y + size * 0.5
	if kind == "play" then
		love.graphics.polygon("line", x + 4, y + 3, x + size - 4, cy, x + 4, y + size - 3)
	elseif kind == "box" then
		love.graphics.rectangle("line", x + 4, y + 4, size - 8, size - 8)
	elseif kind == "grid" then
		for gx = 0, 1 do
			for gy = 0, 1 do
				love.graphics.rectangle("line", x + 3 + gx * 8, y + 3 + gy * 8, 5, 5)
			end
		end
	elseif kind == "cross" then
		love.graphics.line(cx, y + 2, cx, y + size - 2)
		love.graphics.line(x + 2, cy, x + size - 2, cy)
	elseif kind == "slash" then
		love.graphics.rectangle("line", x + 4, y + 4, size - 8, size - 8)
		love.graphics.line(x + 4, y + size - 4, x + size - 4, y + 4)
	else
		love.graphics.line(x + 3, y + 5, x + size - 3, y + 5)
		love.graphics.line(x + 3, cy, x + size - 3, cy)
		love.graphics.line(x + 3, y + size - 5, x + size - 3, y + size - 5)
	end
end

local function drawSidebar(app, root)
	local s, theme, fonts = app.schema, app.schema.theme, app.fonts
	local x, y, w, h = root.x + 10, root.y + 64, 252, root.h - 118
	renderer.drawBox(theme, x, y, w, h, theme.panel, theme.border)
	local rowH = 44
	for i, item in ipairs(s.modules) do
		local ry = y + 10 + (i - 1) * rowH
		local active = item.id == app.activeModule
		local hover = contains({ x = x + 8, y = ry, w = w - 16, h = 38 }, app.mx, app.my)
		local fill = active and theme.rowActive or (hover and theme.rowHover or theme.bg)
		renderer.drawBox(theme, x + 8, ry, w - 16, 38, fill, active and theme.borderStrong or nil, 4)
		drawIcon(item.icon, x + 20, ry + 11, 16, theme)
		renderer.leftText(fonts.text, item.label, x + 48, ry, w - 72, 38, active and theme.text or theme.muted)
		renderer.centerText(fonts.small, tostring(i), x + w - 40, ry, 22, 38, theme.muted)
		renderer.pushHit(app, { x = x + 8, y = ry, w = w - 16, h = 38 }, { type = "module", id = item.id, label = item.label })
	end
end

local function drawTopAndFooter(app, root)
	local theme, fonts = app.schema.theme, app.fonts
	renderer.drawBox(theme, root.x, root.y, root.w, root.h, theme.bg, theme.border)
	renderer.drawBox(theme, root.x + 10, root.y + 10, root.w - 20, 44, theme.toolbar, theme.border)
	renderer.drawBox(theme, root.x + 28, root.y + 19, 24, 24, theme.accentSoft, theme.borderStrong)
	renderer.centerText(fonts.small, "UX", root.x + 28, root.y + 19, 24, 24, theme.accent)
	renderer.leftText(fonts.text, "Ultra XGUI", root.x + 64, root.y + 10, 220, 44, theme.text)
	renderer.drawBox(theme, root.x + root.w - 44, root.y + 15, 34, 34, theme.bg, theme.danger)
	color(theme.danger)
	love.graphics.line(root.x + root.w - 34, root.y + 25, root.x + root.w - 20, root.y + 39)
	love.graphics.line(root.x + root.w - 20, root.y + 25, root.x + root.w - 34, root.y + 39)

	renderer.drawBox(theme, root.x + 10, root.y + root.h - 44, root.w - 20, 34, theme.toolbar, theme.border)
	renderer.leftText(fonts.small, "Ultra ULX 2.98.50  |  preview schema  |  GLua target: XGUI", root.x + 18, root.y + root.h - 44, root.w - 160, 34, theme.text)
	renderer.centerText(fonts.small, os.date("%I:%M:%S %p"), root.x + root.w - 140, root.y + root.h - 40, 116, 26, theme.text)
end

local function drawCommandRows(app, x, y, w, h)
	local theme, fonts = app.schema.theme, app.fonts
	local rowH = 45
	local cy = y
	for _, cat in ipairs(app.schema.commandCategories) do
		local expanded = app.expanded[cat.id]
		local hover = contains({ x = x, y = cy, w = w, h = rowH }, app.mx, app.my)
		renderer.drawBox(theme, x, cy, w, rowH, hover and theme.rowHover or theme.row, theme.border)
		renderer.centerText(fonts.text, cat.label, x, cy, w, rowH, theme.text)
		renderer.pushHit(app, { x = x, y = cy, w = w, h = rowH }, { type = "category", id = cat.id, label = cat.label })
		cy = cy + rowH + 2
		if expanded then
			for _, cmd in ipairs(cat.commands) do
				local active = app.selectedCommand and app.selectedCommand.id == cmd.id
				local cmdHover = contains({ x = x, y = cy, w = w, h = rowH }, app.mx, app.my)
				local fill = active and theme.rowActive or (cmdHover and theme.rowHover or theme.bg)
				renderer.drawBox(theme, x, cy, w, rowH, fill, active and theme.borderStrong or theme.border)
				renderer.centerText(fonts.text, cmd.label, x, cy, w, rowH, active and theme.text or theme.muted)
				renderer.pushHit(app, { x = x, y = cy, w = w, h = rowH }, { type = "command", command = cmd, label = cmd.label })
				cy = cy + rowH
			end
			cy = cy + 2
		end
	end
	-- Visual scrollbar preview.
	renderer.drawBox(theme, x + w - 12, y + 4, 8, h - 8, theme.panel2, nil, 4)
	renderer.drawBox(theme, x + w - 12, y + 10, 8, 96, theme.accentSoft, nil, 4)
end

local function drawPlayers(app, x, y, w, h)
	local theme, fonts = app.schema.theme, app.fonts
	renderer.drawBox(theme, x, y, w, 45, theme.row, theme.borderStrong)
	renderer.centerText(fonts.text, "玩家名称", x, y, w * 0.48, 45, theme.muted)
	renderer.centerText(fonts.text, "用户组", x + w * 0.48, y, w * 0.52, 45, theme.muted)
	local rowH = 45
	for i, player in ipairs(app.schema.players) do
		local ry = y + i * rowH
		renderer.drawBox(theme, x, ry, w, rowH, i == 1 and theme.rowActive or theme.bg, theme.border)
		renderer.centerText(fonts.text, player.name, x, ry, w * 0.48, rowH, theme.text)
		renderer.centerText(fonts.text, player.group, x + w * 0.48, ry, w * 0.52, rowH, theme.text)
	end
end

local function drawSliderArg(app, arg, x, y, w)
	local theme, fonts = app.schema.theme, app.fonts
	renderer.drawBox(theme, x, y, w, 72, theme.panel2, theme.border)
	renderer.centerText(fonts.text, arg.label, x + 10, y + 4, w - 20, 22, theme.text)
	local trackX, trackY, trackW = x + 12, y + 40, w - 118
	renderer.drawBox(theme, trackX, trackY, trackW, 12, theme.bg, theme.border, 6)
	local t = (arg.value - arg.min) / math.max(1, arg.max - arg.min)
	renderer.drawBox(theme, trackX, trackY, trackW * t, 12, theme.accentSoft, nil, 6)
	renderer.drawBox(theme, trackX + trackW * t - 8, y + 32, 18, 28, theme.accent, theme.borderStrong, 4)
	renderer.drawBox(theme, x + w - 96, y + 29, 84, 36, theme.rowActive, theme.borderStrong)
	renderer.centerText(fonts.text, tostring(arg.value), x + w - 96, y + 29, 84, 36, theme.text)
end

local function drawArgs(app, x, y, w, h)
	local theme, fonts = app.schema.theme, app.fonts
	local cmd = app.selectedCommand
	if not cmd then
		renderer.centerText(fonts.text, "No command selected", x, y + h * 0.45, w, 36, theme.muted)
		return
	end
	local cy = y
	for _, arg in ipairs(cmd.args or {}) do
		if arg.type == "checkbox" then
			renderer.drawBox(theme, x, cy, w, 46, theme.panel2, theme.border)
			local textW = fonts.text:getWidth(arg.label)
			local total = textW + 30
			renderer.drawBox(theme, x + (w - total) * 0.5, cy + 15, 16, 16, theme.bg, theme.borderStrong)
			renderer.leftText(fonts.text, arg.label, x + (w - total) * 0.5 + 30, cy, textW, 46, theme.text)
			cy = cy + 54
		elseif arg.type == "slider" then
			drawSliderArg(app, arg, x, cy, w)
			cy = cy + 80
		elseif arg.type == "button" then
			local bw = math.min(280, w * 0.72)
			renderer.drawBox(theme, x + (w - bw) * 0.5, cy + 4, bw, 48, theme.rowActive, theme.borderStrong, 4)
			renderer.centerText(fonts.text, arg.label, x + (w - bw) * 0.5, cy + 4, bw, 48, theme.text)
			cy = cy + 56
		end
	end
	renderer.drawBox(theme, x + w - 12, y + 4, 8, h - 8, theme.panel2, nil, 4)
	renderer.drawBox(theme, x + w - 12, y + 10, 8, 120, theme.accentSoft, nil, 4)
end

local function drawCommandsModule(app, root)
	local theme, fonts = app.schema.theme, app.fonts
	local x, y, w, h = root.x + 272, root.y + 64, root.w - 282, root.h - 118
	renderer.drawBox(theme, x, y, w, h, theme.panel, theme.border)
	local innerX, innerY, innerW, innerH = x + 8, y + 8, w - 16, h - 16
	renderer.drawBox(theme, innerX + 10, innerY + 10, innerW - 20, 44, theme.toolbar, theme.borderStrong)
	renderer.centerText(fonts.title, "命令", innerX + 10, innerY + 10, innerW - 20, 44, theme.text)
	local colY = innerY + 64
	local colH = innerH - 74
	local leftW = 408
	local playerW = 256
	local argsW = innerW - 30 - leftW - playerW
	local leftX = innerX + 10
	local playerX = leftX + leftW + 10
	local argsX = playerX + playerW + 10
	renderer.drawBox(theme, leftX, colY, leftW, colH, theme.panel, theme.border)
	renderer.drawBox(theme, playerX, colY, playerW, colH, theme.panel, theme.border)
	renderer.drawBox(theme, argsX, colY, argsW, colH, theme.panel, theme.border)
	renderer.drawBox(theme, leftX + 10, colY + 10, leftW - 20, 42, theme.bg, theme.borderStrong)
	renderer.centerText(fonts.text, "搜索命令", leftX + 10, colY + 10, leftW - 20, 42, theme.muted)
	drawCommandRows(app, leftX + 10, colY + 62, leftW - 20, colH - 72)
	drawPlayers(app, playerX + 10, colY + 10, playerW - 20, colH - 20)
	local title = app.selectedCommand and app.selectedCommand.label or "No command"
	local help = app.selectedCommand and app.selectedCommand.help or "No command selected"
	renderer.drawBox(theme, argsX + 10, colY + 10, argsW - 20, 54, theme.toolbar, theme.borderStrong)
	renderer.centerText(fonts.text, title, argsX + 10, colY + 10, argsW - 20, 26, theme.text)
	renderer.centerText(fonts.small, help, argsX + 10, colY + 32, argsW - 20, 18, theme.muted)
	drawArgs(app, argsX + 10, colY + 74, argsW - 20, colH - 84)
end

function renderer.draw(app)
	app.hits = {}
	local ww, wh = love.graphics.getDimensions()
	local rootW = math.min(1500, ww - 32)
	local rootH = math.min(980, wh - 32)
	local root = {
		x = math.floor((ww - rootW) * 0.5),
		y = math.floor((wh - rootH) * 0.48),
		w = rootW,
		h = rootH,
	}
	local theme = app.schema.theme
	color({ 16, 20, 26, 255 })
	love.graphics.rectangle("fill", 0, 0, ww, wh)
	drawTopAndFooter(app, root)
	drawSidebar(app, root)
	drawCommandsModule(app, root)
	if app.showInspector then
		for _, hit in ipairs(app.hits) do
			if contains(hit, app.mx, app.my) then
				color(theme.accent)
				love.graphics.rectangle("line", hit.x + 0.5, hit.y + 0.5, hit.w - 1, hit.h - 1)
				local label = string.format("%s  %dx%d  %s", hit.meta.type, hit.w, hit.h, hit.meta.label or hit.meta.id or "")
				renderer.drawBox(theme, app.mx + 14, app.my + 14, app.fonts.mono:getWidth(label) + 16, 26, theme.toolbar, theme.borderStrong)
				renderer.leftText(app.fonts.mono, label, app.mx + 22, app.my + 14, 500, 26, theme.text)
				break
			end
		end
	end
end

function renderer.mousepressed(app, x, y)
	for i = #app.hits, 1, -1 do
		local hit = app.hits[i]
		if contains(hit, x, y) then
			if hit.meta.type == "module" then
				app.activeModule = hit.meta.id
			elseif hit.meta.type == "category" then
				app.expanded[hit.meta.id] = not app.expanded[hit.meta.id]
			elseif hit.meta.type == "command" then
				app.selectedCommand = hit.meta.command
			end
			return true
		end
	end
	return false
end

return renderer
