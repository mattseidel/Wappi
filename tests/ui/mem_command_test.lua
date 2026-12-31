-- Tests of /wappi mem (UI.Commands): prints Wappi's own memory usage cleanly in KB or MB.
-- Loaded by tests/run.lua with its helper table T.
local T = ...
local test, eq, ok = T.test, T.eq, T.ok

local function printedSince(r, startIdx)
	local out = {}
	for i = startIdx + 1, #r.chatLines do
		out[#out + 1] = r.chatLines[i]
	end
	return table.concat(out, "\n")
end

test("mem_command: /wappi mem calls UpdateAddOnMemoryUsage and GetAddOnMemoryUsage('Wappi') and formats MB", function()
	local w = T.newWorld()
	local r = T.rider(w, T.TESTCHAR)
	T.settle(w)
	local updated, asked = 0, nil
	r.env.UpdateAddOnMemoryUsage = function() updated = updated + 1 end
	r.env.GetAddOnMemoryUsage = function(name)
		asked = name
		return 1536.2
	end
	local before = #r.chatLines
	r:slash("/wappi mem")
	eq(updated, 1, "UpdateAddOnMemoryUsage called once")
	eq(asked, "Wappi", "GetAddOnMemoryUsage called for Wappi")
	local msg = printedSince(r, before)
	ok(msg:find("1%.50 MB", 1, false), "shows MB: " .. tostring(msg))
	ok(msg:find("1536 KB", 1, false), "shows KB: " .. tostring(msg))
	eq(#w.errors, 0, "no Lua errors: " .. table.concat(w.errors, "; "))
	T.clean(w)
end)

test("mem_command: /wappi mem formats values below 1024 KB cleanly", function()
	local w = T.newWorld()
	local r = T.rider(w, T.TESTCHAR)
	T.settle(w)
	r.env.UpdateAddOnMemoryUsage = function() end
	r.env.GetAddOnMemoryUsage = function() return 412.6 end
	local before = #r.chatLines
	r:slash("/wappi mem")
	local msg = printedSince(r, before)
	ok(msg:find("413 KB", 1, false), "shows rounded KB: " .. tostring(msg))
	ok(not msg:find("MB", 1, true), "does not show MB under 1024 KB: " .. tostring(msg))
	eq(#w.errors, 0, "no Lua errors: " .. table.concat(w.errors, "; "))
	T.clean(w)
end)

test("mem_command: /wappi mem handles missing or bad memory API safely", function()
	local w = T.newWorld()
	local r = T.rider(w, T.TESTCHAR)
	T.settle(w)
	r.env.GetAddOnMemoryUsage = false
	local before = #r.chatLines
	r:slash("/wappi mem")
	local msg = printedSince(r, before)
	ok(msg:find("Memory usage isn't available", 1, true), "reports unavailable when API missing: " .. tostring(msg))
	r.env.GetAddOnMemoryUsage = function() return -5 end
	before = #r.chatLines
	r:slash("/wappi mem")
	msg = printedSince(r, before)
	ok(msg:find("Memory usage isn't available", 1, true), "reports unavailable when value negative: " .. tostring(msg))
	eq(#w.errors, 0, "no Lua errors: " .. table.concat(w.errors, "; "))
	T.clean(w)
end)

test("mem_command: /wappi mem works with default harness stubs", function()
	local w = T.newWorld()
	local r = T.rider(w, T.TESTCHAR)
	T.settle(w)
	local before = #r.chatLines
	r:slash("/wappi mem")
	local msg = printedSince(r, before)
	ok(msg:find("Wappi memory:", 1, true), "prints memory line: " .. tostring(msg))
	eq(#w.errors, 0, "no Lua errors: " .. table.concat(w.errors, "; "))
	T.clean(w)
end)
