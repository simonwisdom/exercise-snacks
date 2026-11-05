# Exercise Snacks

Swift package, macOS 13+. Timing rules and the moves-file parser live in `Sources/SnackCore` and have
tests (`swift test`); the AppKit/SwiftUI app is `Sources/ExerciseSnacks`. Build with `bin/build`. See
README.md for behaviour. Check visual changes with `--snapshot` (figures) and `--demo` plus
`screencapture -l <window id>` (the real card). To check motion, record `--demo-tour` (card, Begin, another move,
done, in about 10 s, logging nothing) with `screencapture -v`. Launch it with
`open -n "build/Exercise Snacks.app" --args --demo-tour`: the bare binary, or the bundle's binary started from a
shell, is killed by macOS when it asks about Focus.

Format with `xcrun swift-format format -i -r Sources Tests Package.swift` before committing; `xcrun swift-format lint -r Sources Tests Package.swift` should print nothing.
