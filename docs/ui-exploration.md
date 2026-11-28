# UI comparison

Run `scripts/ui-preview` to build and open the comparison inside Halfway. It uses a separate
bundle identity, empty API credentials, and the bounded `~/DerivedData/halfway-slot-0` cache.
Its launchable copy lives in that cache's `UIPreview` directory, outside protected Documents.
The `--ui-exploration` launch argument skips the live AppModel entirely. All comparison state
stays in memory; no account, login-item, update, or playback service is called.

Choose **Quiet Utility** or **Music Companion**, or press **1** / **2**. The selection applies
to both the comparison window and the preview app's real menu bar panel. The window has
Menu Bar, General, Account, and First Run surfaces, plus a scenario menu and an appearance
selector. Opening Settings from the actual panel opens the app's native Settings scene.
Ordinary Debug builds also offer **Compare UI…** in their panel; release builds exclude it.

Both directions use the same sample account, tracks, scrobble progress, and local preferences.
Quiet Utility emphasizes compact text, native forms, and direct command rows. Music Companion
emphasizes locally drawn artwork, account identity, and a compact footer with an app menu.
Both retain the system accent. General settings consolidate updates into a status/action row;
Account removes app-version information. The sample avatar is a monogram, not a Last.fm photo.

Use **First Run** to reset to the connection introduction. Connect Last.fm simulates waiting
for browser approval; **Simulate Approval** in the comparison footer advances to success.
The State menu also exercises cancellation/retry context, idle, paused, offline, and long titles.
Open Music simulates detection rather than controlling the real Music app. Reset restores
the current surface's starting scenario. Spotify is outside this exploration.

This is a reversible design comparison, not a production implementation. After selecting a
direction, remove the rejected variant and comparison controls. The cleanup inventory is
`UIExploration.swift`, `ExplorationMenu.swift`, `ExplorationSettings.swift`, `scripts/ui-preview`,
this document, and the Debug-only scene/entry points in `HalfwayApp.swift` and `MenuContent.swift`.
The cached `UIPreview` app and ignored `build/ui-preview-build.log` can be regenerated.
No temporary checkout is used.
