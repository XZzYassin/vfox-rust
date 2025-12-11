local utils = require("utils")

function PLUGIN:PostInstall(ctx)
    local sdkInfo = ctx.sdkInfo['rust']

    local path = sdkInfo.path
    local version = sdkInfo.version
    
    local osType = RUNTIME.osType:lower()
    local archType = RUNTIME.archType:lower()

    local toolchainName = utils:getToolchainName(osType, archType, version)
    local rustStdDirName = "rust-std-" .. toolchainName

    local sourceDir = path .. '/' .. rustStdDirName .. '/lib/rustlib/' .. toolchainName .. '/lib'
    local destDir = path .. '/rustc/lib/rustlib/' .. toolchainName .. '/lib'

    local hard_link_map = {
        windows = 'powershell New-Item -ItemType Junction -Path "%s" -Target "%s"',
        linux   = 'ln -sf "%s" "%s"',
        macos   = 'ln -sf "%s" "%s"'
    }
    
    if osType == "windows" then
        sourceDir = sourceDir:gsub('/', '\\')
        destDir = destDir:gsub('/', '\\')
    end

    local cmdTemplate = hard_link_map[osType]
    if not cmdTemplate then
        print("Error: Unsupported OS - " .. osType)
        return
    end

    local execCmd = osType == "windows" and string.format(cmdTemplate, destDir, sourceDir) or string.format(cmdTemplate, sourceDir, destDir)
    local exitCode = os.execute(execCmd)
    local isSuccess = (exitCode == 0) or (exitCode == true)

    if not isSuccess then
        print("Error: Failed to create link | Cmd: " .. execCmd)
        if osType == "windows" then
            print("Fix: Run CMD as admin and execute the command manually")
        elseif osType == "linux" then
            print("Fix: Run with sudo - 'sudo " .. execCmd .. "'")
        elseif osType == "macos" then
            print("Fix: Run with sudo and check system security policy")
        end
    end
end