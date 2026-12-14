# HTML Email Signature

An Outlook-friendly HTML email signature with clickable links and buttons, built to display correctly in email clients that don't support modern CSS.

**Live preview:** https://sburbo42.github.io/email-signature/
![Email signature displayed in an Outlook test email](screenshot.png)

## Features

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