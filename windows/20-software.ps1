$packages = @(
    @{ id = 'DominikReichl.KeePass' },

    # references:
    # - https://firefox-source-docs.mozilla.org/browser/installer/windows/installer/FullConfig.html
    @{ id = 'Mozilla.Firefox.it'; custom = "/S /INI=$PSScriptRoot\firefox_install_options.ini" },
    @{
        id     = 'Mozilla.Firefox.DeveloperEdition'
        custom = "/S /InstallDirectoryPath=%LOCALAPPDATA%\Firefox Developer Edition /INI=$PSScriptRoot\firefox_install_options.ini"
    },

    # references:
    # - https://github.com/microsoft/winget-cli/discussions/3462
    # - https://gitforwindows.org/silent-or-unattended-installation.html
    @{ id = 'Git.Git'; custom = "/VERYSILENT /NORESTART /NOCANCEL /LOADINF=$PSScriptRoot\git_install_options.ini" },

    @{ id = 'MartinBresson.Executor' },
    # references:
    # - https://www.autohotkey.com/docs/v2/Program.htm#install
    # - https://www.autohotkey.com/docs/v2/Scripts.htm#ahk2exe-run
    @{ id = 'AutoHotkey.AutoHotkey'; custom = '/silent' },

    @{ id = 'Microsoft.WindowsTerminal' },

    @{ id = 'VSCodium.VSCodium'; custom = '/VERYSILENT /NORESTART /MERGETASKS=!runcode,addcontextmenufiles,addcontextmenufolders' },

    @{ id = 'fjsoft.MyPhoneExplorer' },

    @{ id = 'Adobe.Acrobat.Reader.64-bit' },
    @{ id = 'TheDocumentFoundation.LibreOffice' },

    # references:
    # - https://silentinstallhq.com/apple-itunes-silent-install-how-to-guide/
    @{ id = 'Apple.iTunes'; custom = '/qn ALLUSERS=1 DESKTOP_SHORTCUTS=0 REBOOT=ReallySuppress' },
    @{ id = 'FlorianHeidenreich.Mp3tag' },

    @{ id = 'Microsoft.VisualStudioCode' },

    @{ id = 'ZedIndustries.Zed' },

    @{ id = 'Python.PythonInstallManager' },
    # TODO: install actual python release...
    @{ id = 'astral-sh.uv' },

    @{ id = 'Microsoft.VisualStudio.2022.BuildTools' },
    @{
        id       = 'Microsoft.VisualStudio.2022.Community'
        override = '--wait --quiet --add Microsoft.VisualStudio.Workload.NativeDesktop --add Microsoft.VisualStudio.Workload.VCTools --add Microsoft.VisualStudio.Workload.MSBuildTools --includeRecommended'
    },
    # @{ id = 'Microsoft.WindowsSDK.10.0.26100' },
    @{ id = 'Microsoft.WinDbg' },
    @{
        id          = 'LLVM.LLVM'
        postInstall = {
            # TODO: check directory exists
            $p = 'C:\Program Files\LLVM\bin'
            $path = [Environment]::GetEnvironmentVariable('Path', 'User')
            if ([string]::IsNullOrWhiteSpace($path)) {
                [Environment]::SetEnvironmentVariable('Path', $p, 'User')
            } elseif (($path -split ';') -notcontains $p) {
                [Environment]::SetEnvironmentVariable('Path', (($path.TrimEnd(';') + ';' + $p).Trim(';')), 'User')
            }
            # no need to update current PATH, this is just an installation session not meant to be used for other purposes
        }
    },

    @{ id = 'Rustlang.Rustup' },
    # TODO: run "rustup update"

    @{ id = 'GoLang.Go' },
    # TODO: run "go install golang.org/x/tools/gopls@latest"

    @{ id = 'zig.zig' },
    @{ id = 'zigtools.zls' },

    # @{ id = 'Google.AndroidStudio' },
    # @{ id = 'Microsoft.OpenJDK.17' },

    @{ id = 'Dlang.DMD' },
    @{ id = 'DEVCOM.Lua' },
    @{ id = 'DEVCOM.LuaJIT' },
    # @{ id = 'odin-lang.Odin' },
    # # @{ id = 'CoreyButler.NVMforWindows' },

    @{ id = 'DEVCOM.JetBrainsMonoNerdFont' },

    @{ id = 'WinMerge.WinMerge' },

    @{ id = 'Microsoft.PowerToys' },
    @{ id = '7zip.7zip' },
    @{ id = 'MiKTeX.MiKTeX' },
    @{ id = 'VideoLAN.VLC' },

    # @{ id = 'Microsoft.PowerShell' },

    # @{ id = 'Mozilla.Thunderbird.it' },
    @{ id = 'Google.Chrome' },

    @{ id = 'Neovim.Neovim' },
    @{ id = 'LuaLS.lua-language-server' },
    @{ id = 'JohnnyMorganz.StyLua' },
    @{ id = 'tree-sitter.tree-sitter-cli' },
    @{ id = 'Neovide.Neovide' },

    # CLI tools
    @{ id = 'JesseDuffield.lazygit' },
    @{ id = 'dandavison.delta' },
    @{ id = 'sharkdp.bat' },
    @{ id = 'BurntSushi.ripgrep.MSVC' },
    @{ id = 'yorukot.superfile' },
    @{ id = 'ajeetdsouza.zoxide' },
    @{ id = 'sharkdp.fd' },
    @{ id = 'sxyazi.yazi' }
)

$processTimeoutSeconds = 1800    # (=30 minutes) install timeout

function Log {
    param($msg)

    Write-Host "[$(Get-Date -Format o)] $msg"
}

function Test-InstalledWinget {
    param($id)

    try {
        $out = & winget list --accept-source-agreements -e --id $id 2>$null
        # checking $LASTEXITCODE could be misleading
        if ([string]::IsNullOrWhiteSpace($out)) { return $false }
        $escapedId = [regex]::Escape($id)
        # "Select-Object -Skip 2" to ignore headers
        $numMatches = ($out -split "`n" | Select-Object -Skip 2 | Where-Object { $_ -match "(^|\s)$escapedId(\s|$)" } | Measure-Object).Count
        return $numMatches -gt 0
    } catch {
        return $false
    }
}

function Test-InstalledChoco {
    param($id)

    try {
        $out = & choco list --local-only --exact $id --limit-output 2>$null
        if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($out)) { return $false }
        $escapedId = [regex]::Escape($id)
        return $out -match "^$escapedId\|" -or $out -match "^$escapedId$"
    } catch {
        return $false
    }
}

function Start-ProcessAndWait {
    param(
        [string]$FilePath,
        [string[]]$Arguments,
        [int]$TimeoutSeconds = $processTimeoutSeconds
    )

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $FilePath
    $psi.Arguments = $Arguments -join ' '
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true

    $p = New-Object System.Diagnostics.Process
    $p.StartInfo = $psi

    try {
        $started = $p.Start()
        if (-not $started) {
            return @{
                Success  = $false
                ExitCode = $null
                StdOut   = ''
                StdErr   = 'Failed to start process'
            }
        }
        $stdOut = $p.StandardOutput
        $stdErr = $p.StandardError

        $exited = $p.WaitForExit($TimeoutSeconds * 1000)
        if (-not $exited) {
            try { $p.Kill() } catch {}
            return @{
                Success  = $false
                ExitCode = $null
                StdOut   = $stdOut.ReadToEnd()
                StdErr   = $stdErr.ReadToEnd()
                TimedOut = $true
            }
        }
        $exit = $p.ExitCode
        return @{
            Success  = ($exit -eq 0)
            ExitCode = $exit
            StdOut   = $stdOut.ReadToEnd()
            StdErr   = $stdErr.ReadToEnd()
            TimedOut = $false
        }
    } catch {
        return @{
            Success  = $false
            ExitCode = $null
            StdOut   = ''
            StdErr   = $_.Exception.Message
            TimedOut = $false
        }
    } finally {
        try { $p.Dispose() } catch {}
    }
}

winget upgrade --accept-package-agreements --accept-source-agreements --exact --id Microsoft.AppInstaller

winget configure --enable

foreach ($pkg in $packages) {
    $pkgId = $pkg['id']
    $pkgSource = if ($pkg.ContainsKey('source')) { $pkg['source'] } else { 'winget' }
    $pkgCustom = if ($pkg.ContainsKey('custom')) { $pkg['custom'] } else { '' }
    $pkgOverride = if ($pkg.ContainsKey('override')) { $pkg['override'] } else { '' }

    $installed = $false
    if ($pkgSource -eq 'winget') {
        $installed = Test-InstalledWinget -id $pkgId
    } elseif ($pkgSource -eq 'choco') {
        $installed = Test-InstalledChoco -id $pkgId
    }
    if ($installed) {
        Log "$pkgId is already installed."
        continue
    }

    Log "Installing $pkgId with $pkgSource..."
    if ($pkgSource -eq 'winget') {
        $arguments = @(
            'install', '--accept-package-agreements', '--accept-source-agreements',
            '--source', 'winget',
            '--silent',
            '--exact', '--id', $pkgId
        )
        if ($pkgCustom -ne '') {
            $arguments += @('--custom', $pkgCustom)
        }
        if ($pkgOverride -ne '') {
            $arguments += @('--override', $pkgOverride)
        }
        $exe = 'winget'
    } elseif ($pkgSource -eq 'choco') {
        $arguments = @('install', $pkgId, '-y')
        if ($pkgCustom -ne '') {
            $arguments += $pkgCustom
        }
        $exe = 'choco'
    } else {
        Log "Unknown source '$pkgSource' for $pkgId, skipping."
        continue
    }

    $maxRetries = 3
    $retryDelay = 5
    $attempt = 1
    $success = $false

    while (-not $success -and $attempt -le $maxRetries) {
        Log "Attempt $attempt for $pkgId..."

        $res = Start-ProcessAndWait -FilePath $exe -Arguments $arguments -TimeoutSeconds $processTimeoutSeconds

        if ($res.StdOut) { Log ('OUT: ' + ($res.StdOut | Select-Object -First 20)) }
        if ($res.StdErr) { Log ('ERR: ' + ($res.StdErr | Select-Object -First 20)) }

        if ($res.Success) {
            Log "$pkgId installed successfully (exit $($res.ExitCode))."
            $success = $true
            break
        } else {
            Log "$pkgId installation failed. Exit=$($res.ExitCode). TimedOut=$($res.TimedOut -eq $true)."
            if ($attempt -lt $maxRetries) {
                Log "Retrying in $retryDelay seconds..."
                Start-Sleep -Seconds $retryDelay
                $retryDelay = [math]::Min(60, $retryDelay * 2)  # backoff (cap 60s)
            }
            $attempt++
        }
    }

    if (-not $success) {
        Log "Failed to install $pkgId after $maxRetries attempts."
    } else {
        if ($pkg.ContainsKey('postInstall') -and $pkg.postInstall -is [scriptblock]) {
            & $pkg.postInstall
        }
    }

}

# install AutoHotkey compiler
& "$env:LOCALAPPDATA\Programs\AutoHotkey\v2\AutoHotkey64.exe" "$PSScriptRoot\install-ahk2exe.ahk"

# TODO: upgrade rustc...
# TODO: install actual python release...
