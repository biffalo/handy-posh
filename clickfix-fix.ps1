<#
   ___ _ _    _    __ _      ___ _      
  / __| (_)__| |__/ _(_)_ __| __(_)_ __ 
 | (__| | / _| / /  _| \ \ /| _|| \ \ / 
  \___|_|_\__|_\_\_| |_/_\_\|_| |_/_\_\ 
                                        
#>

#requires -RunAsAdministrator

$PolicyPath = 'Software\Microsoft\Windows\CurrentVersion\Policies\Explorer'

function Set-ClickFixInHive {
    param(
        [Parameter(Mandatory)]
        [string]$Hive,

        [Parameter(Mandatory)]
        [string]$ProfileName
    )

    try {
        $users = [Microsoft.Win32.Registry]::Users
        $advanced = $users.CreateSubKey("$Hive\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced")
        try {
            # Preserve unrelated shortcut restrictions across repeated runs.
            $keys = [string]$advanced.GetValue('DisabledHotkeys', '')
            foreach ($letter in 'R', 'X') {
                if ($keys -notmatch $letter) { $keys += $letter }
            }
            $advanced.SetValue('DisabledHotkeys', $keys, [Microsoft.Win32.RegistryValueKind]::String)
        }
        finally { if ($advanced) { $advanced.Dispose() } }

        # Restore Not Configured only after the replacement was written.
        $policy = $users.OpenSubKey("$Hive\$PolicyPath", $true)
        if ($policy) {
            try { $policy.DeleteValue('NoRun', $false) }
            finally { $policy.Dispose() }
        }
        Write-Host "[OK] $ProfileName - NoRun removed or absent, DisabledHotkeys=$keys"
    }
    catch {
        Write-Warning "[FAILED] $ProfileName - $_"
    }
}

# Process all existing user profiles
$Profiles = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList\*' |
    Where-Object {
        $_.PSChildName -match '^S-1-(?:5-21|12-1)-(\d+-){3}\d+$' -and
        $_.ProfileImagePath
    }

foreach ($Profile in $Profiles) {
    $SID = $Profile.PSChildName
    $ProfilePath = [Environment]::ExpandEnvironmentVariables($Profile.ProfileImagePath)
    $NTUserDat = Join-Path $ProfilePath 'NTUSER.DAT'

    if (Test-Path "Registry::HKEY_USERS\$SID") {
        Set-ClickFixInHive -Hive $SID -ProfileName $ProfilePath
        continue
    }

    if (-not (Test-Path $NTUserDat)) {
        Write-Warning "[SKIPPED] $ProfilePath - NTUSER.DAT not found"
        continue
    }

    $TempHive = "ClickFix_$([guid]::NewGuid().ToString('N'))"
    $LoadResult = & reg.exe load "HKU\$TempHive" "$NTUserDat" 2>&1

    if ($LASTEXITCODE -ne 0) {
        Write-Warning "[FAILED] Could not load $NTUserDat - $LoadResult"
        continue
    }

    try {
        Set-ClickFixInHive -Hive $TempHive -ProfileName $ProfilePath
    }
    finally {
        [GC]::Collect()
        [GC]::WaitForPendingFinalizers()

        $UnloadResult = & reg.exe unload "HKU\$TempHive" 2>&1
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "[WARNING] Could not unload HKU\$TempHive - $UnloadResult"
        }
    }
}

# Update Default User for profiles created in the future
$DefaultNTUserDat = "$env:SystemDrive\Users\Default\NTUSER.DAT"

if (Test-Path $DefaultNTUserDat) {
    $TempHive = "ClickFix_Default_$([guid]::NewGuid().ToString('N'))"
    $LoadResult = & reg.exe load "HKU\$TempHive" "$DefaultNTUserDat" 2>&1

    if ($LASTEXITCODE -eq 0) {
        try {
            Set-ClickFixInHive -Hive $TempHive -ProfileName 'Default User'
        }
        finally {
            [GC]::Collect()
            [GC]::WaitForPendingFinalizers()

            $UnloadResult = & reg.exe unload "HKU\$TempHive" 2>&1
            if ($LASTEXITCODE -ne 0) {
                Write-Warning "[WARNING] Could not unload HKU\$TempHive - $UnloadResult"
            }
        }
    }
    else {
        Write-Warning "[FAILED] Could not load Default User hive - $LoadResult"
    }
}
else {
    Write-Warning "[FAILED] Default User NTUSER.DAT not found"
}

Write-Host 'Complete. Sign out and back in to apply shortcut changes.'
