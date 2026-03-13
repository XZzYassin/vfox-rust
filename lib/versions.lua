require("constants")

local fallback_versions = require("fallback_versions")

local versions = {}
local available_result = nil

local function fetch_url(url, fetcher)
    if fetcher ~= nil then
        return fetcher(url)
    end

    local http = require("http")
    local resp, err = http.get({
        url = url,
    })

    if err ~= nil or resp == nil or resp.status_code ~= 200 then
        return nil
    end

    if resp.body == nil or resp.body == "" then
        return nil
    end

    return resp.body
end

function versions.normalize_version(version)
    if version == nil then
        return nil
    end

    local parts = {}
    for part in string.gmatch(version, "(%d+)") do
        table.insert(parts, tonumber(part))
    end

    if #parts == 2 then
        table.insert(parts, 0)
    end

    if #parts < 3 then
        return nil
    end

    return string.format("%d.%d.%d", parts[1], parts[2], parts[3])
end

function versions.compare_versions(v1, v2)
    local v1_parts = {}
    for part in string.gmatch(v1, "[^.]+") do
        table.insert(v1_parts, tonumber(part))
    end

    local v2_parts = {}
    for part in string.gmatch(v2, "[^.]+") do
        table.insert(v2_parts, tonumber(part))
    end

    for i = 1, math.max(#v1_parts, #v2_parts) do
        local left = v1_parts[i] or 0
        local right = v2_parts[i] or 0
        if left > right then
            return true
        elseif left < right then
            return false
        end
    end

    return false
end

function versions.parse_release_versions(body)
    local seen = {}
    local result = {}

    for raw_version in string.gmatch(body or "", "/%d%d%d%d/%d%d/%d%d/Rust%-(%d+%.%d+%.?%d*)/") do
        local version = versions.normalize_version(raw_version)
        if version ~= nil and not seen[version] then
            seen[version] = true
            table.insert(result, version)
        end
    end

    table.sort(result, versions.compare_versions)
    return result
end

function versions.parse_latest_stable_version(body)
    if body == nil then
        return nil
    end

    local rust_section = body:match("%[pkg%.rust%](.-)\n%[")
    if rust_section == nil then
        rust_section = body:match("%[pkg%.rust%](.*)")
    end

    if rust_section == nil then
        return nil
    end

    local version = rust_section:match('version = "([0-9]+%.[0-9]+%.[0-9]+)')
    return versions.normalize_version(version)
end

function versions.build_available_entries(version_list, latest_version)
    local result = {}
    local latest_found = false

    for _, version in ipairs(version_list) do
        if version == latest_version then
            latest_found = true
            break
        end
    end

    for index, version in ipairs(version_list) do
        local note = ""
        if latest_found then
            if version == latest_version then
                note = "latest"
            end
        elseif index == 1 then
            note = "latest"
        end

        table.insert(result, {
            version = version,
            note = note,
            addition = {},
        })
    end

    return result
end

function versions.get_available_versions(fetcher)
    local releases_body = fetch_url(RUST_RELEASES_PAGE_URL, fetcher)
    if releases_body == nil then
        return versions.build_available_entries(fallback_versions, fallback_versions[1])
    end

    local version_list = versions.parse_release_versions(releases_body)
    if #version_list == 0 then
        return versions.build_available_entries(fallback_versions, fallback_versions[1])
    end

    local latest_body = fetch_url(RUST_STABLE_CHANNEL_URL, fetcher)
    local latest_version = versions.parse_latest_stable_version(latest_body)

    return versions.build_available_entries(version_list, latest_version)
end

function versions.get_available(ctx)
    if available_result ~= nil then
        return available_result
    end

    available_result = versions.get_available_versions()
    return available_result
end

return versions
