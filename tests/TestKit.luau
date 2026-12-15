--!strict
-- Bộ test tối giản cho Lune. Ví dụ trong một spec:
--   return function(t)
--       t.test("cộng", function()
--           t.eq(1 + 1, 2)
--       end)
--   end

local TestKit = {}

export type T = {
	test: (name: string, fn: () -> ()) -> (),
	eq: (actual: any, expected: any, message: string?) -> (),
	ok: (value: any, message: string?) -> (),
}

local function describe(value: any): string
	if type(value) == "string" then
		return string.format("%q", value)
	end
	return tostring(value)
end

function TestKit.runSpec(file: string, spec: (T) -> ()): { total: number, failed: number }
	local total, failed = 0, 0
	print(`\n{file}`)

	local t: T
	t = {
		test = function(name: string, fn: () -> ())
			total += 1
			local ok, err = pcall(fn)
			if ok then
				print(`  ✓ {name}`)
			else
				failed += 1
				print(`  ✗ {name}\n      {err}`)
			end
		end,
		eq = function(actual: any, expected: any, message: string?)
			if actual ~= expected then
				error(`{message or "khác nhau"}: nhận {describe(actual)}, cần {describe(expected)}`, 2)
			end
		end,
		ok = function(value: any, message: string?)
			if not value then
				error(message or "giá trị phải đúng", 2)
			end
		end,
	}

	spec(t)
	return { total = total, failed = failed }
end

return TestKit
