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

- [ ] `，`, `。`, `、` and corner brackets stay underlined on a Mac that uses the Zhuyin input method, and the next Chinese text is lost until Return is pressed. macOS looks each character up in the current keyboard layout: one that is found is replayed as a key press, which the input method then holds; any other is typed as text. Found by reading macOS 27.3's code and replaying both paths in a test window, not over a live connection. Choosing ABC on the Mac did not help in one test; the reason is not known.
- [ ] Characters above U+FFFF, such as most emoji, are probably dropped by the Mac. Seen in macOS 27.3's code only.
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
