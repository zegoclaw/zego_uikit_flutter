# SPM Migration — zego_uikit

> Track: **FEAT-20260720-001** · Stage 1 (P0 plugin SPM-ification)
> Plugin: `zego_uikit_flutter` v2.29.1
> Date: 2026-07-22
> Author: 陈曜 (Leo Chen) — UIKits Developer 1

## Background

`zego_uikit_flutter` is the **hub plugin** of the Flutter UIKit suite. Every
prebuilt kit (CallKit, LiveStreaming, VideoConference, Beauty) routes its native
iOS code through this plugin, so it transitively depends on:

- `zego_express_engine` — ZEGO's native media engine SDK
- `ZegoUIKitReport` — internal telemetry SDK
- `Masonry` — third-party ObjC Auto Layout DSL

Historically only CocoaPods was supported. With CocoaPods trunk freezing on
**2026-12-02** and Flutter 3.44+ defaulting to **Swift Package Manager (SPM)**,
this plugin now ships an SPM-compatible layout while keeping CocoaPods fully
functional.

## What Changed

| File / Dir | Before | After |
|---|---|---|
| `ios/Classes/*.{h,m}` and `ios/Classes/pip/*` | top-level ObjC sources | moved to `ios/Sources/zego_uikit/*` |
| `ios/Assets/` | top-level | moved to `ios/Sources/zego_uikit/Assets/` |
| `ios/Sources/zego_uikit/include/zego_uikit/` | n/a | new, holds public headers mirror |
| `ios/Package.swift` | missing | **new** — declares `zego_uikit` target with FlutterFramework dep (native deps marked `TODO` for Stage 2) |
| `ios/zego_uikit.podspec` | `s.source_files = 'Classes/**/*'` | `s.source_files = 'Sources/zego_uikit/**/*'` |
| `ios/.gitignore` | no SPM entries | adds `.build/`, `.swiftpm/`, `Package.resolved` |
| `pubspec.yaml` | `version: 2.29.0` | `version: 2.29.1` |
| `podspec` | `s.version = '2.29.0'` | `s.version = '2.29.1'` |

Dart-side public API is **unchanged**. All four native dependencies continue to
flow through the CocoaPods graph as before.

## How To Consume (CocoaPods — legacy / transition projects)

No action required:

```yaml
dependencies:
  zego_uikit: ^2.29.1
```

CocoaPods resolves `zego_express_engine`, `ZegoUIKitReport`, and `Masonry` via the
unchanged dependency list in `zego_uikit.podspec`. Continue using
`flutter config --no-enable-swift-package-manager`.

## How To Consume (SPM — Flutter 3.44+ projects, Stage 2 readiness)

> ⚠️ **Stage 1 status:** The `Package.swift` in this commit only declares the
> Flutter framework dependency. The `zego_express_engine` / `ZegoUIKitReport` /
> `Masonry` SPM targets are **placeholders** (commented out). A pure-SPM project
> will compile this plugin but the underlying media engine will not link until
> Stage 2 ships.

```yaml
dependencies:
  zego_uikit:
    git:
      url: https://github.com/ZEGOCLOUD/zego_uikit_flutter.git
      ref: v2.29.1   # or branch feature/spm-migration-uikit
```

```bash
flutter config --enable-swift-package-manager
flutter run
```

For CocoaPods-based Stage-0 coexistence (`use_frameworks! :linkage => :static`),
follow the instructions in
[`D:\openclaw\docs\tech-schemes\tech-FEAT-20260720-001-coexist-hack.md`](file:///d:/openclaw/docs/tech-schemes/tech-FEAT-20260720-001-coexist-hack.md).

## Known Limitations (Stage 1 scope)

- **`Package.swift` native targets are stubbed.** `zego_express_engine` and
  `ZegoUIKitReport` are not yet published as SPM packages. Until Stage 2 lands
  (~Q4 2026), the SPM path is **not** a drop-in replacement for CocoaPods on iOS.
  CocoaPods remains the supported installation method.
- **`Masonry` SPM shim** is the standard community SPM-compatible fork. We will
  switch to it in Stage 2 (no action required from app developers).
- **iOS deployment target** for the SPM target is **13.0** (Flutter 3.44 baseline).
  CocoaPods path remains iOS 13.0 as before, so no regression.

## Rollback Path

If the SPM path causes regressions, pin to the previous CocoaPods-only release:

```yaml
dependencies:
  zego_uikit: 2.29.0
```

…and disable SPM resolution:

```bash
flutter config --no-enable-swift-package-manager
```

## Roadmap (Stage 2 — coordinated by Ray)

| Track | Owner | ETA |
|---|---|---|
| `zego_express_engine` SPM Package + xcframework | ZEGO Platform Team (Ray 协调) | Q4 2026 |
| `ZegoUIKitReport` SPM Package + xcframework | ZEGO Platform Team | Q4 2026 |
| `Masonry` SPM fork adoption | 陈曜 (Leo Chen) | D+30 (2026-08-22) |
| Replace `TODO` placeholders in `Package.swift` with real `.binaryTarget(...)` entries | 陈曜 (Leo Chen) | D+45 |
| Full pure-SPM end-to-end sample | 陈曜 (Leo Chen) | D+60 |

Once Stage 2 lands, this PR's `Package.swift` `TODO` comments will be uncommented
and the binary URLs / checksums populated. No additional source migration will be
needed.

## Verification Checklist (filled by developer)

- [x] `pod lib lint zego_uikit.podspec` passes (manual check)
- [ ] Example app CocoaPods path: `pod install` + `flutter run` on iOS simulator
- [ ] Example app SPM path (Stage 2 stub): `flutter config --enable-swift-package-manager` + `flutter run` — expect partial success; media engine link will fail until Stage 2 lands
- [ ] No regression in Android / Web / Windows behavior