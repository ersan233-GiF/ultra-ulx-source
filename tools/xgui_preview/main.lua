local schema = require("schema")
local renderer = require("renderer")

local app = {
	schema = schema,
	activeModule = "commands",
	expanded = { movement = true },
	selectedCommand = nil,
	showInspector = true,
	mx = 0,
	my = 0,
	hits = {},
}

function love.load()
	love.window.setTitle("Ultra XGUI Preview")
	love.window.setMode(1500, 980, {
		resizable = true,
		minwidth = 1024,
		minheight = 680,
		vsync = 1,
	})
	app.fonts = renderer.newFonts()
	for _, cat in ipairs(schema.commandCategories) do
		if cat.id == "movement" then
			app.selectedCommand = cat.commands[1]
			break
		end
	end
end

function love.update()
	app.mx, app.my = love.mouse.getPosition()
end

function love.draw()
	renderer.draw(app)
end

function love.mousepressed(x, y, button)
	if button == 1 then
		renderer.mousepressed(app, x, y)
	end
end

function love.keypressed(key)
	if key == "f1" then
		app.showInspector = not app.showInspector
	elseif key == "1" then
		love.window.setMode(1280, 720, { resizable = true, minwidth = 1024, minheight = 680 })
	elseif key == "2" then
		love.window.setMode(1600, 900, { resizable = true, minwidth = 1024, minheight = 680 })
	elseif key == "3" then
		love.window.setMode(1920, 1080, { resizable = true, minwidth = 1024, minheight = 680 })
	end
end
