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

local test = require("vfox.test")
local plugin = test.load({ os = "linux", arch = "amd64" })

local function selectVersion(version, installed)
    local result = plugin:PreUse({ version = version, installedSdks = installed })
    return result and result.version
end

local mixed = {
    ["3.9.9"] = {},
    ["3.14.2"] = {},
    ["3.15.0-99.0.dev"] = {},
    ["3.15.0-196.0.dev"] = {},
    ["3.15.0-118.2.beta"] = {},
    ["3.15.0-118.10.beta"] = {},
    ["3.16.0-rc.1"] = {},
    ["3.16.0-edge"] = {},
}

assert(selectVersion("stable", mixed) == "3.14.2", "stable must skip pre-releases")
assert(selectVersion("latest", mixed) == "3.14.2", "latest must skip pre-releases")
assert(selectVersion("dev", mixed) == "3.15.0-196.0.dev", "compare dev builds numerically")
assert(selectVersion("beta", mixed) == "3.15.0-118.10.beta", "compare beta builds numerically")
assert(selectVersion("dev", { ["3.15.0-dev.1"] = {} }) == "3.15.0-dev.1")
assert(selectVersion("beta", { ["3.15.0-beta.1"] = {} }) == "3.15.0-beta.1")

for _, channel in ipairs({ "stable", "dev", "beta", "latest" }) do
    assert(selectVersion(channel, {}) == nil)
    mixed[channel] = {}
    assert(selectVersion(channel, mixed) == nil, "leave the link named " .. channel .. " to vfox")
    mixed[channel] = nil
end
assert(selectVersion("stable", { ["3.15.0-118.1.beta"] = {} }) == nil)
assert(selectVersion("dev", { ["3.14.2"] = {} }) == nil)
assert(selectVersion("beta", { ["3.15.0-196.0.dev"] = {} }) == nil)

-- Let vfox handle exact versions, prefixes and unknown names.
for _, name in ipairs({ "3.14.2", "3.14", "nightly", "rc" }) do
    assert(selectVersion(name, mixed) == nil, "unexpected override for " .. name)
end

print("PASS: PreUse selects only installed versions of the requested channel")
