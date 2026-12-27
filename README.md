# beugeltrekkie

Android app for children with a removable brace. Press START when the brace goes
in and STOP when it comes out; Knars the molar keeps track of the hours, points,
streaks and badges. All texts are in Dutch, everything stays on the phone.

## Which day does it count for?

A session counts for the day on which the brace comes out. So a night counts
completely for the next day, whatever the bedtime was, and an evening without the
night (19:00 to 20:30) counts for that evening's own day.

- Until midnight the app cannot know that a running session will become the night.
  So from 17:00 on it asks at START whether the child is going to bed. Yes counts for
  tomorrow, no for today. If the brace then stays in past midnight anyway, it was the
  night after all.
- When the goal is celebrated, the time so far is fixed to that day, so a party is
  never taken back at midnight.
- The usual bedtime is learned from the last seven nights. It is only used for
  advice such as "brace in before 17:00".

This lives in `lib/domain/wear_session.dart` and `lib/domain/session_rules.dart`.

## Running

    flutter run                      # on a connected phone
    flutter test                     # unit and widget tests
    tool/phone_test.sh               # on a phone: real database + frame times
    flutter build apk --release

Debug and profile builds use the app ID `nl.beugeltrekkie.app.dev`, so they sit next
to the real app and leave its data alone. Always use `tool/phone_test.sh` for the
phone tests: a plain `flutter drive` uninstalls the real app when it is done.

Built for Android 17 (`targetSdk` 37). `minSdk` is 31, but older versions than 17
are not tested. Release builds are still signed with the debug key; set up your
own key in `android/app/build.gradle.kts` before publishing.

## Jokes

At most one joke per hour, and only right after START. It then disappears by itself.
The rule is in `lib/domain/joke_rules.dart`, the balloon in
`lib/features/home/balloon.dart`.

## Structure

| Folder | What |
| --- | --- |
| `lib/domain` | The rules, plain Dart: days, goals, score, points, streaks, badges |
| `lib/data` | Storage (SQLite) and loading of the playful texts |
| `lib/state` | Riverpod providers; `AppController` is the only one that writes |
| `lib/features` | One folder per screen; `celebration/scenes` has the eight parties |
| `lib/ui` | Shared widgets, the mascot, and the SVG art loader |
| `assets/content` | Jokes, speech bubbles, ranks, badges (JSON) |
| `lib/l10n/app_nl.arb` | Interface texts; run `flutter gen-l10n` after a change |
| `assets/svg` | All drawings, compiled to a binary format at build time |

Nothing that can be calculated is stored: score, points, streaks and badges follow
from the sessions, so correcting a time corrects everything.

### Adding things

- **A party**: add a value to `Party`, a scene in `celebration/scenes`, and texts
  in `assets/content/celebrations.json`.
- **App icon or splash**: edit `assets/svg/brand` and run
  `python3 tool/svg_to_drawable.py`.
