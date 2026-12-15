--!strict
-- Đồng hồ trận và tiến độ thoát. Logic thuần, test được bằng Lune.

local RaidClock = {}

-- Số giây còn lại (không âm).
function RaidClock.remaining(endsAt: number, now: number): number
	return math.max(0, endsAt - now)
end

-- Tách giây thành phút và giây (giây luôn 2 chữ số) để đưa vào chuỗi dịch "{minutes}:{seconds}".
-- Làm tròn lên: còn 0,2 giây vẫn hiện 0:01, chỉ hiện 0:00 khi đã hết giờ.
function RaidClock.split(seconds: number): (string, string)
	local total = math.max(0, math.ceil(seconds - 1e-6))
	local minutes = total // 60
	local rest = total % 60
	return tostring(minutes), string.format("%02d", rest)
end

-- Cập nhật tiến độ thoát (giây đã đứng trong vòng). Ra khỏi vòng thì về 0.
-- Trả về tiến độ mới và đã thoát hay chưa.
function RaidClock.stepExtract(progress: number, inside: boolean, dt: number, required: number): (number, boolean)
	if not inside then
		return 0, false
	end
	local nextProgress = progress + math.max(0, dt)
	-- Sai số cộng dồn số thực (50 lần 0,1 = 4,9999...) không được làm trễ thêm một nhịp.
	if nextProgress >= required - 1e-6 then
		return required, true
	end
	return nextProgress, false
end

-- Điểm có nằm trong vòng thoát không (so trên mặt phẳng XZ, chênh độ cao giới hạn).
function RaidClock.insideCircle(
	px: number,
	py: number,
	pz: number,
	cx: number,
	cy: number,
	cz: number,
	radius: number,
	maxHeight: number
): boolean
	local dx, dz = px - cx, pz - cz
	return dx * dx + dz * dz <= radius * radius and math.abs(py - cy) <= maxHeight
end

return table.freeze(RaidClock)
