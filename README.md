# HTML Email Signature

An Outlook-friendly HTML email signature with clickable links and buttons, built to display correctly in email clients that don't support modern CSS.

**Live preview:** https://sburbo42.github.io/email-signature/
![Email signature displayed in an Outlook test email](screenshot.png)

## HTML preview features

- Initials badge, name, title, and contact links
- Three clickable buttons (View Portfolio, GitHub, LinkedIn)
- No hosted images needed
- Clearly marked EDIT sections so text and links can be updated without rebuilding the signature

## Built With

- HTML tables for layout
- Inline CSS

## Why Tables and Inline Styles?

Outlook renders email with an older engine that ignores most modern CSS, including Flexbox, CSS Grid, and external stylesheets. To make the signature look the same for every recipient, I:

- Used nested tables instead of Flexbox or Grid for layout
- Put styles inline on each element, with `bgcolor` attributes as a backup for background colors
- Built the buttons as styled table cells with links, since real buttons and JavaScript don't work in email
- Used web-safe fonts (Arial, Helvetica)

Rounded corners may appear square in some versions of Outlook. Everything else displays the same.

## How to Use It in Outlook

1. Open the live preview in your browser.
2. Select everything (Ctrl+A) and copy it (Ctrl+C).
3. In Outlook, go to **Settings > Signatures**, create a new signature, and paste it in.
4. Send yourself a test email to check how it looks.

## How to Edit It

Open `index.html` and look for comments that start with `EDIT`. Each one marks a section you can safely change:

- **Initials badge:** the letters and the color
- **Name and title**
- **Contact links:** the email address and website
- **Buttons:** the button text and the `href` link on each one

To change the brand color, replace every instance of `#5B3FA8` with your new color.

## Generate a classic Outlook signature with PowerShell

On Windows, edit `SignatureSettings.xml`, then run in PowerShell:

```powershell
.\Create-OutlookSignature.ps1
```

In `Offline` mode, set the first name, last name, email and optional display name,
title and phone in the XML. If display name is empty, the first and last names
are combined. In `Online` mode, the current Windows user is looked up in Active
Directory; name, title and email come from AD, and the phone is the AD mobile
number or, if absent, telephone number. First name, last name and email are
required in both modes; phone and title may be blank. Online mode requires
access to a domain and the Windows Directory Services APIs; it does not fall
back to the offline values.

Set the six-digit hex colors and edit, add or remove `Button` elements to
configure their labels and HTTP(S) URLs. Set `Avatar/Type` to `Initials` for the
first letters of the first and last names, or to `Logo` for an image. Some
Outlook versions render the initials badge square rather than round.

To use a logo, generate encrypted XML content **as the Windows user who will
run the script**, on that user's computer:

```powershell
.\Create-OutlookSignature.ps1 -EncryptLogoPath C:\path\logo.png
```

Paste the resulting text into `Avatar/EncryptedLogo` and set `Avatar/Type` to
`Logo`. PNG, JPEG and GIF are supported. The XML contains Windows DPAPI
CurrentUser-protected image bytes, not a portable encryption format: another
user or computer normally cannot decrypt them. Create the encrypted value
separately for each user. The generated signature also stores the decrypted
image in its signature assets folder so Outlook can include it in
outgoing messages; encryption does not conceal it from recipients.

The XML `Output/Location` controls where the script writes `EmailSignature.htm`
(or the configured signature name) and any logo assets:

- `Script` (the default, including when `Output` is absent): the script's folder.
- `Outlook`: both `%APPDATA%\Microsoft\Signatures` and
  `%APPDATA%\Microsoft\Signaturer` in the current user's profile.
- `Custom`: the directory in `Output/CustomPath`. Relative paths are resolved
  against the script's folder; directories are created if needed.

The script also enables Outlook 2013/2016's **Send Pictures With Document**
setting for the current user unless `-SkipRegistry` is used. Select the
signature in classic Outlook's signature settings; the script does not make it
the default. New Outlook and Outlook on the web do not use these local signature
files.

Use `-ConfigPath` to select another XML file. For a preview or automated test,
use `-OutputDirectory <path> -SkipRegistry` to override the XML location and
write to a single directory without changing the registry. A relative
`-OutputDirectory` is resolved against the current working directory.