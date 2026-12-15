--!strict
-- Lấy RemoteEvent theo tên trong Contracts/Remotes. Server tạo, client chờ.
--   local Net = require(ReplicatedStorage.Shared.Util.Net)
--   Net.event("Fire"):FireServer(aimPoint)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = require(script.Parent.Parent.Contracts.Remotes)

local Net = {}

local known: { [string]: boolean } = {}
for _, name in Remotes.ClientToServer do
	known[name] = true
end
for _, name in Remotes.ServerToClient do
	known[name] = true
end

local function folder(): Instance
	if RunService:IsServer() then
		local existing = ReplicatedStorage:FindFirstChild(Remotes.FOLDER)
		if existing then
			return existing
		end
		local created = Instance.new("Folder")
		created.Name = Remotes.FOLDER
		for name in known do
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = created
		end
		created.Parent = ReplicatedStorage
		return created
	end
	return ReplicatedStorage:WaitForChild(Remotes.FOLDER)
end

function Net.event(name: string): RemoteEvent
	assert(known[name], `Remote "{name}" chưa khai báo trong Contracts/Remotes.luau`)
	local remote = folder():WaitForChild(name)
	assert(remote:IsA("RemoteEvent"), `{name} không phải RemoteEvent`)
	return remote
end

return Net
