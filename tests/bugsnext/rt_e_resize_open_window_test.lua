-- Red-team e: the game window or the UI scale shrinks while Wappi is open (Video options, Alt-Enter, a UI pack).
-- The window must still fit the screen so every button, the X above all, can be reached without closing and reopening.
local T = ...
local test, eq, ok = T.test, T.eq, T.ok

local function open(sw, sh)
	local w = T.newWorld()
	local r = T.rider(w, T.TESTCHAR, { spot = "Orgrimmar", screenW = sw, screenH = sh })
	T.settle(w)
	w:advance(5)
	r.W.UI.Toggle(true)
	w:advance(3)
	return w, r, r.W.UI
end

local function fitsScreen(r, UI)
	local win = r.env.WappiFrame
	local ue = r.env.UIParent:GetEffectiveScale()
	local h = (win:GetTop() - win:GetBottom()) * win:GetEffectiveScale() / ue
	local wd = (win:GetRight() - win:GetLeft()) * win:GetEffectiveScale() / ue
	local sh, sw = r.env.UIParent:GetHeight(), r.env.UIParent:GetWidth()
	return h <= sh and wd <= sw, ("window %.0fx%.0f on a screen of %.0fx%.0f"):format(wd, h, sw, sh)
end

test("rt e: the game window shrinks to 1280x720 while Wappi is open: the window shrinks to fit", function()
	local w, r, UI = open(1920, 1080)
	local fits, said = fitsScreen(r, UI)
	ok(fits, "control: it fits at 1920x1080: " .. said)
	local s0 = r.env.WappiFrame:GetScale()
	r.env.UIParent:SetSize(1280, 720)
	r:fire("DISPLAY_SIZE_CHANGED")
	r:fire("UI_SCALE_CHANGED")
	w:advance(3)
	ok(UI.IsShown(), "control: Wappi is still open")
	local want, have = UI.WantedScale(), r.env.WappiFrame:GetScale()
	ok(math.abs(have - want) < 0.001, ("Wappi's own rule is a window no bigger than the screen holds: scale %.2f, the screen holds %.2f"):format(have, want))
	T.clean(w)
end)
