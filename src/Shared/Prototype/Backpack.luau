--!strict
-- Túi tạm dạng danh sách (CP1). Túi lưới ô thật là C1.2.
-- Mỗi ô chứa một món (ID đồ). Logic thuần, test được bằng Lune.

export type ValueLookup = (itemId: string) -> number

export type State = {
	capacity: number,
	items: { string },
}

local Backpack = {}

function Backpack.new(capacity: number): State
	return { capacity = capacity, items = {} }
end

function Backpack.isFull(state: State): boolean
	return #state.items >= state.capacity
end

function Backpack.add(state: State, itemId: string): boolean
	if Backpack.isFull(state) then
		return false
	end
	table.insert(state.items, itemId)
	return true
end

-- Bỏ một món có ID này (món nhặt sau cùng). Trả về false nếu không có.
function Backpack.removeOne(state: State, itemId: string): boolean
	for i = #state.items, 1, -1 do
		if state.items[i] == itemId then
			table.remove(state.items, i)
			return true
		end
	end
	return false
end

function Backpack.count(state: State, itemId: string): number
	local n = 0
	for _, id in state.items do
		if id == itemId then
			n += 1
		end
	end
	return n
end

function Backpack.totalValue(items: { string }, valueOf: ValueLookup): number
	local total = 0
	for _, id in items do
		total += valueOf(id)
	end
	return total
end

-- Lấy hết đồ ra (khi kết thúc trận), túi về rỗng.
function Backpack.takeAll(state: State): { string }
	local items = state.items
	state.items = {}
	return items
end

return table.freeze(Backpack)
