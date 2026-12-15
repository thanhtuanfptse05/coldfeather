--!strict
-- Logic thuần của súng: băng đạn, đạn dự trữ, tốc độ bắn, nạp đạn.
-- Thời gian truyền vào (now, giây) để test được bằng Lune; không chạm game/script.

export type Spec = {
	magSize: number,
	startReserve: number,
	fireInterval: number,
	reloadSeconds: number,
}

export type State = {
	mag: number,
	reserve: number,
	lastShotAt: number,
	-- 0 khi không nạp; khác 0 là thời điểm nạp xong.
	reloadEndsAt: number,
}

-- Lý do từ chối một phát bắn (để ghi log, không hiện cho người chơi).
export type FireResult = "ok" | "too_fast" | "empty" | "reloading"

local Gun = {}

-- Cho phép client gửi sớm hơn một chút vì độ trễ mạng dao động.
Gun.FIRE_TOLERANCE = 0.8

function Gun.new(spec: Spec): State
	return {
		mag = spec.magSize,
		reserve = spec.startReserve,
		lastShotAt = -math.huge,
		reloadEndsAt = 0,
	}
end

-- Hoàn tất nạp nếu đã tới giờ. Gọi trước mọi thao tác khác.
function Gun.update(state: State, spec: Spec, now: number)
	if state.reloadEndsAt ~= 0 and now >= state.reloadEndsAt then
		local need = spec.magSize - state.mag
		local take = math.min(need, state.reserve)
		state.mag += take
		state.reserve -= take
		state.reloadEndsAt = 0
	end
end

function Gun.isReloading(state: State): boolean
	return state.reloadEndsAt ~= 0
end

function Gun.tryFire(state: State, spec: Spec, now: number): FireResult
	Gun.update(state, spec, now)
	if Gun.isReloading(state) then
		return "reloading"
	end
	if now - state.lastShotAt < spec.fireInterval * Gun.FIRE_TOLERANCE then
		return "too_fast"
	end
	if state.mag <= 0 then
		return "empty"
	end
	state.mag -= 1
	state.lastShotAt = now
	return "ok"
end

-- Bắt đầu nạp. Trả về false nếu không cần hoặc không thể nạp.
function Gun.startReload(state: State, spec: Spec, now: number): boolean
	Gun.update(state, spec, now)
	if Gun.isReloading(state) or state.mag >= spec.magSize or state.reserve <= 0 then
		return false
	end
	state.reloadEndsAt = now + spec.reloadSeconds
	return true
end

function Gun.addReserve(state: State, amount: number)
	state.reserve += math.max(0, math.floor(amount))
end

return table.freeze(Gun)
