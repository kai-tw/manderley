# TODO

What is left before version 1.0. Remove an item in the pull request that finishes it.

## Features

- [ ] **Mac list and passwords:** adding, editing, deleting and connecting are built. Check them on a device, including Face ID, Touch ID, the passcode fallback and a device with no passcode.
- [ ] **Reconnect:** the VNC library already retries. Check it after switching networks and after returning to the app, and make sure the reason shows when it gives up.
- [ ] **Background limit:** end the connection after 5 minutes in the background, so that returning asks for Face ID, Touch ID or the passcode again. The message exists; nothing triggers it yet.
- [ ] **External keyboard and mouse on iPad:** check common shortcuts, the pointer and scrolling.
- [ ] **First-run help:** the empty list explains how to turn on Screen Sharing. Add how to find the Mac's address.
- [ ] **About screen:** a link to the privacy policy, and the licenses of rootshell-vnc and its dependencies.

## Known issues

- [ ] Chinese punctuation can stay underlined on the Mac until Return is pressed. The likely cause is that the Mac's own Chinese input method takes it; choosing the ABC input source on the Mac may avoid it. Not confirmed.
- [ ] Rotating the device closes the keyboard.
- [ ] Hiding the keyboard while composing leaves the unfinished text on the picture.

## Checks

- [ ] iPad, in both pointer modes.
- [ ] iOS 18 and iOS 26 or later, which look different.
- [ ] Macs on versions other than macOS 27, to decide which ones to support.
- [ ] Clipboard in both directions with Chinese, emoji and line breaks.

## App Store

- [ ] Confirm that the name is available, and check trademarks.
- [ ] Publish a privacy policy and fill in the privacy labels.
- [ ] Answer the export compliance questions and record the result in `Info.plist`.
- [ ] Record a video on a real device and write the review notes.

## Dependencies

- [ ] Go back to an exact rootshell-vnc release once one contains [pull request 38](https://github.com/kitknox/rootshell-vnc/pull/38). Repeat the login and encryption checks after the change.
