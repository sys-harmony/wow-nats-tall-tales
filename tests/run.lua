-- Runs tests/harness.lua once per client language, each in its own Lua 5.1 process
-- (WoW: Forever embeds Lua 5.1, so the tests run on the same language version).
--   lua5.1 tests/run.lua           all 10 client languages
--   lua5.1 tests/run.lua frFR      one language, with the full log
local LOCALES = { "enUS", "frFR", "deDE", "esES", "esMX", "itIT", "ptBR", "ruRU", "koKR", "zhTW" }
local here = arg[0]:match("^(.*)[/\\]") or "."
local addonDir = here .. "/../NatsTallTales/"

local function readFile(path)
    local f = assert(io.open(path, "r"))
    local text = f:read("*a")
    f:close()
    return text
end

-- Child: one language, in a fresh Lua state. The harness prints its log.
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
    local ok, err = pcall(dofile, here .. "/harness.lua")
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
