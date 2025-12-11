require("constants")

local utils = {}

-- toolchain mapping table
local toolchain_map = {
	windows = {
		default = "pc-windows-gnu",
		gnu = "pc-windows-gnu",
		msvc = "pc-windows-msvc"
	},
	linux = {
		default = "unknown-linux-gnu",
		gnu = "unknown-linux-gnu",
		musl = "unknown-linux-musl"
	},
	macos = {
		default = "apple-darwin",
		["apple-clang"] = "apple-darwin"
	}
}

-- parse version number + toolchain parameters (format: version number-toolchain)
function utils:parse_toolchain(version_str)
	local version, toolchain = version_str:match("^([^-]+)-?([a-zA-Z0-9_-]*)$")
	-- check if the toolchain is empty or invalid, and if so, set it to empty (or use the default if it is)
	if toolchain == "" or not toolchain then
		toolchain = nil
	end
	return {
		version = version or version_str,  -- compatible with pure version numbers
		toolchain = toolchain
	}
end

-- get toolchain name
function utils:getToolchainName(osType, archType, version)
    osType = osType:lower()
	archType = archType:lower()

    -- get toolchain name from version
	local parsed = self:parse_toolchain(version)
	local tc = parsed.toolchain

	-- get os identifier from toolchain map
	local os_map = toolchain_map[osType]
	local os_identifier = os_map[tc] or os_map.default

	-- switch to find the correct archType
	if archType == "x64" or archType == "amd64" then
		archType = "x86_64"
	elseif archType == "x86" or archType == "amd" then
		archType = "i686"
	elseif archType == "arm64" then
		archType = "aarch64"
	end

    return archType .. "-" .. os_identifier
end

function utils:getPrebuiltVersionUrl(osType, archType, version)
	local parsed = self:parse_toolchain(version)
	local real_version = parsed.version

    local toolchainName = self:getToolchainName(osType, archType, version)
    return RUST_URL .. "/rust-" .. real_version .. "-" .. toolchainName .. ".tar.gz"
end

return utils