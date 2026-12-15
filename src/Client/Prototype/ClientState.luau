--!strict
-- Trạng thái phía client của bản chơi thử CP1, dùng chung giữa các Controller.
-- Nguồn sự thật là server: snapshot đến qua Remote "Snapshot". Client chỉ đoán trước
-- số đạn khi bắn để HUD phản hồi ngay, rồi snapshot tiếp theo ghi đè.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Util.Net)
local Remotes = require(ReplicatedStorage.Shared.Contracts.Remotes)

local ClientState = {}

ClientState.snapshot = nil :: Remotes.PlayerSnapshot?
-- Điểm ngắm trên mặt đất dưới con trỏ (CharacterController cập nhật mỗi frame).
ClientState.aimPoint = nil :: Vector3?

-- Cửa sổ đang mở (túi, thùng, kết quả): khi có cửa sổ thì hiện chuột thường và không bắn.
local openWindows: { [string]: boolean } = {}
local listeners: { [string]: { () -> () } } = {}

local function emit(name: string)
	local list: { () -> () } = listeners[name] or {}
	for _, callback in table.clone(list) do
		task.spawn(callback)
	end
end

-- Đăng ký nghe sự kiện: "snapshot", "windows". Trả về hàm hủy.
function ClientState.on(name: string, callback: () -> ()): () -> ()
	local list = listeners[name]
	if not list then
		list = {}
		listeners[name] = list
	end
	table.insert(list, callback)
	return function()
		local index = table.find(list, callback)
		if index then
			table.remove(list, index)
		end
	end
end

function ClientState.setSnapshot(snapshot: Remotes.PlayerSnapshot)
	ClientState.snapshot = snapshot
	emit("snapshot")
end

-- Đoán trước một phát bắn (trừ 1 viên) để HUD không phải chờ mạng.
function ClientState.predictShot()
	local snapshot = ClientState.snapshot
	if snapshot and snapshot.mag > 0 then
		snapshot.mag -= 1
		emit("snapshot")
	end
end

function ClientState.isActive(): boolean
	local snapshot = ClientState.snapshot
	return snapshot ~= nil and snapshot.phase == "active"
end

function ClientState.setWindow(name: string, open: boolean)
	if (openWindows[name] == true) ~= open then
		if open then
			openWindows[name] = true
		else
			openWindows[name] = nil
		end
		emit("windows")
	end
end

function ClientState.isWindowOpen(name: string): boolean
	return openWindows[name] == true
end

function ClientState.anyWindowOpen(): boolean
	return next(openWindows) ~= nil
end

Net.event("Snapshot").OnClientEvent:Connect(function(snapshot: Remotes.PlayerSnapshot)
	ClientState.setSnapshot(snapshot)
end)

return ClientState
