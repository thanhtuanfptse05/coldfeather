--!strict
-- Nạp mọi ModuleScript trong một thư mục (Services hoặc Controllers).
-- Muốn thêm Service/Controller mới: chỉ cần đặt file vào đúng thư mục, không sửa file nào khác.
--
-- Mỗi module trả về một bảng, có thể có:
--   Init(self)  : chạy lần lượt, đồng bộ; dùng để chuẩn bị, không gọi module khác.
--   Start(self) : chạy sau khi mọi Init xong, mỗi module một luồng riêng.

local Log = require(script.Parent.Log)

export type Module = {
	Init: ((self: any) -> ())?,
	Start: ((self: any) -> ())?,
	[any]: any,
}

type Entry = {
	name: string,
	module: Module,
}

local Loader = {}

local function collect(folder: Instance): { ModuleScript }
	local found: { ModuleScript } = {}
	for _, child in folder:GetDescendants() do
		if child:IsA("ModuleScript") then
			table.insert(found, child)
		end
	end
	table.sort(found, function(a, b)
		return a:GetFullName() < b:GetFullName()
	end)
	return found
end

-- Nạp và khởi động mọi module trong folder. Trả về số module chạy được.
function Loader.run(folder: Instance): number
	local entries: { Entry } = {}

	for _, moduleScript in collect(folder) do
		local ok, result = pcall(require, moduleScript)
		if not ok then
			Log.error(`Không nạp được {moduleScript.Name}: {result}`)
		elseif typeof(result) ~= "table" then
			Log.error(`{moduleScript.Name} phải trả về một bảng, nhận được {typeof(result)}`)
		else
			table.insert(entries, { name = moduleScript.Name, module = result :: Module })
		end
	end

	local ready: { Entry } = {}
	for _, entry in entries do
		local init = entry.module.Init
		if init then
			local module = entry.module
			local ok, err = pcall(function()
				init(module)
				return true
			end)
			if ok then
				table.insert(ready, entry)
			else
				Log.error(`{entry.name}:Init lỗi: {err}`)
			end
		else
			table.insert(ready, entry)
		end
	end

	for _, entry in ready do
		local start = entry.module.Start
		if start then
			task.spawn(function()
				local module = entry.module
				local ok, err = pcall(function()
					start(module)
					return true
				end)
				if not ok then
					Log.error(`{entry.name}:Start lỗi: {err}`)
				end
			end)
		end
	end

	return #ready
end

return Loader
