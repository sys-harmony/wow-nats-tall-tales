// Runs tests/harness.lua in a Lua VM (fengari), once per client language.
//   node tests/run.js           all 8 languages
//   node tests/run.js frFR      one language, with the full log
// Needs: cd tests && npm install   (installs fengari, once)
const path = require('path');
const fs = require('fs');
const { lua, lauxlib, lualib, to_luastring } = require('fengari');

const addonDir = path.resolve(__dirname, '..', 'NatsTallTales') + '/';
const harness = path.join(__dirname, 'harness.lua');
const toc = fs.readFileSync(path.join(addonDir, 'NatsTallTales.toc'), 'utf8')
    .split(/\r?\n/).map(l => l.trim()).filter(l => l && !l.startsWith('#'));
const LOCALES = ['enUS', 'frFR', 'deDE', 'esES', 'esMX', 'ptBR', 'ruRU', 'koKR', 'zhTW'];

function run(locale, verbose) {
    const lines = [];
    const L = lauxlib.luaL_newstate();
    lualib.luaL_openlibs(L);
    // Collect print output instead of writing it straight away.
    lua.lua_pushjsfunction(L, (state) => {
        const n = lua.lua_gettop(state);
        const parts = [];
        for (let i = 1; i <= n; i++) parts.push(lauxlib.luaL_tolstring(state, i) && lua.lua_tojsstring(state, -1));
        lines.push(parts.join('\t'));
        return 0;
    });
    lua.lua_setglobal(L, to_luastring('print'));
    // The frame type Nat.xml declares for Nat's talking head (the harness cannot read XML).
    const natXml = fs.readFileSync(path.join(addonDir, 'Nat.xml'), 'utf8');
    const natType = (natXml.match(/<(\w+)\s+name="NatsTallTalesNatFrame"/) || [])[1] || '';
    const setup = `ADDON_DIR = ${JSON.stringify(addonDir)}; LOCALE_UNDER_TEST = "${locale}"; ` +
        `NAT_FRAME_TYPE = ${JSON.stringify(natType)}; ` +
        `TOC_FILES = {${toc.map(l => JSON.stringify(l)).join(',')}}`;
    lauxlib.luaL_dostring(L, to_luastring(setup));
    if (lauxlib.luaL_dofile(L, to_luastring(harness)) !== 0) {
        lines.push('LUA ERROR: ' + lua.lua_tojsstring(L, -1));
    }
    const passed = lines.length > 0 && lines[lines.length - 1] === 'ALL CHECKS PASSED';
    if (verbose) {
        console.log(lines.filter(l => !/^(CHAT|SAY|ADDON)/.test(l)).join('\n'));
    } else {
        const problems = lines.filter(l => /FAIL|LUA ERROR/.test(l));
        console.log(`${locale}: ${passed ? 'ok' : 'FAILED'}` + (problems.length ? '\n  ' + problems.join('\n  ') : ''));
    }
    return passed;
}

const only = process.argv[2];
const results = only ? [run(only, true)] : LOCALES.map(loc => run(loc, false));
process.exit(results.every(Boolean) ? 0 : 1);
