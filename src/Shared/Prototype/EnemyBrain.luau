--!strict
-- Bộ não quái: Tuần tra, Đuổi, Tấn công. Logic thuần, không biết vị trí 3D:
-- EnemyService đo khoảng cách, góc nhìn, tường chắn rồi đưa vào đây dưới dạng Perception,
-- và làm theo Decision trả về (đi đâu, có bắn không).

export type BrainState = "patrol" | "chase" | "attack"

export type Spec = {
	sightRange: number,
	attackRange: number,
	reactionSeconds: number,
	shotInterval: number,
	loseSightSeconds: number,
}

export type Memory = {
	state: BrainState,
	-- Lần cuối thấy hoặc nghe thấy người chơi.
	lastAlertAt: number,
	-- Có thể bắn từ thời điểm này (thời gian phản xạ).
	readyAt: number,
	nextShotAt: number,
}

export type Perception = {
	-- Nhìn thấy người chơi gần nhất (trong tầm, trong góc nhìn nếu đang tuần tra, không bị tường chắn).
	sees: boolean,
	distance: number,
	-- Vừa nghe tiếng súng trong tầm nghe.
	heard: boolean,
}

-- "patrol": đi theo điểm tuần tra. "target": chạy tới người chơi.
-- "last_known": tới chỗ thấy/nghe lần cuối. "hold": đứng yên quay mặt về người chơi.
export type Move = "patrol" | "target" | "last_known" | "hold"

export type Decision = {
	move: Move,
	shoot: boolean,
}

local EnemyBrain = {}

function EnemyBrain.new(): Memory
	return {
		state = "patrol",
		lastAlertAt = -math.huge,
		readyAt = math.huge,
		nextShotAt = 0,
	}
end

-- Khi đang tuần tra, quái chỉ thấy phía trước (góc nhìn). Đã cảnh giác thì thấy mọi hướng.
function EnemyBrain.usesFieldOfView(memory: Memory): boolean
	return memory.state == "patrol"
end

function EnemyBrain.decide(memory: Memory, perception: Perception, spec: Spec, now: number): Decision
	local sees = perception.sees and perception.distance <= spec.sightRange

	if sees then
		memory.lastAlertAt = now
		if perception.distance <= spec.attackRange then
			if memory.state ~= "attack" then
				memory.state = "attack"
				memory.readyAt = now + spec.reactionSeconds
			end
			local shoot = now >= memory.readyAt and now >= memory.nextShotAt
			if shoot then
				memory.nextShotAt = now + spec.shotInterval
			end
			return { move = "hold", shoot = shoot }
		end
		memory.state = "chase"
		return { move = "target", shoot = false }
	end

	if perception.heard then
		memory.lastAlertAt = now
		memory.state = "chase"
		return { move = "last_known", shoot = false }
	end

	if memory.state ~= "patrol" and now - memory.lastAlertAt < spec.loseSightSeconds then
		memory.state = "chase"
		return { move = "last_known", shoot = false }
	end

	memory.state = "patrol"
	return { move = "patrol", shoot = false }
end

return table.freeze(EnemyBrain)
