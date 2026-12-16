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
$Logo = "Trivselhus.png"
$SignatureName = "MaintAid_Trivselhus"
$reklambild1 = "1.png"
#$reklambild2 = "2.png"


$Filter = "(&(objectCategory=User)(samAccountName=$UserName))"
$Searcher = New-Object System.DirectoryServices.DirectorySearcher
$Searcher.Filter = $Filter
$ADUserPath = $Searcher.FindOne()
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

#Create the actuall file
#Create the actuall file
if (!(Test-Path -Path $env:APPDATA\microsoft\signatures)){ mkdir $env:APPDATA\microsoft\signatures }
Copy-Item -Path "$PSScriptRoot\$Logo" -Destination $env:APPDATA\microsoft\signatures -Force
Copy-Item -Path "$PSScriptRoot\pictures\$reklambild1" -Destination $env:APPDATA\microsoft\signatures -Force
Copy-Item -Path "$PSScriptRoot\pictures\$reklambild2" -Destination $env:APPDATA\microsoft\signatures -Force

if (!(Test-Path -Path $env:APPDATA\microsoft\signaturer)){ mkdir $env:APPDATA\microsoft\signaturer }
Copy-Item -Path "$PSScriptRoot\$Logo" -Destination $env:APPDATA\microsoft\signaturer -Force
Copy-Item -Path "$PSScriptRoot\pictures\$reklambild1" -Destination $env:APPDATA\microsoft\signaturer -Force
Copy-Item -Path "$PSScriptRoot\pictures\$reklambild2" -Destination $env:APPDATA\microsoft\signaturer -Force

$domaincheck = Test-NetConnection -ComputerName korsberga.local -WarningAction SilentlyContinue -InformationLevel Quiet


$Html | Out-File "$env:APPDATA\microsoft\signatures\$SignatureName.htm" -Force
$Html | Out-File "$env:APPDATA\microsoft\signaturer\$SignatureName.htm" -Force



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
