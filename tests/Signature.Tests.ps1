$ErrorActionPreference = 'Stop'
$script = Join-Path $PSScriptRoot '../Create-OutlookSignature.ps1'
$example = Join-Path $PSScriptRoot '../SignatureSettings.xml'
$temp = Join-Path ([System.IO.Path]::GetTempPath()) ("signature-tests-" + [guid]::NewGuid())
[void](New-Item -ItemType Directory -Path $temp)

function Assert([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

function Assert-Throws([scriptblock]$Action, [string]$Expected) {
    try { & $Action }
    catch {
        if ($_.Exception.Message -like "*$Expected*") { return }
        throw "Expected error containing '$Expected', got: $($_.Exception.Message)"
    }
    throw "Expected error containing '$Expected'."
}

try {
    $config = [xml](Get-Content -LiteralPath $example -Raw)
    $config.SignatureSettings.Offline.DisplayName = 'Jane & <Doe>'
    $config.SignatureSettings.Offline.Phone = '+1 555 0100'
    $config.SignatureSettings.Buttons.Button[0].Name = 'Go & see'
    $config.SignatureSettings.Buttons.Button[0].Url = 'https://example.com/?a=1&b=2'
    $config.SignatureSettings.Colors.Accent = '#123456'
    $configPath = Join-Path $temp 'config.xml'
    $config.Save($configPath)
    $output = Join-Path $temp 'output'
    & $script -ConfigPath $configPath -OutputDirectory $output -SkipRegistry
    $html = [System.IO.File]::ReadAllText((Join-Path $output 'EmailSignature.htm'))
    Assert ($html.Contains('Jane &amp; &lt;Doe&gt;')) 'Display name was not HTML-encoded.'
    Assert ($html.Contains('>JD</td>')) 'Initials are missing.'
    Assert ($html.Contains('+1 555 0100')) 'Phone is missing.'
    Assert ($html.Contains('href="mailto:jane@example.com"')) 'Email link is missing.'
    Assert ($html.Contains('Go &amp; see')) 'Button label was not HTML-encoded.'
    Assert ($html.Contains('https://example.com/?a=1&amp;b=2')) 'Button URL was not HTML-encoded.'
    Assert ($html.Contains('#123456')) 'Configured color is missing.'

    $config.SignatureSettings.Offline.DisplayName = ''
    $config.SignatureSettings.Offline.Phone = ''
    $config.SignatureSettings.Buttons.RemoveAll()
    $config.Save($configPath)
    & $script -ConfigPath $configPath -OutputDirectory $output -SkipRegistry
    $html = [System.IO.File]::ReadAllText((Join-Path $output 'EmailSignature.htm'))
    Assert ($html.Contains('Jane Doe')) 'Display-name fallback is missing.'
    Assert (-not $html.Contains('Phone:')) 'Empty phone should be omitted.'
    Assert (-not $html.Contains('Go &amp; see')) 'Removed buttons should be omitted.'
    Push-Location $temp
    try {
        & $script -ConfigPath $configPath -OutputDirectory 'relative' -SkipRegistry
        Assert (Test-Path -LiteralPath (Join-Path $temp 'relative/EmailSignature.htm')) 'Relative output directory was not respected.'
    }
    finally { Pop-Location }

    $isolatedScript = Join-Path $temp 'Create-OutlookSignature.ps1'
    Copy-Item -LiteralPath $script -Destination $isolatedScript
    $config = [xml](Get-Content -LiteralPath $example -Raw)
    $config.Save($configPath)
    Push-Location $output
    try { & $isolatedScript -ConfigPath $configPath -SkipRegistry }
    finally { Pop-Location }
    $defaultFile = Join-Path $temp 'EmailSignature.htm'
    Assert (Test-Path -LiteralPath $defaultFile) 'Default output was not written beside the script.'
    Remove-Item -LiteralPath $defaultFile
    [void]$config.SignatureSettings.RemoveChild($config.SignatureSettings.Output)
    $config.Save($configPath)
    & $isolatedScript -ConfigPath $configPath -SkipRegistry
    Assert (Test-Path -LiteralPath $defaultFile) 'Missing Output should default to the script directory.'

    $config = [xml](Get-Content -LiteralPath $example -Raw)
    $config.SignatureSettings.Output.Location = 'Custom'
    $config.SignatureSettings.Output.CustomPath = 'custom/relative'
    $config.Save($configPath)
    Push-Location $output
    try { & $isolatedScript -ConfigPath $configPath -SkipRegistry }
    finally { Pop-Location }
    Assert (Test-Path -LiteralPath (Join-Path $temp 'custom/relative/EmailSignature.htm')) 'Relative custom path should be resolved against the script directory.'
    $custom = Join-Path $temp 'absolute-custom'
    $config.SignatureSettings.Output.CustomPath = $custom
    $config.Save($configPath)
    & $isolatedScript -ConfigPath $configPath -SkipRegistry
    Assert (Test-Path -LiteralPath (Join-Path $custom 'EmailSignature.htm')) 'Absolute custom path was not respected.'
    $config.SignatureSettings.Output.CustomPath = ''
    $config.Save($configPath)
    Assert-Throws { & $isolatedScript -ConfigPath $configPath -SkipRegistry } "'Output.CustomPath' is required"
    $override = Join-Path $temp 'override'
    & $isolatedScript -ConfigPath $configPath -OutputDirectory $override -SkipRegistry
    Assert (Test-Path -LiteralPath (Join-Path $override 'EmailSignature.htm')) 'OutputDirectory should override XML output settings.'
    $config.SignatureSettings.Output.Location = 'Invalid'
    $config.Save($configPath)
    Assert-Throws { & $isolatedScript -ConfigPath $configPath -SkipRegistry } 'Output.Location must be'

    $config.SignatureSettings.Output.Location = 'Outlook'
    $config.Save($configPath)
    $originalAppData = $env:APPDATA
    try {
        $env:APPDATA = Join-Path $temp 'profile'
        & $isolatedScript -ConfigPath $configPath -SkipRegistry
        foreach ($folder in @('Signatures', 'Signaturer')) {
            Assert (Test-Path -LiteralPath (Join-Path $env:APPDATA "Microsoft/$folder/EmailSignature.htm")) "Outlook output missing from $folder."
        }
        $env:APPDATA = ''
        Assert-Throws { & $isolatedScript -ConfigPath $configPath -SkipRegistry } 'APPDATA is not set'
    }
    finally { $env:APPDATA = $originalAppData }

    $config = [xml](Get-Content -LiteralPath $example -Raw)
    $config.SignatureSettings.Mode = 'Unknown'
    $config.Save($configPath)
    Assert-Throws { & $script -ConfigPath $configPath -OutputDirectory $output -SkipRegistry } "Mode must be"
    $config.SignatureSettings.Mode = 'Offline'
    $config.SignatureSettings.Offline.Email = ''
    $config.Save($configPath)
    Assert-Throws { & $script -ConfigPath $configPath -OutputDirectory $output -SkipRegistry } "'Email' is required"
    $config.SignatureSettings.Offline.Email = 'jane@example.com'
    $config.SignatureSettings.Buttons.Button[0].Url = 'javascript:alert(1)'
    $config.Save($configPath)
    Assert-Throws { & $script -ConfigPath $configPath -OutputDirectory $output -SkipRegistry } 'HTTP or HTTPS'
    $config.SignatureSettings.Buttons.Button[0].Url = 'https://example.com/'
    $config.SignatureSettings.Colors.Accent = 'red;display:none'
    $config.Save($configPath)
    Assert-Throws { & $script -ConfigPath $configPath -OutputDirectory $output -SkipRegistry } 'six-digit hex'
    $config.SignatureSettings.Colors.Accent = '#123456'
    $config.SignatureSettings.SignatureName = '../escape'
    $config.Save($configPath)
    Assert-Throws { & $script -ConfigPath $configPath -OutputDirectory $output -SkipRegistry } 'valid Windows file name'

    if ($env:OS -eq 'Windows_NT') {
        $png = [Convert]::FromBase64String('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/aZkAAAAASUVORK5CYII=')
        $logoPath = Join-Path $temp 'logo.png'
        [System.IO.File]::WriteAllBytes($logoPath, $png)
        $encrypted = & $script -EncryptLogoPath $logoPath
        $config = [xml](Get-Content -LiteralPath $example -Raw)
        $config.SignatureSettings.SignatureName = 'Email#Signature'
        $config.SignatureSettings.Avatar.Type = 'Logo'
        $config.SignatureSettings.Avatar.EncryptedLogo = $encrypted
        $config.Save($configPath)
        & $script -ConfigPath $configPath -OutputDirectory $output -SkipRegistry
        $image = [System.IO.File]::ReadAllBytes((Join-Path $output 'Email#Signature_files/logo.png'))
        Assert ([Convert]::ToBase64String($image) -eq [Convert]::ToBase64String($png)) 'Decrypted logo differs from original.'
        $html = [System.IO.File]::ReadAllText((Join-Path $output 'Email#Signature.htm'))
        Assert ($html.Contains('Email%23Signature_files/logo.png')) 'Logo reference is missing or not URL-encoded.'
        $config.SignatureSettings.Avatar.EncryptedLogo = 'invalid'
        $config.Save($configPath)
        Assert-Throws { & $script -ConfigPath $configPath -OutputDirectory $output -SkipRegistry } 'Could not decrypt'
    }
    else {
        Write-Host 'Skipping Windows DPAPI logo tests.'
    }
    Write-Host 'Signature tests passed.'
}
finally {
    Remove-Item -LiteralPath $temp -Recurse -Force
}
