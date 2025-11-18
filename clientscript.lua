-- StarterPlayerScripts: RadiusDriftBrowserV2.lua

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local remote = ReplicatedStorage:WaitForChild("WebDaemonQuery")
local player = Players.LocalPlayer

-- Screen + Frame
local gui = Instance.new("ScreenGui")
gui.Name = "RadiusDriftBrowserV2"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 800, 0, 520)
frame.Position = UDim2.new(0.5, -400, 0.5, -260)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 28)
title.Position = UDim2.new(0, 10, 0, 6)
title.BackgroundTransparency = 1
title.Text = "RadiusDrift FireShell V2"
title.TextColor3 = Color3.fromRGB(200, 200, 200)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.SourceSansBold
title.TextSize = 18
title.Parent = frame

-- Address bar + Go
local addressBar = Instance.new("TextBox")
addressBar.Size = UDim2.new(1, -160, 0, 32)
addressBar.Position = UDim2.new(0, 10, 0, 40)
addressBar.PlaceholderText = "Search or enter URL..."
addressBar.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
addressBar.TextColor3 = Color3.fromRGB(255, 255, 255)
addressBar.ClearTextOnFocus = false
addressBar.Font = Enum.Font.SourceSans
addressBar.TextSize = 16
addressBar.Parent = frame

local searchBtn = Instance.new("TextButton")
searchBtn.Size = UDim2.new(0, 60, 0, 32)
searchBtn.Position = UDim2.new(1, -70, 0, 40)
searchBtn.Text = "Go"
searchBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 180)
searchBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
searchBtn.Parent = frame

local fullscreenBtn = Instance.new("TextButton")
fullscreenBtn.Size = UDim2.new(0, 110, 0, 28)
fullscreenBtn.Position = UDim2.new(1, -120, 0, 6)
fullscreenBtn.Text = "Toggle Fullscreen"
fullscreenBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
fullscreenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
fullscreenBtn.Parent = frame

-- Resizer
local resizer = Instance.new("TextButton")
resizer.Size = UDim2.new(0, 18, 0, 18)
resizer.Position = UDim2.new(1, -18, 1, -18)
resizer.Text = "↘"
resizer.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
resizer.TextColor3 = Color3.fromRGB(255, 255, 255)
resizer.AutoButtonColor = false
resizer.Parent = frame

-- Scroll area
local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 1, -90)
scroll.Position = UDim2.new(0, 10, 0, 80)
scroll.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
scroll.ScrollBarThickness = 8
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

-- Resize logic
local resizing = false
resizer.MouseButton1Down:Connect(function() resizing = true end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then resizing = false end
end)
UserInputService.InputChanged:Connect(function(input)
	if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
		local mousePos = input.Position
		local newW = math.max(600, mousePos.X - frame.AbsolutePosition.X)
		local newH = math.max(360, mousePos.Y - frame.AbsolutePosition.Y)
		frame.Size = UDim2.new(0, newW, 0, newH)
	end
end)

-- Fullscreen toggle
local fullscreen = false
local savedSize, savedPos
fullscreenBtn.MouseButton1Click:Connect(function()
	if not fullscreen then
		savedSize = frame.Size
		savedPos = frame.Position
		frame.Size = UDim2.new(1, 0, 1, 0)
		frame.Position = UDim2.new(0, 0, 0, 0)
		fullscreen = true
	else
		frame.Size = savedSize
		frame.Position = savedPos
		fullscreen = false
	end
end)

-- Helpers
local function addText(parent, text, size, bold)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.Font = bold and Enum.Font.SourceSansBold or Enum.Font.SourceSans
	label.TextSize = size
	label.TextColor3 = Color3.fromRGB(235, 235, 235)
	label.Size = UDim2.new(1, -8, 0, 0)
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.Parent = parent
	label.Text = text
	return label
end

local function addLink(parent, text, href)
	local btn = Instance.new("TextButton")
	btn.Text = text
	btn.Size = UDim2.new(1, -8, 0, 32)
	btn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
	btn.TextColor3 = Color3.fromRGB(180, 220, 255)
	btn.TextWrapped = true
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.Font = Enum.Font.SourceSans
	btn.TextSize = 16
	btn.Parent = parent
	btn.MouseButton1Click:Connect(function()
		remote:FireServer("navigate", href)
	end)
	return btn
end

local function addImage(parent, src)
	local img = Instance.new("ImageLabel")
	img.Size = UDim2.new(1, -8, 0, 220)
	img.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	img.Image = src
	img.ScaleType = Enum.ScaleType.Fit
	img.Parent = parent

	-- Pixelize button
	local pxBtn = Instance.new("TextButton")
	pxBtn.Size = UDim2.new(0, 120, 0, 28)
	pxBtn.Text = "Pixelize"
	pxBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	pxBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	pxBtn.Parent = parent
	pxBtn.MouseButton1Click:Connect(function()
		remote:FireServer("pixelize", { imageUrl = src })
	end)
	return img
end

local function addInput(parent, placeholder, name)
	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, -8, 0, 32)
	box.PlaceholderText = placeholder or ""
	box.BackgroundColor3 = Color3.fromRGB(42, 42, 42)
	box.TextColor3 = Color3.fromRGB(255, 255, 255)
	box.ClearTextOnFocus = false
	box.Font = Enum.Font.SourceSans
	box.TextSize = 16
	box.Parent = parent
	box:SetAttribute("InputName", name or "input")
	return box
end

local function addButton(parent, text, onClick)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 140, 0, 32)
	btn.Text = text or "Submit"
	btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Parent = parent
	btn.MouseButton1Click:Connect(function()
		if onClick then onClick() end
	end)
	return btn
end

local function updateCanvas(container)
	task.delay(0.05, function()
		local totalY = 0
		for _, child in ipairs(container:GetChildren()) do
			if child:IsA("GuiObject") then
				totalY += child.AbsoluteSize.Y + 8
			end
		end
		container.CanvasSize = UDim2.new(0, 0, 0, math.max(totalY, container.AbsoluteSize.Y))
	end)
end

local function stripTags(html)
	html = html:gsub("<br%s*/?>", "\n")
	html = html:gsub("</?[^>]+>", "")
	return html
end

local function resolveURL(baseUrl, href)
	if href:sub(1, 2) == "//" then
		return "https:" .. href
	elseif href:match("^https?://") then
		return href
	elseif baseUrl then
		local host = baseUrl:match("^(https?://[^/]+)")
		if host then
			if href:sub(1, 1) ~= "/" then
				return host .. "/" .. href
			else
				return host .. href
			end
		end
	end
	return href
end

-- HTML renderer: headings, paragraphs, links, images, lists, inputs, buttons, basic forms
local function renderHTML(container, html, baseUrl)
	-- Clear
	for _, c in ipairs(container:GetChildren()) do
		if c:IsA("GuiObject") then c:Destroy() end
	end

	-- Headings
	for h, text in html:gmatch("<(h[1-3])[^>]*>(.-)</%1>") do
		addText(container, stripTags(text), h == "h1" and 22 or (h == "h2" and 20 or 18), true)
	end

	-- Images
	for src in html:gmatch("<img[^>]-src=[\"']([^\"']+)[\"'][^>]*>") do
		addImage(container, resolveURL(baseUrl, src))
	end

	-- Links
	for href, text in html:gmatch("<a[^>]-href=[\"']([^\"']+)[\"'][^>]*>(.-)</a>") do
		local t = stripTags(text)
		addLink(container, t ~= "" and t or href, resolveURL(baseUrl, href))
	end

	-- Paragraphs
	for p in html:gmatch("<p[^>]*>(.-)</p>") do
		addText(container, stripTags(p), 16, false)
	end

	-- Lists
	for ul in html:gmatch("<ul[^>]*>(.-)</ul>") do
		for li in ul:gmatch("<li[^>]*>(.-)</li>") do
			addText(container, "• " .. stripTags(li), 16, false)
		end
	end

	-- Inputs (text/search)
	for inputTag in html:gmatch("<input[^>]*>") do
		local typ = inputTag:match("type=[\"']([^\"']+)[\"']") or "text"
		local name = inputTag:match("name=[\"']([^\"']+)[\"']") or "input"
		local placeholder = inputTag:match("placeholder=[\"']([^\"']+)[\"']") or name
		if typ == "text" or typ == "search" then
			addInput(container, placeholder, name)
		end
	end

	-- Buttons
	for btnTag, inner in html:gmatch("<button([^>]*)>(.-)</button>") do
		local label = stripTags(inner)
		addButton(container, label ~= "" and label or "Submit", function()
			-- Collect sibling inputs and optionally trigger a search or navigate
			local payload = {}
			for _, child in ipairs(container:GetChildren()) do
				if child:IsA("TextBox") then
					local key = child:GetAttribute("InputName") or "input"
					payload[key] = child.Text
				end
			end
			-- Heuristic: if there's a 'q' input, do a search; otherwise ignore or navigate
			if payload.q and payload.q ~= "" then
				remote:FireServer("search", payload.q)
			end
		end)
	end

	-- Simple forms: detect <form action="..." method="...">
	for form in html:gmatch("<form([^>]*)>(.-)</form>") do
		local attrs, inner = form:match("^(.-)>(.*)$")
		local action = attrs and attrs:match("action=[\"']([^\"']+)[\"']") or nil
		local method = attrs and attrs:match("method=[\"']([^\"']+)[\"']") or "get"

		-- Render inputs inside form inner HTML
		for inputTag in inner:gmatch("<input[^>]*>") do
			local typ = inputTag:match("type=[\"']([^\"']+)[\"']") or "text"
			local name = inputTag:match("name=[\"']([^\"']+)[\"']") or "input"
			local placeholder = inputTag:match("placeholder=[\"']([^\"']+)[\"']") or name
			if typ == "text" or typ == "search" then
				addInput(container, placeholder, name)
			end
		end
		-- Submit
		addButton(container, "Submit", function()
			local payload = {}
			for _, child in ipairs(container:GetChildren()) do
				if child:IsA("TextBox") then
					local key = child:GetAttribute("InputName") or "input"
					payload[key] = child.Text
				end
			end
			if action then
				local target = resolveURL(baseUrl, action)
				-- For GET forms, append query string
				if method:lower() == "get" then
					local qs = {}
					for k, v in pairs(payload) do
						table.insert(qs, k .. "=" .. v)
					end
					local url = target
					if #qs > 0 then
						url = url .. (target:find("?", 1, true) and "&" or "?") .. table.concat(qs, "&")
					end
					remote:FireServer("navigate", url)
				else
					-- POST not supported in this simple demo (could proxy server-side)
					remote:FireServer("navigate", target)
				end
			elseif payload.q then
				remote:FireServer("search", payload.q)
			end
		end)
	end

	-- Fallback big text block if nothing matched
	if #container:GetChildren() == 0 then
		addText(container, stripTags(html), 16, false)
	end

	updateCanvas(container)
end

-- URL detection + dispatch
local function isLikelyURL(text)
	return text:match("^https?://") or text:match("^%w+%.%w+")
end

local function go(text)
	if text == "" then return end
	if isLikelyURL(text) then
		local url = text
		if not url:match("^https?://") then url = "https://" .. url end
		remote:FireServer("navigate", url)
	else
		remote:FireServer("search", text)
	end
end

-- Events
remote.OnClientEvent:Connect(function(kind, payload)
	if kind == "error" then
		for _, c in ipairs(scroll:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		addText(scroll, "[Error] " .. tostring(payload), 16, true)
	elseif kind == "render" then
		renderHTML(scroll, payload.html, payload.url)
		addressBar.Text = payload.url
		title.Text = "RadiusDrift FireShell V2 — " .. (payload.url or "render")
	elseif kind == "pixelgrid" then
		-- payload: { width, height, pixels=[{x,y,r,g,b}, ...] }
		-- Render mosaic under current content
		local container = Instance.new("Frame")
		container.Size = UDim2.new(1, -8, 0, payload.height * 4) -- 4px per cell demo
		container.BackgroundTransparency = 1
		container.Parent = scroll

		for _, px in ipairs(payload.pixels) do
			local cell = Instance.new("Frame")
			cell.Size = UDim2.new(0, 4, 0, 4)
			cell.Position = UDim2.new(0, px.x * 4, 0, px.y * 4)
			cell.BackgroundColor3 = Color3.fromRGB(px.r, px.g, px.b)
			cell.BorderSizePixel = 0
			cell.Parent = container
		end
		updateCanvas(scroll)
	end
end)

searchBtn.MouseButton1Click:Connect(function() go(addressBar.Text) end)
addressBar.FocusLost:Connect(function(enterPressed) if enterPressed then go(addressBar.Text) end end)

-- Welcome
addText(scroll, "Welcome to RadiusDrift FireShell V2.\nType a query or URL, press Go.\nInputs, links, and images are now interactive; Pixelize converts images to frame mosaics.", 18, true)
