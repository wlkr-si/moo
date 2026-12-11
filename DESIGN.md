# Moo design

The mood board is [design/moodboard.html](design/moodboard.html). Open it in Safari to see the real SF Pro Rounded and New York; other browsers fall back to SF Pro and a stand-in serif.
Art sources are the SVGs in [design/](design/). This file is the reference for the build: where the board and this file disagree, that is a bug in one of them.

**The idea in one line:** a cream and ink Holstein world with a butter glow. Ink by day, butter by night. Function speaks plainly; Moo herself speaks in dairy.

## Principles

1. **One tap, anywhere.** Every surface logs a side with one tap: Lock Screen, Home Screen, StandBy, Control Center, the Action Button and Siri.
2. **Night first.** Most feeds happen in the dark. Warm darks, no pure white, an amber fill instead of a bright one, huge targets, silence.
3. **Filled is the side she fed on last.** On anything she can tap, the side she fed on last is a solid fill, like a selected switch, and the other side is an outline. Tapping a side fills it. She switches to the outlined side next time. Lock Screen widgets are one color, so shape carries the meaning and color only supports it. (Decided 2026-12-01 after a real-phone test: a filled "next" side read as "the side I just used".)
4. **Plain labels, dairy wit.** Buttons and times read instantly at 3 AM. The humor lives in the margins: empty states, milestones, icon names, the App Store.
5. **Native to the bone.** System fonts, SF Symbols, system materials, haptics and controls. Liquid Glass only where the system puts it. No third-party packages.
6. **Nothing to set up.** No account, no onboarding, no helper text. Settings exists but holds only Appearance (System, Auto, Light, Dark) and Daisy's moo, and nothing needs changing to start.

## Color

Asset catalog color sets, each with an Any (Day) and Dark (Night) appearance. The app follows the system appearance unless Settings says otherwise. Auto is dark from 9 PM to 7 AM, the hours Daisy sleeps, and light the rest of the day, whatever the phone is set to. It needs no location, unlike sunset and sunrise, and night feeds follow the clock, not the sun.

| Token | Day | Night | Used for |
| --- | --- | --- | --- |
| `background` | Milk `#FBF5EA` | Barn `#14100D` | Screens, sheets, the home widget |
| `card` | Cream `#F0E6D6` | Stall `#231B16` | The outlined (last) button, History rows |
| `text` | Ink `#2A211C` | Moonmilk `#EADDCB` | Primary text. Never pure white |
| `quiet` | Hide `#6F6157` | Hide `#9B8C7F` | Secondary text, "ago" |
| `selected` (asset `MooNext`) | Ink `#2A211C` | Glow `#D6A651` | The filled button: the side she fed on last |
| `onSelected` (asset `MooOnNext`) | Milk `#FBF5EA` | Barn `#14100D` | Text on the filled button |
| `hairline` | Ink at 16% | Moonmilk at 14% | The 1.5 pt outline of the last button, row dividers |
| `halo` | Sun `#F6D58A` | Stall `#231B16` | The disc behind Daisy |
| `butter` | `#F2C45A` | `#B98F45` | Daisy's horns, milestone spots. Decoration only |
| `blush` | `#F0A9B4` | `#C88D98` | Daisy's muzzle and ears only |
| `rose` | `#B95A74` | `#8E4A5E` | Daisy's nostrils and smile only |
| `clover` | `#BCD4AC` | same | The Daisy alternate icon only |

- `AccentColor` = `selected` (Ink by day, Glow by night).
- Why the fill changes color: by day the strongest shape on a cream screen is ink. At night a cream slab that size would glare in a dark nursery, so the fill becomes a dim amber, like a night light.
- Night light screen: radial gradient `#4A2C12` (centre) to `#2A190B` to `#0E0906` (edge). Text `#D39E55`, side at 70% opacity, time at 66%.

Checked contrast (WCAG 2, AA needs 4.5:1 for text, 3:1 for large text):

| Pair | Ratio |
| --- | --- |
| Ink on Milk | 14.52:1 |
| Ink on Cream | 12.75:1 |
| Hide on Milk | 5.49:1 |
| Hide on Cream | 4.82:1 |
| Milk on Ink (filled button) | 14.52:1 |
| "Next" tag on Ink (Milk at 70%) | 7.76:1 |
| Moonmilk on Barn | 14.15:1 |
| Moonmilk on Stall | 12.67:1 |
| Night Hide on Barn | 5.81:1 |
| Night Hide on Stall | 5.20:1 |
| Barn on Glow (filled button) | 8.50:1 |
| "Next" tag on Glow (Barn at 70%) | 4.68:1 |
| Moonmilk on black (StandBy) | 15.70:1 |
| Night light side (large text, faint on purpose) | 3.41:1 |
| Night light time (large text, faint on purpose) | 3.18:1 |

Lock Screen widgets render in the system's vibrant style: no custom colors there. On the Home Screen, mark the filled button `.widgetAccentable()` so tinted and clear Home Screens keep "filled is the last side".

## Type

Two system voices, no custom fonts.

- **SF Pro Rounded** does all the work: `.fontDesign(.rounded)` on the app's root view and on every widget's root view.
- **New York italic** is Moo talking: `.fontDesign(.serif)` with `.italic()`. Only for dairy lines (empty states, milestones, the tiny "moo."). Never on a control, a time or a side.

| Role | SwiftUI | Notes |
| --- | --- | --- |
| Hero time ("2h 14m", "now") | `.system(size: 72, weight: .heavy, design: .rounded)`, size from `@ScaledMetric(relativeTo: .largeTitle)` | `.monospacedDigit()`, `.contentTransition(.numericText())`, one line, `minimumScaleFactor(0.6)` |
| "ago" after the hero | `.title2` semibold, `quiet` | Same baseline as the hero. Hidden when the hero is "now" |
| Last feed ("Left · 1:28 AM") | `.title3` medium, `quiet` | |
| Big button label | `.largeTitle` bold; heavy on the filled one | |
| Undo | `.body` semibold | |
| History title | `.largeTitle` bold | Drawn in the sheet's content, so it stays Rounded |
| Day header ("Today") | `.title2` heavy | |
| History row | `.body` semibold; time `.body` medium, `quiet`, `.monospacedDigit()` | |
| Day ring count | `.footnote` heavy | |
| Voice, large ("Holy cow.") | `.title` regular, serif italic | |
| Voice, small ("moo.") | `.body` regular, serif italic | |
| Night light side | `.system(size: 76, weight: .heavy, design: .rounded)` | |
| Night light time | `.title2` semibold | |
| Rectangular widget caption | `.subheadline` bold; the time part semibold at 70% | |
| Rectangular widget button | `.headline` heavy | |
| Circular widget | Letter 27 pt heavy; time 13 pt bold | Fixed sizes; the system scales the widget |
| Home widget | Caption `.caption` bold `quiet`; time `.title` heavy; "ago" `.footnote` semibold; button `.callout` bold, heavy on the filled one | |
| Bell time (Dinner bell list) | `.largeTitle` bold; AM or PM `.title3` semibold, `quiet` | `.monospacedDigit()`, one line. Follows the phone's 12 or 24 hour setting |
| Menu card bell time | `.title2` heavy; AM or PM as above | |

Dynamic Type stays on everywhere in the app. Buttons grow with it; the hero shrinks before it wraps.

## Shapes and layout

Reference canvas is 402 x 874 pt (iPhone 17 Pro). 8 pt grid, 16 pt screen margins.

**Main screen, top to bottom**
- Toolbar (system, Liquid Glass): one button, trailing: `square.grid.2x2`, which opens the menu. No title. Everything that is not logging a feed lives in the menu.
- Daisy: 180 pt wide, centred, on a 140 pt `halo` disc. Awake from 7 AM to 9 PM, asleep overnight. The clock decides, not the appearance; Dark Mode only switches her to night colors.
- Hero time with "ago", then the last feed line 14 pt below.
- Empty space. It is on purpose.
- Two big buttons side by side at the bottom: Left on the left, Right on the right, always. 16 pt margins, 10 pt gap, 196 pt tall (never under 160), continuous corners at 40 pt.
  - Last side: solid `selected`, label in `onSelected`, heavy. No tags on either button. No fill before the first feed.
  - Last side: `card` fill with a 1.5 pt `hairline` stroke, label in `text`. No tag.
- Undo: a glass capsule (`.glassEffect`, 46 pt tall) centred 20 pt above the buttons for 5 seconds after a log.
- The side buttons are solid, never glass.

**Menu** (decided 2026-12-01: Bento layout in Sticker colors)
- Opens over the main screen, scaling up from the four-squares button (0.94, top trailing, `.snappy`). Cards pop in one after another with a soft spring; Reduce Motion fades.
- Header: the Spot icon, "Moo", and a glass close button where the four-squares button was.
- Cards, each a small preview of where it leads, in sticker colors (`tileClover`, `tileBlush`, `tileButter`, `tileLilac`, `tileSpots`, muted at night):
  - History (full width, clover): today's Day ring and the last three feeds.
  - Night light (tall, the warm glow): a lamp and two faint sparkles. Opens the night light over the menu.
  - App Icon (blush): the three icons fanned, the current one in front.
  - Daisy (butter): Daisy peeking from the corner. Tap her right there for a moo.
  - Dinner bell (peach) and Lock Screen (cream), side by side. Dinner bell shows a tilted bell and the next bell's time ("11:30 AM"), or a crossed-out bell and "Off" when no bell will ring. Lock Screen shows a tiny Lock Screen with the widget and opens a three-step how-to.
  - Settings (lilac) and About (cow spots), side by side.
- Small cards sit slightly tilted like stickers (about 1 degree) and straighten when pressed. Sheets open over the menu, so closing one returns to it.

**Dinner bell sheet** (her feed times, like the Clock app's alarms)
- Medium and large detents; large only at accessibility text sizes. "Dinner bell" title top left (`.largeTitle` bold) with the main switch beside it. The main switch shows once there is a time.
- One `card` list of times, earliest first, `hairline` dividers. Each row: the time, big, and its own switch. A time that will not ring (its switch or the main switch off) turns `quiet`; with the main switch off the row switches go `quiet` too.
- Tap a time to change it. Swipe to delete, or Delete in the change sheet.
- Pinned at the bottom: "Add a time" (solid `selected` capsule) and "Try it" (peach capsule), 56 pt tall, side by side; stacked at accessibility sizes. Try it rings the real bell, with its real buttons, a few seconds later.
- Add and change: a medium sheet with an hour and minute wheel, a glass close button and a glass checkmark. A new time starts three hours after the bell she added or changed last. Changing adds a quiet Delete capsule in `card`.
- No times yet: Daisy (110 pt) and "All quiet in the barn."
- If she says no to alarms: a `card` line "Alarms are off for Moo." with "Open Settings". If the phone holds too many alarms: a quiet footnote under the list, "This iPhone holds too many alarms."
- Under the times: a system segmented choice, Sound or Vibrate, for every bell. Sound is the default. Try it uses the choice.
- Bells repeat every day, nights included, and ring whether or not she logged a feed. Logging never moves them. One sound, no names, no presets, no countdowns.

**The ringing bell** (AlarmKit draws it)
- Title "Time to feed" and Stop. No snooze. On Sound, the dinner bell sound rings until she stops it, even on silent or in a Focus. On Vibrate, the phone only vibrates.

**Dinner bell Live Activity** (Lock Screen and Dynamic Island)
- Lock Screen: `background` tint. Daisy on her halo (52 pt), "Time to feed" in `.title2` heavy, and a bell at the trailing edge.
- Dynamic Island: always Moo's night colors. Compact: Daisy, and a bell in `butter`. Expanded: Daisy, "Time to feed", the bell. Minimal: Daisy. Keyline `butter`.
- No buttons of its own; AlarmKit supplies Stop.

**History sheet**
- Large detent, system grabber, `background` color. "History" title top left.
- Each day: a 56 pt Day ring, then the day name. Under it one `card` with 24 pt continuous corners; rows 52 pt tall with `hairline` dividers: side symbol, side name, time at the trailing edge.
- Swipe to delete, tap to edit (system controls).

**Day ring**
- A 24-hour clock: midnight at the top, noon at the bottom, clockwise. 1.8 pt track in `text` at 34%, small ticks at 12 AM, 6 AM, 12 PM and 6 PM, the day's feed count in the centre.
- One dot per feed on the track: Left is an outline dot (2.2 pt stroke, `background` fill), Right is a solid dot. Each dot has a thin `background` ring so neighbours stay apart.
- No axis labels at 56 pt. No chart, no score, no goal.

**Night light**
- Full screen, status bar and home indicator hidden, the gradient above. The side she fed on last at 76 pt and "2h 14m ago" under it, both faint. Nothing else. Tap anywhere to leave.
- Keep the screen awake while it is on.

**Lock Screen widgets** (system vibrant, one color)
- Rectangular: caption row (cow glyph, last side, time since), then two capsule buttons 46 pt tall with a 5 pt gap. The last side is solid with the label knocked out (`.blendMode(.destinationOut)` inside a `.compositingGroup()`); the other is a 1.8 pt outline. Both buttons log.
- Circular: a disc split down the middle. The last side's half is solid with its letter knocked out; the other half holds the time since, stacked ("2h" over "14m", or "now"). The solid half is on the left for Left and on the right for Right.
- Inline: cow glyph, then "Left · 2h 14m" (the last side).
- Controls: `l.circle` and `r.circle`; the last side uses the `.fill` variant.

**Home Screen small widget (also StandBy)**
- `background` container. Caption (cow glyph, last side and clock time), the time since as the hero, then two buttons 62 pt tall with 19 pt corners that copy the app's buttons: the last side filled, no tags.
- One ink hide spot bleeds off the top right corner (same shape language as the icon). In StandBy the system drops the background; the spot goes too.

## Symbols and art

- SF Symbols: `square.grid.2x2` (menu), `lamp.table.fill` (Night light), `gearshape.fill` (Settings), `xmark` (close), `checkmark` (save), `arrow.uturn.backward` (Undo), `l.circle`, `l.circle.fill`, `r.circle`, `r.circle.fill`, `bell.fill` (Dinner bell, Try it, ringing), `bell.slash.fill` (Dinner bell off), `plus` (Add a time), `trash` (Delete a time).
- **Fill has two jobs, never on the same surface.** On anything she taps (buttons, widgets, controls), filled means the side she fed on last. In History (ring and rows), filled means Right and outline means Left: rows use `l.circle` and `r.circle.fill`, so each row is the ring's legend and the letter is always there.
- **Custom symbol `moo.cow`** from [design/glyph-cow.svg](design/glyph-cow.svg): a solid cow head with the eyes and nostrils cut out. One compound path on a 24 unit grid, built to hold at 13 pt. Bring it into the SF Symbols app's custom symbol template (Regular, Small scale as the master; let the app make the other weights) and export to the asset catalog. Used in: inline widget, rectangular widget caption, home widget caption. Nowhere in the app's main screen.
- **Daisy, the mascot**: [design/mascot-daisy.svg](design/mascot-daisy.svg) (awake) and [design/mascot-daisy-asleep.svg](design/mascot-daisy-asleep.svg) (asleep, night colors). The heart spot on her forehead is the same spot as the app icon: Spot is a close-up of Daisy. She appears on the main screen, in the empty states, on milestone sheets and on the Dinner bell Live Activity. Nowhere else.
- **Daisy in winter** (December through February, except in southern hemisphere regions): a cranberry knit hat with a milk stripe and a pom-pom, her horn tips poking out, and a matching scarf with a hanging end. One overlay on the same 100 unit grid, worn over every Daisy: [design/mascot-daisy-winter-day.svg](design/mascot-daisy-winter-day.svg) (knit `#B8433F`, rib `#963531`, stripe Milk) and [design/mascot-daisy-winter-night.svg](design/mascot-daisy-winter-night.svg) (knit `#7A3A33`, rib `#62302A`, stripe `#D8C8B2`), matched to her day or night colors. The brim stops above the heart spot. Not on the Dinner bell Live Activity, which keeps the plain Daisy.
- **Hide spots**: the soft ink blobs from the icon. Allowed on the home widget corner, milestone sheets (as confetti, in butter, blush and moonmilk) and App Store screenshots. Nowhere else.

## Icon

Primary icon: **Spot**, a heart-shaped cow spot on a cream hide, with three plain spots bleeding off the edges so it reads as cow before it reads as heart.

Sources:
- Looks, for reference: [icon-spot.svg](design/icon-spot.svg) (default), [icon-spot-dark.svg](design/icon-spot-dark.svg), [icon-spot-tinted.svg](design/icon-spot-tinted.svg) (grayscale; the system adds the tint and the clear glass).
- Layers for Icon Composer, 1024 square, transparent, black fill: [icon-spot-layer-heart.svg](design/icon-spot-layer-heart.svg) and [icon-spot-layer-spots.svg](design/icon-spot-layer-spots.svg).

Icon Composer build:

| | Default | Dark | Mono (tinted and clear) |
| --- | --- | --- | --- |
| Background (set in Icon Composer, top to bottom) | `#FFFBF2` to `#F2E6D2` | `#2E241E` to `#15100D` | system |
| Back group "Hide": spots layer | `#2A211C` | `#40332B` | white at 22% |
| Front group "Heart": heart layer | `#352A23` to `#211914` | `#FBF3E5` to `#E0D0B8` | white, 100% to 72% |

- Heart group: specular highlight on, a soft neutral shadow, no blur, no translucency in Default and Dark. It should feel like a smooth pebble sitting on the hide.
- Hide group: flat. No specular, no shadow. The spots belong to the background.
- The heart is tilted 7 degrees to the left, about 64% of the canvas wide, centred a touch below the middle. Do not straighten it or sharpen its point: the softness is what makes it a spot.
- The flat SVGs carry no shadow or gloss. Icon Composer supplies those.
- Check it on a Home Screen in default, dark, tinted and clear before shipping, and at Settings size (29 pt).

Alternate icons, picked from the App Icon card in the menu (a grid three to a row, the current one ringed in `text`; the card fans the current icon in front of two others):

| Name | File | What it is |
| --- | --- | --- |
| Spot | default | |
| Daisy | [icon-daisy.svg](design/icon-daisy.svg) | The mascot on clover |
| Butter | [icon-butter.svg](design/icon-butter.svg) | Spot on butter yellow |
| Strawberry | [icon-strawberry.svg](design/icon-strawberry.svg) | Spot on strawberry milk pink, `#FAD3DA` to `#F0A8B6` |
| Blueberry | [icon-blueberry.svg](design/icon-blueberry.svg) | Spot on blueberry milk, `#DEDCF5` to `#B7B3E6` |
| Chocolate | [icon-chocolate.svg](design/icon-chocolate.svg) | A milk heart (`#FBF3E5` to `#E6D3B8`) on chocolate milk (`#8A5A3E` to `#5E3A27`), spots `#3B2519` |

The flavors are milk flavors on purpose: Spot's same spots and heart, only the milk changes. Rendered to 1024 PNGs without alpha with headless Chrome.

## Motion and haptics

- **Logging a side:** `.sensoryFeedback(.success, trigger:)`. The fill slides to the side she tapped with `.snappy`. The hero rolls to "now" with `.contentTransition(.numericText())`.
- **Undo:** fades and scales in from 90%, stays 5 seconds, fades out. Tapping it gives `.impact(.soft)`.
- **Widgets:** `.invalidatableContent()` on the time and the buttons, so a tap shows a pending state until the save lands.
- **Daisy by day:** a slow blink every several seconds. Tap her: a wiggle (rotate to 7 degrees and back on a bouncy spring, about half a second), `.impact(.soft)`, a moo and a small serif "moo." that floats up and fades. The moo is picked at random from twelve real cow moos, never the same one twice in a row. Cows only (people saying "moo" were tried and cut). All public domain, listed in [SOUNDS.md](SOUNDS.md). It plays through the ambient audio session, so the silent switch mutes it.
- **Daisy overnight (9 PM to 7 AM, in either appearance):** asleep. A tap gets a sleepy nod and the soft haptic. She never moos overnight. In Dark Mode by day she is awake in her night colors ([design/mascot-daisy-night.svg](design/mascot-daisy-night.svg)) and moos as usual.
- **Night light:** a 0.6 second cross-fade in and out.
- **Milestones:** shown once, as a medium sheet, the next time the app is open after the count is crossed (never on the Lock Screen). Hide spots drift down once and settle. One `.success` haptic. Swipe or tap to dismiss.
- **Reduce Motion:** cross-fades only. No wiggle, no drifting spots.
- **Sound:** none, except the moo she asks for by tapping Daisy and the Dinner bell at the times she set. Set to Vibrate, the Dinner bell is silent too.

## Words

**Function words are plain and never change:** Left, Right, Undo, History, Today, Yesterday, App Icon. Sides are always whole words; the letters L and R appear only inside circles where space is tight.

**Times**
- Under a minute: "now".
- Then "12m ago", "2h 14m ago". On the main screen the "ago" is the smaller, quieter word after the hero.
- After 24 hours: "Yesterday 11:40 PM", then the date.
- Rectangular widget: "Left · 2h 14m ago". Inline widget: "Left · 2h 14m". Circular widget: "2h" over "14m"; past ten hours, hours only.
- The last feed line: "Left · 1:28 AM".

**VoiceOver**
- Buttons: "Log left side" and "Log right side"; the filled one adds "last used".
- Hero: "2 hours 14 minutes since the last feed, left side".
- Day ring: "Yesterday, 8 feeds".
- Dinner bell card: "Dinner bell, next at 11:30 AM" or "Dinner bell, off". Each time in the list is one switch ("8:30 AM, on") with a "Change time" action; swipe actions delete.

**Where the dairy goes** (serif italic, one line at a time, never on a control)

| Place | Line |
| --- | --- |
| Main screen, no feeds yet (in place of the hero) | The milk bar is open. |
| History, no feeds yet | Not a single moo yet. |
| Dinner bell, no times yet | All quiet in the barn. |
| Tap Daisy by day | moo. |
| 100 feeds | Legen-dairy. |
| 500 feeds | Cream of the crop. |
| 1,000 feeds | Holy cow. |
| App Store promo text | Which side next? Moo knows. |
| App Store description | No account. No ads. No bull. |
| Alternate icon names | Spot, Daisy, Butter |

Under each milestone line, in Rounded: the count, as "100 feeds".

Rules for the wit: the joke is always on the cow, never on her. Short, warm, one per place. If a line needs explaining, cut it.

## Never

- Helper text, taglines, tips or onboarding inside the app.
- A pun on a button, a time or a side.
- Jokes about her body, her supply or how much. No udders.
- A pink side and a blue side.
- Red, alarms she did not set, "overdue", streaks, scores, goals, or anything that judges her.
- Pure white at night. A bright fill at night.
- Color as the only signal.
- Glass on the side buttons. Custom fonts. Third-party art or icon packs.
- Sound she did not ask for.
- Accounts, ads, subscriptions, or tracking of our own.
