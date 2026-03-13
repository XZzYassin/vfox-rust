require("constants")

local utils = {}

local os_triple_suffix = {
    windows = "pc-windows-msvc",
    linux = "unknown-linux-gnu",
    macos = "apple-darwin",
    freebsd = "unknown-freebsd",
    netbsd = "unknown-netbsd",
}

function utils:normalizeOsType(osType)
    local normalized = (osType or ""):lower()

    if normalized == "darwin" then
        return "macos"
    end

    return normalized
end

function utils:normalizeArchType(archType)
    local normalized = (archType or ""):lower()

    if normalized == "x64" or normalized == "amd64" then
        return "x86_64"
    elseif normalized == "x86" or normalized == "amd" then
        return "i686"
    elseif normalized == "arm64" then
        return "aarch64"
    end

    return normalized
end

function utils:getToolchainTriple(osType, archType)
    local normalized_os = self:normalizeOsType(osType)
    local normalized_arch = self:normalizeArchType(archType)
    local suffix = os_triple_suffix[normalized_os] or normalized_os

    return normalized_arch .. "-" .. suffix
end

function utils:getPrebuiltVersionUrl(osType, archType, version)
    local triple = self:getToolchainTriple(osType, archType)
    return RUST_URL .. "/rust-" .. version .. "-" .. triple .. ".tar.gz"
end

function utils:getStdLibLinkPaths(basePath, osType, archType)
    local triple = self:getToolchainTriple(osType, archType)

    return {
        toolchain = triple,
        sourceDir = basePath .. "/rust-std-" .. triple .. "/lib/rustlib/" .. triple .. "/lib",
        targetDir = basePath .. "/rustc/lib/rustlib/" .. triple .. "/lib",
        targetParentDir = basePath .. "/rustc/lib/rustlib/" .. triple,
    }
end

return utils
