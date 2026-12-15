--!strict
-- Điểm vào của server. Không viết logic game ở đây: thêm Service vào thư mục Services.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contracts = require(ReplicatedStorage.Shared.Contracts.Version)
local GameVersion = require(ReplicatedStorage.Shared.GameVersion)
local Loader = require(ReplicatedStorage.Shared.Util.Loader)
local Log = require(ReplicatedStorage.Shared.Util.Log)

local count = Loader.run(script.Parent:WaitForChild("Services"))

Log.info(`Server started v{GameVersion} (contracts v{Contracts.version}, {count} services)`)
