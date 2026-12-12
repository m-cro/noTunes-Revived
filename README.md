# noTunes Revived

[![CI](https://github.com/m-cro/noTunes-Revived/actions/workflows/ci.yml/badge.svg)](https://github.com/m-cro/noTunes-Revived/actions/workflows/ci.yml)

noTunes Revived is a lightweight app that stops Apple Music from opening when you press Play on your headphones. Supports macOS 12 or later in theory (you can help by testing on older versions!)

The [original noTunes](https://github.com/tombonez/noTunes) force-quits iTunes/Music *after* it launches, so you still see the window flash and lose focus. noTunes Revived stops the launch from happening at all by registering as a "Now Playing" app that essentially just plays silent audio when nothing else is playing.

## Installation

Get `noTunesRevived.zip` from the [latest release](https://github.com/m-cro/noTunes-Revived/releases/latest), unzip it, and move `noTunesRevived.app` to your Applications folder. You might need to click "Open Anyways" in settings after attempting to run it for the first time; alternatively, remove the quarantine flag using the terminal:
```sh
xattr -dr com.apple.quarantine /Applications/noTunesRevived.app
```

To start it at login, add it under System Settings > General > Login Items [& Extensions]

### Build
Requires Xcode Command Line Tools (`xcode-select --install`)

Different build options:
```sh
./build.sh                # builds noTunesRevived.app for this Mac
UNIVERSAL=1 ./build.sh    # builds an app compatible with arm64 AND x86_64
./build.sh install        # also copies to ~/Applications, adds a login item and launches it
```
Running `./build.sh install` again replaces the installed copy and its login item.

## Menu
<img width="345" alt="noTunes Revived menu" src="assets/menu.png" />

- **Block Apple Music**: turn blocking on or off.
- **Show Menu Bar Icon**: hide the menu bar icon. Open the app again (e.g. from Finder) to bring it back.
- **Only When Bluetooth Audio Connected**: only claim the media keys while a Bluetooth audio output (headphones, speaker, etc.) is connected. Otherwise the app stops registering as a Now Playing client, but Music is still force-quit if it launches.

## Credits

App and menu bar icons are from [noTunes](https://github.com/tombonez/noTunes) by Tom Taylor, used under the MIT License. See [`assets/LICENSE-noTunes`](assets/LICENSE-noTunes).

## License

noTunes Revived is licensed under the [GNU General Public License v3.0](LICENSE). The bundled noTunes icons remain under their original MIT License.