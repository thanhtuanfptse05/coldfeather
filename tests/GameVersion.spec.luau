--!strict
local GameVersion = require("../src/Shared/GameVersion")
local ContractVersion = require("../src/Shared/Contracts/Version")

return function(t)
	t.test("phiên bản game dạng x.y.z", function()
		t.ok(string.match(GameVersion, "^%d+%.%d+%.%d+$") ~= nil, GameVersion)
	end)

	t.test("phiên bản hợp đồng là số nguyên không âm", function()
		t.eq(type(ContractVersion.version), "number")
		t.ok(ContractVersion.version >= 0 and ContractVersion.version % 1 == 0)
	end)
end
