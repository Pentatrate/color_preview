local colorPreview = {}

function colorPreview.colorButton(i, infos, infoKeys, totalInfo, totalInfoKeys)
	local easing = utilitools.files.ease_list.easing
	local col, colC = easing.getEase("setColor", i, cs.editorBeat)
	if not col then return end

	col = helpers.copy(col)

	if totalInfoKeys[-1].inverted then
		col.r, col.g, col.b = 255 - col.r, 255 - col.g, 255 - col.b
	end

	local buttonPos = imgui.GetCursorScreenPos()
	local size = mod.config.buttonSize

	local eventCountText = "(" .. colC.r.index .. "/" .. colC.r.total .. " " .. colC.g.index .. "/" .. colC.g.total .. " " .. colC.b.index .. "/" .. colC.b.total .. " events)"
	local infoText = infos and #infos > 0 and "\n" .. table.concat(infos, "\n") or ""

	imgui.ColorButton(
		"Color channel " .. i .. " " .. eventCountText .. infoText,
		imgui.ImVec4_Float(love.math.colorFromBytes(col.r, col.g, col.b, 255)),
		imgui.ImGuiColorEditFlags_NoAlpha,
		imgui.ImVec2_Float(size, size)
	)
	if imgui.IsItemClicked(0) then easing.select("setColor", i) end
	if imgui.IsItemClicked(1) then utilitools.string.toClipboard(("%02X%02X%02X"):format(col.r, col.g, col.b)) end
	if imgui.IsItemClicked(2) then cs.placeEvent = "event_placing_event;setColor;color," .. i .. ",number;r," .. col.r .. ",number;g," .. col.g .. ",number;b," .. col.b .. ",number" end

	if not (mods.color_preview.config.colorEasePreview and infoKeys) then
		imgui.SameLine()
		-- imgui.SetCursorScreenPos(imgui.ImVec2_Float(buttonPos.x + size + imgui.GetStyle().ItemSpacing.x, buttonPos.y))
		return
	end

	local halfDim = imgui.ImVec2_Float(size / 2, size / 2)

	if infoKeys.bg then
		imgui.SetCursorScreenPos(buttonPos)
		imgui.Image(imgui.love.TextureRef(sprites.editor.events.setbgcolor), halfDim)
	end
	if infoKeys.void then
		imgui.SetCursorScreenPos(imgui.ImVec2_Float(buttonPos.x + size / 2, buttonPos.y))
		imgui.ImageWithBg(imgui.love.TextureRef(sprites.editor.events.setbgcolor), halfDim, nil, nil, nil, imgui.ImVec4_Float(1, 1, 1, 0.5))
	end
	if infoKeys.outline then
		imgui.SetCursorScreenPos(imgui.ImVec2_Float(buttonPos.x, buttonPos.y + size / 2))
		imgui.Image(imgui.love.TextureRef(sprites.editor.events.outline), halfDim)
	end
	if infoKeys.noise then
		imgui.SetCursorScreenPos(imgui.ImVec2_Float(buttonPos.x + size / 2, buttonPos.y + size / 2))
		imgui.Image(imgui.love.TextureRef(sprites.editor.events.noise), halfDim)
	end
	if infoKeys.additional then
		-- https://www.codestudy.net/blog/formula-to-determine-perceived-brightness-of-rgb-color/#1-simplified-weighted-sum-30-59-11-rule
		local r, g, b = love.math.colorFromBytes(col.r, col.g, col.b)
		local brightness = 0.30 * r + 0.59 * g + 0.11 * b
		local d = brightness > 0.5 and 0 or 1
		imgui.SetCursorScreenPos(imgui.ImVec2_Float(buttonPos.x + (size - imgui.CalcTextSize("+", nil, false, nil).x) / 2, buttonPos.y + (size - imgui.GetFontSize()) / 2))
		imgui.PushStyleColor_Vec4(imgui.ImGuiCol_Text, imgui.ImVec4_Float(d, d, d, 1.0))
		imgui.Text("+")
		imgui.PopStyleColor()
	end

	imgui.SetCursorScreenPos(imgui.ImVec2_Float(buttonPos.x + size + imgui.GetStyle().ItemSpacing.x, buttonPos.y))
end
function colorPreview.imgui()
	if not mods.color_preview.config.colorPreview then return end
	local easing = utilitools.files.ease_list.easing
	local beat = cs.editorBeat

	local infos = {}
	local infoKeys = {}
	local colorEases = { bg = true, void = true, outline = true, noise = true }
	local function addInfo(i, info, key, original)
		i = i or -1
		if original and i == -1 then
			info = info .. " (Original Colors)"
		end

		infos[i] = infos[i] or {}
		table.insert(infos[i], info)

		infoKeys[i] = infoKeys[i] or {}
		infoKeys[i][key] = true
		if not mods.color_preview.config.colorEasePreview or not colorEases[key] then
			infoKeys[i].additional = true
		end
	end

	local inverted = easing.getEase("ease", "vfx.invertColors", beat).value
	if inverted then addInfo(-1, "Inverted", "inverted") end
	if easing.getEase("ease", "vfx.hom", beat).value then
		addInfo(-1, "HoM enabled", "hom")
	else
		addInfo(easing.getEase("ease", "bgColor", beat).value, "Background Color", "bg")
		addInfo(easing.getEase("ease", "voidColor", beat).value, "Void Color", "void")
	end
	addInfo(easing.getEase("ease", "outline", beat).value, "Outline", "outline")
	local bgNoise = easing.getEase("ease", "vfx.bgNoise", beat).value
	if bgNoise ~= 0 and bgNoise ~= 1 then
		addInfo(easing.getEase("ease", "vfx.bgNoiseColor", beat).value, "Noise (" .. (helpers.round(bgNoise * 1e3) / 1e1) .. "%)", "noise")
	end
	addInfo(easing.getEase("ease", "p.faceColor", beat).value, "Player Face", "pFace", true)
	addInfo(easing.getEase("ease", "p.fillColor", beat).value, "Player Fill", "pFill")
	addInfo(easing.getEase("ease", "p.outlineColor", beat).value, "Player Outline", "pOutline")
	addInfo(easing.getEase("ease", "vfx.tapColor", beat).value, "Taps", "taps", true)
	addInfo(easing.getEase("ease", "vfx.uiColor", beat).value, "UI", "ui", true)
	addInfo(easing.getEase("ease", "outlineOnlyHUD", beat).value, "UI Outline", "uiOutline", true)
	local songName = easing.getEase("songNameOverride", nil, cs.editorBeat, nil, nil).newname
	if songName then addInfo(-1, "Song Name (" .. songName .. ")", "songName") end
	addInfo(easing.getEase("ease", "vfx.darkness.color", beat).value, "Darkness", "darkness")

	for i = 0, 7 do colorPreview.colorButton(i, infos[i], infoKeys[i], infos, infoKeys) end

	if infos[-1] then
		imgui.SameLine()
		imgui.Text("[+]")
		utilitools.imguiHelpers.tooltip(table.concat(infos[-1], "\n"))
	end
end
function colorPreview.window(window_flag, inputFlag)
	if not mods.color_preview.config.colorPreview then return end

	helpers.SetNextWindowPos(750, 420, window_flag)
	helpers.SetNextWindowSize(200, 300, window_flag)

	mods.color_preview.config.colorPreview = imgui.Begin("Color Preview", mods.color_preview.config.colorPreview or nil, inputFlag)

	colorPreview.imgui()

	imgui.End()
end

return colorPreview