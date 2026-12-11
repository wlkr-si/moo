# App Store listing

Version 1.0 (build 7) is live. Version 1.0.1 is a draft in App Store Connect with everything below: the new subtitle, keywords, description, screenshots and App Preview. It still needs a build and submitting.

| Field | Value |
| --- | --- |
| Name | Moo: Baby Tracker |
| Subtitle | Breastfeeding side tracker |
| Category | Health and Fitness |
| Price | Free, no in-app purchases |
| Age rating | 4+ |
| Privacy | Data Not Collected |
| Support URL | https://moo.wlkr.si |
| Privacy policy URL | https://moo.wlkr.si/privacy |
| Keywords | nursing,breast,feeding,newborn,infant,lactation,postpartum,mom,widget,lock screen,alarm,log,nurse |

## Screenshots

In listing order. 6.9 inch (1320 x 2868) in `screenshots`, 6.3 inch (1206 x 2622) in `screenshots/6.3`. Each is a headline over a framed iPhone showing the real app, captured from the current build in the simulator.

1. "Which side next? Right on your Lock Screen." The Lock Screen with Moo's rectangular and circular widgets, and the rectangular widget enlarged
2. "Tap a side. Moo remembers." Two phones: Left filled 2h 14m ago, then Right tapped and filled, "now"
3. "Feed times ring like an alarm." The Dinner bell with seven feed times
4. "Made for 3 AM." The main screen in Dark Mode, Daisy asleep
5. "Every feed, day by day." History with the Day ring
6. "A night light for the nursery." Night light
7. "No account. No ads. No bull." The menu, in light and dark

Header: `header/moo-header.png` (3840 x 1646), Daisy beside the Lock Screen and the main screen, everything important in the middle.

App Preview: `preview/moo-preview.mp4` (886 x 1920, H.264, 30 fps, 27 seconds), recorded from the app in the simulator: logging a feed, the menu, History, the Dinner bell and the night light. No frames or text.

Sources and how to rebuild them: `design/README.md`.

## What's New in 1.0.1

Ask Siri "Moo, which side?" and she tells you which side is next and how long it has been, even with the phone locked and your hands full.

New Auto appearance: Moo turns dark at 9 PM and light again at 7 AM, while the rest of your phone stays as it is.

Three new app icons: Strawberry, Blueberry and Chocolate.

Daisy is bundled up for winter in a knit hat and scarf.

## Promotional text

Which side next? Moo knows.

## Description

Moo remembers which side you fed on last, so you don't have to.

Tap Left or Right on your Lock Screen when a feed starts. Moo shows the side you fed on last and how long it has been, right on your Lock Screen, your Home Screen and in StandBy on the nightstand.

• One tap from the Lock Screen, the Home Screen, Control Center, the Action Button or Siri ("Moo left").
• Hands full? Ask Siri "Moo, which side?" and hear which side is next and how long it has been.
• The side you fed on last is always the filled one, so you know to switch. The time since is always there.
• History keeps every feed, with a little day ring that shows your rhythm.
• A Dinner bell for the feed times you set. Each one goes off like an alarm until you stop it. Choose Sound, which rings even on silent, or Vibrate.
• A night light for dark nurseries.
• Six app icons, from Spot to Chocolate.
• Made for 3 AM: warm darks, big buttons, and no sound unless you ask for it. Daisy moos only when you tap her, and the Dinner bell rings only at the times you set.

No account. No ads. No bull. Everything stays on your phone.

Free and open source.


## App Review notes

Pasted into App Review Information, Notes. Version 1.0 answered Apple's 2.1 Information Needed request of 2026-12-04 with a screen recording; from 1.0.1 item 1 points back to it.

1. Screen recording: given with version 1.0, captured on a physical iPhone 17 Pro Max. The flows it shows (logging a feed, History, the Dinner bell, logging from the Lock Screen widget) are unchanged. Moo has no accounts, no sign-in, no user-generated content shared with anyone, and no paid content.

2. Purpose and audience: Moo is a free breastfeeding side tracker for nursing parents of newborns. At night, half asleep, parents forget which side the baby fed on last and how long ago. Moo answers that at a glance and logs a feed with one tap from the Lock Screen, so a parent holding a baby doesn't have to unlock the phone and open an app. The Dinner bell rings at the feed times the parent sets.

3. Setup and main features: no login, no setup and no sample files. Open Moo and tap Left or Right to log a feed. The filled side is the one fed on last, with the time since. The menu button (four squares) opens History (tap a feed to change its side or time, swipe to delete), Dinner bell, Night light, App Icon, Daisy, Lock Screen help, Settings and About.
Lock Screen widget: long-press the Lock Screen, tap Customize, choose the Lock Screen, tap the widget area and add Moo, then tap Left or Right. Moo also has Home Screen widgets, Control Center controls and Siri phrases ("Moo left", "Moo right", and "Moo which side", which answers out loud without opening the app).
Dinner bell: menu, then Dinner bell. Add a time, or tap Try it to hear the bell a few seconds later. Sound or Vibrate sets whether bells ring or only vibrate. The first time a bell is added, iOS asks to let Moo set alarms; allow it so bells can ring.

4. External services: none. Moo runs entirely on the device with Apple frameworks only (SwiftUI, WidgetKit, App Intents, AlarmKit, ActivityKit). No network access, servers, third-party SDKs, analytics, AI services, logins or payments. Feeds are stored in one file on the device.

5. Regional differences: none. Moo works the same in every region where it is available.

6. Regulated industry and third-party material: Moo is not a medical device and gives no medical advice; it only records which side and when, as a personal log. It contains no protected third-party material. The cow sounds are public domain recordings (CC0 1.0, Freesound), the dinner bell sound was synthesized for Moo, and all art is original.
