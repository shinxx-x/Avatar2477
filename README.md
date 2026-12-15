# Avatar2477

A clean-room iOS J2ME player project intended to explore running the user's own Java ME MIDlet (Avatar 2.5.8) on iPhone.

> **Current status:** project scaffold only. This repository does not yet contain a Java ME virtual machine, MIDP implementation, game automation, or a working game runtime. Selecting a JAR only imports and stores the file; it does not run it.

## First milestone

- [x] Native SwiftUI iOS app shell
- [x] Import a local `.jar` file into the app sandbox
- [x] GitHub Actions build for iOS Simulator and unsigned device build
- [ ] ZIP/JAR manifest inspection and MIDlet metadata
- [ ] Java ME bytecode execution (CLDC 1.0)
- [ ] MIDP 2.0 APIs, Canvas, input and networking compatibility
- [ ] Validate Avatar 2.5.8 compatibility with a legally obtained JAR
- [ ] Test on iPhone X / iOS 16.7.16

## Build

The project uses XcodeGen. On a Mac with Xcode installed:

```sh
brew install xcodegen
xcodegen generate
xcodebuild -project Avatar247.xcodeproj -scheme Avatar247 \
  -destination 'generic/platform=iOS Simulator' build
```

GitHub Actions runs the simulator build and an unsigned iOS device build on a macOS runner.

## Important limitations

- iOS does not guarantee that an app can execute continuously in the background for 24/7. A jailbreak does not remove thermal, network, battery, or server-side limits.
- An unsigned build artifact is not a normally installable IPA. Device installation requires an appropriate signing/installation path for the target iPhone.
- This project will not bypass another app's activation, subscription, or licensing checks. It is a separate implementation.
- The Java ME runtime is a substantial engineering task. The current scaffold is not yet a replacement for an existing emulator.

## Repository layout

- `App/`: SwiftUI application shell and JAR import
- `.github/workflows/ios.yml`: macOS build workflow
- `project.yml`: XcodeGen project definition
