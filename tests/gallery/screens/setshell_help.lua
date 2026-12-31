-- Help, "How Wappi finds drivers" (UI.Settings.Panel).
return {
	id = "setshell_help", title = "Help: how Wappi finds drivers", side = "settings",
	files = { "UI/Settings/Panel.lua" },
	data = function(g)
		g.W.SetAdvanced(g.view == "unfolded")
		g.env.WappiHelperData = {} -- (the row "Got an idea?" is there where the Helper runs)
	end, -- (the simple window is never wide)
	open = function(g)
		if g.data == "settings" then g.UI.OpenSettings() g.wait(1) end
		g.UI.OpenHelp(g.data or "home", g.data)
	end,
	frame = function(g) return g.UI.settings.help.panel end,
	words = { folded = 130, unfolded = 260 }, -- (a page to read)
	states = {
		{ id = "first", shows = { "How Wappi finds drivers" } },
		{ id = "settings", title = "opened from Settings", data = "settings", shows = { "How Wappi finds drivers" } },
		{ id = "address", title = "at the address", data = "address", shows = { "Where to get Wappi" } },
		{ id = "end", title = "its end", after = function(g) g.UI.ScrollHelp(-99) g.wait(2) end, shows = { "Send feedback" } },
	},
	allow = {
		-- (it scrolls: whatever stands at its edge is cut there, in one language or another)
		{ kind = "clipped", state = "first,settings,address,end", reason = "it crosses an edge of the page, which scrolls", words = {
			"How Wappi works", "Replay", "Send feedback", "Five short tips: find a driver, pay, sell summons.",
			"You see every open driver on your realm who uses Wappi.",
			"Whispers are the backup, so a driver may show a few seconds late. A driver's price comes only from that driver's own character.",
			"Drivers: Wappi adds the [Wappi] tag to your advert for you. Other players' Wappi reads it.",
			"You only see drivers on your own server type.",
			"World map: best with the free OpenMap addon.",
			"Nobody there? Click Ping drivers, or Tell me when a driver opens.",
			"Wappi answers riders and thanks your driver for you. Settings can turn both off.",
			"Where to get Wappi",
			"To stop the note that says a newer Wappi is out, type /wappi updates off.",
			"Got an idea?",
			"Tell us what would make Wappi better.",
		} },
	},
}
