# Tests for PSProfile.ps1 (Pester 5 or 6). What the profile prints depends on how the shell was
# started, so each test dot-sources a copy of it in a new pwsh, with a stand-in module.

BeforeAll {
    $script:Pwsh = (Get-Process -Id $PID).Path

    # An install folder with PSProfile.ps1 and one module, TestModule, whose .psm1 is -ModuleBody.
    function New-TestProfile {
        param ([string]$ModuleBody = 'function Get-TestValue { "from TestModule" }')
        $path = Join-Path $TestDrive ([guid]::NewGuid().ToString('N'))
        $module = Join-Path (Join-Path $path 'modules') 'TestModule'
        $null = New-Item -ItemType Directory -Path $module -Force
        Copy-Item -LiteralPath (Join-Path (Split-Path -Parent $PSScriptRoot) 'PSProfile.ps1') -Destination $path
        Set-Content -LiteralPath (Join-Path $module 'TestModule.psm1') -Value $ModuleBody
        New-ModuleManifest -Path (Join-Path $module 'TestModule.psd1') -RootModule 'TestModule.psm1' -FunctionsToExport '*'
        return $path
    }

    # Runs the profile in a new pwsh, started with -c as sshd does, or with -File. Returns its
    # stdout and stderr.
    function Invoke-TestProfile {
        param ([string]$InstallPath, [switch]$Ssh, [ValidateSet('-c', '-Command', '-File')][string]$StartWith = '-c', [string]$Then = '')
        $code = ". '$(Join-Path $InstallPath 'PSProfile.ps1')'; $Then"
        if ($StartWith -eq '-File') {
            $wrapper = Join-Path $InstallPath 'wrapper.ps1'
            Set-Content -LiteralPath $wrapper -Value $code
            $code = $wrapper
        }
        $saved = @{ SSH_CONNECTION = $env:SSH_CONNECTION; TERM_PROGRAM = $env:TERM_PROGRAM }
        try {
            $env:SSH_CONNECTION = if ($Ssh) { '192.0.2.1 50000 192.0.2.2 22' } else { $null }
            $env:TERM_PROGRAM = $null
            $errorFile = Join-Path $InstallPath 'stderr.txt'
            $output = & $script:Pwsh -NoProfile -NonInteractive $StartWith $code 2>$errorFile | Out-String
        }
        finally {
            $env:SSH_CONNECTION = $saved.SSH_CONNECTION
            $env:TERM_PROGRAM = $saved.TERM_PROGRAM
        }
        return [pscustomobject]@{ Output = $output.Trim(); ErrorText = "$(Get-Content -Raw -LiteralPath $errorFile)" }
    }
}

Describe 'PSProfile.ps1' {
    It 'Writes nothing to stdout when sshd runs a command with <StartWith>, and still loads the modules' -ForEach @(
        @{ StartWith = '-c' }
        @{ StartWith = '-Command' }
    ) {
        $install = New-TestProfile

        (Invoke-TestProfile -InstallPath $install -Ssh -StartWith $StartWith).Output | Should -BeNullOrEmpty
        (Invoke-TestProfile -InstallPath $install -Ssh -StartWith $StartWith -Then 'Get-TestValue').Output | Should -BeExactly 'from TestModule'
    }

    It 'Keeps what a module prints while loading off stdout when sshd runs a command' {
        $install = New-TestProfile -ModuleBody 'Write-Warning "a warning"; Write-Host "a message"; function Get-TestValue { "from TestModule" }'

        (Invoke-TestProfile -InstallPath $install -Ssh -Then 'Get-TestValue').Output | Should -BeExactly 'from TestModule'
    }

    It 'Reports a module that fails to load on stderr, not stdout, when sshd runs a command' {
        $install = New-TestProfile -ModuleBody 'throw "boom"'

        $result = Invoke-TestProfile -InstallPath $install -Ssh

        $result.Output | Should -BeNullOrEmpty
        $result.ErrorText | Should -Match 'Failed to load module TestModule: .*boom'
    }

    It 'Prints its messages in <Case>' -ForEach @(
        @{ Case = 'an SSH session that was not given a command'; Ssh = $true; StartWith = '-File' }
        @{ Case = 'a local shell that was given a command'; Ssh = $false; StartWith = '-c' }
    ) {
        $result = Invoke-TestProfile -InstallPath (New-TestProfile) -Ssh:$Ssh -StartWith $StartWith

        $result.Output | Should -Match 'Loaded module: TestModule'
        $result.Output | Should -Match 'PowerShell profile loaded'
    }
}
