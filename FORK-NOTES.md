# Fork build notes

- **Base:** upstream commit `c56b89f7007776e725c9a5d4c8b52fa033af150f`, tagged `v1.2.49` (also tagged `v1.2.46`–`v1.2.48`).
- **Updater:** debug builds clear available updates and report `UpToDate`, so startup checks and the About-screen update row never offer a download.
- **Version:** `versionName "1.2.49-l"`, `versionCode 82`.
- **CI:** builds with `./gradlew --no-daemon assembleDebug -x :app:testWorker`; `preBuild` wires in that upstream worker test, so CI excludes only that task.
- **Pinned dependencies** (downloaded by `fetch-deps.sh`, not committed):
  - WSNet AAR, Windscribe Android-App `v4.3`: <https://raw.githubusercontent.com/Windscribe/Android-App/v4.3/base/src/main/libs/wsnet.aar> — SHA-256 `5b0145d526aa10f6b7ec094639bfc8dc2f187d76d1b70915cf4da4802b822f11`.
  - Psiphon Android Library `v2.0.39` ZIP: <https://github.com/Psiphon-Labs/psiphon-tunnel-core/releases/download/v2.0.39/Psiphon-Android-Library.zip> — SHA-256 `51f07acfd548e468d9edc9fe1818c110cd021508d506bfe3dfb33f5e54dd79b3`. The script extracts `ca.psiphon.aar` and applies the documented gomobile namespace/library renames to produce `psiphontunnel-2.0.39-ns.aar` (SHA-256 `7223db1fec5b55ce01ec66cda5118ea905551bc5fda464d48b36f90db1a0f7b6`).
  - libv2ray AAR, AndroidLibXrayLite `v26.10.31`: <https://github.com/2dust/AndroidLibXrayLite/releases/download/v26.10.31/libv2ray.aar> — SHA-256 `2efdf731b1ed624eb1cb0d5a4d0aa95c0672e89f9702226d1ba2dc90308630b6`.
- **Stats compatibility:** `StatsCompat` adapts v26.10.31's batch `queryAllOutboundTrafficStats()` API to cached per-tag/direction lookups expected by the app. A sampling cycle drains all counters once and serves the requested tags from that snapshot; this changes reporting only, not connection setup, routing, or tunnel traffic.
