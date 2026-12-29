local uis = cloneref(game:GetService("UserInputService"))
local players = cloneref(game:GetService("Players"))
local ws = cloneref(game:GetService("Workspace"))
local http_service = cloneref(game:GetService("HttpService"))
local gui_service = cloneref(game:GetService("GuiService"))
local lighting = cloneref(game:GetService("Lighting"))
local run = cloneref(game:GetService("RunService"))
local stats = cloneref(game:GetService("Stats"))
local coregui = cloneref(game:GetService("CoreGui"))
local debris = cloneref(game:GetService("Debris"))
local tween_service = cloneref(game:GetService("TweenService"))
local sound_service = cloneref(game:GetService("SoundService"))
local starter_gui = cloneref(game:GetService("StarterGui"))
local rs = cloneref(game:GetService("ReplicatedStorage"))

local vec2 = Vector2.new
local vec3 = Vector3.new
local dim2 = UDim2.new
local dim = UDim.new
local rect = Rect.new
local cfr = CFrame.new
local empty_cfr = cfr()
local point_object_space = empty_cfr.PointToObjectSpace
local angle = CFrame.Angles
local dim_offset = UDim2.fromOffset

local color = Color3.new
local hsv = Color3.fromHSV
local rgb = Color3.fromRGB
local hex = Color3.fromHex
local rgbseq = ColorSequence.new
local rgbkey = ColorSequenceKeypoint.new
local numseq = NumberSequence.new
local numkey = NumberSequenceKeypoint.new

local camera = ws.CurrentCamera
local lp = players.LocalPlayer
local mouse = lp:GetMouse()
local gui_offset = gui_service:GetGuiInset().Y

local max = math.max
local floor = math.floor
local min = math.min
local abs = math.abs
local noise = math.noise
local rad = math.rad
local random = math.random
local pow = math.pow
local sin = math.sin
local pi = math.pi
local tan = math.tan
local atan2 = math.atan2
local cos = math.cos
local round = math.round
local clamp = math.clamp
local ceil = math.ceil
local sqrt = math.sqrt
local acos = math.acos

local insert = table.insert
local find = table.find
local remove = table.remove
local concat = table.concat

local library = {
	directory = "Domified",
	folders = {
		"/configs",
		"/images",
		"/Font"
	},
	flags = {},
	config_flags = {},
	visible_flags = {},
	guis = {},
	connections = {},
	notifications = {},
	playerlist_data = {},

	current_tab,
	current_element_open,
	font,

	copied_flag,
	is_rainbow,

	instances = {},
	drawings = {},

	panels = {},
	panel_positions = {},
	fadables = {},
	scaled = {},

	display_orders = 0,
	ignore_flags = {},
	checkboxes = {},
	contrast_top = rgb(31, 34, 44),
	contrast_bottom = rgb(21, 23, 30)
}

library.mobile = uis.TouchEnabled and not uis.MouseEnabled
library.scale = library.mobile and 0.72 or 1
library.menu_key = Enum.KeyCode.RightShift
library.binding = false
library.checkbox_color = rgb(195, 200, 215)
library.checkbox_ramp = rgbseq{
	rgbkey(0, rgb(195, 200, 215)),
	rgbkey(1, rgb(120, 125, 145))
}

function library:unscale(value)
	return library.mobile and (value / library.scale) or value
end

local flags = library.flags
local config_flags = library.config_flags

local themes = {
	preset = {
		["outline"] = hex("#0B0C10"),
		["inline"] = hex("#2A2E3A"),
		["accent"] = hex("#6078BE"),
		["high_contrast"] = hex("#15171E"),
		["low_contrast"] = hex("#1F222C"),
		["text"] = hex("#C2C6D4"),
		["text_outline"] = rgb(0, 0, 0),
		["glow"] = hex("#6078BE")
	},

	utility = {
		["outline"] = {
			["BackgroundColor3"] = {},
			["Color"] = {}
		},
		["inline"] = {
			["BackgroundColor3"] = {},
			["ImageColor3"] = {}
		},
		["accent"] = {
			["BackgroundColor3"] = {},
			["TextColor3"] = {},
			["ImageColor3"] = {},
			["ScrollBarImageColor3"] = {}
		},
		["contrast"] = {
			["Color"] = {}
		},
		["text"] = {
			["TextColor3"] = {}
		},
		["text_outline"] = {
			["Color"] = {}
		},
		["glow"] = {
			["ImageColor3"] = {}
		},
		["high_contrast"] = {
			["BackgroundColor3"] = {}
		},
		["low_contrast"] = {
			["BackgroundColor3"] = {}
		}
	}
}

local contrast_ramp = rgbseq{
	rgbkey(0, rgb(31, 34, 44)),
	rgbkey(1, rgb(21, 23, 30))
}

local button_ramp = rgbseq{
	rgbkey(0, rgb(21, 23, 30)),
	rgbkey(1, rgb(31, 34, 44))
}

local keys = {
	[Enum.KeyCode.LeftShift] = "LeftShift",
	[Enum.KeyCode.RightShift] = "RightShift",
	[Enum.KeyCode.LeftControl] = "LeftControl",
	[Enum.KeyCode.RightControl] = "RightControl",
	[Enum.KeyCode.Insert] = "Insert",
	[Enum.KeyCode.Backspace] = "Backspace",
	[Enum.KeyCode.Return] = "Enter",
	[Enum.KeyCode.LeftAlt] = "LeftAlt",
	[Enum.KeyCode.RightAlt] = "RightAlt",
	[Enum.KeyCode.CapsLock] = "CapsLock",
	[Enum.KeyCode.One] = "1",
	[Enum.KeyCode.Two] = "2",
	[Enum.KeyCode.Three] = "3",
	[Enum.KeyCode.Four] = "4",
	[Enum.KeyCode.Five] = "5",
	[Enum.KeyCode.Six] = "6",
	[Enum.KeyCode.Seven] = "7",
	[Enum.KeyCode.Eight] = "8",
	[Enum.KeyCode.Nine] = "9",
	[Enum.KeyCode.Zero] = "0",
	[Enum.KeyCode.KeypadOne] = "Num1",
	[Enum.KeyCode.KeypadTwo] = "Num2",
	[Enum.KeyCode.KeypadThree] = "Num3",
	[Enum.KeyCode.KeypadFour] = "Num4",
	[Enum.KeyCode.KeypadFive] = "Num5",
	[Enum.KeyCode.KeypadSix] = "Num6",
	[Enum.KeyCode.KeypadSeven] = "Num7",
	[Enum.KeyCode.KeypadEight] = "Num8",
	[Enum.KeyCode.KeypadNine] = "Num9",
	[Enum.KeyCode.KeypadZero] = "Num0",
	[Enum.KeyCode.Minus] = "-",
	[Enum.KeyCode.Equals] = "=",
	[Enum.KeyCode.Tilde] = "~",
	[Enum.KeyCode.LeftBracket] = "[",
	[Enum.KeyCode.RightBracket] = "]",
	[Enum.KeyCode.RightParenthesis] = ")",
	[Enum.KeyCode.LeftParenthesis] = "(",
	[Enum.KeyCode.Semicolon] = ",",
	[Enum.KeyCode.Quote] = "'",
	[Enum.KeyCode.BackSlash] = "\\",
	[Enum.KeyCode.Comma] = ",",
	[Enum.KeyCode.Period] = ".",
	[Enum.KeyCode.Slash] = "/",
	[Enum.KeyCode.Asterisk] = "*",
	[Enum.KeyCode.Plus] = "+",
	[Enum.KeyCode.Backquote] = "`",
	[Enum.UserInputType.MouseButton1] = "MB1",
	[Enum.UserInputType.MouseButton2] = "MB2",
	[Enum.UserInputType.MouseButton3] = "MB3",
	[Enum.KeyCode.Escape] = "Escape",
	[Enum.KeyCode.Space] = "Space"
}

local function get_key_name(input)
	if typeof(input) == "EnumItem" then
		return keys[input] or input.Name
	end
	return tostring(input)
end

library.__index = library

for _, path in next, library.folders do
	makefolder(library.directory .. path)
end

library.font = Font.fromEnum(Enum.Font.Code)

pcall(function()
	local fontid = library.directory .. "/Font/esp_font.ttf"
	local fontfile = library.directory .. "/Font/esp_font.font"

	pcall(function()
		if isfile("esp_font.ttf") then
			delfile("esp_font.ttf")
		end
		if isfile("esp_font.font") then
			delfile("esp_font.font")
		end
	end)

	if not isfile(fontid) then
		writefile(fontid, game:HttpGet("https://github.com/i77lhm/storage/raw/refs/heads/main/fonts/smallest_pixel-7.ttf"))
	end
	if isfile(fontfile) then
		delfile(fontfile)
	end
	local fontdata = {
		name = "ESPFont",
		faces = {{
			name = "Regular",
			weight = 400,
			style = "normal",
			assetId = getcustomasset(fontid)
		}}
	}
	writefile(fontfile, http_service:JSONEncode(fontdata))
	library.font = Font.new(getcustomasset(fontfile))
end)

function library:ts(size)
	return max(8, size) + 1
end

function library:hoverify(hover, parent)
	local hover_instance = library:create("Frame", {
		Parent = parent,
		BackgroundTransparency = 1,
		BorderColor3 = rgb(0, 0, 0),
		Size = dim2(1, 0, 1, 0),
		BorderSizePixel = 0,
		BackgroundColor3 = themes.preset.accent,
		ZIndex = 1
	}) library:apply_theme(hover_instance, "accent", "BackgroundColor3")
	hover.MouseEnter:Connect(function()
		library:tween(hover_instance, {
			BackgroundTransparency = 0.85
		})
	end)

	hover.MouseLeave:Connect(function()
		library:tween(hover_instance, {
			BackgroundTransparency = 1
		})
	end)

	return hover_instance
end

function library:make_resizable(frame)
	local handle_size = library.mobile and 24 or 10
	local Frame = Instance.new("TextButton")
	Frame.Position = dim2(1, -handle_size, 1, -handle_size)
	Frame.BorderColor3 = rgb(0, 0, 0)
	Frame.Size = dim2(0, handle_size, 0, handle_size)
	Frame.BorderSizePixel = 0
	Frame.BackgroundColor3 = rgb(255, 255, 255)
	Frame.Parent = frame
	Frame.BackgroundTransparency = 1
	Frame.Text = ""

	local resizing = false
	local start_size
	local start
	local og_size = frame.Size

	Frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			start = input.Position
			start_size = frame.Size
		end
	end)

	Frame.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = false
		end
	end)

	library:connection(uis.InputChanged, function(input, game_event)
		if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local viewport = camera.ViewportSize / library.scale

			local current_size = dim2(
				start_size.X.Scale,
				math.clamp(
					start_size.X.Offset + library:unscale(input.Position.X - start.X),
					og_size.X.Offset,
					viewport.X
				),
				start_size.Y.Scale,
				math.clamp(
					start_size.Y.Offset + library:unscale(input.Position.Y - start.Y),
					og_size.Y.Offset,
					viewport.Y
				)
			)
			frame.Size = current_size
		end
	end)
end

function library:draggify(frame)
	local dragging = false
	local start_size = frame.Position
	local start

	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			start = input.Position
			start_size = frame.Position

			if library.current_element_open then
				library.current_element_open.set_visible(false)
				library.current_element_open.open = false
				library.current_element_open = nil
			end
		end
	end)

	frame.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	library:connection(uis.InputChanged, function(input, game_event)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local viewport = camera.ViewportSize / library.scale

			local current_position = dim2(
				0,
				clamp(
					start_size.X.Offset + library:unscale(input.Position.X - start.X),
					0,
					viewport.X - frame.Size.X.Offset
				),
				0,
				clamp(
					start_size.Y.Offset + library:unscale(input.Position.Y - start.Y),
					0,
					viewport.Y - frame.Size.Y.Offset
				)
			)

			tween_service:Create(frame, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = current_position
			}):Play()
		end
	end)
end

function library:convert_enum(enum)
	local enum_parts = {}

	for part in string.gmatch(enum, "[%w_]+") do
		insert(enum_parts, part)
	end

	local enum_table = Enum
	for i = 2, #enum_parts do
		local enum_item = enum_table[enum_parts[i]]

		enum_table = enum_item
	end

	return enum_table
end

function library:tween(obj, properties)
	local tween = tween_service:Create(obj, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0), properties):Play()

	return tween
end

function library:round(number, float)
	local multiplier = 1 / (float or 1)

	return floor(number * multiplier + 0.5) / multiplier
end

function library:apply_theme(instance, theme, property)
	insert(themes.utility[theme][property], instance)
end

function library:set_title(opts)
	opts = opts or {}
	if opts.left and library.title_left then library.title_left.Text = tostring(opts.left) end
	if opts.middle and library.title_middle then library.title_middle.Text = tostring(opts.middle) end
	if opts.right and library.title_right then library.title_right.Text = tostring(opts.right) end
end

function library:update_theme(theme, color)
	local previous = themes.preset[theme]

	for property, objects in next, themes.utility[theme] do
		for _, object in next, objects do
			pcall(function()
				if object[property] == previous then
					object[property] = color
				end
			end)
		end
	end

	themes.preset[theme] = color

	if theme == "accent" then
		if library.glow_picker then
			library.glow_picker.set(color)
		else
			library:update_theme("glow", color)
		end
	end
end

function library:update_checkboxes(value)
	local ramp = rgbseq(value, color(value.R * 0.615, value.G * 0.625, value.B * 0.674))

	for _, gradient in next, library.checkboxes do
		pcall(function()
			gradient.Color = ramp
		end)
	end

	library.checkbox_color = value
	library.checkbox_ramp = ramp
end

function library:update_contrast(top, bottom)
	local previous_top = library.contrast_top
	local previous_bottom = library.contrast_bottom

	local function close(a, b)
		return abs(a.R - b.R) < 0.004 and abs(a.G - b.G) < 0.004 and abs(a.B - b.B) < 0.004
	end

	for _, object in next, themes.utility.contrast.Color do
		pcall(function()
			if object:IsA("UIGradient") then
				local points = object.Color.Keypoints

				if #points == 2 then
					local first = points[1].Value
					local last = points[2].Value

					if close(first, previous_top) and close(last, previous_bottom) then
						object.Color = rgbseq(top, bottom)
					elseif close(first, previous_bottom) and close(last, previous_top) then
						object.Color = rgbseq(bottom, top)
					end
				end
			end
		end)
	end

	library.contrast_top = top
	library.contrast_bottom = bottom
	contrast_ramp = rgbseq(top, bottom)
	button_ramp = rgbseq(bottom, top)
end

function library:connection(signal, callback)
	local connection = signal:Connect(callback)

	insert(library.connections, connection)

	return connection
end

function library:apply_stroke(parent)
	local stroke = library:create("UIStroke", {
		Parent = parent,
		Color = themes.preset.text_outline,
		LineJoinMode = Enum.LineJoinMode.Miter
	})

	library:apply_theme(stroke, "text_outline", "Color")
end

function library:apply_grey_stroke(parent)
	local stroke = library:create("UIStroke", {
		Parent = parent,
		Color = rgb(30, 32, 38),
		LineJoinMode = Enum.LineJoinMode.Miter
	})
end

function library:create(instance, options)
	local ins = Instance.new(instance)

	for prop, value in next, options do
		ins[prop] = value
	end

	if instance == "TextLabel" or instance == "TextButton" or instance == "TextBox" then
		library:apply_theme(ins, "text", "TextColor3")
		library:apply_stroke(ins)
	elseif instance == "ScreenGui" then
		insert(library.guis, ins)

		if library.mobile then
			local gui_scale = Instance.new("UIScale")
			gui_scale.Scale = library.scale
			gui_scale.Parent = ins
		end
	end

	return ins
end

function library:create_moving_ui_border(parent)
	local thickness = 3.5
	local color = themes.preset.accent
	local line_length = 280
	local line_count = 4
	local speed = 950
	local corner_radius = 2

	local W = parent.AbsoluteSize.X
	local H = parent.AbsoluteSize.Y
	local R = math.min(corner_radius, W * 0.5, H * 0.5)

	local topLen = W - 2 * R
	local rightLen = H - 2 * R
	local bottomLen = W - 2 * R
	local leftLen = H - 2 * R
	local arcLen = 0.5 * math.pi * R
	local totalPerimeter = 2 * (topLen + rightLen) + 4 * arcLen

	local function getPointOnPerimeter(d)
		d = d % totalPerimeter

		if d < topLen then
			return Vector2.new(R + d, 0), 0
		end
		d -= topLen

		if d < arcLen then
			local a = -math.pi * 0.5 + (d / arcLen) * (math.pi * 0.5)
			return Vector2.new(W - R + math.cos(a) * R, R + math.sin(a) * R), math.deg(a + math.pi * 0.5)
		end
		d -= arcLen

		if d < rightLen then
			return Vector2.new(W, R + d), 90
		end
		d -= rightLen

		if d < arcLen then
			local a = (d / arcLen) * (math.pi * 0.5)
			return Vector2.new(W - R + math.cos(a) * R, H - R + math.sin(a) * R), math.deg(a + math.pi * 0.5)
		end
		d -= arcLen

		if d < bottomLen then
			return Vector2.new(W - R - d, H), 180
		end
		d -= bottomLen

		if d < arcLen then
			local a = math.pi * 0.5 + (d / arcLen) * (math.pi * 0.5)
			return Vector2.new(R + math.cos(a) * R, H - R + math.sin(a) * R), math.deg(a + math.pi * 0.5)
		end
		d -= arcLen

		if d < leftLen then
			return Vector2.new(0, H - R - d), 270
		end
		d -= leftLen

		local a = math.pi + (d / arcLen) * (math.pi * 0.5)
		return Vector2.new(R + math.cos(a) * R, R + math.sin(a) * R), math.deg(a + math.pi * 0.5)
	end

	local SEGMENTS_PER_LINE = 64
	local segLen = (line_length / SEGMENTS_PER_LINE) + 2

	local lines = {}

	for lineIdx = 1, line_count do
		local segs = {}
		for s = 1, SEGMENTS_PER_LINE do
			local fade = math.sin(((s - 1) / (SEGMENTS_PER_LINE - 1)) * math.pi)
			local trans = 1 - fade
			
			local seg = library:create("Frame", {
				Parent = parent,
				Name = "Line_" .. lineIdx .. "_Seg_" .. s,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(segLen, thickness),
				BackgroundColor3 = color,
				BackgroundTransparency = trans,
				BorderSizePixel = 0,
				ZIndex = 5
			})
			library:apply_theme(seg, "accent", "BackgroundColor3")
			
			table.insert(segs, seg)
		end
		table.insert(lines, segs)
	end

	task.spawn(function()
		local travel = 0
		while parent.Parent do
			local dt = run.RenderStepped:Wait()
			travel = (travel + speed * dt) % totalPerimeter
			local spacing = totalPerimeter / line_count
			local stepDist = line_length / SEGMENTS_PER_LINE

			for lineIdx, segs in ipairs(lines) do
				local lineStart = travel + (lineIdx - 1) * spacing
				for s, seg in ipairs(segs) do
					local dist = lineStart + (s - 1) * stepDist
					local pos, rot = getPointOnPerimeter(dist)
					seg.Position = UDim2.fromOffset(pos.X, pos.Y)
					seg.Rotation = rot
				end
			end
		end
	end)
end

local tooltip_sgui = library:create("ScreenGui", {
	Enabled = true,
	Parent = gethui(),
	Name = "",
	DisplayOrder = 500
})

function library:tool_tip(options)
	local cfg = {
		name = options.name or "hi",
		path = options.path or nil
	}

	if cfg.path then
		local watermark_outline = library:create("Frame", {
			Parent = tooltip_sgui,
			Name = "",
			Size = dim2(0, 0, 0, 24),
			Position = dim2(0, 500, 0, 300),
			BorderColor3 = rgb(0, 0, 0),
			BorderSizePixel = 0,
			Visible = false,
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = themes.preset.outline
		})

		local watermark_inline = library:create("Frame", {
			Parent = watermark_outline,
			Name = "",
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -2, 1, -2),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.inline
		})

		local watermark_background = library:create("Frame", {
			Parent = watermark_inline,
			Name = "",
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -2, 1, -2),
			BorderSizePixel = 0,
			BackgroundColor3 = rgb(255, 255, 255)
		})

		local UIGradient = library:create("UIGradient", {
			Parent = watermark_background,
			Name = "",
			Color = contrast_ramp
		}) library:apply_theme(UIGradient, "contrast", "Color")

		local text = library:create("TextLabel", {
			Parent = watermark_background,
			Name = "",
			FontFace = library.font,
			TextColor3 = themes.preset.text,
			BorderColor3 = rgb(0, 0, 0),
			Text = " " .. cfg.name .. " ",
			Size = dim2(0, 0, 1, 0),
			BackgroundTransparency = 1,
			Position = dim2(0, 0, 0, -1),
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.X,
			TextSize = library:ts(7),
			BackgroundColor3 = rgb(255, 255, 255)
		})

		local UIStroke = library:create("UIStroke", {
			Parent = text,
			Name = "",
			LineJoinMode = Enum.LineJoinMode.Miter
		})

		cfg.path.MouseEnter:Connect(function()
			watermark_outline.Visible = true
		end)

		cfg.path.MouseLeave:Connect(function()
			watermark_outline.Visible = false
		end)

		library:connection(uis.InputChanged, function(input)
			if watermark_outline.Visible and input.UserInputType == Enum.UserInputType.MouseMovement then
				watermark_outline.Position = dim_offset(input.Position.X + 10, input.Position.Y + 10)
			end
		end)
	end

	return cfg
end

function library:panel(options)
	local cfg = {
		name = options.text or options.name or "Window",
		left = options.left or "V2",
		right = options.right or "HC",
		size = options.size or dim2(0, 530, 0, 590),
		position = options.position or dim2(0, 500, 0, 500),
		anchor_point = options.anchor_point or vec2(0, 0),

		image = options.image or "rbxassetid://79856374238119",
		open = options.open or true,

		items = {}
	}

	local items = cfg.items do

		items.sgui = library:create("ScreenGui", {
			Enabled = true,
			Parent = gethui(),
			Name = ""
		})

		insert(library.panels, items.sgui)

		items.main_holder = library:create("CanvasGroup", {
			Parent = items.sgui,
			Name = "",
			AnchorPoint = vec2(cfg.anchor_point.X, cfg.anchor_point.Y),
			Position = cfg.position,
			Active = true,
			BorderColor3 = rgb(0, 0, 0),
			Size = cfg.size,
			BorderSizePixel = 0,
			BackgroundColor3 = rgb(0, 0, 0)
		})
		
		library:draggify(items.main_holder)
		library:make_resizable(items.main_holder)
		insert(library.panel_positions, items.main_holder)
		library:create_moving_ui_border(items.main_holder)

		local Close = library:create( "TextButton" , {
			Parent = items.main_holder,
			FontFace = library.font,
			Name = "\0",
			AnchorPoint = vec2(1, 0),
			Active = false,
			BorderColor3 = rgb(0, 0, 0),
			Text = "X",
			Size = dim2(0, 0, 0, 0),
			Selectable = false,
			Position = dim2(1, -7, 0, 5),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Right,
			AutomaticSize = Enum.AutomaticSize.XY,
			TextColor3 = themes.preset.text,
			TextSize = library:ts(8),
			ZIndex = 100,
			BackgroundColor3 = rgb(255, 255, 255)
		})

		library:create( "UIStroke" , {
			Parent = Close
		})

		Close.MouseButton1Click:Connect(function()
			items.sgui.Enabled = false
		end)

		local mid_grey = library:create("Frame", {
			Parent = items.main_holder,
			Name = "mid_grey",
			Position = dim2(0, 2, 0, 2),
			Size = dim2(1, -4, 1, -4),
			BackgroundColor3 = rgb(35, 35, 40),
			BorderSizePixel = 0
		})

		items.window_inline = library:create("Frame", {
			Parent = mid_grey,
			Name = "",
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -2, 1, -2),
			BorderSizePixel = 0,
			BackgroundColor3 = rgb(25, 25, 30)
		})

		items.window_holder = library:create("Frame", {
			Parent = items.window_inline,
			Name = "",
			Position = dim2(0, 1, 0, 2),
			BorderColor3 = themes.preset.outline,
			Size = dim2(1, -2, 1, -3),
			BorderSizePixel = 0,
			BackgroundColor3 = rgb(255, 255, 255)
		})

		items.UIGradient = library:create("UIGradient", {
			Parent = items.window_holder,
			Name = "",
			Rotation = 90,
			Color = contrast_ramp
		})

		library:apply_theme(items.UIGradient, "contrast", "Color")

		items.left_tag = library:create("TextLabel", {
			Parent = items.window_holder,
			Name = "",
			FontFace = library.font,
			TextColor3 = themes.preset.text,
			BorderColor3 = rgb(0, 0, 0),
			Text = tostring(cfg.left or "V2"),
			BackgroundTransparency = 1,
			Position = dim2(0, 4, 0, 6),
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.XY,
			TextSize = library:ts(8),
			BackgroundColor3 = rgb(255, 255, 255)
		})
		library:create("UIStroke", { Parent = items.left_tag, LineJoinMode = Enum.LineJoinMode.Miter })

		items.text = library:create("TextLabel", {
			Parent = items.window_holder,
			Name = "",
			FontFace = library.font,
			TextColor3 = themes.preset.accent,
			BorderColor3 = rgb(0, 0, 0),
			Text = cfg.name,
			BackgroundTransparency = 1,
			AnchorPoint = vec2(0.5, 0),
			Position = dim2(0.5, 0, 0, 6),
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.XY,
			TextSize = library:ts(8),
			BackgroundColor3 = rgb(255, 255, 255)
		}) library:apply_theme(items.text, "accent", "TextColor3")

		items.UIStroke = library:create("UIStroke", {
			Parent = items.text,
			Name = "",
			LineJoinMode = Enum.LineJoinMode.Miter
		})

		items.right_tag = library:create("TextLabel", {
			Parent = items.window_holder,
			Name = "",
			FontFace = library.font,
			TextColor3 = themes.preset.text,
			BorderColor3 = rgb(0, 0, 0),
			Text = tostring(cfg.right or "HC"),
			BackgroundTransparency = 1,
			AnchorPoint = vec2(1, 0),
			Position = dim2(1, -20, 0, 6),
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.XY,
			TextSize = library:ts(8),
			BackgroundColor3 = rgb(255, 255, 255)
		})
		library:create("UIStroke", { Parent = items.right_tag, LineJoinMode = Enum.LineJoinMode.Miter })
		library.title_left = items.left_tag
		library.title_middle = items.text
		library.title_right = items.right_tag

		items.UIPadding = library:create("UIPadding", {
			Parent = items.window_holder,
			Name = "",
			PaddingBottom = dim(0, 6),
			PaddingRight = dim(0, 6),
			PaddingLeft = dim(0, 6)
		})

		items.outline = library:create("Frame", {
			Parent = items.window_holder,
			Name = "",
			Position = dim2(0, 0, 0, 21),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, 0, 1, -21),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.inline
		})

		library:apply_theme(items.outline, "inline", "BackgroundColor3")

		items.inline = library:create("Frame", {
			Parent = items.outline,
			Name = "",
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -2, 1, -2),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.outline
		})

		library:apply_theme(items.inline, "outline", "BackgroundColor3")

		items.holder = library:create("Frame", {
			Parent = items.inline,
			Name = "",
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -2, 1, -2),
			BorderSizePixel = 0,
			BackgroundColor3 = rgb(255, 255, 255)
		})

		items.UIGradient = library:create("UIGradient", {
			Parent = items.holder,
			Name = "",
			Rotation = 90,
			Color = contrast_ramp
		})

		library:apply_theme(items.UIGradient, "contrast", "Color")

		items.UIPadding = library:create("UIPadding", {
			Parent = items.holder,
			Name = "",
			PaddingTop = dim(0, 6),
			PaddingBottom = dim(0, 6),
			PaddingRight = dim(0, 6),
			PaddingLeft = dim(0, 6)
		})

		items.glow = library:create("ImageLabel", {
			Parent = items.main_holder,
			Name = "",
			ImageColor3 = themes.preset.glow,
			ScaleType = Enum.ScaleType.Slice,
			BorderColor3 = rgb(0, 0, 0),
			BackgroundColor3 = rgb(255, 255, 255),
			Visible = true,
			Image = "http://www.roblox.com/asset/?id=18245826428",
			BackgroundTransparency = 1,
			ImageTransparency = 0.86,
			Position = dim2(0, -20, 0, -20),
			Size = dim2(1, 40, 1, 40),
			ZIndex = 2,
			BorderSizePixel = 0,
			SliceCenter = rect(vec2(21, 21), vec2(79, 79))
		}) library:apply_theme(items.glow, "glow", "ImageColor3")
	end

	return setmetatable(cfg, library)
end

local sgui = library:create("ScreenGui", {
	Enabled = true,
	Parent = gethui(),
	Name = "",
	DisplayOrder = 999999
})

function library:window(properties)
	local window = {opened = true}
	local cfg = properties or {}
	if not cfg.name then cfg.name = properties and (properties.name or properties.Name) or "domified" end
	cfg.left = properties and (properties.left or properties.Left) or "V2"
	cfg.right = properties and (properties.right or properties.Right) or "HC"
	local opened = {}
	local blur = nil
	local items

	library.cache = library:create("ScreenGui", {
		Enabled = false,
		Parent = gethui(),
		Name = ""
	})

	function window.set_menu_visibility(bool)
		window.opened = bool
		if bool then
			items.main_holder.Visible = true
			tween_service:Create(items.main_holder, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {GroupTransparency = 0}):Play()
			for _,gui in opened do
				gui.Enabled = true
			end
			opened = {}
		else
			tween_service:Create(items.main_holder, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {GroupTransparency = 1}):Play()
			for _,gui in library.guis do
				if gui.Enabled and gui ~= items.sgui and gui ~= tooltip_sgui then
					table.insert(opened, gui)
				end
			end
			task.delay(0.25, function()
				if not window.opened then
					items.main_holder.Visible = false
					for _, gui in opened do
						gui.Enabled = false
					end
					opened = {}
				end
			end)
		end

		sgui.Enabled = true
		tooltip_sgui.Enabled = true
		library.cache.Enabled = false

		for _,tooltip in tooltip_sgui:GetChildren() do
			tooltip.Visible = false
		end

		if library.current_element_open then
			library.current_element_open.set_visible(false)
			library.current_element_open.open = false
			library.current_element_open = nil
		end
	end

	local main_window = library:panel({
		name = properties and properties.name or "Domified",
		left = properties and (properties.left or properties.Left) or "V1",
		right = properties and (properties.right or properties.Right) or "DAS HOOD",
		size = dim2(0, 680, 0, 780),
		position = dim2(0, (camera.ViewportSize.X / 2) - 340 - 96, 0, (camera.ViewportSize.Y / 2) - 390 - 12),
		image = "rbxassetid://98823308062942"
	})

	items = main_window.items
	window._panel_sgui = items.sgui
	window._main_holder = items.main_holder or items.window_holder or items.sgui

	library:connection(uis.InputBegan, function(input, gpe)
		if gpe or library.binding then return end
		local key = input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode or input.UserInputType
		if key == library.menu_key then
			window.set_menu_visibility(not window.opened)
		end
	end)

	window["tab_holder"] = library:create("Frame", {
		Parent = items.holder,
		Name = " ",
		BackgroundTransparency = 1,
		Size = dim2(1, 0, 0, 25),
		BorderColor3 = rgb(0, 0, 0),
		ZIndex = 5,
		BorderSizePixel = 0,
		BackgroundColor3 = rgb(255, 255, 255)
	})

	library:create("UIListLayout", {
		Parent = window["tab_holder"],
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalFlex = Enum.UIFlexAlignment.Fill,
		Padding = dim(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder
	})

	local section_holder = library:create("Frame", {
		Parent = items.holder,
		Name = " ",
		BackgroundTransparency = 1,
		Position = dim2(0, -1, 0, 22),
		BorderColor3 = rgb(0, 0, 0),
		Size = dim2(1, 0, 1, -24),
		BorderSizePixel = 0,
		BackgroundColor3 = rgb(255, 255, 255)
	})
	window["section_holder"] = section_holder

	local outline = library:create("Frame", {
		Parent = section_holder,
		Name = "\0",
		Position = dim2(0, 1, 0, 1),
		BorderColor3 = rgb(0, 0, 0),
		Size = dim2(1, 0, 1, 2),
		BorderSizePixel = 0,
		BackgroundColor3 = themes.preset.outline
	})

	library:apply_theme(outline, "outline", "BackgroundColor3")

	local inline = library:create("Frame", {
			Parent = outline,
			Name = "\0",
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -2, 1, -2),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.inline
		})

	library:apply_theme(inline, "inline", "BackgroundColor3")

	local background = library:create("Frame", {
		Parent = inline,
		Name = "\0",
		Position = dim2(0, 1, 0, 1),
		BorderColor3 = rgb(0, 0, 0),
		Size = dim2(1, -2, 1, -2),
		BorderSizePixel = 0,
		BackgroundColor3 = rgb(255, 255, 255)
	})

	library.section_holder = background

	library:create("UIPadding", {
		Parent = background,
		PaddingTop = dim(0, 5),
		PaddingBottom = dim(0, 5),
		PaddingRight = dim(0, 5),
		PaddingLeft = dim(0, 5)
	})

	local UIGradient = library:create("UIGradient", {
		Parent = background,
		Rotation = 90,
		Color = contrast_ramp
	})

	library:apply_theme(UIGradient, "contrast", "Color")
	library:make_resizable(items.main_holder)

	if library.mobile then
		task.defer(function()
			local vp = camera.ViewportSize / library.scale

			for _, frame in next, library.panel_positions do
				local x = frame.AbsolutePosition.X / library.scale
				local w = frame.AbsoluteSize.X / library.scale

				if x + w > vp.X then
					frame.Position = dim_offset(clamp(x - (x + w - vp.X) - 8, 4, vp.X - w - 4), frame.Position.Y.Offset)
				end
			end
		end)
	end

	return setmetatable(window, library)
end

function library:tab(options)
	local cfg = {
		name = options.name or "tab",
		enabled = false
	}

		local tab_holder = library:create("TextButton", {
			Parent = self.tab_holder,
			FontFace = library.font,
			TextColor3 = themes.preset.text,
			BorderColor3 = rgb(0, 0, 0),
			Text = "",
			Name = "\0",
			BorderSizePixel = 0,
			Size = dim2(0, 0, 1, 0),
			ZIndex = 5,
			TextSize = library:ts(8),
			BackgroundColor3 = themes.preset.outline,
			AutoButtonColor = false
		}) library:apply_theme(tab_holder, "outline", "BackgroundColor3")

		local inline = library:create("Frame", {
			Parent = tab_holder,
			Size = dim2(1, -2, 1, -2),
			Name = "\0",
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = rgb(0, 0, 0),
			ZIndex = 5,
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.inline
		}) library:apply_theme(inline, "inline", "BackgroundColor3")

		local background = library:create("Frame", {
			Parent = inline,
			Size = dim2(1, -2, 1, -2),
			Name = "\0",
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = rgb(0, 0, 0),
			ZIndex = 5,
			BorderSizePixel = 0,
			BackgroundColor3 = rgb(255, 255, 255)
		})

		local UIGradient = library:create("UIGradient", {
			Parent = background,
			Rotation = 90,
			Color = button_ramp
		}) library:apply_theme(UIGradient, "contrast", "Color")

		local text = library:create("TextLabel", {
			Parent = background,
			FontFace = library.font,
			TextColor3 = themes.preset.text,
			BorderColor3 = rgb(0, 0, 0),
			Text = cfg.name,
			Name = "\0",
			BackgroundTransparency = 1,
			Size = dim2(1, 0, 1, 0),
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.X,
			Position = dim2(0, 0, 0, -1),
			TextSize = library:ts(8),
			ZIndex = 5,
			BackgroundColor3 = rgb(255, 255, 255)
		}, "text")
		library:apply_theme(text, "accent", "TextColor3")

		local section_holder = library:create("Frame", {
			Parent = library.section_holder,
			BackgroundTransparency = 1,
			Name = "\0",
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, 0, 1, 0),
			BorderSizePixel = 0,
			Visible = false,
			BackgroundColor3 = rgb(255, 255, 255)
		})

		local scroll_frame = library:create("ScrollingFrame", {
			Parent = section_holder,
			BackgroundTransparency = 1,
			Size = dim2(1, 0, 1, 0),
			CanvasSize = dim2(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = themes.preset.accent,
			Active = true,
			BorderSizePixel = 0,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ElasticBehavior = Enum.ElasticBehavior.Never
		})
		library:apply_theme(scroll_frame, "accent", "ScrollBarImageColor3")

		local content = library:create("Frame", {
			Parent = scroll_frame,
			Name = "content",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = dim2(1, -6, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Position = dim2(0, 0, 0, 0)
		})

		library:create("UIPadding", {
			Parent = content,
			PaddingTop = dim(0, 4),
			PaddingBottom = dim(0, 8),
			PaddingRight = dim(0, 2),
			PaddingLeft = dim(0, 2)
		})

		cfg["holder"] = scroll_frame
		cfg["content"] = content
		cfg["section_holder"] = section_holder

	function cfg.open_tab()
		if library.current_tab and library.current_tab[1] ~= background then
			local button = library.current_tab[1]
			button:FindFirstChildOfClass("UIGradient").Rotation = 90
			button:FindFirstChildOfClass("TextLabel").TextColor3 = themes.preset.text
			library.current_tab[2].Visible = false

			library.current_tab = nil
		end

		library.current_tab = {
			background, section_holder, cfg
		}

		local button = library.current_tab[1]
		button:FindFirstChildOfClass("UIGradient").Rotation = -90
		button:FindFirstChildOfClass("TextLabel").TextColor3 = themes.preset.accent

		library.current_tab[2].Visible = true

		if library.current_element_open and library.current_element_open ~= cfg then
			library.current_element_open.set_visible(false)
			library.current_element_open.open = false
			library.current_element_open = nil
		end
	end

	tab_holder.MouseButton1Click:Connect(cfg.open_tab)

	return setmetatable(cfg, library)
end

local function parse_section_tabs(options)
	local names = {}

	local function collect(value)
		if type(value) == "table" then
			for _, entry in ipairs(value) do
				insert(names, tostring(entry))
			end
		elseif type(value) == "string" then
			for part in value:gmatch("[^/,|]+") do
				local trimmed = part:match("^%s*(.-)%s*$")

				if trimmed ~= "" then
					insert(names, trimmed)
				end
			end
		end
	end

	local count = options.Tabs or options.tabs

	collect(options.Names or options.names)

	local total = tonumber(count)

	if total == nil and type(count) == "string" and count ~= "" and #names == 0 then
		collect(count)
	end

	if total then
		total = floor(total)

		if total <= 1 then
			return {}
		end

		for index = #names + 1, total do
			names[index] = tostring(index)
		end

		while #names > total do
			remove(names)
		end
	end

	if #names <= 1 then
		return {}
	end

	return names
end

function library.resolve_holder(self, options)
	local tabs = self.section_tabs

	if not tabs or #tabs == 0 then
		return self.holder
	end

	local pick = options and (options.Tab or options.tab)
	local target = tabs[1]

	if type(pick) == "number" then
		target = tabs[floor(pick)] or tabs[1]
	elseif type(pick) == "string" then
		local numeric = tonumber(pick)

		if numeric then
			target = tabs[floor(numeric)] or tabs[1]
		else
			for _, tab in ipairs(tabs) do
				if string.lower(tab.name) == string.lower(pick) then
					target = tab
					break
				end
			end
		end
	end

	return target.elements
end

function library:create_section(options)
	local tab_cfg = options.tab or (library.current_tab and library.current_tab[3]) or self
	if type(tab_cfg) == "table" and not tab_cfg.content and tab_cfg.open then
		tab_cfg = options.tab
	end
	local content = tab_cfg and tab_cfg.content
	if not content then
		local section_holder = (library.current_tab and library.current_tab[2]) or nil
		content = section_holder and section_holder:FindFirstChild("content")
		if not content and section_holder then
			local scroll = section_holder:FindFirstChildOfClass("ScrollingFrame")
			content = scroll and (scroll:FindFirstChild("content") or scroll)
		end
	end
	if not content and tab_cfg.holder then
		content = tab_cfg.holder:FindFirstChild("content") or tab_cfg.holder
	end

	local title = options.title or "Section"
	local side = options.side or "Left"
	local side_name = side .. "_HOLDER"

	if content and not content:FindFirstChild(side_name) then
		local holder = library:create("Frame", {
			Parent = content,
			Name = side_name,
			BackgroundTransparency = 1,
			Size = dim2(0.5, -4, 0, 0),
			Position = side == "Left" and dim2(0, 0, 0, 0) or dim2(0.5, 4, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 1
		})
		local side_layout = library:create("UIListLayout", {
			Parent = holder,
			Padding = dim(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			HorizontalAlignment = Enum.HorizontalAlignment.Left
		})
		pcall(function()
			side_layout.VerticalFlex = Enum.UIFlexAlignment.None
		end)
	end

	local parent_holder = content and content:FindFirstChild(side_name) or content
	local section = library:create("Frame", {
		Parent = parent_holder,
		Name = "Section_" .. title,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 2
	})
	local flex = Instance.new("UIFlexItem")
	flex.FlexMode = Enum.UIFlexMode.None
	flex.Parent = section

	local outline = library:create("Frame", {
		Parent = section,
		Name = "outline",
		BackgroundColor3 = themes.preset.outline,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 3
	})
	library:apply_theme(outline, "outline", "BackgroundColor3")
	library:apply_grey_stroke(outline)

	local background = library:create("Frame", {
		Parent = outline,
		Name = "background",
		BackgroundColor3 = themes.preset.high_contrast,
		BorderSizePixel = 0,
		Size = dim2(1, -2, 0, 0),
		Position = dim2(0, 1, 0, 1),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 4
	})
	library:apply_theme(background, "high_contrast", "BackgroundColor3")

	library:create("UIListLayout", {
		Parent = background,
		Padding = dim(0, 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Top
	})

	library:create("UIPadding", {
		Parent = background,
		PaddingTop = dim(0, 1),
		PaddingBottom = dim(0, 4),
		PaddingLeft = dim(0, 1),
		PaddingRight = dim(0, 1)
	})

	local header = library:create("Frame", {
		Parent = background,
		Name = "header",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 0, 16),
		ZIndex = 5
	})

	local accent = library:create("Frame", {
		Parent = header,
		Name = "accent",
		BackgroundColor3 = themes.preset.accent,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 0, 1),
		Position = dim2(0, 0, 0, 0),
		ZIndex = 5
	})
	library:apply_theme(accent, "accent", "BackgroundColor3")
	
	library:create("UIGradient", {
		Parent = accent,
		Transparency = NumberSequence.new{
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.1, 0),
			NumberSequenceKeypoint.new(0.9, 0),
			NumberSequenceKeypoint.new(1, 1)
		}
	})

	local text = library:create("TextLabel", {
		Parent = header,
		Name = "title",
		FontFace = library.font,
		Text = title,
		TextColor3 = themes.preset.text,
		TextSize = library:ts(7),
		BackgroundTransparency = 1,
		Size = dim2(1, -8, 1, 0),
		Position = dim2(0, 4, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5
	})
	library:apply_theme(text, "text", "TextColor3")

	local tab_names = parse_section_tabs(options)
	local section_object = {title = title}

	local function build_elements(visible)
		local elements = library:create("Frame", {
			Parent = background,
			Name = "elements",
			BackgroundTransparency = 1,
			Size = dim2(1, -6, 0, 0),
			Visible = visible,
			ZIndex = 10
		})

		local elements_layout = library:create("UIListLayout", {
			Parent = elements,
			Padding = dim(0, 3),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			HorizontalAlignment = Enum.HorizontalAlignment.Left
		})
		pcall(function()
			elements_layout.VerticalFlex = Enum.UIFlexAlignment.None
			elements_layout.HorizontalFlex = Enum.UIFlexAlignment.None
		end)

		library:create("UIPadding", {
			Parent = elements,
			PaddingTop = dim(0, 2),
			PaddingBottom = dim(0, 4),
			PaddingLeft = dim(0, 4),
			PaddingRight = dim(0, 4)
		})

		local function resize_elements()
			local h = elements_layout.AbsoluteContentSize.Y + 6
			elements.Size = dim2(1, -6, 0, h)
		end
		elements_layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resize_elements)
		task.defer(resize_elements)

		return elements
	end

	if #tab_names > 1 then
		local tab_bar = library:create("Frame", {
			Parent = background,
			Name = "tabs",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = dim2(1, 0, 0, 22),
			ZIndex = 6
		})

		library:create("UIPadding", {
			Parent = tab_bar,
			PaddingTop = dim(0, 2),
			PaddingBottom = dim(0, 2),
			PaddingLeft = dim(0, 4),
			PaddingRight = dim(0, 4)
		})

		library:create("UIListLayout", {
			Parent = tab_bar,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalFlex = Enum.UIFlexAlignment.Fill,
			Padding = dim(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder
		})

		local tabs = {}

		local function select_tab(index)
			for tab_index, tab in ipairs(tabs) do
				local on = tab_index == index

				tab.elements.Visible = on
				tab.gradient.Rotation = on and -90 or 90
				tab.label.TextColor3 = on and themes.preset.accent or themes.preset.text
			end

			section_object.selected_tab = index

			if library.current_element_open then
				library.current_element_open.set_visible(false)
				library.current_element_open.open = false
				library.current_element_open = nil
			end
		end

		for index, name in ipairs(tab_names) do
			local button = library:create("TextButton", {
				Parent = tab_bar,
				Name = "\0",
				Text = "",
				AutoButtonColor = false,
				BorderSizePixel = 0,
				Size = dim2(1, 0, 1, 0),
				LayoutOrder = index,
				BackgroundColor3 = themes.preset.outline,
				ZIndex = 6
			})
			library:apply_theme(button, "outline", "BackgroundColor3")
			library:apply_grey_stroke(button)

			local tab_inline = library:create("Frame", {
				Parent = button,
				Name = "\0",
				Position = dim2(0, 1, 0, 1),
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(1, -2, 1, -2),
				BorderSizePixel = 0,
				BackgroundColor3 = themes.preset.inline,
				ZIndex = 6
			})
			library:apply_theme(tab_inline, "inline", "BackgroundColor3")

			local tab_background = library:create("Frame", {
				Parent = tab_inline,
				Name = "\0",
				Position = dim2(0, 1, 0, 1),
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(1, -2, 1, -2),
				BorderSizePixel = 0,
				BackgroundColor3 = rgb(255, 255, 255),
				ZIndex = 7
			})

			local tab_gradient = library:create("UIGradient", {
				Parent = tab_background,
				Rotation = 90,
				Color = button_ramp
			})
			library:apply_theme(tab_gradient, "contrast", "Color")

			local tab_label = library:create("TextLabel", {
				Parent = tab_background,
				Name = "\0",
				FontFace = library.font,
				TextColor3 = themes.preset.text,
				BorderColor3 = rgb(0, 0, 0),
				Text = name,
				BackgroundTransparency = 1,
				Size = dim2(1, 0, 1, 0),
				Position = dim2(0, 0, 0, -1),
				BorderSizePixel = 0,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextSize = library:ts(7),
				ZIndex = 8,
				BackgroundColor3 = rgb(255, 255, 255)
			})
			library:apply_theme(tab_label, "accent", "TextColor3")

			insert(tabs, {
				name = name,
				elements = build_elements(index == 1),
				gradient = tab_gradient,
				label = tab_label
			})

			button.MouseButton1Click:Connect(function()
				select_tab(index)
			end)
		end

		select_tab(1)

		section_object.section_tabs = tabs
		section_object.holder = tabs[1].elements
	else
		section_object.holder = build_elements(true)
	end

	return setmetatable(section_object, library)
end

function library:toggle(options)
	local holder = library.resolve_holder(self, options)
	local cfg = {
		enabled = options.enabled or nil,
		name = options.name or "Toggle",
		flag = options.flag or tostring(random(1,9999999)),
		callback = options.callback or function() end,
		default = options.default or false,
		colorpicker = options.color or nil,
		visible = options.visible ~= false,
		tooltip = options.tooltip or nil
	}

		local toggle_holder = library:create("TextButton", {
			Parent = holder,
			FontFace = library.font,
			TextColor3 = rgb(151, 151, 151),
			BorderColor3 = rgb(0, 0, 0),
			Text = "",
			Name = "toggle",
			ZIndex = 10,
			Size = dim2(1, 0, 0, 18),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextSize = library:ts(7),
			AutoButtonColor = false,
			ClipsDescendants = false,
			BackgroundColor3 = rgb(255, 255, 255)
		})
		pcall(function()
			local fi = Instance.new("UIFlexItem")
			fi.FlexMode = Enum.UIFlexMode.None
			fi.Parent = toggle_holder
		end)

		local left_components = library:create("Frame", {
			Parent = toggle_holder,
			Name = "left_components",
			BackgroundTransparency = 1,
			Position = dim2(0, 0, 0, 0),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -50, 1, 0),
			BorderSizePixel = 0,
			BackgroundColor3 = rgb(255, 255, 255),
			ZIndex = 10
		})

		library:create("UIListLayout", {
			Parent = left_components,
			Padding = dim(0, 6),
			Name = "_",
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder
		})

		local toggle = library:create("Frame", {
			Parent = left_components,
			Name = "!toggle",
			LayoutOrder = 0,
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(0, 13, 0, 13),
			BorderSizePixel = 0,
			ZIndex = 10,
			BackgroundColor3 = rgb(12, 12, 14)
		}) library:apply_theme(toggle, "outline", "BackgroundColor3")

		local text = library:create("TextLabel", {
			Parent = left_components,
			FontFace = library.font,
			TextColor3 = themes.preset.text,
			BorderColor3 = rgb(0, 0, 0),
			Text = cfg.name,
			Name = "text",
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			Size = dim2(0, 0, 1, 0),
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.X,
			TextSize = library:ts(7),
			ZIndex = 10,
			BackgroundColor3 = rgb(255, 255, 255)
		})

		library:create("UIStroke", {
			Parent = text,
			LineJoinMode = Enum.LineJoinMode.Miter
		})

		local topHighlight = library:create("Frame", {
			Parent = toggle,
			Size = dim2(1, 0, 0, 1),
			Position = dim2(0, 0, 0, 0),
			BackgroundColor3 = rgb(70, 70, 80),
			BorderSizePixel = 0,
			ZIndex = 11,
			Visible = true
		})

		local box = library:create("Frame", {
			Parent = toggle,
			Size = dim2(1, -2, 1, -2),
			Position = dim2(0, 1, 0, 1),
			BackgroundColor3 = rgb(28, 28, 34),
			BorderSizePixel = 0,
			ZIndex = 12
		})

		local fill = library:create("Frame", {
			Parent = box,
			Name = "fill",
			Size = dim2(1, 0, 1, 0),
			BorderSizePixel = 0,
			BackgroundColor3 = rgb(255, 255, 255),
			BackgroundTransparency = 1,
			ZIndex = 13
		})

		local gradient = library:create("UIGradient", {
			Parent = fill,
			Color = library.checkbox_ramp,
			Rotation = 90
		})
		insert(library.checkboxes, gradient)

	library:hoverify(toggle_holder, toggle)

		cfg.enabled = cfg.default and true or false

		function cfg.set(bool)
			bool = bool and true or false
			cfg.enabled = bool
			flags[cfg.flag] = bool
			if bool then
				topHighlight.Visible = false
				fill.BackgroundTransparency = 1
				tween_service:Create(fill, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					BackgroundTransparency = 0
				}):Play()
			else
				topHighlight.Visible = true
				tween_service:Create(fill, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					BackgroundTransparency = 1
				}):Play()
			end
			cfg.callback(bool)
		if library.update_keybind_states then
			library:update_keybind_states()
		end
		end

	function cfg.set_element_visible(bool)
		toggle_holder.Visible = bool
	end

	local function flip()
		cfg.set(not cfg.enabled)
	end

	local right_holder = library:create("Frame", {
		Parent = toggle_holder,
		Name = "right_holder",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = dim2(1, 0, 0.5, 0),
		Size = dim2(0, 0, 0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 12
	})
	library:create("UIListLayout", {
		Parent = right_holder,
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = dim(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder
	})
	cfg.right_holder = right_holder
	cfg.section_title = self.title

	library:connection(toggle_holder.MouseButton1Click, flip)

	if cfg.tooltip then
		library:tool_tip({name = cfg.tooltip, path = toggle_holder})
	end

	cfg.set(cfg.default)
	cfg.set_element_visible(cfg.visible)

	library.config_flags[cfg.flag] = cfg.set
	library.visible_flags[cfg.flag] = cfg.set_element_visible

	return setmetatable(cfg, library)
end

local function decimals_of(value)
	if type(value) == "string" then
		local fraction = value:match("%.(%d+)")
		return fraction and #fraction or 0
	end

	if type(value) ~= "number" then
		return 0
	end

	local text = string.format("%.8f", value)
	text = text:gsub("0+$", "")

	local fraction = text:match("%.(%d+)")

	return fraction and #fraction or 0
end

local function number_of(value, fallback)
	if type(value) == "string" then
		return tonumber(value) or fallback
	end

	if type(value) == "number" then
		return value
	end

	return fallback
end

function library:slider(options)
	local holder = library.resolve_holder(self, options)
	local raw_min = options.min or options.minimum or 0
	local raw_max = options.max or options.maximum or 100
	local raw_default = options.default or 10
	local raw_step = options.float or options.interval or options.decimal or options.step or options.increment or options.rounding
	local decimals = max(decimals_of(raw_min), decimals_of(raw_max), decimals_of(raw_default), decimals_of(raw_step), options.decimals or 0)
	local step = number_of(raw_step, nil) or (10 ^ -decimals)

	local cfg = {
		name = options.name or nil,
		suffix = options.suffix or "",
		flag = options.flag or tostring(random(1, 9999999)),
		callback = options.callback or function() end,
		visible = options.visible ~= false,
		min = number_of(raw_min, 0),
		max = number_of(raw_max, 100),
		intervals = step,
		decimals = decimals,
		default = number_of(raw_default, 10),
		dragging = false,
		value = number_of(raw_default, 10)
	}

	local root = library:create("Frame", {
		Parent = holder,
		Name = "slider",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 0, cfg.name and 29 or 15),
		ZIndex = 12
	})

	if cfg.name then
		library:create("TextLabel", {
			Parent = root,
			FontFace = library.font,
			Text = cfg.name,
			TextColor3 = themes.preset.text,
			TextSize = library:ts(6),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = dim2(1, 0, 0, 13),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 13
		})
	end

	local outline = library:create("TextButton", {
		Parent = root,
		Name = "outline",
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 0, 13),
		Position = dim2(0, 0, 0, cfg.name and 15 or 1),
		BackgroundColor3 = themes.preset.outline,
		ZIndex = 13
	})
	library:apply_theme(outline, "outline", "BackgroundColor3")
	library:apply_grey_stroke(outline)

	local inline = library:create("Frame", {
		Parent = outline,
		BorderSizePixel = 0,
		Size = dim2(1, -2, 1, -2),
		Position = dim2(0, 1, 0, 1),
		BackgroundColor3 = themes.preset.inline,
		ZIndex = 14
	})
	library:apply_theme(inline, "inline", "BackgroundColor3")

	local background = library:create("Frame", {
		Parent = inline,
		BorderSizePixel = 0,
		Size = dim2(1, -2, 1, -2),
		Position = dim2(0, 1, 0, 1),
		BackgroundColor3 = themes.preset.accent,
		ZIndex = 14
	})
	library:apply_theme(background, "accent", "BackgroundColor3")

	local contrast = library:create("Frame", {
		Parent = background,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 1, 0),
		BackgroundColor3 = rgb(255, 255, 255),
		ZIndex = 15
	})
	library:create("UIGradient", {
		Parent = contrast,
		Rotation = 90,
		Color = contrast_ramp
	})
	library:apply_theme(contrast:FindFirstChildOfClass("UIGradient"), "contrast", "Color")

	local fill = library:create("Frame", {
		Parent = contrast,
		Name = "fill",
		BorderSizePixel = 0,
		Size = dim2(0.5, 0, 1, 0),
		BackgroundColor3 = themes.preset.accent,
		ZIndex = 16
	})
	library:apply_theme(fill, "accent", "BackgroundColor3")
	library:create("UIGradient", {
		Parent = fill,
		Rotation = 90,
		Color = rgbseq{
			rgbkey(0, rgb(225, 228, 235)),
			rgbkey(1, rgb(170, 175, 190))
		}
	})

	local value_text = library:create("TextLabel", {
		Parent = contrast,
		FontFace = library.font,
		Text = "",
		TextColor3 = themes.preset.text,
		TextSize = library:ts(6),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 1, 0),
		ZIndex = 17
	})

	function cfg.set(value)
		value = number_of(value, nil)

		if type(value) ~= "number" then
			return
		end

		value = math.clamp(library:round(value, cfg.intervals), cfg.min, cfg.max)
		cfg.value = tonumber(string.format("%." .. cfg.decimals .. "f", value))

		local range = cfg.max - cfg.min
		local pct = range > 0 and (cfg.value - cfg.min) / range or 0

		fill.Size = dim2(math.clamp(pct, 0, 1), 0, 1, 0)
		value_text.Text = string.format("%." .. cfg.decimals .. "f", cfg.value) .. cfg.suffix .. "/" .. string.format("%." .. cfg.decimals .. "f", cfg.max) .. cfg.suffix
		flags[cfg.flag] = cfg.value
		cfg.callback(cfg.value)
	end

	function cfg.set_element_visible(bool)
		root.Visible = bool
	end

	library:connection(uis.InputChanged, function(input)
		if cfg.dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local size_x = (input.Position.X - outline.AbsolutePosition.X) / math.max(outline.AbsoluteSize.X, 1)
			cfg.set(cfg.min + (cfg.max - cfg.min) * size_x)
		end
	end)

	library:connection(uis.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			cfg.dragging = false
		end
	end)

	outline.MouseButton1Down:Connect(function()
		cfg.dragging = true
		local size_x = (uis:GetMouseLocation().X - outline.AbsolutePosition.X) / math.max(outline.AbsoluteSize.X, 1)
		cfg.set(cfg.min + (cfg.max - cfg.min) * size_x)
	end)

	cfg.set(cfg.default)
	cfg.set_element_visible(cfg.visible)
	library.config_flags[cfg.flag] = cfg.set
	library.visible_flags[cfg.flag] = cfg.set_element_visible
	return setmetatable(cfg, library)
end

function library:dropdown(options)
	local holder = library.resolve_holder(self, options)
	local cfg = {
		name = options.name or nil,
		flag = options.flag or tostring(random(1,9999999)),
		items = options.items or options.values or {"1", "2", "3"},
		callback = options.callback or function() end,
		multi = options.multiple == true or options.Multiple == true or options.multi == true,
		max_selected = number_of(options.max or options.Max or options.maximum, nil),
		visible = options.visible ~= false,
		open = false
	}
	cfg.default = options.default or cfg.items[1]

	if cfg.max_selected then
		cfg.max_selected = max(1, floor(cfg.max_selected))
	end

	local root = library:create("Frame", {
		Parent = holder,
		Name = "dropdown",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 0, cfg.name and 31 or 17),
		ZIndex = 12
	})

	if cfg.name then
		library:create("TextLabel", {
			Parent = root,
			FontFace = library.font,
			Text = cfg.name,
			TextColor3 = themes.preset.text,
			TextSize = library:ts(7),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = dim2(1, 0, 0, 13),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 13
		})
	end

	local outline = library:create("TextButton", {
		Parent = root,
		Name = "outline",
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 0, 15),
		Position = dim2(0, 0, 0, cfg.name and 15 or 1),
		BackgroundColor3 = themes.preset.outline,
		ZIndex = 13
	})
	library:apply_theme(outline, "outline", "BackgroundColor3")
	library:apply_grey_stroke(outline)

	local inline = library:create("Frame", {
		Parent = outline,
		BorderSizePixel = 0,
		Size = dim2(1, -2, 1, -2),
		Position = dim2(0, 1, 0, 1),
		BackgroundColor3 = themes.preset.inline,
		ZIndex = 14
	})
	library:apply_theme(inline, "inline", "BackgroundColor3")

	local background = library:create("Frame", {
		Parent = inline,
		BorderSizePixel = 0,
		Size = dim2(1, -2, 1, -2),
		Position = dim2(0, 1, 0, 1),
		BackgroundColor3 = themes.preset.accent,
		ZIndex = 14
	})
	library:apply_theme(background, "accent", "BackgroundColor3")

	local contrast = library:create("Frame", {
		Parent = background,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 1, 0),
		BackgroundColor3 = rgb(255, 255, 255),
		ZIndex = 15
	})
	local cg = library:create("UIGradient", {
		Parent = contrast,
		Rotation = 90,
		Color = contrast_ramp
	})
	library:apply_theme(cg, "contrast", "Color")

	local chosen = library:create("TextLabel", {
		Parent = contrast,
		FontFace = library.font,
		Text = "",
		TextColor3 = themes.preset.text,
		TextSize = library:ts(7),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = dim2(1, -18, 1, 0),
		Position = dim2(0, 5, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 16
	})

	local plus = library:create("TextLabel", {
		Parent = contrast,
		FontFace = library.font,
		Text = "+",
		TextColor3 = themes.preset.text,
		TextSize = library:ts(7),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = dim2(0, 14, 1, 0),
		Position = dim2(1, -16, 0, 0),
		ZIndex = 16
	})

	local dropdown_holder = library:create("CanvasGroup", {
		Parent = sgui,
		BorderColor3 = rgb(0, 0, 0),
		Name = "dropdown_holder",
		BackgroundTransparency = 1,
		Position = dim2(0, library:unscale(outline.AbsolutePosition.X) + 1, 0, library:unscale(outline.AbsolutePosition.Y) + (library.mobile and 15 or 22)),
		Size = dim2(0, outline.AbsoluteSize.X, 0, 0),
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = themes.preset.outline,
		Visible = false
	})

	local d_inline = library:create("Frame", {
		Parent = dropdown_holder,
		Size = dim2(1, -2, 1, 2),
		Name = "inline",
		Position = dim2(0, 1, 0, 1),
		BorderColor3 = rgb(0, 0, 0),
		ZIndex = 2,
		BorderSizePixel = 0,
		BackgroundColor3 = themes.preset.inline
	}) library:apply_theme(d_inline, "inline", "BackgroundColor3")

	local d_background = library:create("Frame", {
		Parent = d_inline,
		BorderColor3 = rgb(0, 0, 0),
		Name = "background",
		BackgroundTransparency = 1,
		Position = dim2(0, 1, 0, 1),
		Size = dim2(1, -2, 1, 1),
		ZIndex = 2,
		BorderSizePixel = 0,
		BackgroundColor3 = themes.preset.accent
	})
	library:apply_theme(d_background, "accent", "BackgroundColor3")

	local d_contrast = library:create("Frame", {
		Parent = d_background,
		Name = "contrast",
		BorderColor3 = rgb(0, 0, 0),
		Size = dim2(1, 0, 1, -4),
		BorderSizePixel = 0,
		ZIndex = 2,
		BackgroundColor3 = rgb(255, 255, 255),
		AutomaticSize = Enum.AutomaticSize.None
	})

	library:create("UIPadding", {
		Parent = d_contrast,
		PaddingTop = dim(0, 3),
		PaddingBottom = dim(0, 3),
		PaddingRight = dim(0, 0),
		PaddingLeft = dim(0, 4)
	})

	local d_contrast_gradient = library:create("UIGradient", {
		Parent = d_contrast,
		Rotation = 90,
		Color = contrast_ramp
	}) library:apply_theme(d_contrast_gradient, "contrast", "Color")

	library:create("UIListLayout", {
		Parent = d_contrast,
		Padding = dim(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder
	})

	local d_background_gradient = library:create("UIGradient", {
		Parent = d_background,
		Rotation = 90,
		Color = rgbseq{
			rgbkey(0, rgb(225, 228, 235)),
			rgbkey(1, rgb(170, 175, 190))
		}
	}) library:apply_theme(d_background_gradient, "contrast", "Color")

	local stroke = library:create("UIStroke", {
		Parent = d_inline,
		Color = themes.preset.outline,
		LineJoinMode = Enum.LineJoinMode.Miter
	}) library:apply_theme(stroke, "outline", "Color")

	local option_instances = {}

	local function refresh_options(items)
		for _, v in next, option_instances do
			v:Destroy()
		end
		option_instances = {}

		for i,v in next, items do
			local btn = library:create("TextButton", {
				Parent = d_contrast,
				FontFace = library.font,
				TextColor3 = themes.preset.text,
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(1, 0, 0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				TextWrapped = true,
				AutomaticSize = Enum.AutomaticSize.Y,
				TextSize = library:ts(7),
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 2,
				Text = v,
				BackgroundColor3 = rgb(255, 255, 255)
			}) library:apply_theme(btn, "accent", "TextColor3")

			library:create("UIStroke", {
				Parent = btn,
				LineJoinMode = Enum.LineJoinMode.Miter
			})

			insert(option_instances, btn)

			btn.MouseEnter:Connect(function()
				btn.TextColor3 = themes.preset.accent
			end)

			btn.MouseLeave:Connect(function()
				btn.TextColor3 = btn:GetAttribute("Selected") and themes.preset.accent or themes.preset.text
			end)

			btn.MouseButton1Down:Connect(function()
				if cfg.multi then
					cfg.toggle_option(btn.Text)
				else
					cfg.set(btn.Text)
					cfg.set_visible(false)
					cfg.open = false
				end
			end)
		end
	end

	function cfg.set_visible(bool)
		cfg.open = bool
		plus.Text = bool and "-" or "+"
		dropdown_holder.Visible = bool

		if bool then
			if library.current_element_open and library.current_element_open ~= cfg then
				library.current_element_open.set_visible(false)
				library.current_element_open.open = false
			end
			library.current_element_open = cfg
			dropdown_holder.Position = dim2(0, library:unscale(outline.AbsolutePosition.X) + 1, 0, library:unscale(outline.AbsolutePosition.Y) + (library.mobile and 15 or 22))
			dropdown_holder.Size = dim2(0, outline.AbsoluteSize.X, 0, 0)
			local tp = dropdown_holder.Position
			dropdown_holder.Position = dim_offset(tp.X.Offset, tp.Y.Offset + 6)
			dropdown_holder.GroupTransparency = 1
			tween_service:Create(dropdown_holder, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position = tp, GroupTransparency = 0}):Play()
		else
			tween_service:Create(dropdown_holder, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {GroupTransparency = 1}):Play()
		end
	end

	cfg.selected = {}
	cfg.order = {}

	local function ordered()
		local list = {}

		for _, item in ipairs(cfg.items) do
			if cfg.selected[item] then
				insert(list, item)
			end
		end

		for _, item in ipairs(cfg.order) do
			if not find(cfg.items, item) then
				insert(list, item)
			end
		end

		return list
	end

	local function apply()
		local list = ordered()
		local value = cfg.multi and list or list[1]

		chosen.Text = concat(list, ", ")
		flags[cfg.flag] = value

		for _, v in next, option_instances do
			local on = cfg.selected[v.Text] == true

			v.TextColor3 = on and themes.preset.accent or themes.preset.text
			v:SetAttribute("Selected", on)
		end

		cfg.callback(value)
	end

	function cfg.set(value)
		local picked = {}

		if type(value) == "table" then
			for _, item in ipairs(value) do
				insert(picked, tostring(item))
			end
		elseif value ~= nil then
			insert(picked, tostring(value))
		end

		local order = {}
		local seen = {}

		for _, item in ipairs(picked) do
			if not seen[item] then
				seen[item] = true
				insert(order, item)
			end
		end

		if not cfg.multi then
			order = {order[1]}
		end

		if cfg.max_selected then
			while #order > cfg.max_selected do
				remove(order, 1)
			end
		end

		if #order == 0 and cfg.items[1] ~= nil then
			order = {cfg.items[1]}
		end

		cfg.order = order
		cfg.selected = {}

		for _, item in ipairs(order) do
			cfg.selected[item] = true
		end

		apply()
	end

	function cfg.toggle_option(item)
		if cfg.selected[item] then
			if #cfg.order <= 1 then
				return
			end

			cfg.selected[item] = nil
			remove(cfg.order, find(cfg.order, item))
		else
			if cfg.max_selected and #cfg.order >= cfg.max_selected then
				local oldest = remove(cfg.order, 1)
				cfg.selected[oldest] = nil
			end

			cfg.selected[item] = true
			insert(cfg.order, item)
		end

		apply()
	end

	function cfg.set_element_visible(bool)
		root.Visible = bool
	end

	outline.MouseButton1Click:Connect(function()
		cfg.set_visible(not cfg.open)
	end)

	refresh_options(cfg.items)
	cfg.set(cfg.default)
	cfg.set_element_visible(cfg.visible)
	library.config_flags[cfg.flag] = cfg.set
	library.visible_flags[cfg.flag] = cfg.set_element_visible
	return setmetatable(cfg, library)
end

function library:colorpicker(options)
	local parent = self.right_holder
	if not parent then
		warn("[Domified] colorpicker needs to be called on a toggle (row:colorpicker)")
		return setmetatable({}, library)
	end

	local cfg = {
		name = options.name or "Color",
		flag = options.flag or tostring(2^789),
		color = options.color or color(1, 1, 1),
		alpha = options.alpha or 1,
		callback = options.callback or function() end,
		right_holder = self.right_holder
	}

	local dragging_sat = false
	local dragging_hue = false
	local dragging_alpha = false

	local h, s, v = cfg.color:ToHSV()
	local a = cfg.alpha

		local colorpicker_button = library:create("TextButton", {
			Parent = parent,
			Name = "colorpicker",
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(0, 28, 0, 16),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.outline,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 20
		}) library:apply_theme(colorpicker_button, "outline", "BackgroundColor3")
		library:apply_grey_stroke(colorpicker_button)

		local box = library:create("Frame", {
			Parent = colorpicker_button,
			Size = dim2(1, -2, 1, -2),
			Position = dim2(0, 1, 0, 1),
			BackgroundColor3 = rgb(28, 28, 34),
			BorderSizePixel = 0,
			ZIndex = 21
		})

		local handler = library:create("Frame", {
			Parent = box,
			Name = "handler",
			ZIndex = 22,
			Position = dim2(0, 1, 0, 1),
			Size = dim2(1, -2, 1, -2),
			BorderSizePixel = 0,
			BackgroundColor3 = cfg.color
		})

		library:create("UIGradient", {
			Parent = handler,
			Rotation = 90,
			Color = rgbseq{
				rgbkey(0, rgb(255, 255, 255)),
				rgbkey(0.45, rgb(220, 220, 230)),
				rgbkey(1, rgb(140, 145, 160))
			}
		})

		library:hoverify(colorpicker_button, colorpicker_button)

		if not sgui or not sgui.Parent then
			sgui = library:create("ScreenGui", {
				Name = "DomifiedColorpickers",
				Parent = gethui(),
				Enabled = true,
				DisplayOrder = 1000,
				ResetOnSpawn = false
			})
		end

		local colorpicker_holder = library:create("CanvasGroup", {
			Parent = sgui,
			Name = "colorpicker",
			Position = dim2(0, library:unscale(colorpicker_button.AbsolutePosition.X) + 1, 0, library:unscale(colorpicker_button.AbsolutePosition.Y) + (library.mobile and 12 or 17)),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(0, 190, 0, 210),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.outline,
			Visible = false,
			ZIndex = 1
		}) library:apply_theme(colorpicker_holder, "outline", "BackgroundColor3")
		library:apply_grey_stroke(colorpicker_holder)

		library:make_resizable(colorpicker_holder)

		local window_inline = library:create("Frame", {
			Parent = colorpicker_holder,
			Name = "window_inline",
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -2, 1, -2),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.accent
		}) library:apply_theme(window_inline, "accent", "BackgroundColor3")

		local window_holder = library:create("Frame", {
			Parent = window_inline,
			Name = "window_holder",
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = themes.preset.outline,
			Size = dim2(1, -2, 1, -2),
			BorderSizePixel = 0,
			BackgroundColor3 = rgb(255, 255, 255)
		})

		local UIGradient = library:create("UIGradient", {
			Parent = window_holder,
			Rotation = 90,
			Name = "_",
			Color = contrast_ramp
		}) library:apply_theme(UIGradient, "contrast", "Color")

		local picker_tick = library:create("Frame", {
			Parent = window_holder,
			Name = "tick",
			Position = dim2(0, 1, 0, 5),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(0, 2, 0, 12),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.accent
		}) library:apply_theme(picker_tick, "accent", "BackgroundColor3")

		local text = library:create("TextLabel", {
			Parent = window_holder,
			FontFace = library.font,
			TextColor3 = themes.preset.text,
			BorderColor3 = rgb(0, 0, 0),
			Text = cfg.name,
			Name = "text",
			BackgroundTransparency = 1,
			Position = dim2(0, 7, 0, 5),
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.XY,
			TextSize = library:ts(7),
			BackgroundColor3 = rgb(255, 255, 255)
		})

		library:create("UIStroke", {
			Parent = text,
			LineJoinMode = Enum.LineJoinMode.Miter
		})

		library:create("UIPadding", {
			Parent = window_holder,
			Name = "_",
			PaddingBottom = dim(0, 4),
			PaddingRight = dim(0, 4),
			PaddingLeft = dim(0, 4)
		})

		local main_holder = library:create("Frame", {
			Parent = window_holder,
			Name = "main_holder",
			Position = dim2(0, 0, 0, 21),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, 0, 1, -42),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.inline
		}) library:apply_theme(main_holder, "inline", "BackgroundColor3")

		cfg.holder = library:create( "Frame" , {
			Parent = colorpicker_holder,
			Name = "\0",
			Position = dim2(0, 5, 1, -22),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -132, 0, 0),
			BorderSizePixel = 0
		})

		local RainbowToggle = setmetatable(cfg, library):toggle({name = "Rainbow", flag = cfg.flag .. "_RAINBOW_FLAG"})

		cfg.holder = library:create( "Frame" , {
			Parent = colorpicker_holder,
			Name = "\0",
			Position = dim2(1, -5, 1, -23),
			BorderColor3 = rgb(0, 0, 0),
			AnchorPoint = vec2(1, 0),
			Size = dim2(0, 122, 0, 0),
			BorderSizePixel = 0
		})

		local section = setmetatable(cfg, library)
		section:button_holder({})
		section:button({name = "Copy", callback = function()
			library.copied_flag = flags[cfg.flag]
			library.is_rainbow = cfg.flag .. "_RAINBOW_FLAG"
		end})
		section:button({name = "Paste", callback = function()
			RainbowToggle.set(library.is_rainbow)
			cfg.set(library.copied_flag.Color, library.copied_flag.Transparency)
		end})

		local main_holder_inline = library:create("Frame", {
			Parent = main_holder,
			Name = "main_holder_inline",
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -2, 1, -2),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.outline
		}) library:apply_theme(main_holder_inline, "outline", "BackgroundColor3")

		local main_holder_background = library:create("Frame", {
			Parent = main_holder_inline,
			Name = "main_holder_background",
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -2, 1, -2),
			BorderSizePixel = 0,
			BackgroundColor3 = rgb(255, 255, 255)
		})

		local UIGradient = library:create("UIGradient", {
			Parent = main_holder_background,
			Rotation = 90,
			Name = "_",
			Color = contrast_ramp
		}) library:apply_theme(UIGradient, "contrast", "Color")

		library:create("UIPadding", {
			Parent = main_holder_background,
			PaddingTop = dim(0, 5),
			Name = "_",
			PaddingBottom = dim(0, 5),
			PaddingRight = dim(0, 5),
			PaddingLeft = dim(0, 5)
		})

		local alpha = library:create("TextButton", {
			Parent = main_holder_background,
			AnchorPoint = vec2(0, 0.5),
			Name = "alpha",
			Position = dim2(0, 0, 1, -8),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -20, 0, 14),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.inline,
			Text = "",
			AutoButtonColor = false
		}) library:apply_theme(alpha, "inline", "BackgroundColor3")
		library:apply_grey_stroke(alpha)

		local outline = library:create("Frame", {
			Parent = alpha,
			Name = "outline",
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -2, 1, -2),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.outline
		}) library:apply_theme(outline, "outline", "BackgroundColor3")

		local alpha_drag = library:create("Frame", {
			Parent = outline,
			Name = "alpha_drag",
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -2, 1, -2),
			BorderSizePixel = 0,
			BackgroundColor3 = rgb(0, 221, 255)
		})

		local alphaind = library:create("ImageLabel", {
			Parent = alpha_drag,
			ScaleType = Enum.ScaleType.Tile,
			BorderColor3 = rgb(0, 0, 0),
			Image = "rbxassetid://18274452449",
			BackgroundTransparency = 1,
			Name = "alphaind",
			Size = dim2(1, 0, 1, 0),
			TileSize = dim2(0, 6, 0, 6),
			BorderSizePixel = 0,
			BackgroundColor3 = rgb(255, 255, 255)
		})

		local UIGradient = library:create("UIGradient", {
			Parent = alphaind,
			Transparency = numseq{
				numkey(0, 0),
				numkey(1, 1)
			}
		})

		local alpha_picker = library:create("Frame", {
			Parent = alpha_drag,
			Name = "alpha_picker",
			BorderMode = Enum.BorderMode.Inset,
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(0, 4, 1, 0),
			BackgroundColor3 = rgb(255, 255, 255)
		})

		local hue = library:create("TextButton", {
			Parent = main_holder_background,
			AnchorPoint = vec2(1, 0),
			Name = "hue",
			Position = dim2(1, -1, 0, 0),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(0, 14, 1, -20),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.inline,
			Text = "",
			AutoButtonColor = false
		})
		library:apply_grey_stroke(hue)

		local outline = library:create("Frame", {
			Parent = hue,
			Name = "outline",
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -2, 1, -2),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.outline
		})

		local Frame = library:create("Frame", {
			Parent = outline,
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -2, 1, -2),
			BorderSizePixel = 0,
			BackgroundColor3 = rgb(255, 255, 255)
		})

		local UIGradient = library:create("UIGradient", {
			Parent = Frame,
			Rotation = 270,
			Color = rgbseq{
				rgbkey(0, rgb(255, 0, 0)),
				rgbkey(0.17000000178813934, rgb(255, 255, 0)),
				rgbkey(0.33000001311302185, rgb(0, 255, 0)),
				rgbkey(0.5, rgb(0, 255, 255)),
				rgbkey(0.6700000166893005, rgb(0, 0, 255)),
				rgbkey(0.8299999833106995, rgb(255, 0, 255)),
				rgbkey(1, rgb(255, 0, 0))
			}
		})

		local hue_picker = library:create("Frame", {
			Parent = Frame,
			Name = "hue_picker",
			BorderMode = Enum.BorderMode.Inset,
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, 0, 0, 4),
			BackgroundColor3 = rgb(255, 255, 255)
		})

		local visualize = library:create("Frame", {
			Parent = main_holder_background,
			AnchorPoint = vec2(1, 1),
			Name = "visualize",
			Position = dim2(1, -1, 1, -1),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(0, 14, 0, 14),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.inline
		}) library:apply_theme(visualize, "inline", "BackgroundColor3")
		library:apply_grey_stroke(visualize)

		local outline = library:create("Frame", {
			Parent = visualize,
			Size = dim2(1, -2, 1, -2),
			Name = "outline",
			Active = true,
			BorderColor3 = rgb(0, 0, 0),
			Position = dim2(0, 1, 0, 1),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.outline
		}) library:apply_theme(outline, "outline", "BackgroundColor3")

		local visualize = library:create("Frame", {
			Parent = outline,
			Size = dim2(1, -2, 1, -2),
			Name = "visualize",
			Active = true,
			BorderColor3 = rgb(0, 0, 0),
			Position = dim2(0, 1, 0, 1),
			BorderSizePixel = 0,
			BackgroundColor3 = rgb(0, 221, 255)
		})

		local satval_picker = library:create("Frame", {
			Parent = main_holder_background,
			Name = "satval_picker",
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -20, 1, -20),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.inline
		}) library:apply_theme(satval_picker, "inline", "BackgroundColor3")
		library:apply_grey_stroke(satval_picker)

		local outline = library:create("Frame", {
			Parent = satval_picker,
			Name = "outline",
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -2, 1, -2),
			BorderSizePixel = 0,
			BackgroundColor3 = themes.preset.outline
		}) library:apply_theme(outline, "outline", "BackgroundColor3")

		local colorpicker = library:create("Frame", {
			Parent = outline,
			Name = "colorpicker",
			Position = dim2(0, 1, 0, 1),
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, -2, 1, -2),
			BorderSizePixel = 0,
			BackgroundColor3 = rgb(0, 221, 255)
		})

		local sat = library:create("TextButton", {
			Parent = colorpicker,
			Name = "sat",
			Size = dim2(1, 0, 1, 0),
			BorderColor3 = rgb(0, 0, 0),
			ZIndex = 2,
			BorderSizePixel = 0,
			BackgroundColor3 = rgb(255, 255, 255),
			Text = "",
			AutoButtonColor = false
		})

		local UIGradient = library:create("UIGradient", {
			Parent = sat,
			Rotation = 270,
			Transparency = numseq{
				numkey(0, 0),
				numkey(1, 1)
			},
			Color = rgbseq{
				rgbkey(0, rgb(0, 0, 0)),
				rgbkey(1, rgb(0, 0, 0))
			}
		})

		local val = library:create("TextButton", {
			Parent = colorpicker,
			Name = "val",
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(1, 0, 1, 0),
			BorderSizePixel = 0,
			BackgroundColor3 = rgb(255, 255, 255),
			Text = "",
			AutoButtonColor = false
		})

		local UIGradient = library:create("UIGradient", {
			Parent = val,
			Transparency = numseq{
				numkey(0, 0),
				numkey(1, 1)
			}
		})

		local satval_picker_REAL = library:create("Frame", {
			Parent = colorpicker,
			Name = "satval_picker_REAL",
			BorderColor3 = rgb(0, 0, 0),
			Size = dim2(0, 2, 0, 2),
			BorderSizePixel = 1,
			BackgroundColor3 = rgb(255, 255, 255),
			ZIndex = 3
		})

		function cfg.set_visible(bool)
			colorpicker_holder.Visible = bool

			if bool then
				if library.current_element_open and library.current_element_open ~= cfg then
					library.current_element_open.set_visible(false)
					library.current_element_open.open = false
				end

				library.current_element_open = cfg
				colorpicker_holder.Position = dim2(0, library:unscale(colorpicker_button.AbsolutePosition.X) + 1, 0, library:unscale(colorpicker_button.AbsolutePosition.Y) + (library.mobile and 12 or 17))

				local tp = colorpicker_holder.Position
				colorpicker_holder.Position = dim_offset(tp.X.Offset, tp.Y.Offset + 6)
				colorpicker_holder.GroupTransparency = 1
				tween_service:Create(colorpicker_holder, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position = tp, GroupTransparency = 0}):Play()
			else
				tween_service:Create(colorpicker_holder, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {GroupTransparency = 1}):Play()
			end
		end

	colorpicker_button.MouseButton1Click:Connect(function()
		cfg.open = not cfg.open

		cfg.set_visible(cfg.open)
	end)

	function cfg.set(color, alpha)
		if color then
			h, s, v = color:ToHSV()
		end

		if alpha then
			a = alpha
		end

		local hsv_position = Color3.fromHSV(h, s, v)
		local Color = Color3.fromHSV(h, s, v)

		local value = 1 - h
		local offset = (value < 1) and 0 or -4
		hue_picker.Position = dim2(0, 0, value, offset)

		local offset = (a < 1) and 0 or -4
		alpha_picker.Position = dim2(a, offset, 0, 0)

		alpha_drag.BackgroundColor3 = Color3.fromHSV(h, s, v)

		visualize.BackgroundColor3 = Color
		handler.BackgroundColor3 = Color

		colorpicker.BackgroundColor3 = Color3.fromHSV(h, 1, 1)

		cfg.color = Color
		cfg.alpha = a

		local s_offset = (s < 1) and 0 or -3
		local v_offset = (1 - v < 1) and 0 or -3
		satval_picker_REAL.Position = dim2(s, s_offset, 1 - v, v_offset)

		flags[cfg.flag] = {}
		flags[cfg.flag]["Color"] = Color
		flags[cfg.flag]["Transparency"] = a

		cfg.callback(Color, a)
	end

	function cfg.update_color()
		local mouse = uis:GetMouseLocation()

		if dragging_sat then
			s = math.clamp((vec2(mouse.X, mouse.Y - gui_offset) - val.AbsolutePosition).X / val.AbsoluteSize.X, 0, 1)
			v = 1 - math.clamp((vec2(mouse.X, mouse.Y - gui_offset) - sat.AbsolutePosition).Y / sat.AbsoluteSize.Y, 0, 1)
		elseif dragging_hue then
			h = math.clamp(1 - (vec2(mouse.X, mouse.Y - gui_offset) - hue.AbsolutePosition).Y / hue.AbsoluteSize.Y, 0, 1)
		elseif dragging_alpha then
			a = math.clamp((vec2(mouse.X, mouse.Y - gui_offset) - alpha.AbsolutePosition).X / alpha.AbsoluteSize.X, 0, 1)
		end

		cfg.set(nil, nil)
	end

	alpha.MouseButton1Down:Connect(function()
		dragging_alpha = true
	end)

	hue.MouseButton1Down:Connect(function()
		dragging_hue = true
	end)

	sat.MouseButton1Down:Connect(function()
		dragging_sat = true
	end)

	uis.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging_sat = false
			dragging_hue = false
			dragging_alpha = false
		end
	end)

	uis.InputChanged:Connect(function(input)
		if (dragging_sat or dragging_hue or dragging_alpha) and input.UserInputType == Enum.UserInputType.MouseMovement then
			cfg.update_color()
		end
	end)

	task.spawn(function()
		while true do
			task.wait()
			if flags[cfg.flag .. "_RAINBOW_FLAG"] then
				cfg.set(
					hsv(math.abs(math.sin(tick())),
					s,
					v
				), a)
			end
		end
	end)

	cfg.set(cfg.color, cfg.alpha)

	library.config_flags[cfg.flag] = cfg.set

	return setmetatable(cfg, library)
end

function library:keybind(options)
	local parent = self.right_holder
	if not parent then return setmetatable({}, library) end
	local cfg = {
		flag = options.flag or tostring(random(1,9999999)),
		callback = options.callback or function() end,
		name = options.name or nil,
		key = options.key or Enum.KeyCode.Unknown,
		mode = options.mode or "toggle",
		active = false,
		binding = false
	}
	
	cfg.parent = self
	cfg.display_name = options.name or self.name
	cfg.section_title = self.section_title

	local key_name = get_key_name(cfg.key)
	local btn_width = math.max(24, #key_name * 7 + 12)

	local outline = library:create("TextButton", {
		Parent = parent,
		Name = "keybind",
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Size = dim2(0, btn_width, 0, 15),
		BackgroundColor3 = themes.preset.outline,
		ZIndex = 13
	})
	library:apply_theme(outline, "outline", "BackgroundColor3")
	library:apply_grey_stroke(outline)

	local inline = library:create("Frame", {
		Parent = outline,
		BorderSizePixel = 0,
		Size = dim2(1, -2, 1, -2),
		Position = dim2(0, 1, 0, 1),
		BackgroundColor3 = themes.preset.inline,
		ZIndex = 14
	})
	library:apply_theme(inline, "inline", "BackgroundColor3")

	local background = library:create("Frame", {
		Parent = inline,
		BorderSizePixel = 0,
		Size = dim2(1, -2, 1, -2),
		Position = dim2(0, 1, 0, 1),
		BackgroundColor3 = themes.preset.accent,
		ZIndex = 14
	})
	library:apply_theme(background, "accent", "BackgroundColor3")

	local contrast = library:create("Frame", {
		Parent = background,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 1, 0),
		BackgroundColor3 = rgb(255, 255, 255),
		ZIndex = 15
	})
	local cg = library:create("UIGradient", {
		Parent = contrast,
		Rotation = 90,
		Color = contrast_ramp
	})
	library:apply_theme(cg, "contrast", "Color")

	local label = library:create("TextLabel", {
		Parent = contrast,
		FontFace = library.font,
		Text = string.lower(key_name),
		TextColor3 = themes.preset.text,
		TextSize = library:ts(7),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 1, 0),
		ZIndex = 16
	})
	library:apply_stroke(label)
	
	function cfg.set(input)
		if type(input) == "boolean" then
			cfg.active = input
			if type(flags[cfg.flag]) == "table" then flags[cfg.flag].active = input end
			cfg.callback(input)
			library:update_keybind_states()
			return
		end
		if typeof(input) == "EnumItem" then
			cfg.key = input
			label.Text = string.lower(get_key_name(input))
			library:refresh_keybind_list()
			flags[cfg.flag] = { key = cfg.key, mode = cfg.mode, active = cfg.active }
			return
		end
		if type(input) == "table" then
			if input.key then cfg.set(input.key) end
			if input.mode then cfg.mode = input.mode end
			if input.active ~= nil then cfg.set(input.active) end
		end
	end
	
	outline.MouseButton1Click:Connect(function()
		label.Text = "..."
		cfg.binding = true
		local conn
		conn = uis.InputBegan:Connect(function(input)
			if not cfg.binding then return end
			local k = input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode or input.UserInputType
			if k == Enum.KeyCode.Escape then
				cfg.binding = false
				label.Text = "none"
				conn:Disconnect()
				return
			end
			cfg.binding = false
			cfg.set(k)
			conn:Disconnect()
		end)
	end)
	
	library:connection(uis.InputBegan, function(input, gpe)
		if gpe or cfg.binding then return end
		local k = input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode or input.UserInputType
		if k == cfg.key then
			if cfg.mode == "toggle" then cfg.set(not cfg.active)
			elseif cfg.mode == "hold" then cfg.set(true) end
		end
	end)
	library:connection(uis.InputEnded, function(input)
		local k = input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode or input.UserInputType
		if k == cfg.key and cfg.mode == "hold" then cfg.set(false) end
	end)
	flags[cfg.flag] = { key = cfg.key, mode = cfg.mode, active = cfg.active }
	library.config_flags[cfg.flag] = cfg.set
	library:register_keybind(cfg)
	return setmetatable(cfg, library)
end

function library:button_holder(options)
	local holder = library.resolve_holder(self, options)
	local cfg = {
		flag = options.flag or "hi",
		visible = options.visible ~= false
	}

	local button_holder = library:create("Frame", {
		Parent = holder,
		Name = "button_holder",
		ZIndex = 10,
		Size = dim2(1, 0, 0, 19),
		BorderSizePixel = 0,
		BackgroundTransparency = 1
	})

	library:create("UIListLayout", {
		Parent = button_holder,
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalFlex = Enum.UIFlexAlignment.Fill,
		Padding = dim(0, 5),
		SortOrder = Enum.SortOrder.LayoutOrder
	})

	cfg.current_holder = button_holder
	cfg.holder = button_holder

	function cfg.set_element_visible(bool)
		button_holder.Visible = bool
	end

	cfg.set_element_visible(cfg.visible)
	library.visible_flags[cfg.flag] = cfg.set_element_visible

	return setmetatable(cfg, library)
end

function library:button(options)
	local cfg = {
		callback = options.callback or function() end,
		name = options.text or options.name or "Button"
	}

	local parent = self.current_holder or library.resolve_holder(self, options)
	local button = library:create("TextButton", {
		Parent = parent,
		Name = "button",
		Position = dim2(0, 0, 0, 0),
		BorderColor3 = rgb(0, 0, 0),
		Size = dim2(1, 0, 0, 19),
		BorderSizePixel = 0,
		BackgroundColor3 = themes.preset.outline,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 12
	})
	library:apply_grey_stroke(button)

	local hover = library:hoverify(button, button)
	hover.ZIndex = 14

	library:apply_theme(button, "outline", "BackgroundColor3")

	local inline = library:create("Frame", {
		Parent = button,
		Name = "",
		ZIndex = 12,
		Position = dim2(0, 1, 0, 1),
		BorderColor3 = rgb(0, 0, 0),
		Size = dim2(1, -2, 1, -2),
		BorderSizePixel = 0,
		BackgroundColor3 = themes.preset.inline
	})

	library:apply_theme(inline, "inline", "BackgroundColor3")

	local background = library:create("Frame", {
		Parent = inline,
		Name = "",
		ZIndex = 12,
		Position = dim2(0, 1, 0, 1),
		BorderColor3 = rgb(0, 0, 0),
		Size = dim2(1, -2, 1, -2),
		BorderSizePixel = 0,
		BackgroundColor3 = themes.preset.accent
	})

	library:apply_theme(background, "accent", "BackgroundColor3")

	local background_gradient = library:create("UIGradient", {
		Parent = background,
		Name = "",
		Rotation = 90,
		Color = rgbseq{
			rgbkey(0, rgb(225, 228, 235)),
			rgbkey(1, rgb(170, 175, 190))
		}
	})

	library:apply_theme(background_gradient, "contrast", "Color")

	local contrast = library:create("Frame", {
		Parent = background,
		Name = "",
		ZIndex = 12,
		BorderColor3 = rgb(0, 0, 0),
		Size = dim2(1, 0, 1, 0),
		BorderSizePixel = 0,
		BackgroundColor3 = rgb(255, 255, 255)
	})

	local contrast_gradient = library:create("UIGradient", {
		Parent = contrast,
		Name = "",
		Rotation = 90,
		Color = contrast_ramp
	})

	library:apply_theme(contrast_gradient, "contrast", "Color")

	local text = library:create("TextLabel", {
		Parent = contrast,
		Name = "",
		TextWrapped = true,
		ZIndex = 12,
		TextColor3 = themes.preset.text,
		BorderColor3 = rgb(0, 0, 0),
		Text = cfg.name,
		Size = dim2(1, -8, 1, 0),
		Position = dim2(0, 5, 0, 0),
		BackgroundTransparency = 1,
		TextTruncate = Enum.TextTruncate.AtEnd,
		BorderSizePixel = 0,
		FontFace = library.font,
		TextSize = library:ts(7),
		BackgroundColor3 = rgb(255, 255, 255)
	})

	local UIStroke = library:create("UIStroke", {
		Parent = text,
		Name = "",
		LineJoinMode = Enum.LineJoinMode.Miter
	})

	library:connection(button.MouseButton1Down, function()
		library:tween(inline, {Position = dim2(0, 1, 0, 2), Size = dim2(1, -3, 1, -3)})
	end)

	library:connection(button.MouseButton1Up, function()
		library:tween(inline, {Position = dim2(0, 1, 0, 1), Size = dim2(1, -2, 1, -2)})
	end)

	button.MouseButton1Click:Connect(function()
		cfg.callback()
	end)

	return setmetatable(cfg, library)
end

function library:label(options)
	local holder = library.resolve_holder(self, options)
	local cfg = {name = options.text or options.name or "Label"}

	local dropdown = library:create("TextLabel", {
		Parent = holder,
		Name = "",
		FontFace = library.font,
		TextColor3 = themes.preset.text,
		BorderColor3 = rgb(0, 0, 0),
		Text = "",
		ZIndex = 10,
		Size = dim2(1, 0, 0, 16),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutomaticSize = Enum.AutomaticSize.Y,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextSize = library:ts(7),
		BackgroundColor3 = rgb(255, 255, 255)
	})

	local UIStroke = library:create("UIStroke", {
		Parent = dropdown,
		Name = ""
	})

	local left_components = library:create("Frame", {
		Parent = dropdown,
		Name = "",
		BackgroundTransparency = 1,
		Position = dim2(0, 2, 0, -1),
		BorderColor3 = rgb(0, 0, 0),
		Size = dim2(0, 0, 0, 14),
		BorderSizePixel = 0,
		BackgroundColor3 = rgb(255, 255, 255)
	})

	local TextLabel = library:create("TextLabel", {
		Parent = left_components,
		Name = "",
		FontFace = library.font,
		TextColor3 = themes.preset.text,
		BorderColor3 = rgb(0, 0, 0),
		Text = cfg.name,
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		TextSize = library:ts(7),
		BackgroundColor3 = rgb(255, 255, 255)
	})

	local UIStroke = library:create("UIStroke", {
		Parent = TextLabel,
		Name = ""
	})

	function cfg.set(text)
		TextLabel.Text = text
	end

	return setmetatable(cfg, library)
end

function library:get_config(name)
	local config = {}

	if type(name) == "string" and name ~= "" then
		config.NAME = name
	end

	for flag, value in next, flags do
		if not library.ignore_flags[flag] then
			if type(value) == "table" and value.key ~= nil then
				config[flag] = {
					key = tostring(value.key),
					mode = value.mode,
					active = value.active
				}
			elseif type(value) == "table" and value.Color and value.Transparency then
				config[flag] = {
					Transparency = value.Transparency,
					Color = value.Color:ToHex()
				}
			elseif type(value) == "boolean" or type(value) == "number" or type(value) == "string" or type(value) == "table" then
				config[flag] = value
			end
		end
	end

	return http_service:JSONEncode(config)
end

function library:load_config(config_json)
	local success, config = pcall(http_service.JSONDecode, http_service, config_json)

	if not success or type(config) ~= "table" then
		return false
	end

	for flag, value in next, config do
		local setter = library.config_flags[flag]

		if setter then
			pcall(function()
				if type(value) == "table" and value.Color and value.Transparency then
					setter(hex(value.Color), value.Transparency)
				elseif type(value) == "table" and value.key ~= nil then
					setter({key = value.key, mode = value.mode, active = value.active})
				else
					setter(value)
				end
			end)
		end
	end

	return true
end

function library:create_row(name, options)
	local holder = library.resolve_holder(self, options)
	local row = library:create("Frame", {
		Parent = holder,
		Name = "row",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 0, 18),
		ZIndex = 10
	})

	pcall(function()
		local flex_item = Instance.new("UIFlexItem")
		flex_item.FlexMode = Enum.UIFlexMode.None
		flex_item.Parent = row
	end)

	library:create("TextLabel", {
		Parent = row,
		Name = "text",
		FontFace = library.font,
		TextColor3 = themes.preset.text,
		BorderColor3 = rgb(0, 0, 0),
		Text = name,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = dim2(0, 2, 0, 0),
		Size = dim2(0.5, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextSize = library:ts(7),
		ZIndex = 10,
		BackgroundColor3 = rgb(255, 255, 255)
	})

	local right_holder = library:create("Frame", {
		Parent = row,
		Name = "right_holder",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AnchorPoint = vec2(1, 0.5),
		Position = dim2(1, 0, 0.5, 0),
		Size = dim2(0, 0, 0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 12
	})

	library:create("UIListLayout", {
		Parent = right_holder,
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = dim(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder
	})

	return row, right_holder
end

function library:textbox(options)
	local holder = library.resolve_holder(self, options)
	options = options or {}

	local cfg = {
		name = options.name,
		placeholder = options.placeholder or options.placeholdertext or options.holder or options.holdertext or "type here...",
		default = options.default,
		flag = options.flag or tostring(random(1, 9999999)),
		callback = options.callback or function() end,
		visible = options.visible ~= false,
		save = options.save ~= false
	}

	local box_y = cfg.name and 15 or 1

	local root = library:create("Frame", {
		Parent = holder,
		Name = "textbox",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 0, box_y + 19),
		ZIndex = 12
	})

	pcall(function()
		local flex_item = Instance.new("UIFlexItem")
		flex_item.FlexMode = Enum.UIFlexMode.None
		flex_item.Parent = root
	end)

	if cfg.name then
		library:create("TextLabel", {
			Parent = root,
			FontFace = library.font,
			Text = cfg.name,
			TextColor3 = themes.preset.text,
			TextSize = library:ts(7),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = dim2(1, 0, 0, 13),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 13
		})
	end

	local outline = library:create("Frame", {
		Parent = root,
		Name = "outline",
		BorderSizePixel = 0,
		Position = dim2(0, 0, 0, box_y),
		Size = dim2(1, 0, 0, 18),
		BackgroundColor3 = themes.preset.outline,
		ZIndex = 13
	})
	library:apply_theme(outline, "outline", "BackgroundColor3")
	library:apply_grey_stroke(outline)

	local inline = library:create("Frame", {
		Parent = outline,
		BorderSizePixel = 0,
		Size = dim2(1, -2, 1, -2),
		Position = dim2(0, 1, 0, 1),
		BackgroundColor3 = themes.preset.inline,
		ZIndex = 14
	})
	library:apply_theme(inline, "inline", "BackgroundColor3")

	local background = library:create("Frame", {
		Parent = inline,
		BorderSizePixel = 0,
		Size = dim2(1, -2, 1, -2),
		Position = dim2(0, 1, 0, 1),
		BackgroundColor3 = themes.preset.accent,
		ZIndex = 14
	})
	library:apply_theme(background, "accent", "BackgroundColor3")

	local contrast = library:create("Frame", {
		Parent = background,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 1, 0),
		BackgroundColor3 = rgb(255, 255, 255),
		ZIndex = 15
	})

	local contrast_gradient = library:create("UIGradient", {
		Parent = contrast,
		Rotation = 90,
		Color = contrast_ramp
	})
	library:apply_theme(contrast_gradient, "contrast", "Color")

	local text_box = library:create("TextBox", {
		Parent = contrast,
		FontFace = library.font,
		TextColor3 = themes.preset.text,
		PlaceholderColor3 = rgb(110, 114, 128),
		PlaceholderText = cfg.placeholder,
		Text = "",
		ClearTextOnFocus = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = dim2(0, 5, 0, 0),
		Size = dim2(1, -10, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = library:ts(7),
		ZIndex = 16
	})

	function cfg.get()
		return text_box.Text
	end

	function cfg.set(text)
		text = tostring(text or "")
		flags[cfg.flag] = text

		if text_box.Text ~= text then
			text_box.Text = text
		else
			cfg.callback(text)
		end
	end

	function cfg.set_element_visible(bool)
		root.Visible = bool
	end

	text_box:GetPropertyChangedSignal("Text"):Connect(function()
		flags[cfg.flag] = text_box.Text
		cfg.callback(text_box.Text)
	end)

	cfg.textbox = text_box
	flags[cfg.flag] = ""

	if cfg.default then
		cfg.set(cfg.default)
	end

	cfg.set_element_visible(cfg.visible)

	if cfg.save then
		library.config_flags[cfg.flag] = cfg.set
	else
		library.ignore_flags[cfg.flag] = true
	end

	library.visible_flags[cfg.flag] = cfg.set_element_visible

	return setmetatable(cfg, library)
end

function library:uikeybind(options)
	options = options or {}

	local cfg = {
		name = options.name or "UI Bind",
		flag = options.flag or "ui_bind",
		key = options.key or library.menu_key,
		callback = options.callback or function() end
	}

	local row, right_holder = self:create_row(cfg.name, options)

	local outline = library:create("TextButton", {
		Parent = right_holder,
		Name = "keybind",
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Size = dim2(0, 24, 0, 15),
		BackgroundColor3 = themes.preset.outline,
		ZIndex = 13
	})
	library:apply_theme(outline, "outline", "BackgroundColor3")
	library:apply_grey_stroke(outline)

	local inline = library:create("Frame", {
		Parent = outline,
		BorderSizePixel = 0,
		Size = dim2(1, -2, 1, -2),
		Position = dim2(0, 1, 0, 1),
		BackgroundColor3 = themes.preset.inline,
		ZIndex = 14
	})
	library:apply_theme(inline, "inline", "BackgroundColor3")

	local background = library:create("Frame", {
		Parent = inline,
		BorderSizePixel = 0,
		Size = dim2(1, -2, 1, -2),
		Position = dim2(0, 1, 0, 1),
		BackgroundColor3 = themes.preset.accent,
		ZIndex = 14
	})
	library:apply_theme(background, "accent", "BackgroundColor3")

	local contrast = library:create("Frame", {
		Parent = background,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 1, 0),
		BackgroundColor3 = rgb(255, 255, 255),
		ZIndex = 15
	})

	local contrast_gradient = library:create("UIGradient", {
		Parent = contrast,
		Rotation = 90,
		Color = contrast_ramp
	})
	library:apply_theme(contrast_gradient, "contrast", "Color")

	local label = library:create("TextLabel", {
		Parent = contrast,
		FontFace = library.font,
		Text = "",
		TextColor3 = themes.preset.text,
		TextSize = library:ts(7),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 1, 0),
		ZIndex = 16
	})

	local function show(text)
		label.Text = text
		outline.Size = dim2(0, max(24, #text * 7 + 12), 0, 15)
	end

	function cfg.set(input)
		if type(input) == "table" then
			input = input.key
		end

		if type(input) == "string" then
			local success, converted = pcall(library.convert_enum, library, input)
			input = success and converted or nil
		end

		if typeof(input) ~= "EnumItem" then
			return
		end

		cfg.key = input
		library.menu_key = input
		flags[cfg.flag] = {key = input}
		show(string.lower(get_key_name(input)))
		cfg.callback(input)
	end

	outline.MouseButton1Click:Connect(function()
		if library.binding then
			return
		end

		library.binding = true
		show("...")

		local connection
		connection = uis.InputBegan:Connect(function(input)
			local key = input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode or input.UserInputType

			if key == Enum.UserInputType.Keyboard or key == Enum.UserInputType.Focus then
				return
			end

			connection:Disconnect()

			if key == Enum.KeyCode.Escape then
				show(string.lower(get_key_name(cfg.key)))
			else
				cfg.set(key)
			end

			task.defer(function()
				library.binding = false
			end)
		end)
	end)

	cfg.set(cfg.key)

	library.config_flags[cfg.flag] = cfg.set

	return setmetatable(cfg, library)
end

function library:style(options)
	options = options or {}

	local base = options.flag or "style"
	local cfg = {}

	local function add(name, pickers)
		local row, right_holder = self:create_row(name, options)
		local holder = setmetatable({right_holder = right_holder}, library)
		local created = {}

		for _, picker in ipairs(pickers) do
			created[picker.flag] = holder:colorpicker({
				name = picker.name or name,
				flag = base .. "_" .. picker.flag,
				color = picker.color,
				callback = picker.callback
			})
		end

		return created
	end

	add("Accent", {
		{flag = "accent", color = themes.preset.accent, callback = function(value)
			library:update_theme("accent", value)
		end}
	})

	add("Contrast", {
		{name = "Contrast Top", flag = "contrast_top", color = library.contrast_top, callback = function(value)
			library:update_contrast(value, library.contrast_bottom)
		end},
		{name = "Contrast Bottom", flag = "contrast_bottom", color = library.contrast_bottom, callback = function(value)
			library:update_contrast(library.contrast_top, value)
		end}
	})

	add("Inline", {
		{flag = "inline", color = themes.preset.inline, callback = function(value)
			library:update_theme("inline", value)
		end}
	})

	add("Outline", {
		{flag = "outline", color = themes.preset.outline, callback = function(value)
			library:update_theme("outline", value)
		end}
	})

	add("Text Color", {
		{name = "Text", flag = "text", color = themes.preset.text, callback = function(value)
			library:update_theme("text", value)
		end},
		{name = "Text Outline", flag = "text_outline", color = themes.preset.text_outline, callback = function(value)
			library:update_theme("text_outline", value)
		end}
	})

	library.glow_picker = add("Glow", {
		{flag = "glow", color = themes.preset.glow, callback = function(value)
			library:update_theme("glow", value)
		end}
	}).glow

	add("Checkboxes", {
		{flag = "checkboxes", color = library.checkbox_color, callback = function(value)
			library:update_checkboxes(value)
		end}
	})

	return setmetatable(cfg, library)
end

function library:listbox(options)
	local holder = library.resolve_holder(self, options)
	options = options or {}

	local cfg = {
		items = options.items or {},
		height = options.height or 150,
		callback = options.callback or function() end,
		selected = nil,
		buttons = {}
	}

	local root = library:create("Frame", {
		Parent = holder,
		Name = "listbox",
		BorderSizePixel = 0,
		Size = dim2(1, 0, 0, cfg.height),
		BackgroundColor3 = themes.preset.outline,
		ZIndex = 12
	})
	library:apply_theme(root, "outline", "BackgroundColor3")
	library:apply_grey_stroke(root)

	pcall(function()
		local flex_item = Instance.new("UIFlexItem")
		flex_item.FlexMode = Enum.UIFlexMode.None
		flex_item.Parent = root
	end)

	local inline = library:create("Frame", {
		Parent = root,
		BorderSizePixel = 0,
		Size = dim2(1, -2, 1, -2),
		Position = dim2(0, 1, 0, 1),
		BackgroundColor3 = themes.preset.inline,
		ZIndex = 13
	})
	library:apply_theme(inline, "inline", "BackgroundColor3")

	local background = library:create("Frame", {
		Parent = inline,
		BorderSizePixel = 0,
		Size = dim2(1, -2, 1, -2),
		Position = dim2(0, 1, 0, 1),
		BackgroundColor3 = rgb(255, 255, 255),
		ZIndex = 14
	})

	local background_gradient = library:create("UIGradient", {
		Parent = background,
		Rotation = 90,
		Color = contrast_ramp
	})
	library:apply_theme(background_gradient, "contrast", "Color")

	local scroll = library:create("ScrollingFrame", {
		Parent = background,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 1, 0),
		CanvasSize = dim2(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = themes.preset.accent,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		Active = true,
		ZIndex = 15
	})
	library:apply_theme(scroll, "accent", "ScrollBarImageColor3")

	library:create("UIListLayout", {
		Parent = scroll,
		Padding = dim(0, 2),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center
	})

	library:create("UIPadding", {
		Parent = scroll,
		PaddingTop = dim(0, 6),
		PaddingBottom = dim(0, 6),
		PaddingLeft = dim(0, 4),
		PaddingRight = dim(0, 4)
	})

	function cfg.select(name)
		cfg.selected = name

		for item_name, button in next, cfg.buttons do
			button.TextColor3 = item_name == name and themes.preset.accent or themes.preset.text
		end

		cfg.callback(name)
	end

	function cfg.set_items(items)
		for _, button in next, cfg.buttons do
			button:Destroy()
		end

		cfg.buttons = {}
		cfg.items = items

		local found = false

		for index, name in ipairs(items) do
			local button = library:create("TextButton", {
				Parent = scroll,
				Name = name,
				FontFace = library.font,
				Text = name,
				TextColor3 = themes.preset.text,
				TextSize = library:ts(7),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Size = dim2(1, 0, 0, 14),
				LayoutOrder = index,
				ZIndex = 16
			})
			library:apply_theme(button, "accent", "TextColor3")

			button.MouseEnter:Connect(function()
				if cfg.selected ~= name then
					button.TextColor3 = themes.preset.accent
				end
			end)

			button.MouseLeave:Connect(function()
				if cfg.selected ~= name then
					button.TextColor3 = themes.preset.text
				end
			end)

			button.MouseButton1Click:Connect(function()
				cfg.select(name)
			end)

			cfg.buttons[name] = button

			if name == cfg.selected then
				found = true
				button.TextColor3 = themes.preset.accent
			end
		end

		if not found then
			cfg.selected = nil
		end
	end

	cfg.set_items(cfg.items)

	return setmetatable(cfg, library)
end

function library:configurations(options)
	local holder = library.resolve_holder(self, options)
	local tab_pick = options and (options.Tab or options.tab)
	options = options or {}

	local cfg = {
		name = options.name,
		flag = options.flag or "configurations",
		directory = library.directory .. "/configs"
	}

	local function clean(text)
		text = tostring(text or "")
		text = text:gsub("[^%w%s_%-%.]", "")
		text = text:gsub("^%s+", ""):gsub("%s+$", "")
		text = text:gsub("[Aa][Tt][Ll][Aa][Nn][Tt][Aa]", "domified")
		return text
	end

	local function path_for(name)
		return cfg.directory .. "/" .. name .. ".json"
	end

	local function decode(text)
		local success, decoded = pcall(http_service.JSONDecode, http_service, text)

		if success and type(decoded) == "table" then
			return decoded
		end
	end

	local function with_name(text, name)
		local decoded = decode(text)

		if not decoded then
			return text
		end

		decoded.NAME = name

		local success, encoded = pcall(http_service.JSONEncode, http_service, decoded)

		return success and encoded or text
	end

	if cfg.name then
		library:create("TextLabel", {
			Parent = holder,
			FontFace = library.font,
			Text = cfg.name,
			TextColor3 = themes.preset.text,
			TextSize = library:ts(7),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = dim2(1, 0, 0, 13),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 13
		})
	end

	local list = self:listbox({height = options.height or 170, Tab = tab_pick})

	local name_box = self:textbox({
		Tab = tab_pick,
		placeholder = "Config Name",
		flag = cfg.flag .. "_name",
		save = false
	})

	local status_label = library:create("TextLabel", {
		Parent = holder,
		Name = "status",
		FontFace = library.font,
		Text = "",
		TextColor3 = themes.preset.text,
		TextSize = library:ts(7),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = dim2(1, 0, 0, 12),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 13
	})

	local function status(text)
		status_label.Text = text
	end

	local function guard(callback)
		return function()
			local success, err = pcall(callback)

			if not success then
				status("Error: " .. tostring(err))
			end
		end
	end

	function cfg.refresh()
		local names = {}

		pcall(function()
			for _, file in next, listfiles(cfg.directory) do
				local name = file:match("([^/\\]+)%.json$")

				if name then
					insert(names, name)
				end
			end
		end)

		table.sort(names)
		list.set_items(names)
	end

	local first_row = self:button_holder({flag = cfg.flag .. "_row_one", Tab = tab_pick})

	first_row:button({name = "Create", callback = guard(function()
		local name = clean(name_box.get())

		if name == "" then
			return status("Enter a config name")
		end

		if isfile(path_for(name)) then
			return status("Config already exists")
		end

		writefile(path_for(name), library:get_config(name))
		name_box.set("")
		cfg.refresh()
		list.select(name)
		status("Created " .. name)
	end)})

	first_row:button({name = "Delete", callback = guard(function()
		local name = list.selected

		if not name then
			return status("Select a config")
		end

		if isfile(path_for(name)) then
			delfile(path_for(name))
		end

		cfg.refresh()
		status("Deleted " .. name)
	end)})

	local second_row = self:button_holder({flag = cfg.flag .. "_row_two", Tab = tab_pick})

	second_row:button({name = "Load", callback = guard(function()
		local name = list.selected

		if not name or not isfile(path_for(name)) then
			return status("Select a config")
		end

		if library:load_config(readfile(path_for(name))) then
			status("Loaded " .. name)
		else
			status("Invalid config file")
		end
	end)})

	second_row:button({name = "Save", callback = guard(function()
		local name = list.selected

		if not name then
			return status("Select a config")
		end

		writefile(path_for(name), library:get_config(name))
		status("Saved " .. name)
	end)})

	local third_row = self:button_holder({flag = cfg.flag .. "_row_three", Tab = tab_pick})

	third_row:button({name = "Refresh Configs", callback = guard(function()
		cfg.refresh()
		status("Refreshed")
	end)})

	local paste_box = self:textbox({
		Tab = tab_pick,
		placeholder = "Export Config",
		flag = cfg.flag .. "_paste",
		save = false
	})

	local transfer_row = self:button_holder({flag = cfg.flag .. "_row_transfer", Tab = tab_pick})

	transfer_row:button({name = "Import", callback = guard(function()
		local text = paste_box.get()
		text = text:gsub("[Aa][Tt][Ll][Aa][Nn][Tt][Aa]", "domified")
		text = text:gsub("^%s+", ""):gsub("%s+$", "")

		if text == "" then
			return status("Paste a config first")
		end

		local decoded = decode(text)

		if not decoded then
			return status("Invalid config")
		end

		local name = clean(name_box.get())

		if name == "" and type(decoded.NAME) == "string" then
			name = clean(decoded.NAME)
		end

		if name == "" then
			name = "imported"
		end

		local final = name
		local index = 1

		while isfile(path_for(final)) do
			index = index + 1
			final = name .. "_" .. index
		end

		writefile(path_for(final), with_name(text, final))
		paste_box.set("")
		name_box.set("")
		cfg.refresh()
		list.select(final)
		status("Imported " .. final)
	end)})

	transfer_row:button({name = "Export", callback = guard(function()
		local name = list.selected
		local content

		if name and isfile(path_for(name)) then
			content = readfile(path_for(name))
		else
			name = clean(name_box.get())

			if name == "" then
				name = "domified"
			end

			content = library:get_config(name)
		end

		setclipboard(with_name(content, name))
		status("Exported " .. name)
	end)})

	cfg.list = list
	cfg.refresh()

	return setmetatable(cfg, library)
end

library.keybind_entries = {}
library.keybind_list_state = nil
library.keybind_refresh_queued = false

function library:create_dynamic_border(parent, options)
	options = options or {}

	local thickness = options.thickness or 2.5
	local fraction = options.fraction or 0.1
	local line_count = options.line_count or 4
	local segments = options.segments or 32
	local lap_time = options.lap_time or 3.07
	local corner_radius = options.corner_radius or 2

	local W, H, R, topLen, rightLen, arcLen, perimeter = 0, 0, 0, 0, 0, 0, 1

	local function point_at(d)
		d = d % perimeter

		if d < topLen then
			return Vector2.new(R + d, 0), 0
		end
		d = d - topLen

		if d < arcLen then
			local a = -math.pi * 0.5 + (d / arcLen) * (math.pi * 0.5)
			return Vector2.new(W - R + math.cos(a) * R, R + math.sin(a) * R), math.deg(a + math.pi * 0.5)
		end
		d = d - arcLen

		if d < rightLen then
			return Vector2.new(W, R + d), 90
		end
		d = d - rightLen

		if d < arcLen then
			local a = (d / arcLen) * (math.pi * 0.5)
			return Vector2.new(W - R + math.cos(a) * R, H - R + math.sin(a) * R), math.deg(a + math.pi * 0.5)
		end
		d = d - arcLen

		if d < topLen then
			return Vector2.new(W - R - d, H), 180
		end
		d = d - topLen

		if d < arcLen then
			local a = math.pi * 0.5 + (d / arcLen) * (math.pi * 0.5)
			return Vector2.new(R + math.cos(a) * R, H - R + math.sin(a) * R), math.deg(a + math.pi * 0.5)
		end
		d = d - arcLen

		if d < rightLen then
			return Vector2.new(0, H - R - d), 270
		end
		d = d - rightLen

		local a = math.pi + (d / arcLen) * (math.pi * 0.5)
		return Vector2.new(R + math.cos(a) * R, R + math.sin(a) * R), math.deg(a + math.pi * 0.5)
	end

	local lines = {}

	for line_index = 1, line_count do
		local segs = {}

		for s = 1, segments do
			local fade = math.sin(((s - 1) / (segments - 1)) * math.pi)

			local seg = library:create("Frame", {
				Parent = parent,
				Name = "Line_" .. line_index .. "_Seg_" .. s,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = dim_offset(4, thickness),
				BackgroundColor3 = themes.preset.accent,
				BackgroundTransparency = 1 - fade,
				BorderSizePixel = 0,
				ZIndex = 5
			})
			library:apply_theme(seg, "accent", "BackgroundColor3")

			insert(segs, seg)
		end

		insert(lines, segs)
	end

	task.spawn(function()
		local travel = 0

		while parent.Parent do
			local dt = run.RenderStepped:Wait()
			local divisor = library.mobile and library.scale or 1

			W = parent.AbsoluteSize.X / divisor
			H = parent.AbsoluteSize.Y / divisor

			if W > 8 and H > 8 then
				R = math.min(corner_radius, W * 0.5, H * 0.5)
				topLen = W - 2 * R
				rightLen = H - 2 * R
				arcLen = 0.5 * math.pi * R
				perimeter = 2 * (topLen + rightLen) + 4 * arcLen

				local step = (perimeter * fraction) / segments
				local seg_len = step + 2
				local spacing = perimeter / line_count

				travel = (travel + (perimeter / lap_time) * dt) % perimeter

				for line_index, segs in ipairs(lines) do
					local line_start = travel + (line_index - 1) * spacing

					for s, seg in ipairs(segs) do
						local position, rotation = point_at(line_start + (s - 1) * step)

						seg.Position = dim_offset(position.X, position.Y)
						seg.Rotation = rotation
						seg.Size = dim_offset(seg_len, thickness)
					end
				end
			end
		end
	end)
end

function library:create_keybind_list()
	if library.keybind_list_state then
		return library.keybind_list_state
	end

	local state = {}
	local width = 220
	local chrome = 56
	local divisor = library.mobile and library.scale or 1
	local viewport = camera.ViewportSize / divisor

	state.visible = false
	state.token = 0

	state.gui = Instance.new("ScreenGui")
	state.gui.Name = ""
	state.gui.Enabled = false
	state.gui.DisplayOrder = 5
	state.gui.ResetOnSpawn = false
	state.gui.Parent = gethui()

	if library.mobile then
		local gui_scale = Instance.new("UIScale")
		gui_scale.Scale = library.scale
		gui_scale.Parent = state.gui
	end

	state.main_holder = library:create("CanvasGroup", {
		Parent = state.gui,
		Name = "",
		Position = dim_offset(24, floor(viewport.Y / 2) - 80),
		Size = dim_offset(width, chrome),
		Active = true,
		BorderSizePixel = 0,
		BorderColor3 = rgb(0, 0, 0),
		BackgroundColor3 = rgb(0, 0, 0),
		GroupTransparency = 1
	})

	library:draggify(state.main_holder)
	library:create_dynamic_border(state.main_holder, {fraction = 0.1, thickness = 2.5, segments = 32})

	local mid_grey = library:create("Frame", {
		Parent = state.main_holder,
		Name = "mid_grey",
		Position = dim2(0, 2, 0, 2),
		Size = dim2(1, -4, 1, -4),
		BackgroundColor3 = rgb(35, 35, 40),
		BorderSizePixel = 0
	})

	local window_inline = library:create("Frame", {
		Parent = mid_grey,
		Name = "",
		Position = dim2(0, 1, 0, 1),
		BorderColor3 = rgb(0, 0, 0),
		Size = dim2(1, -2, 1, -2),
		BorderSizePixel = 0,
		BackgroundColor3 = rgb(25, 25, 30)
	})

	local window_holder = library:create("Frame", {
		Parent = window_inline,
		Name = "",
		Position = dim2(0, 1, 0, 2),
		BorderColor3 = themes.preset.outline,
		Size = dim2(1, -2, 1, -3),
		BorderSizePixel = 0,
		BackgroundColor3 = rgb(255, 255, 255)
	})

	local window_gradient = library:create("UIGradient", {
		Parent = window_holder,
		Name = "",
		Rotation = 90,
		Color = contrast_ramp
	})
	library:apply_theme(window_gradient, "contrast", "Color")

	local title = library:create("TextLabel", {
		Parent = window_holder,
		Name = "",
		FontFace = library.font,
		TextColor3 = themes.preset.accent,
		BorderColor3 = rgb(0, 0, 0),
		Text = "Keybinds",
		BackgroundTransparency = 1,
		AnchorPoint = vec2(0, 0),
		Position = dim2(0, 14, 0, 6),
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.XY,
		TextSize = library:ts(8),
		BackgroundColor3 = rgb(255, 255, 255)
	})
	library:apply_theme(title, "accent", "TextColor3")

	library:create("UIStroke", {
		Parent = title,
		Name = "",
		LineJoinMode = Enum.LineJoinMode.Miter
	})

	library:create("UIPadding", {
		Parent = window_holder,
		Name = "",
		PaddingBottom = dim(0, 6),
		PaddingRight = dim(0, 6),
		PaddingLeft = dim(0, 6)
	})

	local outline = library:create("Frame", {
		Parent = window_holder,
		Name = "",
		Position = dim2(0, 0, 0, 21),
		BorderColor3 = rgb(0, 0, 0),
		Size = dim2(1, 0, 1, -21),
		BorderSizePixel = 0,
		BackgroundColor3 = themes.preset.inline
	})
	library:apply_theme(outline, "inline", "BackgroundColor3")

	local inline = library:create("Frame", {
		Parent = outline,
		Name = "",
		Position = dim2(0, 1, 0, 1),
		BorderColor3 = rgb(0, 0, 0),
		Size = dim2(1, -2, 1, -2),
		BorderSizePixel = 0,
		BackgroundColor3 = themes.preset.outline
	})
	library:apply_theme(inline, "outline", "BackgroundColor3")

	state.content = library:create("Frame", {
		Parent = inline,
		Name = "",
		Position = dim2(0, 1, 0, 1),
		BorderColor3 = rgb(0, 0, 0),
		Size = dim2(1, -2, 1, -2),
		BorderSizePixel = 0,
		BackgroundColor3 = rgb(255, 255, 255)
	})

	local content_gradient = library:create("UIGradient", {
		Parent = state.content,
		Name = "",
		Rotation = 90,
		Color = contrast_ramp
	})
	library:apply_theme(content_gradient, "contrast", "Color")

	library:create("UIPadding", {
		Parent = state.content,
		Name = "",
		PaddingTop = dim(0, 6),
		PaddingBottom = dim(0, 10),
		PaddingRight = dim(0, 6),
		PaddingLeft = dim(0, 6)
	})

	state.layout = library:create("UIListLayout", {
		Parent = state.content,
		Padding = dim(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Top
	})

	local glow = library:create("ImageLabel", {
		Parent = state.main_holder,
		Name = "",
		ImageColor3 = themes.preset.glow,
		ScaleType = Enum.ScaleType.Slice,
		BorderColor3 = rgb(0, 0, 0),
		BackgroundColor3 = rgb(255, 255, 255),
		Visible = true,
		Image = "http://www.roblox.com/asset/?id=18245826428",
		BackgroundTransparency = 1,
		ImageTransparency = 0.86,
		Position = dim2(0, -20, 0, -20),
		Size = dim2(1, 40, 1, 40),
		ZIndex = 2,
		BorderSizePixel = 0,
		SliceCenter = rect(vec2(21, 21), vec2(79, 79))
	})
	library:apply_theme(glow, "glow", "ImageColor3")

	function state.resize()
		local height = state.layout.AbsoluteContentSize.Y / divisor + chrome

		state.main_holder.Size = dim_offset(width, height)
	end

	state.layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(state.resize)

	library.keybind_list_state = state

	task.defer(function()
		library:rebuild_keybind_list()
	end)

	return state
end

function library:register_keybind(keybind)
	insert(library.keybind_entries, {
		name = keybind.display_name or "Keybind",
		title = keybind.section_title or "Other",
		keybind = keybind,
		parent = keybind.parent
	})

	library:refresh_keybind_list()
end

function library:refresh_keybind_list()
	if library.keybind_refresh_queued then
		return
	end

	library.keybind_refresh_queued = true

	task.defer(function()
		library.keybind_refresh_queued = false
		library:rebuild_keybind_list()
	end)
end

function library:update_keybind_states()
	for _, entry in next, library.keybind_entries do
		if entry.name_label and entry.name_label.Parent then
			local parent_on = true

			if entry.parent and entry.parent.enabled ~= nil then
				parent_on = entry.parent.enabled
			end

			local on = entry.keybind.active and parent_on

			entry.name_label.TextColor3 = on and rgb(100, 235, 110) or rgb(235, 85, 85)
		end
	end
end

function library:rebuild_keybind_list()
	local state = library.keybind_list_state

	if not state then
		return
	end

	for _, child in next, state.content:GetChildren() do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	local shown = {}

	for _, entry in next, library.keybind_entries do
		entry.name_label = nil

		local key = entry.keybind.key

		if key and key ~= Enum.KeyCode.Unknown then
			insert(shown, entry)
		end
	end

	if #shown > 0 then
		local section = library:create("Frame", {
			Parent = state.content,
			Name = "Section",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = dim2(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 2
		})

		local outline = library:create("Frame", {
			Parent = section,
			Name = "outline",
			BackgroundColor3 = themes.preset.outline,
			BorderSizePixel = 0,
			Size = dim2(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 3
		})
		library:apply_theme(outline, "outline", "BackgroundColor3")
		library:apply_grey_stroke(outline)

		local background = library:create("Frame", {
			Parent = outline,
			Name = "background",
			BackgroundColor3 = themes.preset.high_contrast,
			BorderSizePixel = 0,
			Size = dim2(1, -2, 0, 0),
			Position = dim2(0, 1, 0, 1),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 4
		})
		library:apply_theme(background, "high_contrast", "BackgroundColor3")

		library:create("UIListLayout", {
			Parent = background,
			Padding = dim(0, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top
		})

		library:create("UIPadding", {
			Parent = background,
			PaddingTop = dim(0, 1),
			PaddingBottom = dim(0, 4),
			PaddingLeft = dim(0, 1),
			PaddingRight = dim(0, 1)
		})

		local header = library:create("Frame", {
			Parent = background,
			Name = "header",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = dim2(1, 0, 0, 3),
			ZIndex = 5
		})

		local accent = library:create("Frame", {
			Parent = header,
			Name = "accent",
			BackgroundColor3 = themes.preset.accent,
			BorderSizePixel = 0,
			Size = dim2(1, 0, 0, 1),
			Position = dim2(0, 0, 0, 0),
			ZIndex = 5
		})
		library:apply_theme(accent, "accent", "BackgroundColor3")

		library:create("UIGradient", {
			Parent = accent,
			Transparency = NumberSequence.new{
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.1, 0),
				NumberSequenceKeypoint.new(0.9, 0),
				NumberSequenceKeypoint.new(1, 1)
			}
		})

		local elements = library:create("Frame", {
			Parent = background,
			Name = "elements",
			BackgroundTransparency = 1,
			Size = dim2(1, -6, 0, 0),
			ZIndex = 10
		})

		local elements_layout = library:create("UIListLayout", {
			Parent = elements,
			Padding = dim(0, 3),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			HorizontalAlignment = Enum.HorizontalAlignment.Left
		})

		library:create("UIPadding", {
			Parent = elements,
			PaddingTop = dim(0, 2),
			PaddingBottom = dim(0, 4),
			PaddingLeft = dim(0, 4),
			PaddingRight = dim(0, 4)
		})

		local function resize_elements()
			elements.Size = dim2(1, -6, 0, elements_layout.AbsoluteContentSize.Y + 6)
		end

		elements_layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resize_elements)
		task.defer(resize_elements)

		for row_index, entry in ipairs(shown) do
			local row = library:create("Frame", {
				Parent = elements,
				Name = "row",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = dim2(1, 0, 0, 16),
				LayoutOrder = row_index,
				ZIndex = 10
			})

			entry.name_label = library:create("TextLabel", {
				Parent = row,
				Name = "name",
				FontFace = library.font,
				Text = entry.name,
				TextColor3 = rgb(235, 85, 85),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = dim2(1, -64, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextSize = library:ts(7),
				ZIndex = 10
			})

			library:create("UIStroke", {
				Parent = entry.name_label,
				LineJoinMode = Enum.LineJoinMode.Miter
			})

			local key_label = library:create("TextLabel", {
				Parent = row,
				Name = "key",
				FontFace = library.font,
				Text = "[" .. get_key_name(entry.keybind.key) .. "]",
				TextColor3 = themes.preset.text,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AnchorPoint = vec2(1, 0),
				Position = dim2(1, 0, 0, 0),
				Size = dim2(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				TextSize = library:ts(7),
				ZIndex = 10
			})

			library:create("UIStroke", {
				Parent = key_label,
				LineJoinMode = Enum.LineJoinMode.Miter
			})
		end
	end

	library:update_keybind_states()
	state.resize()
end

function library:set_keybind_list_visible(bool)
	local state = library:create_keybind_list()

	state.visible = bool and true or false
	state.token = state.token + 1

	local token = state.token

	if state.visible then
		state.gui.Enabled = true
		tween_service:Create(state.main_holder, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			GroupTransparency = 0
		}):Play()
	else
		tween_service:Create(state.main_holder, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			GroupTransparency = 1
		}):Play()

		task.delay(0.2, function()
			if token == state.token and not state.visible then
				state.gui.Enabled = false
			end
		end)
	end
end

function library:keybindlist(options)
	options = options or {}

	library:create_keybind_list()

	return self:toggle({
		Tab = options.Tab or options.tab,
		name = options.name or "Keybind list",
		flag = options.flag or "keybind_list",
		default = options.default or false,
		visible = options.visible,
		tooltip = options.tooltip,
		callback = function(value)
			library:set_keybind_list_visible(value)

			if options.callback then
				options.callback(value)
			end
		end
	})
end

library.Keybindlist = library.keybindlist
library.KeybindList = library.keybindlist

return library, themes
