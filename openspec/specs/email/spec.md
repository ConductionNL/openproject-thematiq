# E-mail in the house style

## Purpose

OpenProject's e-mails can carry the house style: a band at the top in the primary colour with the app's title and logo, and the organisation's text and legal links underneath. Mail clients drop style sheets, so everything is inline and built from validated token values. Reverse-specced from the shipped code (`OpenProject::Thematiq::Email`, `Store#email_styled?`, `Store#email_footer`, `Store#save_email_settings`, the mail header and footer hooks) for story #228.

## Requirements

### Requirement: E-mail is styled only when an administrator turns it on

E-mail MUST keep OpenProject's own look until an administrator turns the house style on. The organisation's footer text MUST be stored as plain text of at most 1,000 characters with its lines kept; a text that is longer or holds `<` or `>` MUST be refused and MUST change nothing.

#### Scenario: The store keeps plain text only
- GIVEN the house style for e-mail is off
- WHEN an administrator turns it on with the footer "Line one" and "Line two" on two lines, and then tries a footer with markup and one of 1,001 characters
- THEN the footer MUST read the two lines AND the last two attempts MUST be refused

### Requirement: The header band is inline and escapes what it shows

When the house style is on, every e-mail MUST start with a band in the design system's primary colour, with text in the best contrasting of white, the set's ink and `#1b1c1d`, the app's title and, when there is one, the logo from an absolute address. Every style MUST be inline, with no `<style>` element, and the title and the logo address MUST be HTML-escaped.

#### Scenario: The header is inline and escapes the title
- GIVEN the design system `zuiddrecht` and the title `<b>Town</b> & co`
- WHEN the header band is made with a logo address that holds a double quote
- THEN it MUST carry the primary colour inline AND show the title escaped AND escape the quote in the logo address AND hold no `<style>`

### Requirement: The footer keeps the organisation's lines and lists the legal links

When the house style is on, every e-mail MUST end with the organisation's text, HTML-escaped and with its lines kept, and the legal links with their labels, under a line in the primary colour. With no text and no links there MUST be no footer at all.

#### Scenario: The footer keeps lines, escapes text and lists links
- GIVEN the footer text "Gemeente Zuiddrecht" and "Postbus 1 <script>" on two lines and a privacy link
- WHEN the footer is made
- THEN it MUST show both lines with the markup escaped AND link the privacy statement AND an empty text without links MUST make no footer
