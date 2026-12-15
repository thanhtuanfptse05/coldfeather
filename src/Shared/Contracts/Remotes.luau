--!strict
-- Tên Remote và kiểu dữ liệu đi qua mạng. Chỉ khai báo ở đây (CLAUDE.md).
-- Server tạo các RemoteEvent trong ReplicatedStorage.Remotes (Util/Net); client chờ chúng.
--
-- Client -> server (server LUÔN kiểm tra kiểu, tần suất, khoảng cách, trạng thái):
--   Fire(aimPoint: Vector3)              bắn về phía điểm ngắm
--   Reload()                             nạp đạn
--   UseBandage()                         dùng một băng gạc trong túi
--   TakeItem(containerId: string, index: number)   lấy món thứ index trong thùng đang mở
--   TakeAll(containerId: string)
--   CloseContainer(containerId: string)
--   PlayAgain()                          sau màn kết quả
--
-- Server -> client:
--   Snapshot(PlayerSnapshot)             trạng thái của chính người chơi (đạn, túi, trận)
--   Shot(ShotEvent)                      hiệu ứng một phát bắn (gửi mọi người)
--   HitConfirm(HitConfirm)               phát bắn của bạn trúng địch
--   ContainerView(ContainerView)         mở hoặc cập nhật cửa sổ thùng; items rỗng + closed = đóng
--   Toast(ToastEvent)                    thông báo ngắn (khóa chuỗi + tham số)
--   RaidResult(RaidResult)               màn kết quả

local Remotes = {}

Remotes.FOLDER = "Remotes"

Remotes.ClientToServer = table.freeze({
	"Fire",
	"Reload",
	"UseBandage",
	"TakeItem",
	"TakeAll",
	"CloseContainer",
	"PlayAgain",
})

Remotes.ServerToClient = table.freeze({
	"Snapshot",
	"Shot",
	"HitConfirm",
	"ContainerView",
	"Toast",
	"RaidResult",
})

export type RaidPhase = "active" | "ended"
export type RaidOutcome = "extracted" | "dead" | "timeout"

export type PlayerSnapshot = {
	phase: RaidPhase,
	-- Thời điểm theo workspace:GetServerTimeNow().
	raidEndsAt: number,
	mag: number,
	reserve: number,
	magSize: number,
	reloadEndsAt: number, -- 0 khi không nạp
	healEndsAt: number, -- 0 khi không băng bó
	extractProgress: number, -- 0..1
	backpack: { string },
	capacity: number,
}

export type ShotEvent = {
	shooterUserId: number?, -- nil khi quái bắn
	origin: Vector3,
	hitPosition: Vector3,
	hit: boolean,
	fromEnemy: boolean,
}

export type HitConfirm = {
	position: Vector3,
	damage: number,
	killed: boolean,
}

export type ContainerView = {
	containerId: string,
	-- Khóa chuỗi tên thùng ("loot.crate", "loot.bag").
	titleKey: string,
	items: { string },
	closed: boolean,
}

export type ToastEvent = {
	key: string,
	args: { [string]: string | number }?,
	-- Tham số là khóa chuỗi cần dịch trước khi thay (ví dụ tên đồ).
	keyArgs: { [string]: string }?,
}

export type RaidResult = {
	outcome: RaidOutcome,
	items: { string },
	value: number,
	seconds: number,
	kills: number,
}

return table.freeze(Remotes)
