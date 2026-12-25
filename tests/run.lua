-- Runs the test scenarios once per client language, each language in its own Lua 5.1
-- process (WoW: Forever embeds Lua 5.1, so the tests run on the same language version).
-- tests/harness.lua is the fake client; tests/scenarios/ holds the scenarios, which run
-- in the order below, in one game: each one starts where the one before left off.
--   lua5.1 tests/run.lua           all 10 client languages
--   lua5.1 tests/run.lua frFR      one language, with the full log
local LOCALES = { "enUS", "frFR", "deDE", "esES", "esMX", "itIT", "ptBR", "ruRU", "koKR", "zhTW" }
local SCENARIOS = {
    "01_login", "02_trackers", "03_banners", "04_nat_speaks", "05_journal", "06_minimap_and_tooltip",
    "07_tales_from_0_5_0", "08_milestones", "09_guild_news", "10_asides", "11_statistics_and_debug",
    "12_secrets", "13_game_statistics", "14_every_tale", "15_full_names",
}
local here = arg[0]:match("^(.*)[/\\]") or "."
local addonDir = here .. "/../NatsTallTales/"

local function readFile(path)
    local f = assert(io.open(path, "r"))
    local text = f:read("*a")
    f:close()
    return text
end

-- Child: one language, in a fresh Lua state. The scenarios print the log.
if arg[1] == "--child" then
    local toc = {}
    for line in io.lines(addonDir .. "NatsTallTales.toc") do
        line = line:match("^%s*(.-)%s*$")
        if line ~= "" and line:sub(1, 1) ~= "#" then toc[#toc + 1] = line end
    end
    -- The frame type Nat.xml declares for Nat's talking head (the harness cannot read XML).
    local natXml = readFile(addonDir .. "Nat.xml")
    ADDON_DIR = addonDir
    LOCALE_UNDER_TEST = arg[2]
    NAT_FRAME_TYPE = natXml:match('<(%w+)%s+name="NatsTallTalesNatFrame"') or ""
    TOC_FILES = toc
    local ok, err = pcall(function()
        local T = dofile(here .. "/harness.lua")
        for _, name in ipairs(SCENARIOS) do
            assert(loadfile(here .. "/scenarios/" .. name .. ".lua"))(T)
        end
        print(T.failures == 0 and "ALL CHECKS PASSED" or (T.failures .. " FAILURE(S)"))
    end)
    if not ok then print("LUA ERROR: " .. tostring(err)) end
    return
end

-- Parent: runs each language as a child and reads its log.
local lua = arg[-1] or "lua5.1"
local function run(locale, verbose)
    local cmd = ('"%s" "%s" --child %s 2>&1'):format(lua, arg[0], locale)
    local h = assert(io.popen(cmd))
    local lines = {}
    for line in h:read("*a"):gmatch("[^\n]+") do lines[#lines + 1] = line end
    h:close()
    local passed = lines[#lines] == "ALL CHECKS PASSED"
    if verbose then
        for _, line in ipairs(lines) do
            if not (line:find("^CHAT") or line:find("^SAY") or line:find("^ADDON")) then print(line) end
        end
    else
        local problems = {}
        for _, line in ipairs(lines) do
            if line:find("FAIL") or line:find("LUA ERROR") then problems[#problems + 1] = "  " .. line end
        end
        print(locale .. ": " .. (passed and "ok" or "FAILED") .. (#problems > 0 and ("\n" .. table.concat(problems, "\n")) or ""))
        -- On GitHub, failures also become annotations, readable without access to the log.
        if os.getenv("GITHUB_ACTIONS") == "true" and not passed then
            if #problems == 0 then problems[1] = lines[#lines] or "no output" end
            for _, problem in ipairs(problems) do
                print(("::error title=Smoke tests (%s)::%s"):format(locale, (problem:gsub("^%s+", ""))))
            end
        end
    end
    return passed
end

local allPassed = true
if arg[1] then
    allPassed = run(arg[1], true)
else
    for _, locale in ipairs(LOCALES) do
        if not run(locale, false) then allPassed = false end
    end
end
os.exit(allPassed and 0 or 1)
