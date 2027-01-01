# Development and packaging

[Workspace.swift](../mac/Workspace.swift) owns the AppKit window, editor and SwiftUI state. [BatchView.swift](../mac/BatchView.swift) handles German batch review. [BatchIO.swift](../mac/BatchIO.swift) parses CSV and UTF-8 text. [Engine.swift](../mac/Engine.swift) evaluates local German model files using JavaScriptCore.

Use macOS 14 or later, Xcode Command Line Tools and Node.js 22 for these checks.

~~~bash
bash build.sh
bash Tests/run.sh
bash verify.sh
~~~

The app builds for the local architecture. This locally signed build has no Apple notarization. For distribution, review third-party licenses and signing requirements.

Use `./Zeilenkompass.app/Contents/MacOS/Zeilenkompass --smoke-test` to check model loading and all nine example categories without opening a window. The [automated workflow](../.github/workflows/tests.yml) builds the app.

## Interface and privacy

Both models process German headlines locally. The interface supports 249 offline languages. Button labels and other interface strings use the selected language table in `Resources/locales.js`. English is the default and serves as a fallback if a translation is missing. Machine translations may contain errors. Changing the language does not translate the input or alter predictions.

[Model card](MODEL_CARD.md) · [Data terms](../DATA_LICENSE.md)
