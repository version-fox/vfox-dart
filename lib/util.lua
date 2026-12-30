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

local json = require("json")
local http = require("http")
local util = {}

util.VersionURL =
    "https://storage.googleapis.com/storage/v1/b/dart-archive/o?delimiter=/&prefix=channels/%s/release/&alt=json"
util.DownloadURL = "https://storage.googleapis.com/dart-archive/channels/%s/release/%s/sdk/dartsdk-%s-%s-release.zip"
util.SHA256URL =
    "https://storage.googleapis.com/dart-archive/channels/%s/release/%s/sdk/dartsdk-%s-%s-release.zip.sha256sum"
util.LatestVersionURL = "https://storage.googleapis.com/dart-archive/channels/%s/release/latest/VERSION"

function util:extractChecksum(url, version)
    local resp, err = http.get({
        url = url,
    })
    if err ~= nil then
        error("get checksum failed: " .. err)
    end
    if resp.status_code == 404 and version then
        local platform = self:getOsTypeAndArch()
        local target = platform.osType .. "-" .. platform.archType
        error("Dart SDK " .. version .. " is unavailable for " .. target .. " (checksum HTTP 404)")
    end
    if resp.status_code ~= 200 then
        error("get checksum failed: HTTP " .. tostring(resp.status_code))
    end
    local checksum = resp.body:match("^(%x+)%s")
    if not checksum or #checksum ~= 64 then
        error("get checksum failed: invalid SHA-256")
    end
    return checksum
end

--- Percent-encodes a value for a query string. Page tokens are opaque and can
--- contain characters such as "+", "/" or "=".
local function encodeQueryValue(value)
    local encoded = value:gsub("[^%w%-%._~]", function(c)
        return string.format("%%%02X", c:byte())
    end)
    return encoded
end

--- Adds the versions of one channel to resultArr. The listing returns at most
--- 1000 prefixes per page and a nextPageToken while more pages follow, so every
--- page is requested until a response has no token.
function util:parseReleases(devType, resultArr)
    local type = util:getOsTypeAndArch()
    local seenTokens = {}
    local pageToken = nil
    while true do
        local url = util.VersionURL:format(devType)
        if pageToken ~= nil then
            url = url .. "&pageToken=" .. encodeQueryValue(pageToken)
        end
        local resp, err = http.get({
            url = url,
        })
        if err ~= nil then
            error("get version failed: " .. err)
        end
        if resp.status_code ~= 200 then
            error("get version failed: HTTP " .. tostring(resp.status_code))
        end
        local body = json.decode(resp.body)
        -- A page may have no prefixes field at all; it is then just empty.
        for _, info in ipairs(body.prefixes or {}) do
            local version = util:extractVersions(info)
            if version ~= nil then
                table.insert(resultArr, {
                    version = version,
                    url = util.DownloadURL:format(devType, version, type.osType, type.archType),
                    sha256 = util.SHA256URL:format(devType, version, type.osType, type.archType),
                    note = devType,
                })
            end
        end
        local nextToken = body.nextPageToken
        if nextToken == nil or nextToken == "" then
            return
        end
        -- A token that comes back again would make this loop run forever.
        if seenTokens[nextToken] then
            error("list versions failed: nextPageToken repeated for " .. devType)
        end
        seenTokens[nextToken] = true
        pageToken = nextToken
    end
end

function util:extractVersions(str)
    local version = str:match(".*/(.-)/$")
    if version and not version:match("^%d+$") and version ~= "latest" then
        return version
    end
    return nil
end

--- Split a Dart version into its numeric release components and pre-release
--- identifiers. `3.9.0-95.0.dev` becomes { 3, 9, 0 } and { "95", "0", "dev" }.
local function splitVersion(version)
    local core, pre = version:match("^([^%-]+)%-(.+)$")
    if not core then
        core, pre = version, nil
    end
    local numbers = {}
    for number in core:gmatch("%d+") do
        table.insert(numbers, tonumber(number))
    end
    local identifiers = {}
    if pre then
        for identifier in pre:gmatch("[^%.%-]+") do
            table.insert(identifiers, identifier)
        end
    end
    return numbers, identifiers
end

--- Compare two Dart versions by precedence, returning -1, 0 or 1.
--- Numeric components are compared as numbers, so 3.14.0 is newer than 3.9.4;
--- a release outranks its own pre-releases (3.15.0 > 3.15.0-dev.1).
--- @param a string First version
--- @param b string Second version
--- @return number -1 when a is older, 0 when equal, 1 when a is newer
function util:compareVersions(a, b)
    local an, ai = splitVersion(a)
    local bn, bi = splitVersion(b)
    for i = 1, math.max(#an, #bn) do
        local av, bv = an[i] or 0, bn[i] or 0
        if av ~= bv then
            return av < bv and -1 or 1
        end
    end
    if #ai == 0 and #bi == 0 then
        return 0
    end
    if #ai == 0 then
        return 1
    end
    if #bi == 0 then
        return -1
    end
    for i = 1, math.max(#ai, #bi) do
        local x, y = ai[i], bi[i]
        if not x then
            return -1
        end
        if not y then
            return 1
        end
        local xn, yn = tonumber(x), tonumber(y)
        if xn and yn then
            if xn ~= yn then
                return xn < yn and -1 or 1
            end
        elseif xn then
            -- Numeric identifiers have lower precedence than non-numeric ones.
            return -1
        elseif yn then
            return 1
        elseif x ~= y then
            return x < y and -1 or 1
        end
    end
    return 0
end

function util:getOsTypeAndArch()
    local osType = RUNTIME.osType
    local archType = RUNTIME.archType
    if RUNTIME.osType == "darwin" then
        osType = "macos"
    end
    if RUNTIME.archType == "amd64" then
        archType = "x64"
    elseif RUNTIME.archType == "386" then
        archType = "ia32"
    elseif RUNTIME.archType ~= "arm64" then
        error("dart does not support " .. RUNTIME.archType .. " architecture")
    end
    return {
        osType = osType,
        archType = archType,
    }
end

return util
