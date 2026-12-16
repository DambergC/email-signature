<#
Created:	 2015-02-22
Version:	 1.0
Author       Peter Löfgren
Homepage:    http://syscenramblings.wordpress.com

Disclaimer:
This script is provided "AS IS" with no warranties, confers no rights and 
is not supported by the authors or DeploymentArtist.

Author - Peter Löfgren
    Twitter: @LofgrenPeter
    Blog   : http://syscenramblings.wordpress.com
#>

#Find the User and all values
$UserName = $env:username
$SignatureName = "EmailSignature"


$Filter = "(&(objectCategory=User)(samAccountName=$UserName))"
$Searcher = New-Object System.DirectoryServices.DirectorySearcher
$Searcher.Filter = $Filter
$ADUserPath = $Searcher.FindOne()
if (-not $ADUserPath) {
    throw "No Active Directory user was found for '$UserName'."
}

$ADUser = $ADUserPath.GetDirectoryEntry()
$ADDisplayName = $ADUser.DisplayName
$aduserFIRST = $aduser.givenname
$aduserLAST = $aduser.sn
$ADTitle = $ADUser.Title
$ADMobile = $ADUser.Mobile
$ADFax = $ADUser.facsimileTelephoneNumber
$AdPhone = $ADUser.telephoneNumber
$AdCompany = $ADUser.company
$AdStreet = $ADUser.streetAddress
$AdZip = $ADUser.postalCode
$AdLocation = $ADUser.l
$AdCountry = $ADUser.co
$ADemail = $ADUser.mail
$ADBox = $ADUser.postOfficeBox
$AdIPPhone = $ADUser.ipphone

if($ADMobile)
{
#Create the signaturefile with Mobil
$Html=@"
<html>
<head>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
	<style>
	
	span { font-family:Arial,sans-serif;mso-fareast-font-family:Times New Roman;}
		
	</style>

</head>
<body lang=SV>
<div>

<table border=0 padding=0 cellpadding=0 width="600">
<tr>
<td align="left">
<span style='font-size:10.0pt;color:Black'>
Grattis till ert nya hem från Trivselhus!<p> 
För att hjälpa er att ta hand om det på bästa sätt har vi fyllt appen MaintAid med aviseringar och länkar till skötselanvisningar och råd gällande material och utrustning.<p> 

Att dessa följs är både ekonomiskt fördelaktigt med tanke på materialens livslängd, men även ett krav för att garantierna ska gälla.<P> 

Observera att Trivselhus inte överlämnar några andra skötselanvisningar än dem som finns i appen.<p>

Er unika kod för att ladda hem ert hus är:<p>

<a href="https://backend.trivselhus.se/app/uploads/2022/11/mailsignatur-maintaid-trivselhus.pdf">Följ denna instruktion för att komma igång</a><p>


</span></td>
	
	<tr>
</table>
<br>
<br>

<table border=0 padding=0 cellpadding=0 width="260">

	
<tr>
<td align="center">
<strong>
<span style='text-transform: uppercase;font-size:12.0pt;color:#242E3B;letter-spacing:0.3em'>
$ADUSERFIRST<br>$ADUSERLAST</span></strong></td>

	
	<tr>
<td align="Center">
<span style='text-transform: uppercase;font-size:8.0pt;color:#242E3B'>
$ADTitle
</span>
</td>
</tr>

	
	<tr>
<td align="center" height="20">
	
	
</td>
</tr>



<tr>
<td align="Center">
<span style='text-transform: uppercase;font-size:8.0pt;color:#242E3B'>
Mobil $ADMobile
</span>
</td>
</tr>

	
<tr>
<td align="Center">
<span style='text-transform: uppercase;font-size:8.0pt;color:#242E3B'>
<a href="mailto:$ADemail">$ADemail</a>
</span>    
</td>
</tr>

	


	
<tr>
<td align="Center">
<span style='text-transform: uppercase;font-size:8.0pt;color:#242E3B'>
Tel $AdIPPhone
</span>
</td>
</tr>

	
	<tr>
<td align="Center">
<span style='text-transform: uppercase;font-size:8.0pt;color:#242E3B'>
$AdStreet&nbsp;&nbsp;&nbsp;$Adzip $AdLocation
</span>
</td>
</tr>

	
		<tr>
<td align="Center">
<span style='text-transform: uppercase;font-size:8.0pt;color:#242E3B'>
TRIVSELHUS.SE
</span>
</td>
</tr>
	
	<tr>
<td align="Center">
	<img src="$env:APPDATA\microsoft\signatures\$Logo" />
</td>
</tr>
</table>
<img src="$env:APPDATA\microsoft\signatures\$reklambild1" />
<br>

<br>
$(
  $ExtraPic = ""
  if (Test-Path "$PSScriptRoot\Pictures") {
  if ((Get-ChildItem -Path "$PSScriptRoot\Pictures").count -ge 1) {
    $Pictures = Get-ChildItem -Path "$PSScriptRoot\Pictures" | select name | sort name
    foreach ($Picture in $Pictures) {
$ExtraPic += @"

<img src="$PSScriptRoot\Pictures\$($Picture.Name)" />
<br>
<br>
"@
    }
  }
}
)


</div>
</body>
</html>
"@
}

if (!$ADMobile){
#Create the signaturefile without Mobil
$Html=@"
<html>
<head>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
	<style>
	
	span { font-family:Arial,sans-serif;mso-fareast-font-family:Times New Roman;}
		
	</style>

</head>
<body lang=SV>
<div>
<table border=0 padding=0 cellpadding=0 width="600">
<tr>
<td align="left">
<span style='font-size:10.0pt;color:Black'>
Grattis till ert nya hem från Trivselhus!<p> 
För att hjälpa er att ta hand om det på bästa sätt har vi fyllt appen MaintAid med aviseringar och länkar till skötselanvisningar och råd gällande material och utrustning.<p> 

Att dessa följs är både ekonomiskt fördelaktigt med tanke på materialens livslängd, men även ett krav för att garantierna ska gälla.<P> 

Observera att Trivselhus inte överlämnar några andra skötselanvisningar än dem som finns i appen.<p>

Er unika kod för att ladda hem ert hus är:<p>

<a href="https://backend.trivselhus.se/wp-content/uploads/2022/11/mailsignatur-maintaid-trivselhus.pdf">Följ denna instruktion för att komma igång</a><p>


</span></td>
	
	<tr>
</table>
<br>
<br>
<table border=0 padding=0 cellpadding=0 width="260">

	
<tr>
<td align="center">
<strong>
<span style='text-transform: uppercase;font-size:12.0pt;color:#242E3B;letter-spacing:0.3em'>
$ADUSERFIRST<br>$ADUSERLAST</span></strong></td>

	
	<tr>
<td align="Center">
<span style='text-transform: uppercase;font-size:8.0pt;color:#242E3B'>
$ADTitle
</span>
</td>
</tr>

	
	<tr>
<td align="center" height="20">
	
	
</td>
</tr>



<tr>
<td align="Center">
<span style='text-transform: uppercase;font-size:8.0pt;color:#242E3B'>
Mobil $ADMobile
</span>
</td>
</tr>

	
<tr>
<td align="Center">
<span style='text-transform: uppercase;font-size:8.0pt;color:#242E3B'>
<a href="mailto:$ADemail">$ADemail</a>
</span>    
</td>
</tr>

	


	
<tr>
<td align="Center">
<span style='text-transform: uppercase;font-size:8.0pt;color:#242E3B'>
Tel $AdIPPhone
</span>
</td>
</tr>

	
	<tr>
<td align="Center">
<span style='text-transform: uppercase;font-size:8.0pt;color:#242E3B'>
$AdStreet&nbsp;&nbsp;&nbsp;$Adzip $AdLocation
</span>
</td>
</tr>

	
		<tr>
<td align="Center">
<span style='text-transform: uppercase;font-size:8.0pt;color:#242E3B'>
TRIVSELHUS.SE
</span>
</td>
</tr>
	
	<tr>
<td align="Center">
	<img src="$env:APPDATA\microsoft\signatures\$Logo" />
</td>
</tr>
</table>
<img src="$env:APPDATA\microsoft\signatures\$reklambild1" />
<br>

<br>
$(
  $ExtraPic = ""
  if (Test-Path "$PSScriptRoot\Pictures") {
  if ((Get-ChildItem -Path "$PSScriptRoot\Pictures").count -ge 1) {
    $Pictures = Get-ChildItem -Path "$PSScriptRoot\Pictures" | select name | sort name
    foreach ($Picture in $Pictures) {
$ExtraPic += @"

<img src="$PSScriptRoot\Pictures\$($Picture.Name)" />
<br>
<br>
"@
    }
  }
}
)


</div>
</body>
</html>
"@
}

$GivenName = [string]$ADUser.givenName
$Surname = [string]$ADUser.sn
$Initials = ""
if ($GivenName) { $Initials += $GivenName.Substring(0, 1) }
if ($Surname) { $Initials += $Surname.Substring(0, 1) }

$HtmlDisplayName = [System.Net.WebUtility]::HtmlEncode([string]$ADDisplayName)
$HtmlTitle = [System.Net.WebUtility]::HtmlEncode([string]$ADTitle)
$HtmlEmail = [System.Net.WebUtility]::HtmlEncode([string]$ADemail)
$HtmlInitials = [System.Net.WebUtility]::HtmlEncode($Initials)

$Html = @"
<html>
<head>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
</head>
<body style="margin:0; padding:24px; background-color:#ffffff;">
<table cellpadding="0" cellspacing="0" border="0" role="presentation" style="border-collapse:collapse; font-family:Arial, Helvetica, sans-serif; color:#333333;">
  <tr>
    <td valign="top" style="padding:0 16px 0 0;">
      <table cellpadding="0" cellspacing="0" border="0" role="presentation">
        <tr>
          <td width="64" height="64" align="center" valign="middle" bgcolor="#5B3FA8" style="width:64px; height:64px; background-color:#5B3FA8; border-radius:32px; color:#ffffff; font-size:24px; font-weight:bold; font-family:Arial, Helvetica, sans-serif;">
            $HtmlInitials
          </td>
        </tr>
      </table>
    </td>
    <td width="2" bgcolor="#5B3FA8" style="width:2px; background-color:#5B3FA8; font-size:1px; line-height:1px;">&nbsp;</td>
    <td valign="top" style="padding:0 0 0 16px;">
      <p style="margin:0; font-size:18px; font-weight:bold; color:#222222;">$HtmlDisplayName</p>
      <p style="margin:2px 0 10px 0; font-size:13px; color:#5B3FA8;">$HtmlTitle</p>
      <p style="margin:0 0 4px 0; font-size:13px;">
        <span style="color:#777777;">Email:</span>
        <a href="mailto:$HtmlEmail" style="color:#333333; text-decoration:none;">$HtmlEmail</a>
      </p>
      <p style="margin:0 0 12px 0; font-size:13px;">
        <span style="color:#777777;">Web:</span>
        <a href="https://sburbo42.github.io/" style="color:#333333; text-decoration:none;">sburbo42.github.io</a>
      </p>
      <table cellpadding="0" cellspacing="0" border="0" role="presentation">
        <tr>
          <td bgcolor="#5B3FA8" style="background-color:#5B3FA8; border-radius:4px; padding:7px 14px;">
            <a href="https://sburbo42.github.io/" style="color:#ffffff; font-size:12px; font-weight:bold; text-decoration:none; font-family:Arial, Helvetica, sans-serif;">View Portfolio</a>
          </td>
          <td width="8" style="width:8px; font-size:1px;">&nbsp;</td>
          <td bgcolor="#ffffff" style="background-color:#ffffff; border:1px solid #5B3FA8; border-radius:4px; padding:6px 13px;">
            <a href="https://github.com/sburbo42" style="color:#5B3FA8; font-size:12px; font-weight:bold; text-decoration:none; font-family:Arial, Helvetica, sans-serif;">GitHub</a>
          </td>
          <td width="8" style="width:8px; font-size:1px;">&nbsp;</td>
          <td bgcolor="#ffffff" style="background-color:#ffffff; border:1px solid #5B3FA8; border-radius:4px; padding:6px 13px;">
            <a href="https://www.linkedin.com/in/sburbo" style="color:#5B3FA8; font-size:12px; font-weight:bold; text-decoration:none; font-family:Arial, Helvetica, sans-serif;">LinkedIn</a>
          </td>
        </tr>
      </table>
    </td>
  </tr>
</table>
</body>
</html>
"@

$SignatureDirectories = @(
    (Join-Path $env:APPDATA "Microsoft\Signatures"),
    (Join-Path $env:APPDATA "Microsoft\Signaturer")
)

foreach ($SignatureDirectory in $SignatureDirectories) {
    if (-not (Test-Path -Path $SignatureDirectory)) {
        New-Item -Path $SignatureDirectory -ItemType Directory -Force | Out-Null
    }

    $SignaturePath = Join-Path $SignatureDirectory "$SignatureName.htm"
    [System.IO.File]::WriteAllText($SignaturePath, $Html, [System.Text.Encoding]::UTF8)
}

$domaincheck = Test-NetConnection -ComputerName korsberga.local -WarningAction SilentlyContinue -InformationLevel Quiet


#Enforce embedded pictures in outlook
if (!(Test-Path -Path HKCU:\Software\Microsoft\Office\15.0\Outlook\Options\Mail)) { New-Item -Path HKCU:\Software\Microsoft\Office\15.0\Outlook\Options\Mail -ItemType Directory -Force }
New-ItemProperty HKCU:\Software\Microsoft\Office\15.0\Outlook\Options\Mail -Name 'Send Pictures With Document' -Value 1 -PropertyType 4 -Force
if (!(Test-Path -Path HKCU:\Software\Microsoft\Office\16.0\Outlook\Options\Mail)) { New-Item -Path HKCU:\Software\Microsoft\Office\16.0\Outlook\Options\Mail -ItemType Directory -Force }
New-ItemProperty HKCU:\Software\Microsoft\Office\16.0\Outlook\Options\Mail -Name 'Send Pictures With Document' -Value 1 -PropertyType 4 -Force

#Set the signature as default for new mails
#if (!(Test-Path -Path HKCU:\Software\Microsoft\Office\15.0\Common\mailsettings)) { New-Item -Path HKCU:\Software\Microsoft\Office\15.0\Common\mailsettings -ItemType Directory -Force }
#New-ItemProperty HKCU:\Software\Microsoft\Office\15.0\Common\MailSettings -Name 'NewSignature' -Value $SignatureName -PropertyType 'String' -Force
#if (!(Test-Path -Path HKCU:\Software\Microsoft\Office\16.0\Common\mailsettings)) { New-Item -Path HKCU:\Software\Microsoft\Office\16.0\Common\mailsettings -ItemType Directory -Force }
#New-ItemProperty HKCU:\Software\Microsoft\Office\16.0\Common\MailSettings -Name 'NewSignature' -Value $SignatureName -PropertyType 'String' -Force

#Set the signature as default for reply mails
#New-ItemProperty HKCU:'\Software\Microsoft\Office\15.0\Common\MailSettings' -Name 'ReplySignature' -Value $SignatureName -PropertyType 'String' -Force
#New-ItemProperty HKCU:'\Software\Microsoft\Office\16.0\Common\MailSettings' -Name 'ReplySignature' -Value $SignatureName -PropertyType 'String' -Force
