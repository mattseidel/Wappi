-- The tests were written for Wuber's founders, VIG marks and Helper: Core/Base.lua is loaded with those.
local rows = {
	{ [==[W.CREATOR = { ["albóndiga depollo"] = true }]==], [==[W.CREATOR = { ["anita lift"] = true, ["farra way"] = true, ["hayley cab"] = true, ["wuber rocks"] = true }]==] },
	{ [==[W.SEED_FOUNDERS = { "Albóndiga Depollo" } -- = W.CREATOR, as names]==], [==[W.SEED_FOUNDERS = { "Anita Lift", "Farra Way", "Hayley Cab", "Wappi Rocks" } -- = W.CREATOR, as names]==] },
	{ [==[W.FOUNDER_RULESET = "US-PvP"]==], [==[W.FOUNDER_RULESET = "EU-PvE"]==] },
	{ [==[W.FOUNDER_SERVERS = { [6798] = true, [6800] = true, [6801] = true, [6922] = true, [6924] = true, [6926] = true,
	[6930] = true, [6932] = true, [6934] = true }]==], [==[W.FOUNDER_SERVERS = { [6841] = true, [6855] = true, [6937] = true, [6939] = true, [6941] = true, [6945] = true,
	[6947] = true, [6949] = true }]==] },
	{ [==[	["EU-PvE"] = {},]==], [==[	["EU-PvE"] = { "Summgolf Four", "Kane Blackdeath", "Craito Go", "Doc Porter", "Apotheker Deadhawk", "Rippsaw Lock", "Nakitu Mijasi", "Lunter Hugin", "Kage Oniyama", "Bungus Enjoyer", "Luna Soulshatter", "Twinkdeath Moansoul", "Morpheus Thul", "Zulmarx Manifesto", "Slovved Warlock", "Tyrine Arlesia", "Nestum Noir", "Drazhul Iceskull", "Assi Osborn", "Nekrissa Morthera", "Granz Bert", "Enzo Pirelli", "Winston Gravecourt", "Kyscha Velkrath", "Zeus Keinplan", "Lootwig Mcgreed", "Mikesch Schwarzmaler", "Barrie Cinque", "Lynara Pinias", "Vexia Forg" },]==] },
	{ [==[W.VIG_ON = false]==], [==[W.VIG_ON = true]==] },
	{ [==[W.HELPER_ON = false]==], [==[W.HELPER_ON = true]==] },
}
return function(path, text)
	if not text or not path:gsub("\\", "/"):find("Wappi/Core/Base%.lua$") then return text end
	-- an older release a test loads (Wuber's own, tests/lib/oldwappi.lua) has those already
	if not text:find("W.VIG_ON", 1, true) then return text end
	for _, row in ipairs(rows) do
		local a, b = text:find(row[1], 1, true)
		if not a then error("fork_fixture: Core/Base.lua no longer has: " .. row[1]) end
		text = text:sub(1, a - 1) .. row[2] .. text:sub(b + 1)
	end
	return text
end
