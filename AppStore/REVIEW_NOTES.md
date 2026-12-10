# App Review Notes

The text between the rules goes in App Store Connect → Distribution → the version being submitted →
App Review Information → Notes (4,000 characters at most). It answers App Review's standard
questions for a new app: purpose, setup, external services, regional differences, regulated
status and purchases.

---

A screen recording made on a Mac running macOS 27.2.1 is attached. It starts with launching SimpleCalc from the Dock and shows typical calculations, the History panel and the Settings window.

1. PURPOSE AND AUDIENCE
SimpleCalc is a desk calculator for anyone who does everyday arithmetic on a Mac: bills, budgets, invoices, homework. The built-in tools either forget each calculation as soon as you start the next one or make you work with a mouse. SimpleCalc works entirely from the keyboard, shows the answer as you type, and keeps every calculation in a history you can search, star, annotate and export.

2. HOW TO USE IT (no account, no login, no sample files needed)
- Launch the app. The calculator is ready immediately.
- Type with the keyboard or click the buttons, for example 2+3*4 (the answer, 14, appears as you type), then press Return or = to finish. Parentheses, percent and ± work. Escape clears, Delete removes the last character.
- Click the clock button in the toolbar to open History. Each finished calculation is listed by day with a daily total. Click the star to favorite an entry, add a note to it, search, filter by date, or double-click an entry to load it back into the calculator. The ⋯ menu exports the history as CSV or PDF (through the standard Save panel) or clears it.
- ⌘C copies the result and ⌘V pastes a number into the calculator.
- SimpleCalc ▸ Settings… (⌘,) sets the number of decimal places and lets the user choose one of six app icons, which changes the Dock icon while SimpleCalc is running.

3. EXTERNAL SERVICES
None. SimpleCalc makes no network connections and has no network entitlement. It uses no third-party services, SDKs, analytics, advertising, AI services, payment processors, iCloud or data providers. History and settings are stored only on the Mac, in the app's own sandbox container. The developer collects no data.

4. REGIONAL DIFFERENCES
All features are the same in every region. Only number formatting follows the Mac's region setting: the decimal and grouping separators (1,234.5 in the US, 1.234,5 in Germany, 1 234,5 in France). The app is in English and is available in every territory except China mainland.

5. REGULATED INDUSTRY AND THIRD-PARTY MATERIAL
Not applicable. SimpleCalc is a general-purpose calculator. It is not a financial, medical or other regulated service, and it contains no third-party or protected content.

6. IN-APP PURCHASES
None. SimpleCalc is free, with no in-app purchases, subscriptions or paid features. It has no accounts and no user-generated content shared with other people.

---

## Screen recording checklist

App Review wants a recording made on a physical Mac running the latest macOS, starting with the
app's launch.

Before recording:
- System Settings → General → Software Update shows the Mac is up to date.
- Turn on Do Not Disturb, and close windows with anything private in them.
- Quit SimpleCalc and keep it in the Dock.

Record (about one to two minutes) with ⌘⇧5 → Record Entire Screen:
1. Click SimpleCalc in the Dock.
2. Type `2+3*4`, then Return. Type `(2+3)*4`, then Return.
3. Type `200+15%`, then Return.
4. Press ⌘C, press Escape, then press ⌘V.
5. Click the clock button. Star an entry, add a note, and double-click an entry to load it.
6. Open the ⋯ menu to show Export CSV, Export PDF and Clear History (cancel out).
7. Press ⌘, and pick a different app icon. Show the Dock icon change, then pick Amber again.
8. Quit SimpleCalc and stop the recording from the menu bar.

Save the recording to `~/Dropbox/Screenshots`.
