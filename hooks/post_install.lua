local utils = require("utils")

local function commandSucceeded(result)
    return result == 0 or result == true
end

local function pathExists(path, osType)
    local normalized_os = utils:normalizeOsType(osType)

    if normalized_os == "windows" then
        local windows_path = path:gsub('/', '\\')
        return commandSucceeded(os.execute('cmd /c if exist "' .. windows_path .. '" (exit /b 0) else (exit /b 1)'))
    end

    return commandSucceeded(os.execute('[ -e "' .. path .. '" ] || [ -L "' .. path .. '" ]'))
end

local function ensureParentDir(path, osType)
    local normalized_os = utils:normalizeOsType(osType)

    if normalized_os == "windows" then
        local windows_path = path:gsub('/', '\\')
        return commandSucceeded(os.execute('cmd /c if not exist "' .. windows_path .. '" mkdir "' .. windows_path .. '"'))
    end

    return commandSucceeded(os.execute('mkdir -p "' .. path .. '"'))
end

local function createLink(sourceDir, targetDir, osType)
    local normalized_os = utils:normalizeOsType(osType)

    if normalized_os == "windows" then
        local source = sourceDir:gsub('/', '\\')
        local target = targetDir:gsub('/', '\\')
        return commandSucceeded(os.execute('cmd /c mklink /J "' .. target .. '" "' .. source .. '"'))
    end

    return commandSucceeded(os.execute('ln -sfn "' .. sourceDir .. '" "' .. targetDir .. '"'))
end

function PLUGIN:PostInstall(ctx)
    local sdkInfo = ctx.sdkInfo and ctx.sdkInfo[PLUGIN.name] or nil
    local installPath = ctx.path or (sdkInfo and sdkInfo.path) or nil
    local osType = RUNTIME.osType
    local archType = RUNTIME.archType

    if installPath == nil or installPath == "" then
        print("Warning: Skip stdlib linking because install path is unavailable")
        return
    end

    local paths = utils:getStdLibLinkPaths(installPath, osType, archType)

    if not pathExists(paths.sourceDir, osType) then
        print("Warning: Skip stdlib linking because source dir is missing: " .. paths.sourceDir)
        return
    end

    if pathExists(paths.targetDir, osType) then
        return
    end

    if not ensureParentDir(paths.targetParentDir, osType) then
        print("Warning: Failed to create stdlib target parent dir: " .. paths.targetParentDir)
        return
    end

    if not createLink(paths.sourceDir, paths.targetDir, osType) then
        print("Warning: Failed to create stdlib link from " .. paths.sourceDir .. " to " .. paths.targetDir)
    end
end
