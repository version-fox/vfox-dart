-- Copyright 2026 Han Li and contributors
--
-- Licensed under the Apache License, Version 2.0 (the "License");
-- you may not use this file except in compliance with the License.
-- You may obtain a copy of the License at
--
--   http://www.apache.org/licenses/LICENSE-2.0
--
-- Unless required by applicable law or agreed to in writing, software
-- distributed under the License is distributed on an "AS IS" BASIS,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the License for the specific language governing permissions and
-- limitations under the License.

-- Detect finds Dart SDKs already on the machine for `vfox link --detect dart`.
-- The test VM disables io.popen, so both the directory listings and the
-- `version` files are stubbed below; no real filesystem is touched.

local test = require("vfox.test")
local plugin = test.load()

if plugin.Detect == nil then
    -- An older vfox never loads hooks/detect.lua. The Test Plugin workflow
    -- pins a release that has `vfox link --detect`.
    print("SKIP: the Detect hook needs vfox 1.1.0 or later")
    return
end

local files = {}
local dirs = {}

local function norm(path)
    return (path or ""):gsub("\\", "/")
end

local function addSdk(home, version, binNames)
    local root = norm(home)
    files[root .. "/version"] = version .. "\n"
    dirs[root .. "/bin"] = binNames
    for _, name in ipairs(binNames) do
        files[root .. "/bin/" .. name] = ""
    end
    -- List the home in its parent, the parent in the one above, and so on.
    local parent, base = root:match("^(.*)/([^/]+)$")
    while parent and parent ~= "" do
        dirs[parent] = dirs[parent] or {}
        local seen = false
        for _, child in ipairs(dirs[parent]) do
            if child == base then
                seen = true
            end
        end
        if not seen then
            table.insert(dirs[parent], base)
        end
        parent, base = parent:match("^(.*)/([^/]+)$")
    end
end

io.open = function(path, mode)
    if mode == "r" then
        local content = files[norm(path)]
        if content == nil then
            return nil
        end
        return {
            read = function()
                return content:match("^([^\r\n]*)")
            end,
            close = function()
                return true
            end,
        }
    end
    return nil
end

-- The directory that sh lists for `ls -1 "..."`: a backslash before \, ", $ or `
-- is dropped, and one of the last three without it would end the name or be
-- replaced, so nothing is listed.
local function listedBySh(command)
    local quoted = command:match('^ls %-1 "(.*)" 2>/dev/null$')
    if quoted == nil or quoted:gsub('\\[\\"$`]', ""):find('["$`]') then
        return nil
    end
    return (quoted:gsub('\\([\\"$`])', "%1"))
end

local seenCommands = {}
io.popen = function(command)
    seenCommands[#seenCommands + 1] = command
    local dir = listedBySh(command) or command:match('^dir /b "(.-)"')
    local names = (dir and dirs[norm(dir)]) or {}
    local index = 0
    return {
        lines = function()
            return function()
                index = index + 1
                return names[index]
            end
        end,
        close = function()
            return true
        end,
    }
end

local fakeEnv = {}
local realGetenv = os.getenv
os.getenv = function(name)
    local value = fakeEnv[name]
    if value ~= nil then
        return value
    end
    return realGetenv(name)
end

local function detect()
    local found = {}
    for _, item in ipairs(plugin:Detect({})) do
        assert(
            type(item.version) == "string"
                and item.version:match("^[A-Za-z0-9][A-Za-z0-9._+%-]*$")
                and item.version ~= "latest",
            "bad version " .. tostring(item.version)
        )
        assert(type(item.path) == "string" and item.path ~= "", "path missing")
        assert(type(item.note) == "string" and item.note ~= "", "note missing")
        found[item.version .. "\0" .. norm(item.path)] = true
    end
    return found
end

local function expect(found, version, path)
    assert(found[version .. "\0" .. norm(path)], "missing " .. version .. " at " .. path)
end

-- Linux: the active DART_SDK, a hand-unpacked SDK on PATH, Flutter's bundled
-- SDK (also on PATH), asdf and mise. A directory under VFOX_HOME, one with no
-- version file and one with no dart binary are all skipped.
files = {}
dirs = {}
addSdk("/fake/active", "3.13.0", { "dart" })
addSdk("/fake/manual", "3.12.0", { "dart" })
-- Flutter 3.35 still has its own version file and a dart launcher at the root.
addSdk("/fake/flutter", "3.35.7", { "dart", "flutter" })
addSdk("/fake/flutter/bin/cache/dart-sdk", "3.9.2", { "dart" })
addSdk("/fake/asdf/installs/dart/3.10.0", "3.10.0", { "dart" })
addSdk("/fake/mise/installs/dart/3.9.0", "3.9.0", { "dart" })
addSdk("/fake/.vfox/sdks/dart", "3.8.0", { "dart" })
files["/fake/broken/version"] = "3.7.0\n"
dirs["/fake/broken/bin"] = {}
dirs["/fake/noversion/bin"] = { "dart" }
dirs["/fake/asdf/installs/dart"] = { "3.10.0" }
dirs["/fake/mise/installs/dart"] = { "3.9.0" }

RUNTIME.osType = "linux"
fakeEnv = {
    DART_SDK = "/fake/active",
    DART_HOME = "/fake/broken",
    FLUTTER_HOME = "/fake/flutter",
    PATH = "/fake/manual/bin:/fake/flutter/bin:/fake/.vfox/sdks/dart/bin:/fake/noversion/bin:/fake/broken/bin:/usr/bin",
    ASDF_DATA_DIR = "/fake/asdf",
    MISE_DATA_DIR = "/fake/mise",
    VFOX_HOME = "/fake/.vfox",
}
local found = detect()
expect(found, "3.13.0", "/fake/active")
expect(found, "3.12.0", "/fake/manual")
expect(found, "3.9.2", "/fake/flutter/bin/cache/dart-sdk")
assert(found["3.35.7\0/fake/flutter"] == nil, "a Flutter version is not a Dart version")
expect(found, "3.10.0", "/fake/asdf/installs/dart/3.10.0")
expect(found, "3.9.0", "/fake/mise/installs/dart/3.9.0")
assert(found["3.8.0\0/fake/.vfox/sdks/dart"] == nil, "a vfox-managed SDK must not be reported")
assert(found["3.7.0\0/fake/broken"] == nil, "a directory without dart must not be reported")
for key in pairs(found) do
    assert(key:find("noversion", 1, true) == nil, "a directory without a version file must not be reported")
end
assert(seenCommands[1]:sub(1, 7) == 'ls -1 "', "linux must list directories with ls")

-- A path is a name, never shell syntax. sh reads two backslashes as one.
for _, name in ipairs({ "$tools", "$(none)", "`none`", 'the "new" one', "two\\\\slashes" }) do
    local data = "/fake/" .. name
    addSdk(data .. "/installs/dart/3.5.4", "3.5.4", { "dart" })
    fakeEnv = { PATH = "", DART_SDK = "", DART_HOME = "", FLUTTER_HOME = "", MISE_DATA_DIR = data }
    expect(detect(), "3.5.4", data .. "/installs/dart/3.5.4")
end

-- Either Dart variable can be the only hint that Flutter is installed.
for _, name in ipairs({ "DART_SDK", "DART_HOME" }) do
    fakeEnv = { PATH = "", DART_SDK = "", DART_HOME = "", FLUTTER_HOME = "" }
    fakeEnv[name] = "/fake/flutter/"
    local bundled = detect()
    expect(bundled, "3.9.2", "/fake/flutter/bin/cache/dart-sdk")
    assert(bundled["3.35.7\0/fake/flutter"] == nil)
end

-- Windows: dart.exe is required, a PATH entry in a scoop app is stripped of
-- its bin, and the Unix fixtures (bin/dart, no .exe) are not reported.
seenCommands = {}
RUNTIME.osType = "windows"
fakeEnv = {
    USERPROFILE = "C:\\fake\\home",
    DART_SDK = "C:\\fake\\active",
    PATH = "C:\\fake\\flutter\\bin;C:\\fake\\dart\\bin;C:\\fake\\scoop\\apps\\dart-sdk\\current\\bin;C:\\Windows",
    LOCALAPPDATA = "C:\\fake\\appdata",
    ASDF_DATA_DIR = "C:\\fake\\asdf",
    MISE_DATA_DIR = "C:\\fake\\mise",
}
addSdk("C:\\fake\\active", "3.6.0", { "dart.exe" })
addSdk("C:\\fake\\scoop\\apps\\dart-sdk\\current", "3.5.0", { "dart.exe" })
addSdk("C:\\fake\\appdata\\mise\\installs\\dart\\3.4.0", "3.4.0", { "dart.exe" })
dirs["C:/fake/appdata/mise/installs/dart"] = { "3.4.0" }
-- A Flutter release must not hide a standalone Dart SDK with the same version number.
addSdk("C:/fake/flutter", "3.10.5", { "dart.bat", "flutter.bat" })
addSdk("C:/fake/flutter/bin/cache/dart-sdk", "3.0.5", { "dart.exe" })
addSdk("C:/fake/dart", "3.10.5", { "dart.exe" })
local winFound = detect()
expect(winFound, "3.0.5", "C:/fake/flutter/bin/cache/dart-sdk")
expect(winFound, "3.10.5", "C:/fake/dart")
expect(winFound, "3.6.0", "C:\\fake\\active")
expect(winFound, "3.5.0", "C:\\fake\\scoop\\apps\\dart-sdk\\current")
expect(winFound, "3.4.0", "C:\\fake\\appdata\\mise\\installs\\dart\\3.4.0")
assert(winFound["3.13.0\0/fake/active"] == nil, "a Unix bin/dart is not a Windows SDK")
local sawDir = false
for _, command in ipairs(seenCommands) do
    if command:sub(1, 8) == 'dir /b "' then
        sawDir = true
    end
end
assert(sawDir, "windows must list directories with dir /b")

fakeEnv = { PATH = "", DART_SDK = "", DART_HOME = "C:\\fake\\flutter", FLUTTER_HOME = "" }
expect(detect(), "3.0.5", "C:/fake/flutter/bin/cache/dart-sdk")

-- Homebrew's flutter cask: the Dart of the Flutter in share/flutter of the prefix, also below
-- HOMEBREW_PREFIX, on Linux and on macOS.
local function brewSdk(osType, env, sdks)
    files = {}
    dirs = {}
    RUNTIME.osType = osType
    fakeEnv = {
        HOME = "/fake/home",
        PATH = "",
        DART_SDK = "",
        DART_HOME = "",
        FLUTTER_HOME = "",
        VFOX_HOME = "/fake/.vfox",
        HOMEBREW_PREFIX = "",
    }
    for name, value in pairs(env) do
        fakeEnv[name] = value
    end
    for home, version in pairs(sdks) do
        addSdk(home, version, { "dart" })
    end
    return detect()
end

local function brewDart(osType, env, sdks)
    local homes = {}
    for prefix, version in pairs(sdks) do
        homes[prefix .. "/share/flutter/bin/cache/dart-sdk"] = version
    end
    local result = brewSdk(osType, env, homes)
    for home, version in pairs(homes) do
        expect(result, version, home)
    end
end
brewDart("linux", { HOMEBREW_PREFIX = "/fake/brew/" }, {
    ["/home/linuxbrew/.linuxbrew"] = "3.14.0",
    ["/fake/home/.linuxbrew"] = "3.13.7",
    ["/fake/brew"] = "3.13.5",
})
brewDart("darwin", {}, { ["/opt/homebrew"] = "3.14.0", ["/usr/local"] = "3.13.7" })
-- Homebrew's formulae under every prefix: dart of the dart-lang tap and dart-sdk of homebrew-core,
-- linked from opt or only in the Cellar.
for _, case in ipairs({
    { "linux", {}, "/home/linuxbrew/.linuxbrew/opt/dart/libexec" },
    { "linux", {}, "/fake/home/.linuxbrew/opt/dart-sdk/libexec" },
    { "linux", { HOMEBREW_PREFIX = "/fake/brew" }, "/fake/brew/opt/dart-sdk/libexec" },
    { "darwin", {}, "/opt/homebrew/opt/dart-sdk/libexec" },
    { "darwin", {}, "/usr/local/opt/dart-sdk/libexec" },
}) do
    local result = brewSdk(case[1], case[2], { [case[3]] = "3.14.2" })
    expect(result, "3.14.2", case[3])
end
files = {}
dirs = {}
addSdk("/home/linuxbrew/.linuxbrew/Cellar/dart-sdk/3.14.1/libexec", "3.14.1", { "dart" })
dirs["/home/linuxbrew/.linuxbrew/Cellar/dart-sdk"] = { "3.14.1" }
RUNTIME.osType = "linux"
fakeEnv = {
    HOME = "/fake/home",
    PATH = "",
    DART_SDK = "",
    DART_HOME = "",
    FLUTTER_HOME = "",
    VFOX_HOME = "/fake/.vfox",
    HOMEBREW_PREFIX = "",
}
expect(detect(), "3.14.1", "/home/linuxbrew/.linuxbrew/Cellar/dart-sdk/3.14.1/libexec")
-- A version that Homebrew's dart formula has too stays reported from the formula.
files = {}
dirs = {}
addSdk("/opt/homebrew/opt/dart/libexec", "3.14.0", { "dart" })
addSdk("/opt/homebrew/share/flutter/bin/cache/dart-sdk", "3.14.0", { "dart" })
local both = detect()
expect(both, "3.14.0", "/opt/homebrew/opt/dart/libexec")
assert(
    both["3.14.0\0/opt/homebrew/share/flutter/bin/cache/dart-sdk"] == nil,
    "the cask's Dart must not take over a version of the formula"
)

-- Neither package manager needs to put Dart on PATH. Prefer the versioned
-- directory even when Scoop's current junction is listed first.
files = {}
dirs = {}
RUNTIME.osType = "windows"
fakeEnv = {
    HOME = "",
    USERPROFILE = "C:\\fake\\home",
    PATH = "C:\\Windows",
    DART_SDK = "",
    DART_HOME = "",
    FLUTTER_HOME = "",
    SCOOP = "",
    ChocolateyToolsLocation = "",
    SystemDrive = "C:",
    LOCALAPPDATA = "",
    ASDF_DATA_DIR = "",
    MISE_DATA_DIR = "",
}
local app = "C:/fake/home/scoop/apps/dart"
addSdk(app .. "/current", "3.14.4", { "dart.exe" })
addSdk(app .. "/3.14.4", "3.14.4", { "dart.exe" })
addSdk(app .. "/3.13.3", "3.13.3", { "dart.exe" })
addSdk("C:/tools/dart-sdk", "3.14.5", { "dart.exe" })
local packages = detect()
expect(packages, "3.14.4", app .. "/3.14.4")
expect(packages, "3.13.3", app .. "/3.13.3")
expect(packages, "3.14.5", "C:/tools/dart-sdk")
assert(not packages["3.14.4\0" .. app .. "/current"])

-- Scoop puts the moving junction on PATH ahead of the version directories.
fakeEnv.PATH = "C:\\fake\\home\\scoop\\apps\\dart\\current\\bin;C:\\Windows"
fakeEnv.SystemDrive = "E:"
addSdk("E:/tools/dart-sdk", "3.14.6", { "dart.exe" })
local onPath = detect()
expect(onPath, "3.14.4", app .. "/3.14.4")
assert(not onPath["3.14.4\0" .. app .. "/current"])
expect(onPath, "3.14.6", "E:/tools/dart-sdk")
assert(not onPath["3.14.5\0C:/tools/dart-sdk"])

fakeEnv.PATH = app .. "/current/bin\\"
local withSeparator = plugin:Detect({})[1]
assert(withSeparator.note == "found on PATH" and norm(withSeparator.path) == app .. "/3.14.4")

fakeEnv.PATH = "C:\\Windows"
fakeEnv.SCOOP = "D:\\My Apps\\"
fakeEnv.ChocolateyToolsLocation = "D:\\My Tools\\"
addSdk("D:/My Apps/apps/dart/current", "3.12.1", { "dart.exe" })
addSdk("D:/My Tools/dart-sdk", "3.12.2", { "dart.exe" })
local relocated = detect()
expect(relocated, "3.12.1", "D:/My Apps/apps/dart/current")
expect(relocated, "3.12.2", "D:/My Tools/dart-sdk")
assert(not relocated["3.14.5\0C:/tools/dart-sdk"])
assert(not relocated["3.14.6\0E:/tools/dart-sdk"])

-- Only follow a version directory that contains the same SDK.
fakeEnv.DART_SDK = "D:\\My Apps\\apps\\dart\\current\\"
addSdk("D:/My Apps/apps/dart/3.12.1", "3.11.0", { "dart.exe" })
expect(detect(), "3.12.1", "D:/My Apps/apps/dart/current")
addSdk("D:/My Apps/apps/dart/3.12.1", "3.12.1", { "dart.exe" })
expect(detect(), "3.12.1", "D:/My Apps/apps/dart/3.12.1")

-- Homebrew's opt/<formula> and mise's 3, 3.13 and latest lead to another version after an upgrade.
-- Each case has the moving folders first, as a listing or the environment has them.
local function pinned(osType, env, sdks, want)
    files = {}
    dirs = {}
    seenCommands = {}
    RUNTIME.osType = osType
    fakeEnv = {
        HOME = "/fake/home",
        USERPROFILE = "/fake/home",
        PATH = "",
        DART_SDK = "",
        DART_HOME = "",
        FLUTTER_HOME = "",
        VFOX_HOME = "/fake/.vfox",
        HOMEBREW_PREFIX = "",
        ASDF_DATA_DIR = "",
        MISE_DATA_DIR = "/fake/mise",
        XDG_DATA_HOME = "",
        LOCALAPPDATA = "",
        SCOOP = "",
        ProgramFiles = "",
        ChocolateyToolsLocation = "",
        SystemDrive = "C:",
    }
    for name, value in pairs(env) do
        fakeEnv[name] = value
    end
    for _, sdk in ipairs(sdks) do
        addSdk(sdk[1], sdk[2], { osType == "windows" and "dart.exe" or "dart" })
    end
    local got = {}
    for _, item in ipairs(plugin:Detect({})) do
        got[#got + 1] = item.version .. " " .. norm(item.path)
    end
    table.sort(got)
    assert(
        table.concat(got, "\n") == table.concat(want, "\n"),
        "got:\n" .. table.concat(got, "\n") .. "\nwant:\n" .. table.concat(want, "\n")
    )
end

local mise = "/fake/mise/installs/dart/"
local miseLayout = {
    { mise .. "3", "3.13.4" },
    { mise .. "3.12", "3.12.1" },
    { mise .. "3.12.1", "3.12.1" },
    { mise .. "3.13", "3.13.4" },
    { mise .. "3.13.4", "3.13.4" },
    { mise .. "latest", "3.13.4" },
}
local miseVersions = { "3.12.1 " .. mise .. "3.12.1", "3.13.4 " .. mise .. "3.13.4" }
pinned("linux", {}, miseLayout, miseVersions)
pinned("windows", {}, miseLayout, miseVersions)
pinned("linux", { PATH = mise .. "3/bin:/usr/bin" }, miseLayout, miseVersions)
pinned("windows", { PATH = (mise .. "3/bin"):gsub("/", "\\") .. ";C:\\Windows" }, miseLayout, miseVersions)
pinned("linux", { DART_SDK = mise .. "latest/" }, miseLayout, miseVersions)
-- The same with the SDK one folder deeper, also when the variable names that folder.
local nested = {
    { mise .. "3/dart-sdk", "3.13.4" },
    { mise .. "3.13.4/dart-sdk", "3.13.4" },
}
pinned("linux", {}, nested, { "3.13.4 " .. mise .. "3.13.4/dart-sdk" })
pinned("linux", { DART_SDK = mise .. "3/dart-sdk" }, nested, { "3.13.4 " .. mise .. "3.13.4/dart-sdk" })
-- Without a folder of that version the moving one is all there is.
pinned("linux", {}, { { mise .. "3", "3.13.4" } }, { "3.13.4 " .. mise .. "3" })
pinned(
    "linux",
    {},
    { { mise .. "3", "3.13.4" }, { mise .. "3.13.4", "3.13.3" } },
    { "3.13.3 " .. mise .. "3.13.4", "3.13.4 " .. mise .. "3" }
)
-- vfox's own folder is never linked, not even for a folder that leads to it.
pinned(
    "linux",
    { DART_SDK = "/fake/current", VFOX_HOME = "/fake/3.13.4" },
    { { "/fake/current", "3.13.4" }, { "/fake/3.13.4", "3.13.4" } },
    { "3.13.4 /fake/current" }
)

for _, prefix in ipairs({ "/opt/homebrew", "/usr/local", "/home/linuxbrew/.linuxbrew" }) do
    for _, formula in ipairs({ "dart", "dart-sdk" }) do
        local opt = prefix .. "/opt/" .. formula .. "/libexec"
        local cellar = prefix .. "/Cellar/" .. formula .. "/"
        -- Homebrew adds _1 to the name of a keg when only the formula changed.
        local kegs = {
            { opt, "3.14.5" },
            { cellar .. "3.13.4/libexec", "3.13.4" },
            { cellar .. "3.14.5_1/libexec", "3.14.5" },
        }
        local want = {
            "3.13.4 " .. cellar .. "3.13.4/libexec",
            "3.14.5 " .. cellar .. "3.14.5_1/libexec",
        }
        pinned("linux", {}, kegs, want)
        pinned("darwin", { DART_SDK = opt }, kegs, want)
        pinned("darwin", { DART_SDK = prefix .. "/opt/" .. formula }, kegs, want)
        pinned("darwin", { PATH = opt .. "/bin" }, kegs, want)
        -- Without a cleanup the older keg stays beside its revisions, first in the listing.
        local revised = {
            { opt, "3.14.5" },
            { cellar .. "3.14.5/libexec", "3.14.5" },
            { cellar .. "3.14.5_10/libexec", "3.14.5" },
            { cellar .. "3.14.5_9/libexec", "3.14.5" },
        }
        local newest = { "3.14.5 " .. cellar .. "3.14.5_10/libexec" }
        pinned("linux", {}, revised, newest)
        pinned("darwin", { DART_SDK = opt }, revised, newest)
        -- A keg named in the environment is already a fixed folder.
        local named = { "3.14.5 " .. cellar .. "3.14.5_9/libexec" }
        pinned("darwin", { PATH = cellar .. "3.14.5_9/bin" }, revised, named)
    end
end

print("PASS: Detect found the active SDK, PATH, Flutter, asdf, mise, Homebrew, Scoop and Chocolatey")
