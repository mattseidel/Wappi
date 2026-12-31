-- The /reload proof: every button of these screens, clicked in a Wappi whose new files the game did not load
-- (tests/lib/reload_clicks.lua, docs/RELOAD-PROOF.md).
local T = ...
dofile(T.dir .. "/lib/reload_clicks.lua")(T).tests("earnings", "earnings3", "earnings4", "settings1")
