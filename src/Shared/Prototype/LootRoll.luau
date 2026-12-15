--!strict
-- Rút đồ ngẫu nhiên theo bảng rơi đồ. Logic thuần: hàm ngẫu nhiên truyền vào để test được.

-- randomInt(min, max) trả số nguyên trong [min, max].
export type RandomInt = (min: number, max: number) -> number

export type LootEntry = { itemId: string, weight: number }
export type LootTable = {
	minItems: number,
	maxItems: number,
	entries: { LootEntry },
}

local LootRoll = {}

function LootRoll.totalWeight(lootTable: LootTable): number
	local total = 0
	for _, entry in lootTable.entries do
		total += math.max(0, entry.weight)
	end
	return total
end

-- Chọn một món theo trọng số.
function LootRoll.pick(lootTable: LootTable, randomInt: RandomInt): string?
	local total = LootRoll.totalWeight(lootTable)
	if total <= 0 then
		return nil
	end
	local roll = randomInt(1, total)
	for _, entry in lootTable.entries do
		local weight = math.max(0, entry.weight)
		if roll <= weight then
			return entry.itemId
		end
		roll -= weight
	end
	return nil
end

-- Rút một lượt: từ minItems đến maxItems món.
function LootRoll.roll(lootTable: LootTable, randomInt: RandomInt): { string }
	local count = randomInt(lootTable.minItems, lootTable.maxItems)
	local items: { string } = {}
	for _ = 1, count do
		local itemId = LootRoll.pick(lootTable, randomInt)
		if itemId then
			table.insert(items, itemId)
		end
	end
	return items
end

return table.freeze(LootRoll)
