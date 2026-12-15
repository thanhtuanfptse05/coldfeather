--!strict
-- Chạy mọi file tests/*.spec.luau bằng Lune: `lune run tests/run`
-- Mỗi spec trả về một hàm nhận `t` (xem tests/TestKit.luau).

local fs = require("@lune/fs")
local process = require("@lune/process")

local TestKit = require("./TestKit")

local files = {}
for _, name in fs.readDir("tests") do
	if string.match(name, "%.spec%.luau$") then
		table.insert(files, name)
	end
end
table.sort(files)

local total, failed = 0, 0
for _, file in files do
	local spec = require(`./{string.gsub(file, "%.luau$", "")}`) :: (any) -> ()
	local result = TestKit.runSpec(file, spec)
	total += result.total
	failed += result.failed
end

print(`\n{total - failed}/{total} test đạt, {failed} test lỗi, {#files} file`)
if failed > 0 or total == 0 then
	process.exit(1)
end
