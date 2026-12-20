-- Scrollable error text: long tracebacks used to be cut off by the fixed text box.
-- Mouse wheel, arrow keys or Page Up / Page Down scroll it.

local G = GLOBAL

local function Lang()
	local t = G.STRINGS.UI.MAINSCREEN.BETTERCRASHSCREEN
	return t and (t[G.TUNING.BETTECRASHSCREEN_LANGUAGE] or t.en) or {}
end

AddClassPostConstruct("widgets/scripterrorwidget", function(self)
	if not (self.text and self.root) then
		return
	end

	local full = self.text:GetString() or ""
	local size = self.text.size or 24
	local per_line = math.max(40, math.floor(960 / (size * 0.55)))

	-- Pre-wrap so we know exactly which lines are on screen.
	local lines = {}
	for raw in (full .. "\n"):gmatch("(.-)\n") do
		raw = raw:gsub("\t", "    ")
		if raw == "" then
			table.insert(lines, "")
		end
		while #raw > 0 do
			table.insert(lines, raw:sub(1, per_line))
			raw = raw:sub(per_line + 1)
		end
	end

	local visible = math.max(4, math.floor(200 / (size + 3)) - 1)
	if #lines <= visible then
		return
	end

	local Text = G.require("widgets/text")
	local pos = self.text:GetPosition()
	local hint = self.root:AddChild(Text(self.text.font or G.BODYTEXTFONT, 16, "", { 0.75, 0.75, 0.75, 1 }))
	hint:SetRegionSize(960, 20)
	hint:SetHAlign(G.ANCHOR_RIGHT)
	hint:SetPosition(pos.x, pos.y - 112)
	self.bcs_scroll_hint = hint

	local first = 1
	local function render()
		local last = math.min(#lines, first + visible - 1)
		local slice = {}
		for i = first, last do
			table.insert(slice, lines[i])
		end
		local s = table.concat(slice, "\n")
		self.text:SetString(s)
		if self.text_shadow then
			self.text_shadow:SetString(s)
		end
		local fmt = Lang().SCROLLHINT or "Lines %d-%d of %d (mouse wheel or arrow keys to scroll)"
		hint:SetString(string.format(fmt, first, last, #lines))
	end

	local function scroll(delta)
		local new_first = math.max(1, math.min(#lines - visible + 1, first + delta))
		if new_first ~= first then
			first = new_first
			render()
		end
	end

	local old_OnControl = self.OnControl
	self.OnControl = function(s, control, down)
		if down and control == G.CONTROL_SCROLLBACK then
			scroll(-3)
			return true
		elseif down and control == G.CONTROL_SCROLLFWD then
			scroll(3)
			return true
		end
		return old_OnControl(s, control, down)
	end

	local old_OnUpdate = self.OnUpdate
	local cooldown = 0
	self.OnUpdate = function(s, dt)
		cooldown = cooldown - (dt or 0)
		if cooldown <= 0 then
			local input = G.TheInput
			if input:IsKeyDown(G.KEY_UP) then
				scroll(-1)
				cooldown = 0.08
			elseif input:IsKeyDown(G.KEY_DOWN) then
				scroll(1)
				cooldown = 0.08
			elseif input:IsKeyDown(G.KEY_PAGEUP) then
				scroll(-visible)
				cooldown = 0.2
			elseif input:IsKeyDown(G.KEY_PAGEDOWN) then
				scroll(visible)
				cooldown = 0.2
			end
		end
		return old_OnUpdate(s, dt)
	end

	render()
end)
