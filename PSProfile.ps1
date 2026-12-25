# PowerShell Profile - Core Functions
# Simple, clean profile with essential functions

# sshd runs SFTP, SCP and "ssh host <command>" as "<shell> -c <command>". Anything printed there goes
# to stdout, ahead of the command's own output, and breaks a file transfer, so print nothing.
$IsSshCommand = $env:SSH_CONNECTION -and [bool]([Environment]::GetCommandLineArgs() -match '^[-/]c(ommand)?$')

# Load custom modules
$ModulesDir = if ($PSCommandPath) { 
    Join-Path (Split-Path $PSCommandPath) "modules" 
} else { 
    # Fallback for when loaded via profile system
    Join-Path "$env:USERPROFILE\.config\powershell-profile" "modules" 
}

if (Test-Path $ModulesDir) {
    Get-ChildItem $ModulesDir -Directory | ForEach-Object {
        $moduleName = $_.Name
        $manifestPath = Join-Path $_.FullName "$moduleName.psd1"
        if (Test-Path $manifestPath) {
            try {
                if ($IsSshCommand) {
                    Import-Module $manifestPath -Force 3>$null 6>$null
                } else {
                    Import-Module $manifestPath -Force
                }
                if (-not $IsVSCode -and -not $IsSshCommand) {
                    Write-Host "✅ Loaded module: $moduleName" -ForegroundColor Green
                }
            } catch {
                $message = "Failed to load module ${moduleName}: $($_.Exception.Message)"
                if ($IsSshCommand) { [Console]::Error.WriteLine($message) } else { Write-Warning $message }
            }
        }
    }
}

# Profile initialization - silent in VS Code and when sshd runs a command
$IsVSCode = $null -ne $psEditor -or $env:TERM_PROGRAM -eq "vscode"

if (-not $IsVSCode -and -not $IsSshCommand) {
    Write-Host 'PowerShell profile loaded' -ForegroundColor Green
}