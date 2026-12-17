# CountCount

CountCount is a macOS menu bar app. It keeps an ordered list of dates and shows how many days remain until a future date, or how many days have passed since a past date.

The first date in the list is the one shown in the menu bar. The others appear when you click the menu bar icon. Reorder the list in Settings to choose which date stays in the menu bar.

## Requirements

- macOS 27 or later
- Xcode 27 or later
- Apple silicon (`arm64`)

## Build

```bash
xcodebuild -project CountCount.xcodeproj -scheme CountCount \
  -configuration Release -destination 'platform=macOS' build
```

The product is `CountCount.app`. It is a menu bar app and does not show a Dock icon.

## Tests

```bash
swiftc -o /tmp/event_tests \
  CountCount/EventMath.swift CountCount/EventFile.swift Tests/event_tests.swift
/tmp/event_tests
```

## Installer

`CountCount.dmg` in this directory is a Release build. Open it and drag `CountCount.app` to Applications. The package is ad-hoc signed and not notarized. If Gatekeeper blocks the first launch, right-click the app and choose Open.

## Settings

Settings is where you add, update, remove, and reorder dates. You can also choose whether the menu bar shows the icon and the event name. About is at the bottom of that window.
