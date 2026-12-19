<p align="center">
  <img src="logo.png" width="168" alt="Galet logo: three floating islands">
</p>

<h1 align="center">Galet</h1>

<p align="center">
  A native menu bar for macOS, written in Swift.<br>
  Floating islands tinted by your wallpaper, with Control Center style detail menus.
</p>

<p align="center">
  <img src="docs/overview.jpg" alt="The Galet bar over a desktop, with the processor menu open">
</p>

## At a glance

Galet (French for "pebble", the shape of its islands) replaces the Mac menu bar with a row of islands: desktops and their apps on the left; system figures, Wi-Fi, battery and the date on the right. Everything is drawn with AppKit and SwiftUI, with no script running in a loop: when idle, the bar uses around 1 % of one core.

## What each island does

| Island | Shows | On click |
| --- | --- | --- |
| Apple | The logo | Reveals the real macOS menu bar |
| Desktops | One island per desktop, with the icons of its open apps | Goes to that desktop; scrolling steps to the next one |
| Front app | The app in front | — |
| Network | Upload and download rates | Menu: graph, IP address, Wi-Fi signal, apps using the network |
| Processor | Load as a percentage | Menu: history, load of each core, busiest apps |
| Memory | Memory in use | Menu: breakdown, pressure, heaviest apps and services, Quit button, cache purge |
| Wi-Fi | Connection state | Opens the real macOS Wi-Fi menu |
| Battery | Percentage inside the icon | Opens the real Control Center |
| Date | Day and time | Menu: month calendar and the events of the day you pick |

## The menus

Clicking the network, processor, memory or date island drops a menu under it. It closes on a second click, on a click anywhere else, or with Escape.

<table>
  <tr>
    <td align="center" valign="top"><img src="docs/menu-network.png" width="360" alt="Network menu"><br><b>Network</b><br>Rates, history, address, Wi-Fi signal and the apps exchanging data.</td>
    <td align="center" valign="top"><img src="docs/menu-cpu.png" width="360" alt="Processor menu"><br><b>Processor</b><br>History, user and system share, load of each core.</td>
  </tr>
  <tr>
    <td align="center" valign="top"><img src="docs/menu-memory.png" width="360" alt="Memory menu"><br><b>Memory</b><br>Breakdown, pressure and what uses the most, with Quit and a cache purge.</td>
    <td align="center" valign="top"><img src="docs/menu-calendar.png" width="360" alt="Calendar menu"><br><b>Date</b><br>The month, week numbers and the events of the day you pick.</td>
  </tr>
</table>

## In fullscreen

The Mac menu bar stays hidden. The Galet bar appears when the pointer touches the top of the screen, without capsules, straight on the black:

<p align="center">
  <img src="docs/fullscreen.png" alt="The bar in fullscreen, on a black background">
</p>

## Other behaviour

- **One bar per desktop.** Each desktop has its own bar window, which slides with it during desktop switches, like the macOS menu bar.
- **Over the Mac menu bar.** The bar sits above the macOS one and paints the top strip of the wallpaper to hide it: no system setting to change.
- **Colours.** They are read again as soon as the theme file changes, for instance when the wallpaper changes.
- **Language.** The interface follows the system language: French or English.

## Installation

### Requirements

- macOS 14 or later, with Xcode or its command line tools (Swift 5.9 or later).
- [yabai](https://github.com/koekeishiya/yabai) for the list of desktops and their windows.
- Optional: a colour file (see [Theme](#theme)). Without one, the bar uses a default dark palette.

### Build

```bash
./build.sh
```

The script builds the package, assembles `build/Galet.app` with its icon, signs the app and restarts the bar if the login agent is installed.

### Start at login

Create `~/Library/LaunchAgents/local.galet.bar.plist`, replacing the path with yours:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key><string>local.galet.bar</string>
    <key>ProgramArguments</key>
    <array>
        <string>/path/to/galet/build/Galet.app/Contents/MacOS/Galet</string>
    </array>
    <key>RunAtLoad</key><true/>
    <key>KeepAlive</key>
    <dict>
        <key>SuccessfulExit</key><false/>
    </dict>
    <key>LimitLoadToSessionType</key><string>Aqua</string>
    <key>ProcessType</key><string>Interactive</string>
    <key>StandardErrorPath</key><string>/tmp/galet.err.log</string>
</dict>
</plist>
```

Then load it:

```bash
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.galet.bar.plist
```

## Permissions

| Permission | Used for | Asked |
| --- | --- | --- |
| Accessibility | Opening Control Center and the Wi-Fi menu | On the first click on the battery or Wi-Fi island |
| Calendars | Showing events in the date menu | Only when you click the button in that menu |
| Administrator password | Purging the memory cache | On every purge, by macOS |

### Keeping the Accessibility permission across builds

With an ad hoc signature, macOS sees every build as a new app and forgets the permission. To avoid that, create once a self-signed code signing certificate named `Galet Local Code Signing` (Keychain Access > Certificate Assistant > Create a Certificate, type "Code Signing"). `build.sh` uses it as soon as it exists.

## Theme

By default the bar reads `~/.config/sketchybar/colors.lua`, a file of `name = 0xAARRGGBB` lines. It can be generated from the wallpaper, for instance with [matugen](https://github.com/InioX/matugen).

| Bar colour | Names read, in order |
| --- | --- |
| Background | `black`, `bar.bg` |
| Text | `white` |
| Accent | `text`, `magenta`, `blue` |
| Secondary | `cyan`, `orange` |
| Tertiary | `yellow` |
| Muted text | `grey` |
| Island surface | `popup.bg`, `bg1` |

## Settings

Optional file `~/.config/galet/config.json`, reloaded on the fly:

```json
{
  "style": "islands",
  "fullscreen": true,
  "colors": "~/.config/sketchybar/colors.lua"
}
```

| Key | Values | Effect |
| --- | --- | --- |
| `style` | `"islands"` (default), `"single"` | Separate islands, or one long capsule |
| `fullscreen` | `true` (default), `false` | Whether the bar shows over fullscreen apps |
| `colors` | A path | Colour file to read |

## Code layout

| File | Role |
| --- | --- |
| `main.swift` | Application, bar windows, fullscreen, opening the menus |
| `Views.swift` | The islands of the bar |
| `Theme.swift`, `Backdrop.swift` | Colours, settings and wallpaper |
| `Stats.swift` | Processor, memory, network, battery |
| `Spaces.swift` | yabai desktops and open apps |
| `WindowServer.swift` | Attaches one bar window to each desktop |
| `SystemMenus.swift` | Control Center and the Wi-Fi menu |
| `Details.swift`, `DetailViews.swift` | Data and views of the detail menus |
| `CalendarEvents.swift` | Calendar events |
| `MouseArea.swift` | Hover, clicks and scrolling |
| `Icon.swift` | The logo, drawn in SwiftUI |
| `Demo.swift` | Sample data for the images of this README |

## Debugging

- Log: `/tmp/galet.err.log` when the bar runs through the login agent. It records startup, the state of the Accessibility permission, and each menu opening and closing.
- Offline render of the bar: `.build/release/Galet --snapshot bar.png`
- Offline render of a menu: `.build/release/Galet --snapshot-detail cpu|memory|network|calendar menu.png`
- Logo: `.build/release/Galet --icon logo.png 512`
- Images of this README: `.build/release/Galet --readme-images docs -AppleLanguages "(en)" -AppleLocale en_US`
- Screens and desktops as the app sees them: `.build/release/Galet --info`

## Known limits

- The list of desktops depends on yabai.
- Attaching a window to each desktop goes through private window server functions, which a macOS update can break. The bar then falls back to a single window shared by all desktops.
- Built and used on macOS 26 with a notched MacBook. Fullscreen behaviour on a screen without a notch has not been tested.

## About the images

The images on this page are produced by the app itself from sample data: the apps, figures, network address and events shown are made up.

## Origin

Galet started from a [SketchyBar](https://github.com/FelixKratz/SketchyBar) configuration in Lua, Felix Kratz's project for building your own bar on macOS. This app takes its idea and layout, rewritten in native Swift, and still reads that configuration's colour file.

## License

Galet is released under the [MIT](LICENSE) license.
