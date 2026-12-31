-- Version 3: every /wappi command answers as in 2.9: the words it prints, what it switches, the page it opens. Loaded by tests/run.lua.
local T = ...
local test, eq, ok, H = T.test, T.eq, T.ok, T.H

local function start(make, who)
	local w = T.newWorld()
	local c = make(w, who)
	T.settle(w)
	local W = c.W
	local said, real = {}, W.Print
	W.Print = function(text, ...) said[#said + 1] = tostring(text) return real(text, ...) end
	-- what one command prints (joined by " / "), the colour codes taken out
	local function run(line)
		for i = #said, 1, -1 do said[i] = nil end
		c:slash(line)
		return (table.concat(said, " / "):gsub("|cff%x%x%x%x%x%x", ""):gsub("|r", ""))
	end
	return w, c, W, W.UI, run
end

local function answers(run, list)
	for _, e in ipairs(list) do
		local got = run(e[1])
		if e.part then ok(got:find(e[2], 1, true), e[1] .. ": " .. got) else eq(got, e[2], e[1]) end
	end
end

test("v3 commands: the switches say what they are now, and change nothing else", function()
	local w, _, W, _, run = start(T.rider)
	answers(run, {
		{ "/wappi map", "Drivers on the world map: off." }, { "/wappi map", "Drivers on the world map: on." },
		{ "/wappi minimap", "Minimap button: off." }, { "/wappi minimap", "Minimap button: on." },
		{ "/wappi updates", "Update notes: on." }, { "/wappi updates off", "Update notes: off." }, { "/wappi updates on", "Update notes: on." },
		{ "/wappi fx off", "Effects: off." }, { "/wappi fx light", "Effects: light." }, { "/wappi fx", "Effects: light." },
		{ "/wappi fx on", "Effects: full." }, { "/wappi fx full", "Effects: full." }, { "/wappi fx much", "Use /wappi fx off, light or on." },
		{ "/wappi advanced", "Advanced mode: off." }, { "/wappi advanced", "Advanced mode: on." },
		{ "/wappi theme cb on", "Colourblind colours: on." }, { "/wappi theme cb off", "Colourblind colours: off." },
		{ "/wappi theme particles low", "Particles: low." }, { "/wappi theme particles", "Particles: low (use off, low, medium, or high)." },
		{ "/wappi theme list", "Theme: ", part = true }, { "/wappi theme list", "Skins: ", part = true },
		{ "/wappi theme nothing", "Use /wappi theme <id|list|test|setup|cb on|off|particles off|low|medium|high>." },
		{ "/wappi xmas on", "Christmas hat preview: on." }, { "/wappi xmas off", "Christmas hat preview: off." },
	})
	eq(W.db.fx, "full") eq(W.db.mapPins, true)
	W.UI.Toggle(true)
	w:advance(3)
	eq(run("/wappi tips"), "", "a tip shows: nothing to say") -- (3.0.0: a tip comes only when it is asked for: there is nothing to turn off)
	eq(H.visible(W.Mod("UI.Tips").Card()), true, "it is there")
	T.clean(w)
end)

test("v3 commands: price, ping, status, mem, test and why", function()
	local w, _, W, _, run = start(T.rider)
	W.Char().price = 10000
	w:advance(60) -- (the login's own question to the drivers is over)
	answers(run, {
		{ "/wappi price", "Your price is " .. W.Money(10000) .. ". Change it with /wappi price 2g." },
		{ "/wappi price abc", "That isn't a price. Try /wappi price 1g or /wappi price 1g 50s." },
		{ "/wappi price 1c", "The lowest fare on Wappi is " .. W.Money(W.MIN_PRICE) .. ". A driver's time is worth it." },
		{ "/wappi price 99999g", "The highest fare on Wappi is " .. W.Money(99999999) .. "." },
		{ "/wappi price 1g 60s", "Your price is now " .. W.Money(16000) .. "." },
		{ "/wappi ping", "Drivers have been asked to check in." },
		{ "/wappi ping", " s before asking again.", part = true },
		{ "/wappi status", "version " .. W.VERSION .. ".", part = true }, { "/wappi status", "Driving: offline.", part = true },
		{ "/wappi status", "Messages: ", part = true },
		{ "/wappi mem", "emory", part = true },
		{ "/wappi test", "checks", part = true },
	})
	eq(W.Char().price, 16000)
	local why = run("/wappi why")
	ok(why == "Nothing is hidden right now." or why:find("^Hidden right now, and why: / "), "why: " .. why)
	T.clean(w)
end)

test("v3 commands: the sheets, the pages, a place, and words that are none", function()
	local w, _, W, UI, run = start(T.rider)
	local shown, real = {}, UI.Show
	UI.Show = function(screen, what, ...) shown[#shown + 1] = screen .. " " .. tostring(what) return real(screen, what, ...) end
	eq(run("/wappi"), "") ok(UI.IsShown(), "/wappi opens it")
	eq(run("/ride"), "") w:advance(2) ok(not UI.IsShown(), "/ride closes it")
	for _, line in ipairs({ "/wappi help", "/wappi settings", "/wappi options" }) do
		shown = {}
		run(line)
		eq(shown[1], "settings nil", line)
	end
	shown = {}
	run("/wappi ratchet") eq(shown[1], "place Ratchet")
	shown = {}
	run("/ride take me to booty bay") eq(shown[1], "place Booty Bay")
	shown = {}
	run("/wappi tanaris") eq(shown[1], "book nil", "a zone: Where to?")
	shown = {}
	run("/wappi blah blah") eq(shown[1], "book nil", "no place: Where to? with the words in it")
	eq(W.ride, nil, "nothing was asked for")
	run("/wappi bug") ok(UI.Bug.Shown(), "bug")
	run("/wappi improve") ok(UI.Bug.ImproveShown(), "improve")
	eq(run("/wappi improve clear"), "Cleared the unsure-requests list.")
	run("/wappi netreport") ok(UI.Bug.NetReportShown(), "netreport")
	run("/wappi theme setup") ok(UI.QuickSetup.IsShown(), "theme setup")
	eq(#w.errors, 0, tostring(w.errors[1])) eq(W.lastError, nil)
	T.clean(w)
end)

test("v3 commands: driving: on, off and the words that go to the driver's own commands", function()
	local w, _, W, UI, run = start(T.driver, T.ANITA)
	run("/wappi drive on") w:advance(1)
	ok(W.DriverBeacon(), "on: riders can see her")
	run("/wappi drive off") w:advance(1)
	ok(not W.DriverBeacon(), "off")
	local got, real = nil, W.Drive.Command
	W.Drive.Command = function(rest) got = rest return real(rest) end
	run("/wappi drive list") eq(got, "list")
	run("/wappi drive") w:advance(1)
	ok(UI.IsShown() and UI.state.tab == "Drive", "alone it opens Drive")
	T.clean(w)
end)

test("v3 commands: a part that did not load is told, never an error", function()
	local w, _, W, UI, run = start(T.rider)
	local bug, setup, picker = UI.Bug, UI.QuickSetup, UI.ThemePicker
	UI.Bug, UI.QuickSetup, UI.ThemePicker = nil, nil, nil
	answers(run, {
		{ "/wappi bug", "The bug report isn't loaded. Restart the game to finish updating Wappi." },
		{ "/wappi improve", "The bug report isn't loaded. Restart the game to finish updating Wappi." },
		{ "/wappi netreport", "The bug report isn't loaded. Restart the game to finish updating Wappi." },
		{ "/wappi theme setup", "Quick setup isn't loaded. Restart the game to finish updating Wappi." },
		{ "/wappi theme test", "Theme preview isn't loaded. Restart the game to finish updating Wappi." },
	})
	UI.Bug, UI.QuickSetup, UI.ThemePicker = bug, setup, picker
	eq(#w.errors, 0, tostring(w.errors[1])) eq(W.lastError, nil)
	T.clean(w)
end)
