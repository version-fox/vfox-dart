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

local util = require("util")

-- The archive uses e.g. 3.15.0-196.0.dev. Also accept the 3.15.0-dev.1
-- spelling used in the install tests. Other pre-releases are not stable.
local function channelOf(version)
    local suffix = version:match("^%d+%.%d+%.%d+(.*)$")
    if suffix == "" then
        return "stable"
    end
    if suffix then
        return suffix:match("^%-%d+[%d.]*%.(%a+)$") or suffix:match("^%-(%a+)%.%d")
    end
end

--- Resolve channel names locally. Leave other requests to vfox's version matching.
--- @param ctx table
--- @return table?
function PLUGIN:PreUse(ctx)
    local channel = ctx.version == "latest" and "stable" or ctx.version
    if channel ~= "stable" and channel ~= "beta" and channel ~= "dev" then
        return nil
    end

    -- A link can have the same name as a channel. Let vfox match it first.
    local installed = ctx.installedSdks or {}
    if installed[ctx.version] then
        return nil
    end

    local best
    for version in pairs(installed) do
        if channelOf(version) == channel and (not best or util:compareVersions(version, best) > 0) then
            best = version
        end
    end
    return best and { version = best }
end
