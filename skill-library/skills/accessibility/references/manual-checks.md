# Manual checks

Do these in each state on your list. The number is the WCAG 2.2 criterion to cite.

## Keyboard

Start at the top of the page. Press `Tab` through all of it, then `Shift+Tab` back. Take a screenshot where the focus matters.

- Everything you can click, you can also reach and use with `Enter`, `Space` or the arrow keys. (2.1.1)
- Focus never gets stuck. (2.1.2)
- The order matches the reading order. (2.4.3)
- You can see where the focus is, and no sticky header or cookie bar covers it completely. (2.4.7, 2.4.11)
- A dialog takes the focus when it opens, keeps it while open, closes with `Escape`, and gives it back to the button that opened it. (2.4.3)
- A page with repeated navigation has a way to skip it. (2.4.1)
- What you can drag also works with a plain click. (2.5.7)
- Focus alone does not submit, navigate or open something. (3.2.1)

## Names and structure

Read the snapshot of the page (`playwright-cli snapshot`) without looking at the screen.

- Every button, link and field has a role and a name that says what it does. (4.1.2)
- The name contains the visible label. (2.5.3)
- State is there too: expanded, selected, checked, disabled. (4.1.2)
- Headings and lists that you see are headings and lists in the snapshot. (1.3.1)
- Images that carry meaning have a text. Decorative ones have none. (1.1.1)
- The page title says which page this is. (2.4.2)
- A message that appears without a focus change, such as "Saved", sits in a `role="status"` or `role="alert"` element. (4.1.3)

## Zoom, color and motion

- At a width of 320 CSS px, nothing is lost and there is no sideways scrolling, except for tables, maps and code. This equals 400% zoom on a 1280 px screen. (1.4.10)
- Text at 200% stays readable and is not cut off. (1.4.4)
- Text contrast is at least 4.5:1, or 3:1 from 24 px, or from 18.66 px in bold. Check hover, disabled-looking, placeholder and error text, in light and dark mode. Disabled controls are exempt. (1.4.3)
- Borders, icons and states you need to understand a control have at least 3:1. (1.4.11)
- Color is never the only signal, for example for an error or a trend. (1.4.1)
- Targets are at least 24 by 24 CSS px, or have enough space around them. (2.5.8)
- Content that moves by itself for more than 5 seconds can be paused. (2.2.2)
- With `playwright-cli set-reduced-motion reduce`, large movement stops. This one is AAA, so report it as a suggestion. (2.3.3)

## Forms

Submit the form empty, then with one wrong value.

- Every field has a visible label. A placeholder is not a label. (3.3.2)
- The error names the field and says what is wrong, in text. (3.3.1)
- The error is linked to its field, for example with `aria-describedby`. (1.3.1)
- The error says how to fix it. (3.3.3)
- A legal, payment or delete step can be checked, corrected or undone. (3.3.4)
- Name, email and address fields have the right `autocomplete`. (1.3.5)
- Sign-in allows pasting and password managers. (3.3.8)
- A flow does not ask for the same data twice. (3.3.7)
