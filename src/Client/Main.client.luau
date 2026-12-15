--!strict
-- Điểm vào của client. Không viết logic ở đây: thêm Controller vào thư mục Controllers.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

ReplicatedStorage:WaitForChild("Shared")
local GameVersion = require(ReplicatedStorage.Shared.GameVersion)
local Loader = require(ReplicatedStorage.Shared.Util.Loader)
local Log = require(ReplicatedStorage.Shared.Util.Log)

local count = Loader.run(script.Parent:WaitForChild("Controllers"))

Log.info(`Client started v{GameVersion} ({count} controllers)`)
