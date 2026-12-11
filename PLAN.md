# Moo build plan

Moo is a free, open-source iPhone app that answers one question at 3 AM: **which side next, and how long since the last feed?** It is built Lock Screen first. The app itself is one screen.

What comes next and when: [ROADMAP.md](ROADMAP.md). Design rules: [DESIGN.md](DESIGN.md). Mood board: [design/moodboard.html](design/moodboard.html).

## v1 scope

**In**
- Log a feed as Left or Right with one tap from: the Lock Screen widget, the Home Screen and StandBy widget, two controls (Lock Screen corners, Control Center, Action Button) and Siri ("Moo left", "Moo right").
- Ask Siri "Moo, which side?" and she says which side is next and how long ago the last feed was, without opening Moo, even on a locked phone (1.0.1).
- See the side she fed on last (filled, like a selected switch) and the time since on the Lock Screen (rectangular, circular and inline widgets), the Home Screen and in the app.
- History: a list grouped by day. Swipe to delete. Tap to change the side or the time.
- **Dinner bell:** feed times she sets, each one a daily alarm until she stops it. She picks Sound (a dinner bell, even on silent) or Vibrate. See Dinner bell below.
- Light and dark, Dynamic Type, VoiceOver labels.

**Small extras (quiet, never on the main screen's first glance)**
- **Menu:** one four-squares button on the main screen opens a bento of sticker-colored cards: History, Dinner bell, Night light, App Icon, Daisy, Lock Screen help, Settings (Appearance: System, Auto, Light or Dark; and Daisy's moo) and About.
- **Night light:** tap the Night light card in the menu and the screen becomes a soft, dim, warm glow with the last side and time faintly in the middle. The screen stays awake while it is on. Tap anywhere to leave. For a dark nursery.
- **Day ring:** each day in History opens with a small 24-hour ring, one dot per feed, filled or outlined by side. Her rhythm at a glance, no charts.
- **Alternate icons:** Spot (default), Daisy, and the milk flavors Butter, Strawberry, Blueberry and Chocolate (1.0.1), picked from the App Icon card in the menu.
- **Moo:** tap Daisy, the cow on the main screen, and she gives a soft moo and a wiggle (muted by the silent switch). At night she sleeps: a tap gets a sleepy blink, never a moo. Milestones at 100, 500 and 1,000 feeds, with dairy jokes.

**Out for v1 (each slots in later without reshaping it; the order is in [ROADMAP.md](ROADMAP.md))**
- Feed timers and durations. Live Activities other than the Dinner bell's.
- Bottles and pumping.
- Export.
- Apple Watch. A second phone through iCloud.

**Not doing:** diapers, sleep tracking, and the rest of the roadmap's Not doing list.

## Decisions

| Decision | Choice | Why |
| --- | --- | --- |
| Name | Moo. App Store name "Moo: Baby Tracker" | Her pick. |
| Platform | iPhone only, iOS 26.1 and later | Covers every iPhone that runs iOS 26 (iPhone 11 and newer). One code path, current SwiftUI and widget APIs. |
| Language | Swift 6, SwiftUI, WidgetKit, App Intents | Fully native, no third-party packages. |
| Storage | One JSON file, `feedings.json`, in the App Group container | Every surface (app, widget, control, Siri) reads the file fresh, so nothing goes stale across processes. A year of feeds is about 4,000 rows, a few hundred KB. New fields are optional, so adding things never needs a migration. The Dinner bell's times and switch are in UserDefaults instead, read only by the app. |
| One action | A single `LogFeedingIntent(side:)` powers every surface | Widget buttons, controls, Siri, Shortcuts and the Action Button all run the same code. Fix it once, fixed everywhere. |
| Fixing a mis-tap | A log within 2 minutes of the previous one replaces it | Tapping the wrong side on the Lock Screen is fixed by tapping the right one. A double tap never makes two feeds. |
| What the time means | Time since she tapped | Tap at the start of a feed; feeding intervals are usually counted start to start. |
| What is filled | The side she fed on last | She thinks "which side did I just use". A filled button reads as selected, and tapping a side fills it. Decided 2026-12-01 after a real-phone test; the first build filled the next side and it read backwards. |
| Privacy | No account, no network, no analytics | App Store privacy label: Data Not Collected. Usage numbers come only from Apple's own reports, with nothing added to the app. |
| Project file | XcodeGen `project.yml` is the source of truth; the `.xcodeproj` is generated and not committed | The project stays readable text that any agent can edit. `brew install xcodegen` once. |
| Identity | Bundle `si.wlkr.moo`, widgets `si.wlkr.moo.widgets`, App Group `group.si.wlkr.moo`, team `QP9SJRTA44` | Existing Apple developer account, automatic signing. |
| License | MIT, public repo `wlkr-si/moo` | Open source, as asked. |

## Architecture

```
              Shared/  (compiled into both targets)
   Side · Feeding · FeedingLog (file store) · LogFeedingIntent · Bell · TimeText · Palette
        ▲                                              ▲
        │                                              │
  Moo (app)                                   MooWidgets (extension)
  MooApp · HomeView · HistoryView              LockWidget  (rectangular, circular, inline)
  EditFeedingView · MooShortcuts (Siri)        HomeWidget  (small, also StandBy)
  DinnerBell · DinnerBellView (alarms)         LogLeftControl · LogRightControl
                                               DinnerBellActivity (Live Activity)
```

The rule that keeps it simple: **views only read; only `FeedingLog` writes feeds and only `DinnerBell` writes bells; every write goes through one of them.**

### Shared

- `Side`: `left` or `right`, with `other`. It is an `AppEnum` so Siri and Shortcuts can offer it.
- `Feeding`: `id`, `side`, `date`. `Codable`. Any future field (`kind`, `duration`, `note`) is added as an optional.
- `FeedingLog`: the only code that touches the file.
  - `all() -> [Feeding]` newest first. `last`. `next` (the other side of `last`, Left when empty).
  - `log(_ side:, at: = .now)` applies the 2-minute replace rule.
  - `update(_:)`, `delete(id:)`.
  - Reads and writes under `NSFileCoordinator` with atomic writes, so the app and the widget extension can never corrupt the file.
  - After every write: `WidgetCenter.shared.reloadAllTimelines()` and `ControlCenter.shared.reloadAllControls()`.
  - File shape: `{ "version": 1, "feedings": [ { "id", "side", "date" } ] }`.
- `LogFeedingIntent`: `@Parameter side`, `perform()` calls `FeedingLog.log`. Does not open the app.
- `Bell`: one feed time in the Dinner bell (`id`, `hour`, `minute`, `isOn`), with `nextRing(after:)`, `date(on:)` and `minuteOfDay`. Its `id` is also its AlarmKit alarm id. `BellMetadata` is the alarm's metadata, shared with the widget extension.
- `TimeText`: the "now / 12m ago / 2h 14m ago / Yesterday 11:40 PM" rules, used by the app and the widgets.
- `Palette`: the color tokens from the asset catalog, named as in DESIGN.md.

### App

- `MooApp`: one `WindowGroup` with `HomeView`. An `@Observable` model reloads from `FeedingLog` on launch, whenever the app becomes active, and after its own writes.
- `HomeView`: the main screen from the mood board: Daisy, the time since the last feed as the hero, the last side and clock time, and the two big buttons, the last side filled. The buttons call `FeedingLog.log` (the same path the widget uses). Undo shows for 5 seconds after a log.
- `HistoryView`: a sheet from the toolbar, grouped by day. Swipe to delete, tap to edit.
- `EditFeedingView`: side picker and time picker.
- `DinnerBell`: the list of bells and the main switch. The only code that writes bells and talks to AlarmKit. Views read it and call its methods.
- `DinnerBellView`: the Dinner bell sheet.
- `WhichSideIntent`: reads `FeedingLog.last` and answers out loud ("Right is next. The last feed was on the left, 2 hours, 14 minutes ago."). Read only, so it runs on a locked phone.
- `MooShortcuts` (`AppShortcutsProvider`): "\(.applicationName) which side" and its variants for `WhichSideIntent`, and phrases "\(.applicationName) left", "\(.applicationName) right", "Log left side in \(.applicationName)". These also appear in Shortcuts and the Action Button picker.

### Widgets

- `LockWidget` (`accessoryRectangular`, `accessoryCircular`, `accessoryInline`)
  - Rectangular: caption (cow glyph, last side, time since) and two buttons, Left and Right, the last side filled. Each button runs `LogFeedingIntent`.
  - Circular: a disc split down the middle. The last side's half is solid with its letter; the other half holds the time since. Tapping opens the app.
  - Inline: "Left · 2h 14m".
- `HomeWidget` (`systemSmall`): last side and clock time, the time since as the hero, and two buttons, the last side filled. Shows in StandBy too, which suits a nightstand.
- `LogLeftControl`, `LogRightControl` (`ControlWidgetButton`): `l.circle` and `r.circle`.
- Timeline: one entry per minute for the first hour after the last feed, then every 5 minutes up to 24 hours. A tap reloads it at once. Use the system's self-updating date text instead if a built-in style reads like "2h 14m".

### Things the system decides

- **Lock Screen taps need Face ID first.** Apple runs widget buttons only on an unlocked phone. On a Face ID iPhone she looks at it and taps; it feels like one step. Showing the side and time works while locked.
- **Alarms need permission.** The first time she adds a bell, iOS asks once to let Moo set alarms. If she says no, the Dinner bell says so and offers Open Settings.
- Widgets get a limited number of refreshes per day. Moo only reloads when something is logged, so it never runs out.
- Lock Screen widgets are drawn in one color by the system, which is why the last side is filled and the other is an outline.

## One-day build

| Time | Step | Proof |
| --- | --- | --- |
| 0:30 | Repo, `project.yml`, both targets, App Group, signing | Builds and launches in the iOS 27 simulator |
| 1:00 | `Shared/`: model, `FeedingLog`, intent, time text | Logging from Shortcuts in the simulator changes the file |
| 1:30 | App: main screen, history, edit, undo, night palette, haptics | Simulator screenshots, light and dark, largest text size |
| 1:30 | Widgets: Lock Screen (3 sizes), home small, 2 controls, Siri phrases | Simulator screenshots of every surface; a tap on a widget updates all of them |
| 1:00 | Icon in Icon Composer, alternate icons, custom cow symbol, accent color | Icon on the Home Screen in default, dark and tinted |
| 1:30 | Extras: night light, day ring, cow tap and milestones | Screenshots and a short recording of each |
| 1:00 | Her phone: install, put the widget on her Lock Screen, live with it for a feed or two | Screen recording of a Lock Screen tap |
| 1:30 | App Store: screenshots, listing, privacy label, a privacy and support page at moo.wlkr.si, submit | Build in review; TestFlight build available |

About 9 and a half hours. Review usually takes a day or two after that.

Proof follows HQ rules: builds plus screenshots and recordings of the real app, no automated tests.

## App Store

- **Name:** "Moo: Baby Tracker". The Home Screen says Moo.
- **Subtitle:** "Which side next, at a glance".
- **Category:** Health and Fitness. Free. No in-app purchases. Age 4+.
- **Privacy:** Data Not Collected. Privacy manifest declares no tracking. `ITSAppUsesNonExemptEncryption = NO`.
- **Needs:** privacy policy URL and support URL (one small page on moo.wlkr.si), 6.9-inch screenshots (Lock Screen widget, app by day, app at night, history).
- **Review note:** explain that the main feature is the Lock Screen widget and how to add it, so the reviewer doesn't judge it by the one-screen app.
- **Risk:** Apple sometimes pushes back on very small apps in crowded categories (guidelines 4.2 and 4.3). The widgets, controls, Siri, history editing and the small extras (night light, day ring, alternate icons) make it a real native app with its own character; if it still bounces, the answer is the review note plus a screen recording.
- **Seller name** on the listing will be "Shane Walker" (the individual developer account).

## Dinner bell

The menu's Dinner bell card holds the feed times she adds by hand, like Clock alarms (8:30, 11:30, 2:30). She can add, change and delete a time. Each time has its own on/off switch, and one main switch turns the whole bell off without forgetting the times. The card shows the next bell time, or that the bell is off.

| Piece | File | Job |
| --- | --- | --- |
| `Bell` | Shared/Bell.swift | One feed time: hour, minute, on or off. Its `id` is also its AlarmKit alarm id. `BellMetadata` is the alarm's metadata type, shared by the app and the widget extension. |
| `DinnerBell` | Moo/DinnerBell.swift | The only code that writes bells and talks to AlarmKit. Keeps the times in UserDefaults (`bell.times`), the main switch (`bell.on`) and Sound or Vibrate (`bell.sound`), asks for alarm permission, and keeps the alarms in step with the list on launch and on every foreground. Only the app schedules bells, never the widgets, controls or Siri. |
| `DinnerBellView` | Moo/DinnerBellView.swift | The Dinner bell sheet: the list of times, the main switch, Sound or Vibrate, Try it, and the permission message with Open Settings. Views only read `DinnerBell` and call its methods. |
| `DinnerBellActivity` | MooWidgets/DinnerBellActivity.swift | The Live Activity for a bell, in the widget extension. Shown while a bell rings. |
| Dinner bell sound | Moo/Resources/dinner-bell.caf | The one sound, played by the alarm. No sound picker. `dinner-bell-quiet.caf` beside it is silence, for bells set to Vibrate. Both are described in SOUNDS.md. |

Rules for the Dinner bell:

- A bell rings every day at its time until she turns it off, nights included.
- A bell keeps going until she stops it, even in a Focus (AlarmKit). The ringing screen says "Time to feed" with Stop. No snooze.
- One choice for every bell: Sound or Vibrate. Sound rings the dinner bell even on silent. Vibrate only vibrates: the system vibrates with every alarm, so it is the same alarm with a silent sound. Changing the choice reschedules every bell.
- Bells ring at their set times whether or not she logged a feed. Logging a feed never changes the bells.
- When she adds a time, the picker starts three hours after the bell she added or changed most recently. Try it rings the real bell, with its real buttons, a few seconds from now.
- No countdown timers, names, presets or pause.

**B, feeding timer (roadmap, January 2027):** add optional `endDate` to `Feeding` (no migration; old feeds have none). A session starts when a side is logged and the timer is on, shows its own Live Activity (ActivityKit) with Daisy, Switch and Done (App Intents), and ends on Done, on the other side, or after an hour. History shows durations. It sends no notifications (`Notifier` is gone), so it stands on its own, apart from the Dinner bell.

**C, countdown timer: not planned.** The Dinner bell replaced it.

## Later, and where it goes

[ROADMAP.md](ROADMAP.md) says what comes next and when. This table only says how each one fits the code.

| Feature | Change |
| --- | --- |
| Feed timer | Optional `endDate` on `Feeding`, a Live Activity. |
| Bottles and pumping | Optional `kind` on `Feeding`, one more pair of buttons. |
