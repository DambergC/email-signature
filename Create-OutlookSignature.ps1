<#
Creates an Outlook HTML signature from SignatureSettings.xml.
Use -EncryptLogoPath to generate a DPAPI-protected logo for the XML file.
#>
[CmdletBinding(DefaultParameterSetName = 'Create')]
param(
    [Parameter(ParameterSetName = 'Create')]
    [string]$ConfigPath = (Join-Path $PSScriptRoot 'SignatureSettings.xml'),

    [Parameter(ParameterSetName = 'Create')]
    [string]$OutputDirectory,

    [Parameter(ParameterSetName = 'Create')]
    [switch]$SkipRegistry,

    [Parameter(Mandatory = $true, ParameterSetName = 'EncryptLogo')]
    [string]$EncryptLogoPath
)

$ErrorActionPreference = 'Stop'

if ($PSCmdlet.ParameterSetName -eq 'EncryptLogo') {
    Add-Type -AssemblyName System.Security
    $bytes = [System.IO.File]::ReadAllBytes((Resolve-Path -LiteralPath $EncryptLogoPath).Path)
    $encrypted = [System.Security.Cryptography.ProtectedData]::Protect(
        $bytes, $null, [System.Security.Cryptography.DataProtectionScope]::CurrentUser)
    [Convert]::ToBase64String($encrypted)
    return
}

function Encode-Html([string]$Value) {
    [System.Net.WebUtility]::HtmlEncode($Value)
}

function Get-RequiredValue([string]$Value, [string]$Name) {
    if ([string]::IsNullOrWhiteSpace($Value)) {
        throw "The setting '$Name' is required."
    }
    return $Value.Trim()
}

function Get-Color([string]$Value, [string]$Name) {
    if ($Value -notmatch '^#[0-9a-fA-F]{6}$') {
        throw "The setting '$Name' must be a six-digit hex color (for example #5B3FA8)."
    }
    return $Value
}

function Get-Initial([string]$Value) {
    if ([string]::IsNullOrWhiteSpace($Value)) { return '' }
    return [System.Globalization.StringInfo]::GetNextTextElement($Value.Trim()).ToUpperInvariant()
}

$settings = New-Object System.Xml.XmlReaderSettings
$settings.DtdProcessing = [System.Xml.DtdProcessing]::Prohibit
$settings.XmlResolver = $null
$reader = [System.Xml.XmlReader]::Create((Resolve-Path -LiteralPath $ConfigPath).Path, $settings)
try {
    $xml = New-Object System.Xml.XmlDocument
    $xml.XmlResolver = $null
    $xml.Load($reader)
}
finally {
    $reader.Dispose()
}
$config = $xml.SignatureSettings
if (-not $config) { throw 'The XML root must be SignatureSettings.' }

$signatureName = Get-RequiredValue $config.SignatureName 'SignatureName'
if ($signatureName -match '[<>:"/\\|?*\x00-\x1f]' -or $signatureName -match '[. ]$' -or
    $signatureName -match '^(?i:CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(\..*)?$') {
    throw 'SignatureName must be a valid Windows file name.'
}

switch ([string]$config.Mode) {
    'Offline' {
        $firstName = [string]$config.Offline.FirstName
        $lastName = [string]$config.Offline.LastName
        $displayName = [string]$config.Offline.DisplayName
        $title = [string]$config.Offline.Title
        $email = [string]$config.Offline.Email
        $phone = [string]$config.Offline.Phone
    }
    'Online' {
        $userName = Get-RequiredValue $env:USERNAME 'USERNAME'
        # Escape LDAP filter metacharacters, including NUL.
        $escapedUserName = $userName.Replace('\', '\5c').Replace('*', '\2a').Replace('(', '\28').Replace(')', '\29').Replace([string][char]0, '\00')
        $searcher = New-Object System.DirectoryServices.DirectorySearcher
        try {
            $searcher.Filter = "(&(objectCategory=person)(objectClass=user)(sAMAccountName=$escapedUserName))"
            foreach ($property in @('givenName', 'sn', 'displayName', 'title', 'mail', 'mobile', 'telephoneNumber')) {
                [void]$searcher.PropertiesToLoad.Add($property)
            }
            $result = $searcher.FindOne()
            if (-not $result) { throw "No Active Directory user was found for '$userName'." }
            $firstName = [string]$result.Properties['givenName'][0]
            $lastName = [string]$result.Properties['sn'][0]
            $displayName = [string]$result.Properties['displayName'][0]
            $title = [string]$result.Properties['title'][0]
            $email = [string]$result.Properties['mail'][0]
            $phone = [string]$result.Properties['mobile'][0]
            if (-not $phone) { $phone = [string]$result.Properties['telephoneNumber'][0] }
        }
        finally {
            $searcher.Dispose()
        }
    }
    default { throw "Mode must be 'Offline' or 'Online'." }
}

$firstName = Get-RequiredValue $firstName 'FirstName'
$lastName = Get-RequiredValue $lastName 'LastName'
$email = Get-RequiredValue $email 'Email'
if ($email -notmatch '^[^\s@<>";,]+@[^\s@<>";,]+$') {
    throw 'Email must be a single email address.'
}
if ([string]::IsNullOrWhiteSpace($displayName)) { $displayName = "$firstName $lastName" }
$accent = Get-Color ([string]$config.Colors.Accent) 'Colors.Accent'
$text = Get-Color ([string]$config.Colors.Text) 'Colors.Text'
$heading = Get-Color ([string]$config.Colors.Heading) 'Colors.Heading'
$muted = Get-Color ([string]$config.Colors.Muted) 'Colors.Muted'
$background = Get-Color ([string]$config.Colors.Background) 'Colors.Background'
$buttonText = Get-Color ([string]$config.Colors.ButtonText) 'Colors.ButtonText'

$buttons = @()
foreach ($button in $config.Buttons.Button) {
    $label = Get-RequiredValue ([string]$button.Name) 'Buttons.Button.Name'
    $url = Get-RequiredValue ([string]$button.Url) 'Buttons.Button.Url'
    $uri = $null
    if (-not [Uri]::TryCreate($url, [UriKind]::Absolute, [ref]$uri) -or
        $uri.Scheme -notin @('http', 'https')) {
        throw "Button '$label' must have an absolute HTTP or HTTPS URL."
    }
    $buttons += '<td bgcolor="{0}" style="background-color:{0}; padding:7px 14px;"><a href="{1}" style="color:{2}; font-size:12px; font-weight:bold; text-decoration:none; font-family:Arial, Helvetica, sans-serif;">{3}</a></td><td width="8">&nbsp;</td>' -f $accent, (Encode-Html $url), $buttonText, (Encode-Html $label)
}

$logoBytes = $null
$logoExtension = $null
switch ([string]$config.Avatar.Type) {
    'Initials' {
        $initials = Encode-Html ((Get-Initial $firstName) + (Get-Initial $lastName))
        $avatar = '<table cellpadding="0" cellspacing="0" border="0" role="presentation"><tr><td width="64" height="64" align="center" valign="middle" bgcolor="{0}" style="width:64px; height:64px; background-color:{0}; border-radius:32px; color:{1}; font-size:24px; font-weight:bold;">{2}</td></tr></table>' -f $accent, $buttonText, $initials
    }
    'Logo' {
        $encodedLogo = Get-RequiredValue ([string]$config.Avatar.EncryptedLogo) 'Avatar.EncryptedLogo'
        Add-Type -AssemblyName System.Security
        try {
            $logoBytes = [System.Security.Cryptography.ProtectedData]::Unprotect(
                [Convert]::FromBase64String($encodedLogo), $null,
                [System.Security.Cryptography.DataProtectionScope]::CurrentUser)
        }
        catch {
            throw "Could not decrypt Avatar.EncryptedLogo using the current Windows user: $($_.Exception.Message)"
        }
        if ($logoBytes.Length -ge 8 -and [BitConverter]::ToString($logoBytes, 0, 8) -eq '89-50-4E-47-0D-0A-1A-0A') {
            $logoExtension = 'png'
        }
        elseif ($logoBytes.Length -ge 3 -and [BitConverter]::ToString($logoBytes, 0, 3) -eq 'FF-D8-FF') {
            $logoExtension = 'jpg'
        }
        elseif ($logoBytes.Length -ge 6 -and [System.Text.Encoding]::ASCII.GetString($logoBytes, 0, 6) -in @('GIF87a', 'GIF89a')) {
            $logoExtension = 'gif'
        }
        else { throw 'The decrypted logo must be a PNG, JPEG, or GIF image.' }
        $logoRelativePath = [Uri]::EscapeDataString("$($signatureName)_files") + "/logo.$logoExtension"
        $avatar = '<img src="{0}" width="64" alt="" style="width:64px; height:auto; border:0;" />' -f (Encode-Html $logoRelativePath)
    }
    default { throw "Avatar.Type must be 'Initials' or 'Logo'." }
}

$htmlName = Encode-Html $displayName
$htmlTitle = Encode-Html $title
$htmlEmail = Encode-Html $email
$emailParts = $email.Split('@')
$emailLink = Encode-Html ([Uri]::EscapeDataString($emailParts[0]) + '@' + [Uri]::EscapeDataString($emailParts[1]))
$htmlPhone = Encode-Html $phone
$titleRow = if ($title) { "<p style=`"margin:2px 0 10px 0; font-size:13px; color:$accent;`">$htmlTitle</p>" } else { '' }
$phoneRow = if ($phone) { "<p style=`"margin:0 0 4px 0; font-size:13px;`"><span style=`"color:$muted;`">Phone:</span> $htmlPhone</p>" } else { '' }
$buttonRow = if ($buttons.Count) { '<table cellpadding="0" cellspacing="0" border="0" role="presentation"><tr>' + ($buttons -join '') + '</tr></table>' } else { '' }
$html = @"
<html>
<head><meta http-equiv="Content-Type" content="text/html; charset=utf-8" /></head>
<body style="margin:0; padding:24px; background-color:$background;">
<table cellpadding="0" cellspacing="0" border="0" role="presentation" style="border-collapse:collapse; font-family:Arial, Helvetica, sans-serif; color:$text;">
  <tr>
    <td valign="top" style="padding:0 16px 0 0;">$avatar</td>
    <td width="2" bgcolor="$accent" style="width:2px; background-color:$accent; font-size:1px; line-height:1px;">&nbsp;</td>
    <td valign="top" style="padding:0 0 0 16px;">
      <p style="margin:0; font-size:18px; font-weight:bold; color:$heading;">$htmlName</p>
      $titleRow
      <p style="margin:0 0 4px 0; font-size:13px;"><span style="color:$muted;">Email:</span> <a href="mailto:$emailLink" style="color:$text; text-decoration:none;">$htmlEmail</a></p>
      $phoneRow
      $buttonRow
    </td>
  </tr>
</table>
</body>
</html>
"@

if ($OutputDirectory) {
    $directories = @($OutputDirectory)
}
else {
    $location = [string]$config.Output.Location
    if ([string]::IsNullOrWhiteSpace($location)) { $location = 'Script' }
    switch ($location.Trim()) {
        'Script' { $directories = @($PSScriptRoot) }
        'Outlook' {
            if (-not $env:APPDATA) { throw 'APPDATA is not set; cannot use the Outlook output location.' }
            $directories = @((Join-Path $env:APPDATA 'Microsoft\Signatures'), (Join-Path $env:APPDATA 'Microsoft\Signaturer'))
        }
        'Custom' {
            $path = Get-RequiredValue ([string]$config.Output.CustomPath) 'Output.CustomPath'
            if (-not [System.IO.Path]::IsPathRooted($path)) { $path = Join-Path $PSScriptRoot $path }
            $directories = @($path)
        }
        default { throw "Output.Location must be 'Script', 'Outlook', or 'Custom'." }
    }
}
foreach ($directory in $directories) {
    $directory = (New-Item -Path $directory -ItemType Directory -Force).FullName
    if ($logoBytes) {
        $imageDirectory = Join-Path $directory "$($signatureName)_files"
        [void](New-Item -Path $imageDirectory -ItemType Directory -Force)
        [System.IO.File]::WriteAllBytes((Join-Path $imageDirectory "logo.$logoExtension"), $logoBytes)
    }
    [System.IO.File]::WriteAllText((Join-Path $directory "$signatureName.htm"), $html, [System.Text.UTF8Encoding]::new($true))
}

if (-not $SkipRegistry) {
    foreach ($version in @('15.0', '16.0')) {
        $key = "HKCU:\Software\Microsoft\Office\$version\Outlook\Options\Mail"
        if (-not (Test-Path -LiteralPath $key)) {
            [void](New-Item -Path $key -Force)
        }
        [void](New-ItemProperty -Path $key -Name 'Send Pictures With Document' -Value 1 -PropertyType DWord -Force)
    }
}
