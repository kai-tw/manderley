# Manderley

Control your Mac from an iPhone or iPad. Manderley connects to the Screen Sharing that is built into macOS, so there is nothing to install on the Mac.

**Status:** in development, not released yet. [TODO.md](TODO.md) lists what is left.

## Security

- It signs in with your Mac user account over Apple SRP. The password is never sent, and the Mac has to prove that it knows it. Other login types are refused.
- If the Mac does not encrypt the connection, the app closes it and never shows the picture.
- Passwords stay in this device's keychain, behind Face ID, Touch ID or the device passcode.

## Build

You need Xcode 26 or later. The app runs on iOS 18 and iPadOS 18 or later.

1. To run on a device, create `Config/Local.xcconfig` with `DEVELOPMENT_TEAM = <your team ID>`.
2. Open `Manderley.xcodeproj` and run the `Manderley` scheme.

## Structure

| Target | Holds | May depend on |
| --- | --- | --- |
| `ManderleyDomain` | Entities, interfaces, use cases, the encryption rule | Foundation |
| `ManderleyData` | File, keychain and VNC implementations | Domain, rootshell-vnc |
| `ManderleyPresentation` | Views and view models | Domain; only `VNCRemoteScreenView` uses rootshell-vnc |
| `Manderley` (app) | Joins the layers | All |

The VNC connection comes from [rootshell-vnc](https://github.com/kitknox/rootshell-vnc) (MIT).

## License

MIT
