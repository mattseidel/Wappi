-- Cases taken out of tests/mutation/b10_minimap_mini_relay_guards_test.lua when version 3 was split up: they look at the screens of the part "mini" and nothing else,
-- so that part may change them with its screen. A case for a bug players had goes only when a new test catches the same bug.
local T = ...
local H, test, eq, ok = T.H, T.test, T.eq, T.ok

-- guards Wappi/UI/Driver/Mini.lua:302 (return -> nil: mapShown returns nil when WorldMapFrame shown)
-- guards Wappi/UI/Driver/Mini.lua:307 (if mapShown() then return nil end)
-- guards Wappi/UI/Driver/Mini.lua:634 (cmp ==->~=: WorldMapFrame OnShow/OnHide hooks not attached)
-- guards Wappi/UI/Driver/Mini.lua:635 (drop statement: hookedMap = true)
test("mutation b10 mini: WappiDriveMini hides on WorldMapFrame Show and returns on Hide", function()
	local w = T.newWorld()
	local lead = T.driver(w, T.BOB, { spot = "Orgrimmar" })
	local d = T.driver(w, T.ANITA, { spot = "Orgrimmar" })
	T.settle(w)
	T.goOnline(lead)
	lead.W.Drive.OfferCrew(T.ANITA)
	w:advance(2)
	d.W.Drive.AnswerOffer(lead.W.myKey, true)
	w:group({ T.BOB, T.ANITA })
	w:advance(2)
	d.W.UI.Toggle(false)
	w:advance(2)

	local mini = d.env.WappiDriveMini
	local wm = d.env.WorldMapFrame
	ok(mini and mini:IsShown(), "WappiDriveMini shown before WorldMapFrame opens")
	ok(wm ~= nil, "WorldMapFrame exists")

	wm:Show()
	ok(not mini:IsShown(), "WappiDriveMini hides immediately when WorldMapFrame:Show() runs")
	wm:Hide()
	ok(mini:IsShown(), "WappiDriveMini returns immediately when WorldMapFrame:Hide() runs")
	T.clean(w)
end)
