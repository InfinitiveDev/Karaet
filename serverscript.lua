local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local remote = ReplicatedStorage:WaitForChild("WebDaemonQuery")

local PROXY = "https://radiusdrift-proxy.onrender.com" -- replace with your actual URL

local function fetchHTML_viaProxy(url)
	local endpoint = PROXY .. "/fetch?url=" .. HttpService:UrlEncode(url)
	local ok, body = pcall(function() return HttpService:GetAsync(endpoint) end)
	if not ok then return nil, "Proxy fetch failed" end
	local data = HttpService:JSONDecode(body)
	if data.error then return nil, data.error end
	return data.html, nil
end

local function pixelize_viaProxy(imageUrl, size)
	local endpoint = PROXY .. "/pixelize?img=" .. HttpService:UrlEncode(imageUrl) .. "&size=" .. tostring(size or 64)
	local ok, body = pcall(function() return HttpService:GetAsync(endpoint) end)
	if not ok then return nil, "Pixelize failed" end
	local data = HttpService:JSONDecode(body)
	if data.error then return nil, data.error end
	return data, nil
end

remote.OnServerEvent:Connect(function(player, action, payload)
	if action == "navigate" then
		local html, err = fetchHTML_viaProxy(payload)
		if not html then
			remote:FireClient(player, "error", err)
			return
		end
		remote:FireClient(player, "render", { url = payload, html = html })
	elseif action == "search" then
		local query = payload
		local duck = "https://api.duckduckgo.com/?q=" .. HttpService:UrlEncode(query) .. "&format=json&no_html=1"
		local ok, body = pcall(function() return HttpService:GetAsync(duck) end)
		if not ok then
			remote:FireClient(player, "error", "Search failed")
			return
		end
		local data = HttpService:JSONDecode(body)
		local target = data.AbstractURL or (data.RelatedTopics and data.RelatedTopics[1] and data.RelatedTopics[1].FirstURL)
		if not target then
			remote:FireClient(player, "error", "No result found")
			return
		end
		local html, err = fetchHTML_viaProxy(target)
		if not html then
			remote:FireClient(player, "error", err)
			return
		end
		remote:FireClient(player, "render", { url = target, html = html })
	elseif action == "pixelize" then
		local imageUrl = payload.imageUrl
		local grid, err = pixelize_viaProxy(imageUrl, 64)
		if not grid then
			remote:FireClient(player, "error", err)
			return
		end
		remote:FireClient(player, "pixelgrid", grid)
	end
end)
