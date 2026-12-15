--!strict
-- Ghi log có tiền tố chung để dễ lọc trong Output.

local Log = {}

local PREFIX = "[Coldfeather]"

local function join(...: any): string
	local parts = table.create(select("#", ...))
	for i = 1, select("#", ...) do
		parts[i] = tostring((select(i, ...)))
	end
	return table.concat(parts, " ")
end

function Log.info(...: any)
	print(PREFIX, join(...))
end

function Log.warn(...: any)
	warn(PREFIX, join(...))
end

-- Báo lỗi màu đỏ trong Output nhưng không dừng luồng đang chạy.
function Log.error(...: any)
	local message = `{PREFIX} {join(...)}`
	task.spawn(error, message, 0)
end

return Log
