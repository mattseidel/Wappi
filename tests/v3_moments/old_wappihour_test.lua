-- Cases taken out of tests/wappihour/wappihour_test.lua when version 3 was split up: they look at the screens of the part "moments" and nothing else,
-- so that part may change them with its screen. A case for a bug players had goes only when a new test catches the same bug.
local T = ...
local test, eq, ok = T.test, T.eq, T.ok

local function setRealmClock(c, h, m, srvTime, pcTime)
	c.env.GetGameTime = function() return h, m end
	if srvTime ~= nil then c.env.GetServerTime = function() return srvTime end end
	if pcTime ~= nil then c.env.time = function() return pcTime end end
end

local function makeDriver(w, name, opts)
	opts = opts or {}
	local d = T.driver(w, name or "Lock One", { price = opts.price or 10000, dest = opts.dest or "Undercity" })
	T.settle(w)
	d.W.Char().price = opts.price or 10000
	if opts.dest then d.W.Char().dest = opts.dest end
	if d.W.Driver and d.W.Driver.SetOnline then d.W.Driver.SetOnline(true) end
	w:advance(1)
	return d
end

local function makeRider(w, name)
	local r = T.rider(w, name or "Pip Rider")
	T.settle(w)
	return r
end

test("wappihour: CFG field 2/17, skewed-PC advertSrvAt waiver, BallerTipFor raw unwrap, and badge guards", function()
	local w = T.newWorld()
	local d = makeDriver(w, "Cfg Driver", { price = 10000, dest = "Undercity" })
	local r = makeRider(w, "Cfg Rider")
	local W, DR = d.W, d.W.Drive
	local srv1620 = 1797783600 -- 16:20:00 UTC
	local skew = 21600 -- +6h PC clock skew
	setRealmClock(d, 16, 25, srv1620 + 300, srv1620 + 300 + skew)

	-- CFG field 2 keeps 10000 while field 17 is "1"
	local sentCfg
	local origSend = DR.Send
	DR.Send = function(kind, ...)
		if kind == "CFG" then sentCfg = { ... } end
		return origSend(kind, ...)
	end
	DR.WappiHourJoinToday()
	ok(sentCfg ~= nil, "CFG sent on join")
	eq(sentCfg[2], 10000, "CFG field 2 never mutated to 6700")
	eq(sentCfg[17], "1", "CFG field 17 = '1' when active")
	DR.Send = origSend

	-- Post after 16:20 respects normal 900s gap even with skewed PC clock
	W.db.advertAt = (srv1620 + 60) + skew
	W.net.advertNow = nil
	W.Char().wappiHourAdvertDay = 0
	ok(W.AdvertWait() > 600, "post after 16:20 respects normal 900s gap")

	-- BallerTipFor unwraps rv.raw
	eq(r.W.BallerTipFor({ raw = { wappiHour = true } }), 25000, "BallerTipFor unwraps rv.raw")
	eq(r.W.BallerTipFor({ raw = { wappiHour = false } }), 50000, "BallerTipFor normal rv.raw = 50000")

	-- MilestoneIcon resolves both new badges; unpaid trip earns no rider badge
	eq(r.W.UI.MilestoneIcon("wappihour_rider"), "ms_wappihour_ride", "rider milestone icon resolves")
	eq(d.W.UI.MilestoneIcon("wappihour_driver"), "ms_wappihour_drive", "driver milestone icon resolves")
	r.W.db.milestones = {}
	r.W.AddTrip({ id = "uwh001", at = srv1620 + 300, driver = "Cfg Driver", driverKey = d.W.myKey, dest = "Undercity", price = 6700, unpaid = true, wappiHour = true })
	r.W.CheckMilestones()
	eq(r.W.db.milestones["wappihour_rider"], nil, "unpaid trip does not earn wappihour_rider")

	-- Non-app whisper DR.Request locks c.wappiHour and c.agreedPrice across 17:20
	local cReq = DR.Request("Whisper Rider", "whisper", "WTB summon")
	eq(cReq.wappiHour, true, "DR.Request locks wappiHour")
	eq(cReq.agreedPrice, 6700, "DR.Request locks agreedPrice 6700")
	setRealmClock(d, 17, 25, srv1620 + 3900, srv1620 + 3900 + skew)
	eq(DR.AgreedPrice(cReq), 6700, "non-app ride stays locked at 6700 past 17:20")

	T.clean(w)
end)
