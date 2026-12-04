# Moo build plan

Moo is a free, open-source iPhone app that answers one question at 3 AM: **which side next, and how long since the last feed?** It is built Lock Screen first. The app itself is one screen.

Design rules: [DESIGN.md](DESIGN.md). Mood board: [design/moodboard.html](design/moodboard.html).

## v1 scope

**In**
- Log a feed as Left or Right with one tap from: the Lock Screen widget, the Home Screen and StandBy widget, two controls (Lock Screen corners, Control Center, Action Button) and Siri ("Moo left", "Moo right").
- See the side she fed on last (filled, like a selected switch) and the time since on the Lock Screen (rectangular, circular and inline widgets), the Home Screen and in the app.
- History: a list grouped by day. Swipe to delete. Tap to change the side or the time.
- Light and dark, Dynamic Type, VoiceOver labels.

**Small extras (quiet, never on the main screen's first glance)**
- **Menu:** one four-squares button on the main screen opens a bento of sticker-colored cards: History, Night light, App Icon, Daisy, Lock Screen help, Settings (Appearance and Daisy's moo) and About.
- **Night light:** tap the Night light card in the menu and the screen becomes a soft, dim, warm glow with the last side and time faintly in the middle. The screen stays awake while it is on. Tap anywhere to leave. For a dark nursery.
- **Day ring:** each day in History opens with a small 24-hour ring, one dot per feed, filled or outlined by side. Her rhythm at a glance, no charts.
- **Alternate icons:** Spot (default), Daisy and Butter, picked from the History sheet's menu.
- **Moo:** tap Daisy, the cow on the main screen, and she gives a soft moo and a wiggle (muted by the silent switch). At night she sleeps: a tap gets a sleepy blink, never a moo. Milestones at 100, 500 and 1,000 feeds, with dairy jokes.

**Not planned:** sync to another phone, Apple Watch.

**Out for v1 (each slots in later without reshaping it)**
- Feed timers, durations and Live Activities.
- Bottles, pumping, diapers, sleep.
- Export.

## Decisions

| Decision | Choice | Why |
| --- | --- | --- |
| Name | Moo. App Store name "Moo: Baby Tracker" | Her pick. |
| Platform | iPhone only, iOS 26 and later | Covers every iPhone that runs iOS 26 (iPhone 11 and newer). One code path, current SwiftUI and widget APIs. |
| Language | Swift 6, SwiftUI, WidgetKit, App Intents | Fully native, no third-party packages. |
| Storage | One JSON file, `feedings.json`, in the App Group container | Every surface (app, widget, control, Siri) reads the file fresh, so nothing goes stale across processes. A year of feeds is about 4,000 rows, a few hundred KB. New fields are optional, so adding things never needs a migration. |
| One action | A single `LogFeedingIntent(side:)` powers every surface | Widget buttons, controls, Siri, Shortcuts and the Action Button all run the same code. Fix it once, fixed everywhere. |
| Fixing a mis-tap | A log within 2 minutes of the previous one replaces it | Tapping the wrong side on the Lock Screen is fixed by tapping the right one. A double tap never makes two feeds. |
| What the time means | Time since she tapped | Tap at the start of a feed; feeding intervals are usually counted start to start. |
| What is filled | The side she fed on last | She thinks "which side did I just use". A filled button reads as selected, and tapping a side fills it. Decided 2026-12-01 after a real-phone test; the first build filled the next side and it read backwards. |
| Privacy | No account, no network, no analytics | App Store privacy label: Data Not Collected. |
| Project file | XcodeGen `project.yml` is the source of truth; the `.xcodeproj` is generated and not committed | The project stays readable text that any agent can edit. `brew install xcodegen` once. |
| Identity | Bundle `si.wlkr.moo`, widgets `si.wlkr.moo.widgets`, App Group `group.si.wlkr.moo`, team `QP9SJRTA44` | Existing Apple developer account, automatic signing. |
| License | MIT, public repo `wlkr-si/moo` | Open source, as asked. |

## Architecture

```
              Shared/  (compiled into both targets)
   Side · Feeding · FeedingLog (file store) · LogFeedingIntent · TimeText · Palette
        ▲                                              ▲
        │                                              │
  Moo (app)                                   MooWidgets (extension)
  MooApp · HomeView · HistoryView              LockWidget  (rectangular, circular, inline)
  EditFeedingView · MooShortcuts (Siri)        HomeWidget  (small, also StandBy)
                                               LogLeftControl · LogRightControl
```

The rule that keeps it simple: **views only read; only `FeedingLog` writes; every write goes through it.**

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
- `TimeText`: the "now / 12m ago / 2h 14m ago / Yesterday 11:40 PM" rules, used by the app and the widgets.
- `Palette`: the color tokens from the asset catalog, named as in DESIGN.md.

### App

- `MooApp`: one `WindowGroup` with `HomeView`. An `@Observable` model reloads from `FeedingLog` on launch, whenever the app becomes active, and after its own writes.
- `HomeView`: the main screen from the mood board: Daisy, the time since the last feed as the hero, the last side and clock time, and the two big buttons, the last side filled. The buttons call `FeedingLog.log` (the same path the widget uses). Undo shows for 5 seconds after a log.
- `HistoryView`: a sheet from the toolbar, grouped by day. Swipe to delete, tap to edit.
- `EditFeedingView`: side picker and time picker.
- `MooShortcuts` (`AppShortcutsProvider`): phrases "\(.applicationName) left", "\(.applicationName) right", "Log left side in \(.applicationName)". These also appear in Shortcuts and the Action Button picker.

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

## Time features

One Timer card in the menu holds everything about time. Built in this order: A now, B and C later, on the same pieces.

| Piece | File | Job |
| --- | --- | --- |
| `Notifier` | Shared/Notifier.swift | The only code that talks to iPhone notifications: permission, scheduling, cancelling, Daisy's picture, the sound. Scheduling takes the notification's id, date, title, body, and sound. |
| `TimerSettings` | Shared/TimerSettings.swift | Every time setting, stored in the App Group so the app, widgets, controls and Siri share it. B and C add fields here. |
| `FeedReminder` | Shared/FeedReminder.swift | **A, the next-feed reminder.** One gentle notification a set time (2h to 4h) after the latest feed. `refresh()` cancels and reschedules; it runs after every log (`LogFeedingIntent`, so Lock Screen taps count) and on every app reload (logs, undo, edits, deletes, foreground). |
| `TimerView` | Moo/TimerView.swift | The Timer sheet. One section per feature; A is the first. |

Rules for every time feature: gentle by default (follows the silent switch, normal interruption level), off until she turns it on, never "late" or "overdue", Daisy's face on every notification.

**B, feeding timer (next):** add optional `endDate` to `Feeding` (no migration; old feeds have none). `FeedingSession` starts when a side is logged and the timer is on, shows a Live Activity (ActivityKit) with Daisy, Switch and Done (App Intents), and ends on Done, on the other side, or after an hour. History shows durations. A "switch sides" nudge is one more `Notifier` note. New Timer section and a `TimerSettings` field.

**C, Moo timer:** a countdown with a Live Activity. If she wants it to ring even on silent like the Clock app, use AlarmKit (iOS 26) behind the same Timer section; otherwise a `Notifier` note.

## Later, and where it goes

| Feature | Change |
| --- | --- |
| Feed timer | Optional `endDate` on `Feeding`, a Live Activity. |
| Bottles and pumping | Optional `kind` on `Feeding`, one more pair of buttons. |
