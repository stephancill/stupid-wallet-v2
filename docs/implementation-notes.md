# Implementation Notes

## Purpose And Rules

This file is the chronological, public-safe engineering log. Append a dated entry after
meaningful implementation, investigation, verification, release, migration, or
architectural work.

Each entry should record:

- What changed.
- Why it changed.
- Decisions made.
- Verification performed and its result.
- Known limitations, failures, and follow-up work.

Do not rewrite old entries to describe current behavior. Add a new entry that supersedes
them. Corrections to factual mistakes may edit an old entry when the correction is
clearly identified.

Do not include personal information, wallet addresses tied to a person, credentials,
private keys, seed phrases, tokens, App Store Connect identifiers, certificate contents,
device identifiers, private hostnames, sensitive signing payloads, or secret-bearing
command output. Use generic placeholders when operational context is necessary.

The current project plan and architecture live in `docs/engineering-handover.md`. Update
that document in the same work whenever an implementation-note entry changes current
scope, architecture, security behavior, acceptance status, known risks, or recommended
next work.

Use this entry template:

```markdown
## YYYY-MM-DD - Short Title

### Summary

- What changed.

### Why

- Why this approach was chosen.

### Verification

- Exact public-safe commands or checks and their outcomes.

### Follow-Up

- Remaining risks, failures, or next work.
```

## 2026-09-28 - Chrome 0.0.9 beta release

### Summary

- Committed and pushed source and public engineering notes as
  `91687e8a87a834188314e2cedd7684904562c0c2`, excluding the unrelated
  untracked backend directory. Packaged the fixed-ID Chrome extension 0.0.9 with
  the enlarged black-on-white icon, badge reconciliation and revised popup timing,
  plus the optimized shared-core helper 0.0.7 under protocol 3. No Apple bundle
  identities, pairing data, wallet keys or grants were changed.
- Reused the existing authorized Developer ID certificate and MAC_APP_DIRECT profile.
  Apple accepted notarization of this exact helper submission; stapling, staple
  validation, strict signature verification and Gatekeeper assessment passed.
  Installed from the finalized helper archive without sudo. The installed version
  and exact user-level Chrome native-host registration were verified.
- Published GitHub prerelease
  https://github.com/stephancill/stupid-wallet-v2/releases/tag/chrome-v0.0.9-beta.1
  against the full source SHA with exactly the extension ZIP, notarized helper ZIP,
  RELEASE-INSTALL.md and SHA256SUMS. No staging metadata, standalone profiles, or
  credentials were uploaded. The signed helper necessarily embeds its authorized
  distribution profile.

### Verification

- `uv run --no-project python ChromeExtension/package-release.py --profile
  <existing-private-direct-profile> --identity <existing-Developer-ID-SHA1>` signed
  the helper and staged the extension. `xcrun notarytool submit --wait` saved its
  raw JSON response privately; an independent `xcrun notarytool info` returned
  Accepted for that submission. `uv run --no-project python
  ChromeExtension/finalize-release.py` stapled, validated, and packaged it.
- Inspected both ZIPs: manifest 0.0.9, four exact toolbar PNGs, helper plist
  0.0.7 (build 7), and the embedded authorized profile; all three SHA256SUMS
  entries match their local files. The extracted release installer passed
  codesign/Gatekeeper and installed the helper and native-host registration.
- `gh release create --target <full-pushed-source-SHA> --prerelease --notes-file
  <public-notes-file>` published the four explicit assets. `gh api` independently
  confirmed the prerelease target and exact four filenames; every uploaded size
  and GitHub SHA-256 digest, including SHA256SUMS itself, equals the local file.
  The packaging Mac had no running Chrome process during this install.

### Follow-Up

- Reload the unpacked extension and dapp tabs in Chrome and run a fresh foreground
  request to accept the revised automatic popup and badge behavior. Live Chrome
  signing, transaction/batch broadcast, multi-profile, interruption, lock/sleep,
  and clean-machine acceptance of this new build remain unproven. No TestFlight
  update was requested or performed.

## 2026-09-28 - Chrome 0.0.9 beta preparation

### Summary

- Prepared the next fixed-ID Chrome extension beta from the pending badge/popup fixes,
  black-on-white enlarged toolbar artwork, and the current shared Safari popup. Set the
  macOS helper's marketing/build versions to 0.0.7/7 in both local and distribution
  packaging and the release archive name, because the shared core has changed since
  helper 0.0.6 was published. Protocol 3 and shared wallet identities remain unchanged.
- The new helper includes the single-send simulated asset-change summary; the previous
  helper remains protocol-compatible but does not provide that preview. The release
  still requires Developer ID signing, notarization, archive inspection, and Chrome
  acceptance before publication can be claimed.

### Verification

- `bun install --frozen-lockfile` in `ChromeExtension/`: no dependency changes.
  `node ChromeExtension/build.mjs` succeeded; `node --test Tests/JavaScript/*.test.mjs`
  passed 43 tests; configured `oxfmt --check`/`oxlint` passed on changed JavaScript.
- `swift build -c release --product StupidWalletChromeHost` succeeded and
  `swift test --quiet` passed 440 tests in 49 suites. `stupid-app doctor` reported
  zero failures/warnings; `stupid-app build` succeeded and `stupid-app run --simulator
  --udid <preferred-simulator>` reinstalled and launched the app.
- Python compilation, installer shell syntax, and `git diff --check` passed.

### Follow-Up

- Sign and notarize the exact optimized helper build, inspect finalized archives,
  publish four public deliverables against the pushed source commit, and verify
  uploaded checksums. Live Chrome review of the changed auto-open behavior remains open.

## 2026-09-28 - Larger Chrome toolbar arrow

### Summary

- Enlarged the black arrow in the four Chrome-only white-background toolbar PNGs.
  ImageMagick crops a centered 560-by-560 square from the existing 1024-pixel app
  artwork before downsampling; the arrow now spans about half the icon width and
  two-thirds of its height instead of appearing small within the original padding.
  The white background, icon dimensions, fixed extension identity, and Chrome source
  version 0.0.9 are retained.

### Verification

- ImageMagick confirmed 16/19/32/38-pixel opaque PNGs with white corners and arrow
  bounds of 7x11, 9x13, 16x22, and 19x26 pixels respectively. Visually inspected the
  38-pixel asset.
- `node ChromeExtension/build.mjs` regenerated the unpacked extension with the revised
  assets; `git diff --check` passed.

### Follow-Up

- Reload the unpacked extension in Chrome to see the revised toolbar artwork.

## 2026-09-28 - Chrome pending badge, popup opening, and toolbar icon

### Summary

- Read-only inspection of the Mac's App Group pending-record statuses found no active native
  pending request. The apparent stuck count was consistent with a service-worker badge that
  had not been reconciled after terminal/expired native state. Chrome now rebuilds its badge
  from the profile-filtered native pending list at worker startup and when the popup lists
  requests; a racing local update takes precedence over an older list response. A transient
  helper error while polling `get` is no longer mistaken for an explicit `not found` result.
- Chrome returns the canonical pending ID to the page before attempting `action.openPopup`,
  so popup presentation cannot delay the dapp's polling. Successful presentation is recorded
  with the browser-only route; if Chrome refused the opening, a duplicate canonical prepare
  can try again while the current document remains valid. Active-tab, focused-window and
  document checks remain in place. The Chrome toolbar icon is again black on a solid white
  square, generated at 16/19/32/38 pixels from the existing app artwork with ImageMagick.
  Chrome source version is 0.0.9 with helper 0.0.6; shared Safari worker manifest is 0.1.59.

### Verification

- `node --test Tests/JavaScript/*.test.mjs`: 43 passed, including stale-badge reconciliation,
  a racing list response, transient helper failure vs explicit not-found, early pending-ID delivery,
  and refusal/retry coverage.
- `PrototypeDapp/node_modules/.bin/oxfmt` and `oxlint` on changed JavaScript passed;
  `node ChromeExtension/build.mjs` generated the 0.0.9 unpacked extension. ImageMagick
  confirmed all four Chrome-only toolbar PNGs are opaque and have white corners.
- `swift build -c release --product StupidWalletChromeHost` succeeded;
  `swift test --quiet` passed 440 tests in 49 suites. `stupid-app doctor` reported zero
  failures/warnings; `stupid-app build` succeeded. `stupid-app run --simulator --udid
  <preferred-simulator>` reinstalled and launched the app with the shared Safari resource.
- `git diff --check` passed. No native pending records were modified and no signing or
  transaction request was initiated.

### Follow-Up

- Reload the unpacked extension and existing dapp tabs in Google Chrome, then verify the
  badge clears and a fresh foreground request opens the toolbar popup. Browser refusal
  still requires the toolbar button. No new Chrome release package was signed or published.

## 2026-09-28 - Internal TestFlight build 1.0.0 (116)

### Summary

- Released the single-send simulated native/ERC-20 asset-change popup preview to internal
  TestFlight as app and Safari extension version 1.0.0 (116). The exact source commit for
  the archive is `4ec7232ae3276c2f7418c8f60c5fe162cd168c11`; unrelated backend work
  and the pre-existing account-switch investigation edits were excluded from that commit.
- Set What to Test to ask testers to review a pending send on a simulation-capable RPC and
  reject it without broadcasting. No external beta submission was made for build 116;
  external testers remain on build 115.

### Verification

- `stupid-app release new-build` selected 116; `release bump --build-number 116`
  synchronized both Apple bundles. `release preflight` reported READY and
  `stupid-app doctor` reported zero failures/warnings on Xcode 27 / iOS SDK 27.
- The preceding full `swift test` passed 440 tests across 49 suites and
  `node --test Tests/JavaScript/*.test.mjs` passed 39 tests; no code changed after those
  runs. `stupid-app release archive` signed the app and nested extension, and passed the
  post-sign verifier. The IPA SHA-256 is
  `c4c26134aad39dccf6acf2b1cfa8dc4c5b970489e856821b46dc155988236ea7`.
  Packaged plists confirmed both bundles at 1.0.0 (116), iPhone-only device family,
  Xcode/SDK build provenance, and Safari resource manifest 0.1.58.
- `stupid-app release upload --wait` completed with processing `VALID` and internal
  `IN_BETA_TESTING`. `release beta-notes` set the public test note.
  `stupid-app release status --live` independently confirmed internal `IN_BETA_TESTING`
  and external `READY_FOR_BETA_SUBMISSION` for build 116.

### Follow-Up

- Inspect a populated transaction preview on a funded key-backed account using an RPC
  with `eth_simulateV1` support. Internal TestFlight availability does not establish the
  physical-device Safari popup result or a network-accepted transaction.

## 2026-09-28 - Wi-Fi iPhone development install

### Summary

- Built, development-signed, installed, and launched the current app and nested Safari
  extension on the paired iPhone over Wi-Fi with `stupid-app`. The installed source includes
  the transaction simulation popup preview and Safari resource manifest 0.1.58.

### Verification

- `stupid-app device list` found the saved network pairing; `git diff --check` passed.
- `stupid-app run --network --udid <paired-device> --sudo /usr/bin/sudo` completed its
  build, signing, packaging, network installation, and containing-app launch. It did not
  exercise the Safari popup or broadcast a transaction on the iPhone.

### Follow-Up

- Reopen or restart Safari as needed to activate the updated extension content, then
  review a pending transaction on a funded account and simulation-capable RPC before
  claiming live asset-change preview acceptance.

## 2026-09-28 - Live simulator popup preview investigation

### Summary

- Opened the current Safari popup from the prototype dapp on the preferred simulator and
  confirmed the new Simulated asset changes section renders on a real pending send. The
  selected Ethereum RPC reported the method unsupported. On Base, the section reported
  an RPC rejection for a transfer from the connected account; a separate read-only probe
  identified insufficient funds for its value. The containing-app portfolio's funded
  home account was watch-only, distinct from the unfunded connected signer.
- Rejected both pending sends without authentication or broadcast. Restored the fixture's
  original zero-value self-send source, the simulator's original Ethereum chain, and the
  prior disconnected state for the temporary localhost origin.

### Verification

- Live simulator popup OCR showed the simulation section and the explicit unavailable
  states on both networks. A public Base RPC probe produced a successful native-transfer
  event for a synthetic address, but did not prove a populated preview for the unfunded
  simulator signer. Read-only chain-balance probes distinguished the connected signer from
  the watch-only home account without exposing either address in public notes.
- `oxfmt --check` and `oxlint` passed on the temporarily edited TypeScript fixture before
  it was restored. No fixture source diff remains.

### Follow-Up

- For a populated live preview, use a funded key-backed account on a selected RPC that
  supports `eth_simulateV1`; queue a small transfer, inspect the popup, then reject it.
  Physical-device and Chrome-helper acceptance remain separate.

## 2026-09-28 - Simulated asset changes in transaction review

### Summary

- The native summary for a single pending `eth_sendTransaction` makes a read-only
  `eth_simulateV1` call through the selected chain RPC with `traceTransfers`, then nets
  successful native/ERC-20 Transfer logs for the signing account. The Safari/Chrome shared
  popup renders the changes in a dedicated section. The review states a revert, unsupported
  endpoint, failed/malformed response, or absence of net fungible changes explicitly.
- Token metadata is read through the existing RPC resolver. Unknown decimals display exact
  raw base units and a contract address instead of guessing. Non-fungible transfers and
  balance changes without standard transfer events are not inferred. The canonical pending
  request, digest, fee resolution, and signing authority are unchanged. Safari's resource
  version is 0.1.58; the Mac XcodeGen project includes the new core source.
- Bounded ERC-20 symbol decoding at 64 bytes and checked the length conversion so an
  untrusted oversized ABI string cannot crash the review during simulation metadata reads.

### Verification

- A public zero-value Base `eth_simulateV1` probe succeeded on the configured default RPC;
  a separate public native-value probe confirmed the synthetic native Transfer log shape.
- `swift test` passed 440 tests across 49 suites, including native/ERC-20 netting, ERC-721
  exclusion, request immutability, RPC rejection, simulation revert, and oversized metadata.
  `node --test Tests/JavaScript/*.test.mjs` passed 39 tests including popup section rendering.
- `xcrun swift-format lint --strict` and the repository-local `oxfmt --check`/`oxlint` passed
  on changed Swift/JavaScript. `node ChromeExtension/build.mjs` succeeded.
- `stupid-app doctor` reported zero failures/warnings; `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, reinstalled and
  launched the containing app and Safari extension. A live populated popup review was not
  performed on the simulator in this pass.

### Follow-Up

- Verify a populated simulated transfer in the actual Safari popup and rebuild the macOS
  Chrome helper before expecting it in Chrome. Add batch-call simulation separately, with
  EIP-7702 execution/state-override parity. A simulated event is indicative, not a balance
  diff or an accepted-network transaction proof.

## 2026-09-27 - External TestFlight build 1.0.0 (115)

### Summary

- Released the portfolio token-balance previews, grouped token totals with symbols, and Send
  outside-tap keyboard dismissal to the existing External TestFlight group. The app and Safari
  extension remain version 1.0.0 with build 115.
- The artifact was built from source commit `c782c8d3fc0c040da17ac731d7e739930d290a48`.
  The unrelated untracked backend directory and account-switch investigation skill changes were
  excluded from the release commit.
- The public What to Test note asks testers to inspect portfolio token balances across networks
  and dismiss Send's keyboard by tapping outside an input.

### Verification

- `stupid-app release new-build` selected unused build 115; `release bump --build-number 115`
  synchronized both Apple bundle versions. `release preflight` reported READY; `stupid-app doctor`
  completed with zero failures and warnings on Xcode 27 / iOS SDK 27.
- `swift test --quiet` passed 437 tests in 49 suites; `stupid-app build` succeeded.
- `stupid-app release archive` signed the app and nested extension and passed the post-sign verifier.
  The IPA SHA-256 is `883ed256176447be715da800fc96dcfc57c701997d4ed7e9961ab36ee7f51558`.
  Packaged plists confirmed matching version/build, iPhone-only device family, and SDK provenance.
- `stupid-app release upload --wait` completed with `VALID` processing and internal
  `IN_BETA_TESTING`. `release external-beta` with the existing External group and a public test
  note assigned the build, set the note, and created the external review submission;
  its approval wait timed out. A subsequent `stupid-app release status --live` reported external
  `IN_BETA_TESTING`, confirming availability. The local manifest still shows the pre-live external
  status, so the live App Store Connect result is authoritative.

### Follow-Up

- Test the Send keyboard interaction and grouped-row spacing on a populated device. A TestFlight
  rollout is not a new proof of signing or broadcast behavior.

## 2026-09-27 - Show symbol beside grouped portfolio quantity

### Summary

- Grouped portfolio subtitles now read `<amount> <symbol> • N networks`, consistent with the
  single-network amount preview.

### Why

- The combined quantity was missing its unit next to the amount.

### Verification

- `xcrun swift-format format --in-place Sources/StupidWallet/ContentView.swift` and
  `xcrun swift-format lint --strict Sources/StupidWallet/ContentView.swift` passed.
- `stupid-app build` succeeded and `stupid-app run --simulator --udid <preferred-simulator>`
  reinstalled and launched the app. The simulator accessibility tree shows a populated grouped
  ETH row in the `<amount> ETH • 4 networks` form.
- The preceding full `swift test --quiet` run passed 437 tests; this follow-up changed only
  SwiftUI subtitle text, which is compiled by the iOS build.

### Follow-Up

- Confirm the grouped row's spacing and expansion visually during portfolio UI acceptance.

## 2026-09-27 - Grouped portfolio token totals

### Summary

- Grouped portfolio rows now show the total token quantity before the network count
  (`<amount> • N networks`) alongside the existing USD value and expansion control.
- The preview sums exact per-network amounts after applying each token's decimals and rounds only
  the combined quantity to six significant figures. Unpriced holdings contribute their balances.

### Why

- A grouped row showed only its USD value and network count, hiding how many tokens were held in
  total across those networks.

### Verification

- `swift test --filter PortfolioTests`: 8 tests passed, including cross-decimal exact summation,
  rounding at the aggregate boundary, tiny quantities, and missing USD prices.
- `swift test --quiet`: 437 tests in 49 suites passed.
- `xcrun swift-format format --in-place` and `xcrun swift-format lint --strict` on the three changed
  Swift files passed; `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` reinstalled and launched the app.
  The simulator accessibility tree exposes a populated grouped ETH row with the summed amount,
  `• 4 networks`, and the existing USD value. Visual spacing and tap-to-expand acceptance remain open.

### Follow-Up

- Confirm the grouped subtitle's layout and expansion behavior with a multi-network portfolio.

## 2026-09-27 - Dismiss Send keyboard on outside taps

### Summary

- Send now resigns the keyboard when tapping outside an input on the form or its recipient/asset
  pickers. A non-cancelling tap recognizer scoped to the sheet ignores taps inside text inputs so
  field selection, editing, navigation, and buttons continue to work.

### Why

- The decimal amount keypad had no dismissal key, and tapping elsewhere in the sheet left it open.

### Verification

- `xcrun swift-format format --in-place Sources/StupidWallet/SendView.swift` and
  `xcrun swift-format lint --strict Sources/StupidWallet/SendView.swift` passed.
- `swift test` passed (436 tests in 49 suites), and `stupid-app build` succeeded for iOS.
- `stupid-app run --simulator --udid <preferred-simulator>` reinstalled and launched the current
  build. Live Send-field interaction was not exercised because the simulator was in an existing
  user flow; verify outside-tap dismissal and input/control taps in the sheet during UI testing.

### Follow-Up

- Confirm keyboard dismissal on blank space and non-input rows while amount and recipient inputs
  are focused, and confirm tapping between inputs and using the asset/recipient controls still works.

## 2026-09-24 - Portfolio token balance previews

### Summary

- Single-network portfolio rows now show `<amount> <symbol> • <network>` beneath the asset symbol.
  Expanded multichain rows show each network's balance below its name beside the existing USD value.
- The preview shares Send's exact six-significant-figure balance formatting, including tiny, zero,
  and unpriced holdings; Send reuses the shared holding display value.

### Why

- USD values alone did not show how many tokens the account holds, especially when comparing the
  same asset across networks.

### Verification

- `swift test --filter PortfolioTests`: 7 tests pass, including unpriced, zero, and tiny balance
  previews. `swift test`: 436 tests in 49 suites pass.
- `xcrun swift-format format --in-place` and `xcrun swift-format lint --strict` on the four changed
  Swift files pass. `git diff --check` passes.
- `stupid-app build` succeeds. `stupid-app run --simulator --udid <preferred-simulator>` reinstalls
  and launches the app after the final Swift edit. The simulator currently shows initial setup with
  no wallet, so populated single- and multichain portfolio rows were not visually exercised there.

### Follow-Up

- Confirm the single- and multichain row layout with a populated portfolio during UI acceptance.

## 2026-09-24 - External TestFlight build 114 test notes

### Summary

- Updated build 114's external TestFlight What to Test from the iPhone-only layout note to a
  high-level summary of changes since the previous external build: watch-only address import,
  custom ERC-20 tracking, the USD portfolio and per-network breakdowns, native/ERC-20 sending
  from the portfolio with recipient and amount choices, and the iPhone-only iPad/Mac layout.

### Verification

- `stupid-app release beta-notes --build-id <build ID> --whats-new <public note>` succeeded.
  A read-only App Store Connect `betaBuildLocalizations` query returned the exact updated note,
  and `betaGroups/{id}/builds` confirmed build 114 remains in External.

### Follow-Up

- None.

## 2026-09-24 - Containing-app account-switch delay investigation

### Summary

- Traced the Accounts row action through `WalletViewModel.selectHomeAccount`, registry adoption,
  `WalletBalanceModel.refresh`, and the Accounts sheet's disabled controls. The switch persists the
  new home account and hydrates cached balances before network work, but `isSaving` remains true
  until all configured-network RPC batches and the catalog price request complete. The account rows
  and Close control are disabled throughout that wait.
- The selection, adoption validation, and protected-source existence probes are synchronous calls
  made from a main-actor view model. They can additionally stall rendering while they execute;
  no per-stage duration was measured. No authentication prompt is part of an ordinary switch.

### Verification

- Inspected the current source call chain and project documentation without changing app code.
  `stupid-app --version` reports 0.0.19; the Safari source manifest is 0.1.57. The booted preferred
  simulator has an older installed app build, so it was not used as evidence of current-build timing.

### Follow-Up

- If improving the switch UX, release the picker busy state after the persisted home selection and
  cached-account publication, keeping balance/price revalidation independent. Measure and, if needed,
  move synchronous registry/keychain checks off the main actor while retaining the current validation
  and persistence boundaries.

## 2026-09-24 - External TestFlight build 1.0.0 (114)

### Summary

- Submitted the already uploaded build 114 for external TestFlight review and assigned it to the
  existing External group, with the iPhone-only layout note in What to Test. The build initially
  entered the other external group; the owner directed us to leave that assignment in place after
  correcting the target. The release manifest now records the External group.

### Verification

- `stupid-app release preflight`: READY for the containing app and Safari extension, both 1.0.0
  (114). The existing IPA digest matched the upload manifest.
- `stupid-app release beta-group add-build --group <External group ID> --build-id <build ID>`
  succeeded. An authenticated read-only App Store Connect `betaGroups/{id}/builds` query confirmed
  build 114 belongs to External.
- `stupid-app release status --live` reports processing `VALID`, internal and external
  `IN_BETA_TESTING`. The initial external-beta command timed out waiting for approval, but the
  subsequent live status confirmed availability; no second review submission was created.

### Follow-Up

- None for external availability of build 114.

## 2026-09-24 - Internal TestFlight build 1.0.0 (114)

### Summary

- Released the iPhone-only device-family change to internal TestFlight as 1.0.0 (114). The app
  and its Safari extension now declare `deviceFamily: iphone` via `stupid-app.yml`, so iPadOS and
  Apple Silicon Mac present the fixed phone layout instead of a resizable iPad layout.
- `stupid-app release new-build` selected unused build 114 and `release bump --build-number 114`
  synchronized the containing app and Safari extension. The What to Test note is "iPhone-only app:
  iPadOS and Apple Silicon Mac now use the same fixed phone layout."

### Verification

- `stupid-app release preflight`: READY, both Apple bundles 1.0.0 (114); `stupid-app doctor`:
  0 failures, 0 warnings (CLI 0.0.19 / Swift 6.4 / Xcode 27 / iOS SDK 27).
- `stupid-app release archive`: IPA SHA-256
  `5410272368bc0dad418fe502026ee498c9f604f5ef4cc2631a5070688d11fe71`; the packaged app and
  extension both report `UIDeviceFamily = [1]` with no `UISupportedInterfaceOrientations~ipad` key.
- `stupid-app release upload --wait`: upload COMPLETE, processing `VALID`, internal
  `IN_BETA_TESTING`. `release status --live` reports the same live state; external beta is
  `READY_FOR_BETA_SUBMISSION` and no external submission was made.

### Follow-Up

- External TestFlight distribution of this build was not requested.
- Mac Safari extension acceptance still requires an Xcode Run on "My Mac (Designed for iPhone)".

## 2026-09-24 - Adopt the deviceFamily project config

### Summary

- Replaced the hand-edited `UIDeviceFamily` Info.plist overrides with the build tool's new
  `deviceFamily` key: `stupid-app.yml` now declares `deviceFamily: iphone`, and the app and
  its Safari extension receive `UIDeviceFamily = [1]` (with no iPad orientation key) from the
  build. Removed the `UIDeviceFamily` entries from `Info.plist` and
  `SafariExtension/Info.plist`, so there is a single source of truth.
- Requires `stupid-app` 0.0.19, which introduced `deviceFamily`; the local CLI was updated from
  the published release and its checksum verified.
- The `Mac/` XcodeGen project keeps its own `TARGETED_DEVICE_FAMILY: "1"` and `UIDeviceFamily`
  plist values because it does not use `stupid-app.yml`.

### Verification

- `stupid-app doctor`: 0 failures, 0 warnings.
- `stupid-app build`: the built app and `PlugIns/StupidWalletSafari.appex` both report
  `UIDeviceFamily = [1]` with no `Info.plist` override present.
- `stupid-app run --simulator --udid <preferred-simulator>`: rebuilt, installed, and launched.

### Follow-Up

- The iPad/Mac visual result is unchanged from the preceding iPhone-only change; Mac Safari
  acceptance still requires an Xcode Run on "My Mac (Designed for iPhone)".

## 2026-09-24 - iPhone-only device family for iPad and Mac

### Summary

- Made the app iPhone-only so iPadOS and Apple Silicon macOS present the same fixed phone-sized
  layout as iPhone instead of a distinct resizable iPad layout. The owner asked for the
  Mac-compatibility app to "look the same as iOS."
- `Info.plist` (shipped app) now carries `UIDeviceFamily = [1]`. `stupid-app` synthesizes
  `UIDeviceFamily = [1, 2]` and merges the project `Info.plist` last, so the project value is
  authoritative.
- `SafariExtension/Info.plist` carries `UIDeviceFamily = [1]` as well. The shipped extension
  previously declared no `UIDeviceFamily` and inherited the app's; pinning it keeps the app and
  extension device families consistent for App Store validation.
- `Mac/project.yml` sets `TARGETED_DEVICE_FAMILY: "1"` at project base and on each iOS target, and
  declares `UIDeviceFamily: [1]` in both `Info-App` and `Info-Ext` info properties. XcodeGen
  injects a per-target `TARGETED_DEVICE_FAMILY: "1,2"` default that overrides the project base, so
  the per-target settings are required. Regenerated `Mac/StupidWalletMac.xcodeproj` with XcodeGen
  2.46.0.

### Why

- The app previously supported device families 1 and 2. On Apple Silicon Mac that installs as
  "Designed for iPad" with a resizable window, so the single SwiftUI layout stretched across a wide
  window instead of matching the iPhone presentation. iPhone-only makes the Mac app open in a fixed
  phone-sized window and makes iPadOS run the same iPhone layout in compatibility mode.
- Safari web extensions from iOS apps are not gated on the containing app's device family; Apple
  documents that iPhone and iPad Safari extensions can both be used on Apple silicon Macs. The
  bundled extension still compiles, embeds, and validates after the change.

### Verification

- `stupid-app doctor`: 0 failures, 0 warnings.
- `stupid-app build`: the built app and `PlugIns/StupidWalletSafari.appex` both report
  `UIDeviceFamily = [1]`.
- `stupid-app run --simulator --udid <preferred-simulator>`: rebuilt, installed, and launched.
- `xcodebuild -project Mac/StupidWalletMac.xcodeproj -scheme StupidWallet -destination
  'platform=macOS,arch=arm64' build`: BUILD SUCCEEDED. The product app and its embedded Safari
  web-extension appex both report `UIDeviceFamily = [1]`, the `com.apple.Safari.web-extension`
  extension point is intact, and the embedded-binary validation step passed.

### Follow-Up

- The Mac compatibility install still requires an Xcode Run (`xcodebuild` does not perform it), so
  the extension registration and a signed round-trip on the Mac were not re-verified here. Confirm
  with an Xcode Run on "My Mac (Designed for iPhone)" plus
  `pluginkit -m -v -p com.apple.Safari.web-extension`, then a connect/sign round-trip.
- Changing device family alters the App Store listing from iPhone + iPad to iPhone-only; existing
  iPad installations receive the iPhone layout on update. No TestFlight build was produced for this
  change.

## 2026-09-22 - Internal TestFlight Build 1.0.0 (113)

### Summary

- Released the app send-target fix to internal TestFlight.
- Workflow via `stupid-app`: `release new-build` (113), `release bump --build-number 113` (both Apple
  bundles moved 112 → 113 in lockstep), `doctor` (0 failures, 0 warnings), `release preflight` READY,
  `release archive` (IPA SHA-256
  `60f01bd61f4947fc31716c9af2fe3bbab510292def3c9543e0c7c34499767596`), and `release upload --wait`
  (upload COMPLETE, processing VALID, internal IN_BETA_TESTING).

### State

- Source commit for the release artifacts: `8496731`.
- Live App Store Connect at the time of writing: processing `VALID`, internal beta
  `IN_BETA_TESTING`, external beta `READY_FOR_BETA_SUBMISSION`. No external beta was submitted.

### Follow-Up

- Live app-UI ERC-20 broadcast acceptance remains unproven; the fix is covered deterministically at
  the send-intent layer.

## 2026-09-22 - App Send Target Fix

### Summary

- Fixed the wallet-owned send path. An ERC-20 send from the containing app was building the
  `transfer(address,uint256)` calldata but placing the **recipient** in the transaction's `to`
  field instead of the token contract. The resulting transaction called the recipient with
  token-transfer calldata, so it succeeded as a no-op (an EOA with no code) and moved no tokens
  while still spending gas. Native sends were unaffected because their amount travels in `value`.
- Moved the send-intent mapping into `StupidWalletCore` as `SendTransfer.native(...)` and
  `SendTransfer.erc20(...)`. `SendView` now derives the destination, value, and calldata from the
  core type, so a future caller cannot reintroduce the recipient-as-target bug at the call site.

### Why

- The send defect was observable as a confirmed onchain ERC-20 send that emitted no transfer. The
  calldata and the amount were correct, so the only wrong field was the target. Keeping the mapping
  in the core makes it unit-testable and harder to misuse.

### Verification

- `swift test`: 435 tests in 49 suites pass, including new `SendTransferTests` (native targets the
  recipient; ERC-20 targets the token contract and encodes the recipient in calldata; invalid
  recipient/token and oversized amounts are rejected).
- `xcrun swift-format lint --strict` is clean on the changed files; `git diff --check` passes.
- `stupid-app build` succeeded, and `stupid-app run --simulator --udid <preferred-simulator>`
  rebuilt, installed, and launched the app on the preferred iOS 26.3 simulator.

### Follow-Up

- A live app-UI ERC-20 broadcast has still not been run end to end; the fix is covered
  deterministically at the intent-mapping layer rather than by an accepted network transfer.

## 2026-09-07 - External TestFlight Build 1.0.0 (104)

### Summary

- Released the registry chain-name lookup (see the adjoining change note) to external TestFlight.
- Workflow via `stupid-app`: `release bump --build-number 104` (both Apple bundles moved 102 → 104 in
  lockstep), `release preflight` READY, `release archive` (IPA SHA-256
  `f97dac4f20b1f244fe4e8dd51a0d86e144052112087aaa13201511eacf3b337e`), `release upload --wait`
  (upload COMPLETE, processing VALID, internal IN_BETA_TESTING), and `release external-beta` against
  the existing External Testers group with a public note that unnamed switched/added networks now
  show their registered chain name instead of a raw chain id.

### State

- Source commit for the release artifacts: `6c90322`.
- Live App Store Connect at the time of writing: processing `VALID`, internal beta `IN_BETA_TESTING`,
  external beta `BETA_APPROVED` (Apple approved the external review; the build is in the External
  Testers group). It has not yet reported external `IN_BETA_TESTING`, so external availability is not
  yet claimed; follow up with `stupid-app release status --live` and re-check for `IN_BETA_TESTING`
  before declaring testers can install.

### Follow-Up

- Confirm `status --live` reports external `IN_BETA_TESTING`, then communicate the build to testers.

## 2026-09-07 - Registry Name Lookup For Unnamed Networks

### Summary

- Added a best-effort chain-name lookup to `wallet_switchEthereumChain` and
  `wallet_addEthereumChain` so an unknown chain is no longer shown to users only as its generic
  `Chain N` id when the request carried no `chainName`.
- `wallet_switchEthereumChain` never carried a name (EIP-3326 supplies only `chainId`), so its
  `NetworkStore.record` call had no suggested name and every non-initial, non-`knownNames` chain
  received the generic numeric name. `wallet_addEthereumChain` could also omit `chainName`.
- `WalletService.suggestedChainName(chainID:dappName:)` now decides the persisted name:
  1. a non-empty request-supplied name wins; 2. otherwise the store's existing real (non-generic)
  name is kept so the shipped initial networks and the pinned `knownNames` table (e.g. 137 →
  Polygon) are preserved and no redundant lookup happens; 3. otherwise it fetches the canonical
  name from the Stupidtech registry `https://evm.stupidtech.net/v1/chains/{decimalChainId}` and
  uses its `name` field; 4. only when no name can be resolved does `NetworkStore.record` apply
  the existing `Chain <id>` generic fallback.
- Added `NetworkStore.hasRealName(chainID:)` so callers can cheaply detect whether a real name
  is already available without duplicating the store's internal initial/known/legacy precedence,
  and `NetworkStore.resolvedRealName(chainID:)` to surface that name for review surfaces.
- The Safari popup summary for an unnamed `wallet_addEthereumChain` now shows the resolved
  chain `Name` too (request name, then a store-known name, then the registry fetch), instead of
  only a bare numeric `Chain ID`. This runs in `WalletService.makeSummary`, which is async, so the
  popup and the persisted store agree on a chain's display name.
- Registry lookup uses the injected `RPCClient` session (so it is stub-routable and network-free
  in tests) with a 5-second timeout, decodes only the `name` field, and never throws — a failed
  or absent lookup falls back to the generic name without failing the switch or add.

### Why

- The displayed name for a newly added or switched unknown chain was the raw chain id
  (`Chain 31337`), which is unhelpful when the registry already publishes a canonical name.

### Verification

- `swift format --in-place` on the three changed Swift files completed.
- `swift test`: all 325 tests in 37 suites passed, including deterministic regression coverage
  for the registry fetch on diagonal switch/add plus popup display (`unnamed added network uses the
  fetched registry name`, `unnamed switched network uses the fetched registry name`, `unnamed added
  network popup shows the fetched registry name`); existing coverage confirming known chain 137 still
  records `Polygon` and dapp-supplied names still win remains green.
- Confirmed the live registry endpoint path: `https://evm.stupidtech.net/v1/chains/137` returns
  `{"chainId":137,"name":"Polygon Mainnet",...}` while `.../chains/137` (no `v1`) returns 404.
- `stupid-app doctor` completed with 0 failures and 0 warnings; `stupid-app build` succeeded.
- `git diff --check` passed.

### Follow-Up

- Repeat network-addition/switch name visibility on the preferred iOS simulator, and verify a few
  real unknown-chain names once a physical-device pass is available.

## 2026-09-06 - ERC-7730 Clear Signing For Calldata Review

### Summary

- Added native, dependency-free ERC-7730 (clear signing) calldata decoding to `StupidWalletCore`
  and wired it into the two review surfaces: the transaction (send/batch) approval summary that
  feeds the Safari popup, and the containing app's Activity detail screen.
- Added `ABI` (project-owned Solidity ABI decoder): parses human-readable signatures
  (`transfer(address to,uint256 value)`, nested tuples, arrays), computes keccak function
  selectors, and decodes calldata (elementary types, `bytesN`/`bytes`, `string`, tuples,
  dynamic/fixed arrays) into a value tree. The decoder strips the selector only when present and
  is cross-checked against hand-encoded ANSI vectors including nested dynamic tuples.
- Added `ClearSigningDescriptor` (lenient JSON parse of ERC-7730 calldata descriptors, including
  deployment bindings, metadata token, and field formats), `ClearSigningFormatter` (renders
  labelled readable fields, short addresses, `tokenAmount` scaled with token decimals), and
  `ClearSigningRegistry` an actor that fetches+caches the public
  `ethereum/clear-signing-erc7730-registry` index and descriptors in the shared App Group and
  only applies a descriptor when its declared deployments match the transaction's chain/contract.
- Added `ClearSigningService` orchestrating descriptor resolution → selector match → ABI decode →
  format. A no-op token resolver keeps formatting deterministic; the production path uses an
  `RPCTokenResolver` that reads ERC-20 `symbol()`/`decimals()` for `tokenAmount` fields.
- Wired decoded rows into `WalletService`'s native summary for `.send` (a single transfer
  showing e.g. `Intent: Send`, `Amount: 1 USDT`, `To: 0x1111…1111`) and each `.batch` call; the
  raw `Data` calldata row remains as the expandable fail-safe when no descriptor matches.
- Extended `ActivityStore` with an additive `transaction_to` column (schema version 9 → 10) so
  activity records retain the destination, and rendered decoded fields in `ActivityDetailView`'s
  new "Clear signing" section above the raw calldata.
- Updated `popup.js` batch rendering to show decoded per-call fields rather than only raw
  Target/Value/Data.

### Why

- Reviewing raw calldata does not protect users from misreading contract intents; ERC-7730
  descriptors let the wallet show intent + formatted labelled fields (e.g. `Approve … USDT
  Spender …`) using the curated public registry. Doing it once inside `WalletCore` makes the
  same decoding drive both the popup and the Activity screen.

### Verification

- `swift test`: 320 tests / 37 suites pass (9 new `ABIDecoderTests`, 5 new `ClearSigningTests`
  including an offline registry→decode→format integration test seeded from warm cache).
  The programmatic-name `xctest` rerun confirms final counts.
- `xcrun swift-format lint --strict` is clean on the new files; `git diff --check` passes.
- `node --check SafariExtension/Resources/popup.js` passes.

### Follow-Up

- Physical-device / simulator review of the popup and Activity renders; `stupid-app build` and
  the signed install run require the physical iPhone. The live registry fetch caches the index
  (15 min) and descriptors (24 h); the first cold decode requires network and falls back to raw
  calldata. EIP-712 typed-message clear signing and `trustedTokens` ERC-20/721 template
  rendering are out of scope for now.

## 2026-09-04 - Physical Network Pairing Repair And Staging Diagnosis

### Summary

- Replaced and verified the selected physical iPhone's native lockdown and CoreDevice remote-pairing
  records over USB. Wireless Pair-Verify, TCP tunnel establishment, RSD identity resolution, and a
  bounded crash-report AFC probe all succeed with the phone physically unplugged.
- Wireless deployment of the corrected action-only notification build reaches native AFC staging, then
  stalls during the multi-megabyte IPA upload. Packet diagnostics show the device acknowledging upload
  data and retransmitting the next AFC status response until the inner connection resets; replacing
  pairing records again does not address this separate data-path failure. The same corrected build was
  subsequently installed and launched successfully over USB without replacing app data.
- Stopped only the stale privileged helper processes left by interrupted network-run attempts. Temporary
  transfer-size and TCP-coalescing experiments were reverted after they did not change the failure.

### Verification

- `stupid-app device pair --usb --replace-lockdown-record` completed native lockdown pairing, verified
  wireless lockdown, and stored a fresh CoreDevice record.
- A bounded `stupid-app device crash --network ... --filter <nonexistent>` run established the wireless
  tunnel, resolved RSD, connected to the crash-report service, and failed only because the intentionally
  nonexistent report filter matched no file. This proves the repaired network pairing independently of
  large-IPA installation.
- `stupid-app run --usb --udid <device> --sudo /usr/bin/sudo` rebuilt and signed the app plus both nested
  extensions, staged and installed the IPA, verified the installed bundle identifier, and launched the
  containing app.
- `stupid-app doctor` completed with zero failures and zero warnings. No diagnostic source changes remain
  in the CLI worktree.

### Follow-Up

- Verify action-only notification presentation on the physical phone. Fix the separate macOS large-IPA
  tunnel staging issue before relying on wireless deployment for similarly sized builds.

## 2026-09-04 - Action-Only Notification Titles

### Summary

- Removed the locally resolved account-label prefix from enriched notification titles. The title now
  contains only the backend action subject, while the existing `<account label> • <chain>` message line
  continues to provide account context without duplication.
- Kept malformed, absent, and oversized subject fallback behavior unchanged.

### Why

- Communication Notification presentation already shows the account label in its message line. Repeating
  it in the title was redundant and made the action harder to scan.

### Verification

- Added a source-level regression assertion that the Notification Service Extension does not pass the
  local account label into subject construction.
- A corrected development build still requires physical-device reinstall and notification presentation
  proof.

## 2026-09-04 - Enriched Notification Subjects Production Deployment

### Summary

- Applied the additive token-cache migration to the production D1 database before deploying the updated
  Worker at the existing production custom domain.
- Deployed webhook subject enrichment and APNs subject propagation with all existing D1, queue, cron,
  domain, and environment bindings retained.
- This deploy changes only the backend. Shipping the matching Notification Service Extension remains a
  separate iOS release step.
- Updated the in-app notification privacy copy to disclose that alerts may include a rounded USD amount
  and asset symbol while account labels and blockies are added locally.

### Verification

- `wrangler d1 migrations list stupid-wallet-backend --remote` reported only
  `0002_token_cache.sql` before migration and no pending migrations afterward.
- A remote schema query confirmed the `token_cache` composite key and metadata, price, and timestamp
  columns. The table was initially empty as expected and will populate from verified webhook activity.
- `wrangler deploy` uploaded the Worker and activated the custom domain, scheduled trigger, upstream
  queue bindings, APNs queue bindings, and production D1 binding. The deployment list confirmed the new
  version receives 100% of traffic.
- HTTPS requests to the production custom domain returned the expected root `404 Not Found` response and
  a `204` CORS preflight response for the public challenge route.
- A development-signed physical-iPhone USB install completed, including both nested extensions, and the
  installer verified the installed bundle identifier. Automatic launch first failed at privileged TUN
  creation; the phone disconnected from USB before the privileged retry, so launch and enriched push
  presentation still require manual confirmation on the phone.

### Follow-Up

- Ship the matching iOS build, then prove one priced transfer and one swap notification on a physical
  lock screen without initiating an unapproved financial transaction.

## 2026-09-04 - Enriched Notification Subjects

### Summary

- Added webhook-time notification-subject enrichment modeled on the wallet email notification service.
  Successful fungible activity resolves token/native symbol, decimals, and USD price through DeFiLlama;
  metadata is cached in D1 for 10 minutes by a new additive migration.
- A priced incoming/outgoing pair produces a bounded swap subject. Another priced leg produces
  `Received/Sent <$value> of <symbol>`. Reorgs, transaction failures, unsupported chains, malformed
  metadata, and unavailable pricing retain the existing categorical title.
- The APNs queue and payload now carry the bounded subject and use it as the base alert title. Older
  queued messages without a subject retain categorical fallback behavior.
- The Notification Service Extension validates the subject and uses it for the Communication
  Notification sender/title. When local display state is available, it prepends the account label only
  to an enriched subject; the existing account/chain message line and local blockie remain unchanged.
- This intentionally expands APNs/lock-screen disclosure for successful fungible activity to a rounded
  USD amount and bounded asset symbol. Account labels, full addresses, token contracts, counterparties,
  and credentials remain absent from the base payload.

### Why

- Categorical titles such as `Token received` omit the useful value and asset context already available
  from the signed webhook. The email implementation provided a proven enrichment and formatting model,
  while this wallet keeps its stricter local-only account identity boundary.

### Verification

- In `server/`, `bun run format:check`, `bun run lint`, `bun run typecheck`, and `bun run test` pass: 30
  tests / 7 files. Coverage includes native USD subjects, two-sided swap subjects, unavailable-price and
  reorg fallbacks, APNs subject propagation, and old queue-message fallback.
- `swift test` passes: 306 tests / 34 suites. The focused notification suite passes 16 tests, including
  the service-extension subject wiring assertions.
- `xcrun swift-format lint` is clean for the changed Swift files. `stupid-app 0.0.15 doctor` passes with
  0 failures and 0 warnings, and `stupid-app build` succeeds against the iOS 26.5 SDK.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app on
  the preferred iOS 26.3 simulator. Accessibility inspection confirmed the retained wallet home is
  running.
- `git diff --check` passes.

### Follow-Up

- The D1 migration and Worker deployment are complete. Install the matching iOS build before expecting
  the new locally prefixed title presentation, then prove one priced transfer and one swap on a physical
  lock screen without initiating an unapproved financial transaction.

## 2026-09-04 - Notification Display-Map Migration Repair

### Summary

- The corrected communication body rendered `Ethereum`, proving the body mapping, but omitted the account label
  and used a blockie that did not match the active account.
- The server and iOS opaque registration-ID algorithms match. Read-only device inspection found no
  `notificationDisplay.json` in the shared App Group.
- Reconciliation now copies installation metadata from an existing notification-only Keychain identity into
  persisted notification state on every successful pass, rather than only when creating a new installation.
  This lets upgraded installations derive and write the backend-compatible registration-ID alias map.
- Local account-alias refresh now performs the same repair and writes the display map before remote
  reconciliation, preventing the observed transient enrollment error from blocking local presentation metadata.
- The display store now uses the shared App Group `UserDefaults` suite instead of caching either a file-container
  URL or a temporary-directory fallback during early coordinator initialization. Notification settings also
  explicitly refreshes the active address and label before loading enrollment state.
- Added regression coverage for an older decoded notification state with account labels but no installation ID.

### Why

- Existing installations can already have a valid installation ID in Keychain while their older persisted state
  predates the mirrored metadata fields. The prior branch reused the identity for backend calls but left
  `state.installationId` nil, causing display-map writing to return without creating a file. In addition, display
  writing was ordered after remote enrollment, unnecessarily coupling local presentation to service availability.
  A cached temporary fallback could also isolate the app's map from the extension for the process lifetime.
  The extension then correctly fell back to a chain-only label and synthetic blockie seed.

### Verification

- Pre-fix physical proof: left avatar and `Wallet activity` rendered; after the body fix, `Ethereum` rendered as
  the message line, but the account label and account-derived blockie were absent.
- `swift test --filter NotificationCoreTests` passes: 16 tests / 0 failures, including the legacy metadata
  repair regression. `stupid-app build` succeeds.
- The repaired app and both nested extensions signed and installed on the paired physical iPhone. Opening
  Notifications updated and enlarged the shared App Group preferences file, proving the local display map was
  written without inspecting its user-linked contents. The subsequent test push was accepted by APNs.
- Final visual confirmation of the account label and account-derived blockie remains on the physical lock screen,
  which iPhone Mirroring does not expose.

### Follow-Up

- Confirm the delivered physical notification shows `Account 1 • Ethereum` and the active account's blockie.

## 2026-09-04 - Communication Notification Message-Line Fix

### Summary

- Physical-device delivery proved the Communication Notifications path and rendered the locally generated
  blockie in the left avatar position with the categorical `Wallet activity` title.
- The same test showed that iOS omitted the `<account label> • <chain>` detail when it was assigned only to
  `UNMutableNotificationContent.subtitle`, despite the intent carrying the same string.
- The Notification Service Extension now assigns the local context to the mutable notification `body` as
  well as `INSendMessageIntent.content`, and clears the subtitle. Added a source-level regression assertion
  because the final communication layout is system-rendered and cannot be deterministically unit-tested.

### Why

- Apple's communication presentation uses the sender for the avatar/title treatment and does not reliably
  display the ordinary notification subtitle. Keeping the intended message in the body preserves it through
  `UNNotificationContent.updating(from:)` while retaining the same privacy boundary.

### Verification

- The pre-fix physical notification showed the correct left-side blockie and `Wallet activity` title but no
  detail line.
- `swift test --filter NotificationCoreTests` passes: 15 tests / 0 failures, including the body-mapping
  regression assertion. `stupid-app build` succeeds for the corrected app and notification extension.
- The corrected build and both nested extensions signed successfully, were installed on the paired physical
  iPhone, and the final test delivery was accepted by APNs on its first attempt. Because iPhone Mirroring does
  not expose the physical lock-screen notification, final visual confirmation of the detail line remains open.

### Follow-Up

- Confirm the delivered lock-screen notification includes `Account 1 • Ethereum` below the categorical title.

## 2026-09-04 - Communication Notification Presentation

### Summary

- Replaced the ordinary notification attachment thumbnail with Apple's Communication Notifications
  presentation. The Notification Service Extension now creates an incoming `INSendMessageIntent`, uses
  a locally generated blockie as the sender's `INPerson.image`, donates the interaction, and returns
  `UNNotificationContent.updating(from:)` only after donation succeeds.
- Mapped the categorical event title to the communication sender title and the local
  `<account label> • <chain>` context to the message line. The ordinary categorical title/subtitle remain
  the fail-safe if donation or content updating fails or the extension reaches its time limit.
- Added `INSendMessageIntent` to the containing app's `NSUserActivityTypes`, added the Siri and
  Communication Notifications entitlements to the containing app only, enabled both capabilities for
  the production App ID, and regenerated development and App Store distribution profiles. The
  Notification Service Extension keeps only App Group access.

### Why

- The product owner explicitly approved Communication Notifications so the account blockie can occupy
  the system's left-side avatar position. This intentionally adopts Apple's communication presentation
  and its associated notification-summary/Focus semantics for wallet activity.
- Apple's current App Store Connect OpenAPI capability enum does not expose Communication Notifications,
  so the capability requires a Developer portal change; Siri remains declarative in `stupid-app.yml`.

### Verification

- Apple's official Communication Notifications sample was checked for target ownership and API order:
  the communication/Siri entitlements belong to the containing app, and interaction donation precedes
  notification-content updating.
- `swift test --filter NotificationCoreTests` passes: 15 tests / 0 failures, including the new
  `NSUserActivityTypes` and entitlement regression test.
- `stupid-app build` succeeds for the iOS app and notification-service extension.
- The replacement development and App Store distribution profiles were decoded locally and both
  authorize the Communication Notifications and Siri entitlements.
- The development app and both nested extensions signed successfully. Physical installation remains
  pending because CoreDevice lost its wireless tunnel and iPhone Mirroring reported the phone as not
  found; no presentation claim is made from the signed artifact alone.

### Follow-Up

- Install the signed build on the physical iPhone and send one explicitly approved test notification
  while collecting the service-extension log. Confirm the left avatar and the two agreed content lines
  on-device before treating presentation as complete.

## 2026-09-04 - Notification Presentation Fallback And Local Display Map

### Summary

- A newly observed live swap reached the production event store as `tokenReceived`, fanned out to the
  installation, and was accepted by APNs, but the physical banner retained the generic `Wallet
  activity` base title and showed no local account presentation. This localizes the remaining defect to
  notification presentation rather than webhook ingestion, classification, fanout, or APNs transport.
- Added the previously missing containing-app writer for the non-secret App Group notification display
  map. The app now derives the same installation-scoped opaque registration ID as the backend and stores
  only the local account label/address mapping needed by the Notification Service Extension.
- Changed the APNs base alert from an always-generic title to the already permitted categorical event
  title. If iOS does not run the extension, token/native/NFT direction and transaction outcome remain
  useful; labels and full addresses still never enter the APNs payload.
- Corrected the notification extension point from the plausible but invalid
  `com.apple.usernotifications.serviceextension` to Apple's exact
  `com.apple.usernotifications.service`. The invalid value prevented iOS from registering the appex for
  mutable notification delivery, which explains the unchanged base alert and silent extension log.
- Added a privacy-safe base alert body and clear it in the extension after enrichment. This uses Apple's
  conservative documented alert shape while preserving the agreed final title plus local subtitle.
- Confirmed that the left-side per-sender avatar used by messaging apps is Communication Notifications
  presentation backed by `INSendMessageIntent`/`INPerson`. Wallet activity is not person-to-person
  communication, so that capability must not be used merely to obtain its avatar layout. Ordinary wallet
  alerts can use the fixed app icon and an attachment thumbnail, but public APIs do not expose an arbitrary
  per-notification replacement for the left icon.
- Deployed the categorical fallback to the production Worker and installed the updated development app
  plus notification-service extension on the physical iPhone.

### Why

- The extension reader existed, but the containing app never created `notificationDisplay.json`.
  Separately, relying on the extension for the categorical title made an extension launch failure erase
  information that was already present in the privacy-safe `eventKind` payload field.

### Verification

- `swift test` passes: 306 tests / 34 suites. New coverage proves atomic display-map round-trip, exact
  Swift compatibility with the backend opaque registration-ID derivation, backward-compatible state
  decoding, and the exact Apple notification-service extension point.
- `stupid-app doctor` passes with 0 failures and 0 warnings; `stupid-app build` succeeds, and the signed
  app and both nested extensions install on the paired physical iPhone.
- Under Node 22, `npm run format:check`, `npm run lint`, `npm run typecheck`, and `npm test` pass: 22 tests
  / 5 files. The title table is exhaustively checked for every bounded event kind plus unknown fallback.
- Production Worker deployment completed successfully.
- The conservative base-alert body update was deployed, and an instrumented corrected appex was installed.

### Follow-Up

- Send one alert with the latest appex installed while collecting the filtered notification-service
  process log, then prove the local subtitle and decide whether to retain the attachment thumbnail or omit
  the blockie under the platform's non-communication presentation constraint.

## 2026-09-04 - Live Activity Webhook Timestamp Fix

### Summary

- Corrected webhook replay-window validation to interpret the provider's `webhook-timestamp` as Unix
  seconds before comparing it with the application's millisecond clock. Malformed and unsafe timestamps
  now fail explicitly.
- Corrected categorical swap classification: decimal value `"0"` is no longer treated as native movement,
  and exact `erc20`/`erc721` effect kinds now map to token/NFT notification categories.
- Deployed both corrections to the production Worker.

### Why

- Production contained no activity or installation events despite four active upstream subscriptions.
  The upstream delivery ledger showed two real activity deliveries dead-lettered after one HTTP 401:
  the earlier delivery hit the obsolete header contract, and the latest hit the seconds/milliseconds
  replay-window mismatch. APNs was not involved in either failure.

### Verification

- `npm run format`, `npm run lint`, `npm run typecheck`, and `npm test` pass under Node 22: 20 tests / 4
  files. HTTP coverage now uses Unix seconds, rejects millisecond and malformed timestamps, and verifies
  a real-shape zero-native-value ERC-20 swap is accepted and classified as `tokenSent`.
- After deployment, two independent provider-generated, provider-signed `webhook.test` deliveries reached
  the production receiver with HTTP 202 and no retry. A privacy-safe production database check localized
  prior failures before ingestion: zero activity events and only the previously proven synthetic APNs
  delivery.

### Follow-Up

- The customer API cannot replay dead-lettered deliveries. Use the provider's operator-authenticated DLQ
  replay or create a newly authorized activity event, then verify activity ingestion, installation fanout,
  APNs acceptance, and the physical banner. Do not initiate a financial transaction without explicit user
  authorization.

## 2026-09-04 - Notification Delivery Contract And Test Push

### Summary

- Corrected the deployed webhook receiver to the Stupid Webhooks delivery contract: standard
  `webhook-*` headers, lowercase-hex HMAC-SHA256 over `<timestamp>.<exact-body>`, and the typed outer
  observed/reverted/test envelope. The receiver now normalizes verified activity into the existing
  internal event model and accepts provider test pings without activity fanout.
- Added a signed, installation-scoped, rate-limited test-notification endpoint and an enrolled-account
  `Send Test Notification` action. It exercises the real APNs queue and token without fabricating an
  upstream/cursor activity event.
- Coalesced concurrent containing-app reconciliation triggered by notification toggles, APNs token
  callbacks, foreground entry, and test sends. Final-account cleanup waits for an in-flight reconciliation,
  removing the observed transient retry-state race.
- Deployed the Worker and installed the matching development build on the paired physical iPhone.

### Why

- The previous receiver fixtures encoded a header, signature, and body shape the upstream provider does
  not emit, so real activity could not reach APNs. The independent test action also makes APNs diagnostics
  possible without requiring a financial transaction.

### Verification

- `npm run format`, `npm run typecheck`, and `npm test` pass under Node 22: 18 tests / 4 files. Coverage
  includes the exact upstream observed envelope, invalid HMAC, provider test ping, and signed test-push
  fanout.
- `swift test` passes: 306 tests / 34 suites.
- `stupid-app doctor` passes with 0 failures and 0 warnings, and `stupid-app build` succeeds against the
  iOS SDK. The signed app and both nested extensions installed on the physical iPhone.
- Through iPhone Mirroring, notification enrollment reconciled with Ethereum, Optimism, Arbitrum One,
  and Base all Active. The signed test endpoint returned HTTP 202, the APNs queue consumed one delivery,
  and the production delivery ledger recorded first-attempt `accepted` from sandbox APNs.
- The product owner confirmed the resulting alert banner was visible on the physical iPhone, completing
  sandbox APNs delivery and banner-presentation proof.

### Follow-Up

- Verify the service-extension subtitle and local blockie directly on the physical phone; the banner itself
  is now proven even though it was not visible inside iPhone Mirroring.
- Trigger the provider's signed test delivery or a deliberately authorized real activity event to prove
  the live upstream receiver, then separately prove production-APNs behavior with a production build.

## 2026-09-04 - App Notification Enrollment And Physical Permission Proof

### Summary

- Added a containing-app `NotificationCoordinator`, app-delegate APNs bridge, and per-current-account
  Notifications settings screen. Opt-in records the desired account, requests native authorization,
  registers for remote notifications, reconciles complete address/chain snapshots, exposes backend
  chain stages, retries on foreground entry, and cleans up the final-account installation.
- Added an app-only, non-synchronizing `ThisDeviceOnly` P-256 installation key store and signed
  installation client. A distinct constrained key is created in the existing app/Safari keychain group
  for later popup-liveness renewal; neither key can release or sign with wallet material.
- Extended registration state with backward-compatible chain stages and a bounded public error, and
  extended backend create/renew contracts to persist the popup key and return the reconciled stages.
- Corrected the upstream adapter to the deployed Stupid Webhooks contract: subscription creation now
  supplies `chainIds` plus the configured webhook ID and parses the returned subscription array; chain
  discovery now treats HTTP 200 as supported and HTTP 404 as unsupported.
- Deployed `server/` at the production custom domain with D1, separate upstream-operations and APNs-
  delivery queues, the initial migration, and one signed upstream webhook destination. Stored the app-
  data, upstream, webhook-HMAC, and APNs credentials as encrypted Worker secrets; no values were written
  to repository files or public notes.
- Explicitly operator-activated Ethereum, Optimism, Arbitrum One, and Base below the normal five-
  installation threshold. The override used the normal activation outbox, upstream capability checks,
  effective-registration recomputation, and subscription creation path rather than fabricating eligible
  installations or directly inserting upstream subscription IDs.
- Corrected the Wrangler scheduled-trigger configuration from an ignored object shape to the supported
  cron-string shape and deployed the intended 15-minute reconciliation schedule. A temporary one-minute
  cadence was used only while draining this activation and then restored.
- Associated the notification-service App ID with the production App Group and regenerated unique
  development profiles for the containing app and service extension after capability changes;
  `stupid-app.yml` now records the containing app's Push/App Group declarations and each extension's
  App Group declaration explicitly.

### Why

- This closes the next app-enrollment slice without weakening explicit account opt-in, app-only
  installation identity, complete-snapshot reconciliation, or the rule that APNs is not activity
  authority.

### Verification

- `bun run format:check`, `bun run lint`, and `bun run typecheck` pass in `server/`.
- With the repository-compatible Node 22 runtime selected, `bun run test` passes: 17 tests / 4 files,
  including the signed HTTP create-installation path that persists the popup-liveness key and focused
  contract coverage for upstream chain discovery and subscription creation.
  A default Node 26 shell correctly failed to load the Node-22-built `better-sqlite3` native module;
  this was a local ABI mismatch, not a test failure.
- `swift test` passes: 306 tests / 34 suites.
- `../stupid-ios-dev/.build/arm64-apple-macosx/debug/stupid-app doctor` passes with 0 errors and
  0 warnings; `stupid-app build` passes for the iOS SDK. The installed release CLI currently aborts
  `doctor` when its adjacent `stupid-app_SigningKit.bundle` is absent, so the matching bundled debug
  executable was used rather than treating launcher failure as a project diagnostic.
- `stupid-app run --usb` signed the app and both nested extensions but correctly rejected the network-
  paired phone as unavailable through usbmuxd. The same signed `stupid-app` artifact installed and
  launched through the active CoreDevice connection.
- On a physical iPhone through iPhone Mirroring, Settings → Notifications rendered, Account Activity
  presented the native permission prompt, Allow succeeded, APNs registration reached reconciliation,
  and the signed production installation create succeeded without wallet authentication. All four
  configured networks rendered as staged, matching the global activation threshold, and a read-only D1
  count confirmed exactly one installation record.
- A newly published custom domain initially resolved through public DNS while the phone retained a
  negative lookup. Worker tail plus an unchanged D1 count localized the failure before the Worker; a
  user-approved Wi-Fi off/on refresh cleared the retry state and enrollment completed.
- Apple rejected creation of another team-scoped APNs key because the account had reached its key limit.
  With explicit product-owner approval, production reuses an existing team-scoped, all-topics key. This
  broad credential authority remains an operational risk; its private material and identifiers were not
  recorded in the repository.
- Production aggregate checks after the operator override reported four active chains, four live
  upstream subscriptions with provider IDs, and zero unfinished outbox operations. The physical iPhone
  then reconciled and rendered all four networks as Active.
- The Browser Control Arc relay did not start, so authenticated Cloudflare queue dispatch used direct Arc
  UI control instead. Each JSON message showed Cloudflare's `Message sent` result, and D1 independently
  proved completion; no credential was entered into browser automation source or output.

### Follow-Up

- Prove signed webhook ingestion, queue processing, sandbox and production APNs delivery, and local
  service-extension subtitle/blockie rendering end to end.
- Wire direct account/group/network mutation triggers, Safari popup liveness, and atomic cursor-feed
  activity persistence.

## 2026-09-04 - App-Enrollment Reconciliation Policy

### Summary

- Added `NotificationPolicy.swift` to `StupidWalletCore`: `NotificationDesiredState` composes the
  desired enrollment (active wallet accounts x configured chains whose globally webhook-active chains
  produce effective address-chain pairs), and `NotificationReconciliationPolicy` encodes notification
  eligibility (authorization + alert + APNs token), liveness-renewal cadence (≤14 days), settings-
  refresh cadence (≤30 days), popup liveness coalescing (≤24 hours), and full-reconciliation triggers.
- Added deterministic `NotificationCoreTests` covering desired state, eligibility, and all cadences.

### Why

- These are the pure, testable decision rules the containing app will call from the APNs coordinator
  and reconciliation scheduler, and they are free of credentials or device state so they can be
  unit-tested now.

### Verification

- `swift test` passes: 305 tests / 34 suites, 0 failures (17 new notification tests total).
- `xcrun swift-format` applied and clean on the new files.

### Follow-Up

- Build the SwiftUI `NotificationsView` + app coordinator (APNs registration, settings read, triggers)
  and wire account/group/networkStore change hooks, then verify on the simulator/device once the
  development profile and physical device are provisioned.

## 2026-09-04 - Notification Service Extension Scaffolded

### Summary

- Added the `StupidWalletNotificationService` appex product and target (bundle id
  `co.za.stephancill.stupid-wallet.notification-service` as a compatibility prefix of the containing
  app) with a `UNNotificationServiceExtension` that resolves the opaque `addressRegistrationId` from
  shared non-secret App Group display state, renders the deterministic account blockie locally, and
  produces `<account label> • <chain>` from the bounded event kind. It holds no wallet or backend
  credential.
- Added a shared `NotificationBlockie` renderer in `StupidWalletCore` (Core Graphics, platform-neutral)
  used by both the app and the extension, with a deterministic-PNG regression test.
- Added `NotificationServiceExtension/Info.plist` (point identifier `...serviceextension`) and
  `NotificationService.entitlements` (App Group only; no push or keychain sharing).
- Configured the extension in `stupid-app.yml` and added `aps-environment: development` to
  `App.entitlements` (the containing app gets Push; the Safari and notification-service extensions do
  not).

### Why

- This is the Gate 4 notification-rendering target that turns the bounded APNs payload into the local
  title, blockie attachment, and subtitle without ever putting a label or full address on the payload.

### Verification

- `swift build --target StupidWalletNotificationService` builds on the current host.
- `swift test` passes: 305 tests / 34 suites, 0 failures (blockie determinism covered).
- `plutil -lint` on the new Info.plist and both entitlements passes.
- The extension is not yet packaged/signed by `stupid-app`: that still requires installing the updated
  tool and provisioning the notification-service profile (Gate 1).

## 2026-09-04 - Swift Notification Core Scaffolding (Gate 4 Foundation)

### Summary

- Added additive, compile-verified `StupidWalletCore` scaffolding matching existing value-type and
  store patterns:
  - `NotificationModels.swift`: bounded event kinds + categorical English titles, notification
    settings observation, chain stage enum, cursor-feed event, versioned `NotificationRegistrationState`,
    and a separate `ObservedActivity` model for remote observations.
  - `NotificationSigning.swift`: base64url helpers, canonical `v1` request construction, `SHA-256`
    body digest, and CryptoKit P-256 import/verify/sign helpers (keychain key material intentionally
    kept out of scope here).
  - `NotificationRegistrationStore.swift`: an actor-held, versioned, atomic App Group JSON store for
    the non-secret desired notification state.
- Added `NotificationCoreTests.swift` proving the independent P-256 vector in
  `server/test/fixtures/p256-vector.json` verifies in CryptoKit exactly as it verifies in the backend
  Web Crypto suite — Gate 0's Swift/TypeScript shared-vector fixture evidence.

### Why

- Foundation value types and the shared request-signing contract belong in `StupidWalletCore` so the
  containing app, the later Notification Service Extension, and (for compatible reads) other targets
  share them instead of duplicating.
- Proving the same cryptographic vector on both sides closes the "both decode the same valid fixtures"
  Gate 0 exit condition with no credentials or hardware required.

### Verification

- `swift test --filter NotificationCoreTests` passed (6 tests, including the cross-language P-256
  verify + tamper rejection, canonical request shape, keypair sign/verify, registration-store atomics).
- Full `swift test` passed: 305 tests / 34 suites, 0 failures (no regression).
- `xcrun swift-format format -i` applied to the four new files; `xcrun swift-format lint` on the new
  files is clean. Pre-existing lint warnings in unrelated files were left untouched.

### Follow-Up

- Wire the app entry (notification coordinator, APNs token registration, reconciliation triggers) and
  the notification settings UI as the credential/tooling gates, and prove deliverability on a physical
  device.

## 2026-09-04 - Wallet Backend MVP Foundation (Gates 0-3) Implemented

### Summary

- Scafolded the MVP backend under `server/` (renamed from the plan's `WalletBackend/` path by developer
  decision; the approved plan's `WalletBackend/` label remains conceptually authoritative and this entry
  records the concrete directory).
- Implemented TypeScript + Hono + Zod + D1 + Cloudflare Queues + Bun with strict TypeScript, oxlint, and
  Prettier. Deployed as a separate Worker intended for `wallet-api.stupidtech.net`.
- Implemented the core MVP scope that is verifiable without credentials or a physical device:
  installation challenge/create, canonical `v1` P-256 request signatures and replay defense, popup
  liveness capability, full chain-inventory snapshots, per-installation enrollment quotas, staging at
  the five-installation threshold, effective address-chain registrations, reference-counted upstream
  subscriptions and an outbox, signed webhook ingestion with `(webhookId, eventType)` composite
  deduplication, installation event fan-out, and an authenticated cursor feed. Added a bounded APNs
  client (token-based ES256 provider JWT, development/production separation) and an injectable upstream
  Stupid Wallet Webhooks client, plus scheduled reconciliation (liveness expiry, event retention,
  scratch-prune, outbox re-drive).
- Provided an independent P-256 ECDSA-SHA256 fixture and HMAC helpers usable by Swift and TypeScript
  tests, plus canonical-request hashing coverage.
- Persisted the control plane in D1 with dedicated tables for installations, challenges, replay ids,
  popup replay ids, configured chains and global chain stages, enrollments, effective registrations,
  upstream subscriptions/outbox, verified activity events, per-installation cursor events, APNs
  deliveries, counters, and rate limits.

### Why

- The backend ownership/auth/identity and event/feed contracts were the Frozen Contracts (Gate 0) that
  every other gate depends on, and they are fully testable hermetically without upstream API keys, APNs
  credentials, or a physical device.
- Using a `Database` abstraction over D1 lets the hermetic test suite run the same schema and SQL on
  in-memory SQLite while the Worker uses the real D1 binding.

### Verification

- `cd server && bun run format:check` passes; `bun run lint` reports 0 warnings/0 errors;
  `bun run typecheck` passes; `bun run test` passes (13 tests, 3 suites: P-256/activity; chain-staging
  + effective registrations + upstream refs + sticky deactivation; webhook HMAC route + dedup + fanout
  delivery).
- Added a Git-ignored `server/.gitignore` so `node_modules/`, `.wrangler/`, `.dev.vars`, and env files
  are not committed.

### Follow-Up

- Wire the `stupid-app` per-bundle Push Notifications capability derivation and profile provisioning
  (Gate 1 prerequisite from the plan).
- Scaffold the Swift `NotificationRegistrationStore`, installation client, activity cursor store, and
  Notification Service Extension with a shared blockie renderer, then prove land deliverability and
  production APNs on a physical device.
- Deploy dev and production Workers with separate D1/queues/secrets and exercise the kill switches when
  credentials are available.

## 2026-09-04 - Wallet Notification MVP Scope Approved

### Summary

- Added `docs/wallet-backend-push-notifications-mvp-plan.md` as the approved, ordered first-release scope
  beneath the broader notification architecture.
- Selected an in-repository `WalletBackend/` TypeScript Cloudflare Worker deployed independently at
  `wallet-api.stupidtech.net`, with Hono, Zod, D1, Queues, scheduled reconciliation, Web Crypto, and Bun.
- Deferred App Attest collection/enforcement and Apple Silicon Mac notification enrollment. The MVP uses
  P-256 installation authentication, ships notifications on iPhone/iPad, and reserves nullable backend
  trust state for a later App Attest decision.
- Locked 30-day installation liveness, 90-day notification-settings freshness, 24-hour popup renewal
  coalescing, foreground renewal at 14 days remaining, and 30-day backend event retention.
- Locked per-installation limits of 25 addresses, 25 configured chains, and 250 effective address-chain
  pairs, with atomic rejection above a limit.
- Locked categorical notification titles without amounts, assets, or counterparties, plus the local
  blockie and `<account label> • <chain>` subtitle.
- Selected `(webhookId, eventType)` as the explicit MVP delivery-deduplication identity so observed and
  reverted events that share the current upstream webhook ID both apply exactly once.
- Added concrete repository boundaries, backend/mobile APIs, persistence responsibilities, lifecycle
  triggers, eight implementation gates, exit conditions, verification commands, and deferred scope.
- Updated the broader plan and engineering handover to distinguish approved MVP decisions from later
  notification scope. Moved the durable event cursor into the SQLite activity transaction boundary.

### Why

- The broader design contained production-hardening and future-platform choices that were too wide to
  execute as one milestone. The MVP retains end-to-end correctness and cleanup while deferring features
  that do not prove notification value.
- Keeping the backend in this repository allows shared fixtures and contract vectors while retaining an
  independent Worker deployment and secret boundary.
- Composite delivery deduplication handles the current external upstream contract without blocking MVP
  on an upstream identifier change.

### Verification

- Confirmed the current app and Safari extension are both version `1.0.0` build `98`.
- Confirmed the installed build authority remains `stupid-app 0.0.13`.
- Re-read the broader notification gates, current SwiftPM products, repository layout, entitlement
  boundaries, and concurrent documentation changes before defining the MVP file layout and gate order.
- `git diff --check` and separate whitespace checks of both untracked notification plans passed.
- Documentation-only planning work; no backend package, dependency, entitlement, profile, keychain item,
  notification target, or runtime behavior changed.

### Follow-Up

- Begin MVP Gate 0 by freezing shared request/event schemas and sanitized Swift/TypeScript fixtures.
- Before scaffolding `WalletBackend/`, decide whether it needs a narrower nested `AGENTS.md` in addition
  to the repository rules.

## 2026-09-04 - Safari Popup Liveness Renewal Added

### Summary

- Added user-opened Safari toolbar popup activity as an installation-liveness renewal trigger in
  `docs/wallet-backend-push-notifications-plan.md` and the maintained engineering handover.
- Kept the app-only installation P-256 key out of the Safari extension. The containing app instead
  creates a second non-synchronizable P-256 key in the existing shared app/Safari keychain group and
  registers its public key as a capability for the liveness route only.
- Limited popup renewal to extending unchanged state for an already-active installation. It cannot
  create or revive an installation, refresh notification authorization, update APNs state, mutate
  accounts/addresses/chains, delete state, or read the event feed.
- Added a containing-app notification-settings freshness ceiling, popup-session coalescing, backend rate
  limits, exact signed-request/replay validation, deletion-time key-association removal, implementation
  gates, tests, and metrics.

### Why

- Opening the wallet's Safari-owned popup proves recent first-party extension use even when the
  containing app has not foregrounded, so it is a useful positive liveness signal.
- Popup use does not prove that system notification authorization remains enabled. Capping renewal at
  the last containing-app settings check preserves eventual cleanup after a dormant Settings change.
- A separate route-scoped signing key prevents popup liveness from expanding the Safari extension into
  broad backend authentication or exposing the installation identity key.

### Verification

- Re-read the plan's trust boundaries, authentication routes, local-state boundary, reconciliation
  triggers, gates, and tests, plus the corresponding notification section in the engineering handover.
- Confirmed the design treats only a user-opened toolbar popup as the trigger; page JavaScript, provider
  traffic, background-worker startup, and popup status polling do not renew liveness.
- `git diff --check` and a separate whitespace check of the untracked notification plan passed.
- Documentation-only planning work; no keychain key, backend route, Safari message, entitlement, or
  deployed behavior changed.

### Follow-Up

- Select the liveness duration, notification-settings freshness ceiling, popup coalescing interval, and
  containing-app renewal cadence before implementation.

## 2026-09-04 - Notification Lifecycle, Content, Identity, And Chain Staging Decisions

### Summary

- Revised `docs/wallet-backend-push-notifications-plan.md` from product-owner review.
- Made client-observed notification settings and permanent APNs token failures primary cleanup signals,
  while retaining a renewable installation liveness window only as the fallback when a deleted or
  dormant app cannot report state and no activity produces an APNs failure.
- Required complete server installation deletion after explicit disablement, client-observed loss of
  authorization, permanent invalidation of the current token, or liveness expiry. No dormant backend
  credential remains after cleanup; a retained local key is not server tracking.
- Specified the desired notification presentation: a locally generated account blockie attachment,
  event title describing what happened, and `<account label> • <chain>` subtitle. Added a bundled
  Notification Service Extension boundary so labels and full addresses remain off the APNs payload;
  exact event vocabulary and disclosure remain a separate content specification.
- Retained remote observations in a separate `observed_activity` table rather than upserting into the
  shipped sender-centric `transactions` table.
- Selected the non-synchronizable `ThisDeviceOnly` P-256 installation key plus backend installation ID as
  a pseudonymous, best-effort same-device reinstall identity while an active server record exists.
  Explicitly rejected APNs tokens and `identifierForVendor` as stable device identifiers.
- Added complete revisioned configured-chain inventories per installation. Only notification-capable
  installations count; a chain is staged until five distinct installations configure it, then becomes
  sticky-active unless operator-disabled. Enabling an account covers all configured active chains.

### Why

- Apple does not expose notification authorization to APNs providers. A disabled notification setting
  does not reliably invalidate the token, APNs success proves only acceptance, and `410` indicates an
  inactive token rather than app deletion. Delivery responses alone cannot guarantee cleanup.
- `ActivityStore` schema version 9 has global transaction-hash uniqueness, required dapp origin linkage,
  and sender-account scoping, so direct remote upsert would require a high-risk table rebuild and would
  mix network observation state with local submission authority.
- Complete chain snapshots and sticky threshold activation prevent lost incremental mutations and
  five-installation threshold flapping.
- Deleting inactive server records matches the requirement that only notification-enabled installations
  are tracked; same-installation recovery cannot override completed cleanup.

### Verification

- Re-read the current engineering handover, implementation notes, notification plan,
  `ActivityStore.swift`, its schema-migration tests, `NetworkStore.swift`, app/extension entitlements,
  `stupid-app.yml`, and the current blockie renderer.
- Confirmed Apple documents that notification settings may change at any time and must be read through
  `UNUserNotificationCenter`; APNs `410` means the token is inactive, may be delayed, and is not a
  reliable disabled-setting or uninstall signal. APNs `200` does not prove device delivery or display.
- Confirmed Apple documents that `identifierForVendor` changes after all vendor apps are removed and
  reinstalled, while Keychain survival across uninstall is observed current behavior but not a promised
  API contract.
- Confirmed `stupid-app 0.0.13` can package configured app extensions, but signing setup currently derives
  one union of requested capabilities across app and extensions; per-bundle capability derivation is a
  prerequisite before adding app-only Push Notifications.
- Confirmed the current app and Safari extension share the wallet keychain group and there is no proven
  dedicated containing-app-only path for the installation identity; provisioning that path is a gate.
- Updated `docs/engineering-handover.md` with the selected notification direction, risks, prerequisites,
  and recommended next work while preserving the concurrent iCloud recovery changes.
- `git diff --check` and a separate whitespace check of the untracked notification plan passed.
- Documentation-only planning work; no app, backend, entitlement, profile, keychain item, or deployed
  behavior changed.

### Follow-Up

- Approve a separate notification-content specification and choose the remaining liveness, event
  retention, quota, bundle-identifier, App Attest, Mac-delivery, and upstream event-identity decisions.

## 2026-09-04 - Initial Notification Scope Limited To Wallet Accounts

### Summary

- Narrowed the first implementation in `docs/wallet-backend-push-notifications-plan.md` to notification
  enrollment for active accounts in the validated `WalletRegistry`.
- Deferred user-entered watch addresses, no-wallet watch flows, watch labels, and watch-specific UI.
- Retained an ownership-neutral backend: it stores canonical address/chain registrations, does not ask
  for an Ethereum ownership signature, and does not treat registration as proof that an installation
  controls an address.
- Added a source-aware local enrollment boundary. The first implementation creates only
  `walletAccount` sources and account deletion queues remote cleanup. A future `watchedAddress` source
  can share the effective backend registration without being removed by wallet-account deletion.
- Updated app flows, lifecycle behavior, acceptance gates, tests, metrics, and API terminology from a
  first-class watchlist product to account notifications with explicit future-watch compatibility.

### Why

- Arbitrary address watching may be useful later, but it is not part of the initial product scope.
- Keeping backend identity based on installation plus public address avoids an unnecessary migration or
  authentication redesign if watch-only functionality is later approved.

### Verification

- Re-read the revised plan and searched it for stale no-wallet and arbitrary-watch acceptance criteria.
- Confirmed arbitrary address entry appears only as a deferred compatibility requirement and a hermetic
  backend protocol test, not as initial app behavior.
- `git diff --check` and a separate whitespace check of the untracked plan passed.
- Documentation-only planning work; no app, backend, entitlement, wallet, or deployed behavior changed.

### Follow-Up

- Review the initial account-notification scope and open backend quota/retention decisions before
  approving the draft or updating `docs/engineering-handover.md`.

## 2026-09-04 - Password-Encrypted iCloud Keychain Backup Selected

### Summary

- Selected one current password-encrypted whole-wallet snapshot in iCloud Keychain as the version-1
  recovery direction, superseding the earlier recommendation to use a private iCloud Documents file.
- Kept operational seed and private-key items unchanged, non-synchronizable, `.userPresence` protected,
  and `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`. Only the separately authenticated backup envelope
  will use `kSecAttrSynchronizable`.
- Specified that Stupid Wallet will not save or synchronize the backup password, add a
  password-independent recovery key, retain backup history, or silently fall back to another cloud
  transport.
- Revised the plan's storage model, lifecycle, UI states, provisioning, failure handling, tests, and
  implementation gates for one exact synchronizable generic-password item.
- Removed iCloud Documents container provisioning from the selected path. The preferred design instead
  adds a containing-app-only backup keychain access group, subject to profile and physical-device proof.

### Why

- A password-encrypted Keychain item combines iCloud Keychain's end-to-end encryption with an
  independent app-level password while preserving the device-bound signing boundary.
- A single current snapshot avoids the file catalog, retention, and conflict-version requirements that
  motivated iCloud Documents, and the expected wallet payload is small enough to justify a bounded
  physical spike.
- Direct seed/private-key synchronization was rejected because Apple Account/iCloud Keychain recovery
  would then be sufficient to recover wallet authority.

### Verification

- Compared direct synchronizable wallet sources, password-encrypted iCloud Documents, and a
  password-encrypted synchronizable Keychain item against recovery authority, encryption layers,
  sizing, conflict behavior, transfer observability, provisioning, and deletion semantics.
- Re-checked the current app and Safari extension keychain access groups and recorded that a dedicated
  containing-app-only backup group must be proven rather than exposing the envelope to the extension.
- Reconciled `docs/icloud-wallet-backup-plan.md` and `docs/engineering-handover.md` with the selected
  direction. Documentation-only work; no keychain item, entitlement, profile, cloud data, or app
  behavior changed.
- `git diff --check` and a separate whitespace check of the new untracked plan passed.

### Follow-Up

- Complete the two-device synchronizable-Keychain spike before relying on this transport. It must cover
  maximum item size, delayed synchronization, no-account behavior, reinstall recovery, concurrent
  updates, deletion propagation, and the absence of a source-device upload receipt.
- Resolve password strength, local-wallet deletion copy, optional device-bound update key, recovery
  metadata, and maximum supported wallet-count decisions before implementation.

## 2026-09-04 - Encrypted iCloud Wallet Backup Scoped

### Summary

- Added `docs/icloud-wallet-backup-plan.md`, a draft threat model, architecture, lifecycle,
  provisioning, and acceptance plan for recovering all active wallet groups from an app-encrypted
  iCloud snapshot.
- Kept the existing seed and private-key signing items explicitly non-synchronizable,
  `.userPresence` protected, and `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`. The proposed backup is
  a separate authenticated export and restore creates newly protected local items without silently
  replacing existing sources.
- Recommended a password-only private iCloud Documents backup for the first release, while preserving
  password-independent iCloud Keychain recovery as a separate product option with a different trust
  model.
- Specified a versioned envelope using authenticated encryption and a strong bounded password KDF,
  strict typed payload validation, immutable cloud generations, authenticated sign-and-recover before
  registry activation, and journaled crash recovery.
- Documented Rainbow's audited backup flow and the parts that must not be copied: low-cost PBKDF2,
  unauthenticated AES-CBC, file-existence-only upload verification, and deprecated Shared Web Credential
  password synchronization.
- Updated the engineering handover with the draft recovery direction, tooling prerequisite, risks, and
  recommended review work. No feature was marked approved or implemented.

### Why

- Directly synchronizing operational keychain items would remove their device-only property and make
  cloud synchronization part of the signing boundary.
- iCloud Drive is not end-to-end encrypted under standard data protection, so wallet secrets require
  application-level authenticated encryption regardless of the user's iCloud settings.
- Password-only and iCloud Keychain recovery answer different loss and account-compromise threats and
  must be chosen explicitly rather than hidden behind a convenience setting.

### Verification

- Re-read the current wallet stores, registry, group lifecycle, settings/export flows, project
  entitlements, Info.plist, and `stupid-app.yml`; also confirmed the existing app has no iCloud backup
  capability or behavior.
- Audited Rainbow source at commit `c838187d2d993c0ecff1281923fb8da705cf589d`, including its backup,
  encryption, keychain/password, cloud-filesystem, entitlements, and restore paths, plus the pinned
  native cloud and AES dependencies.
- Checked current Apple keychain synchronization and iCloud data-protection documentation and the iOS
  26.5 SDK behavior relevant to synchronizable accessibility classes and ubiquitous files.
- Inspected `stupid-app 0.0.13` source and tests. Authorized iCloud entitlements can pass through and
  ubiquity KVS tokens are derived, but signing setup auto-enables only App Groups and AutoFill Credential
  Provider; iCloud container creation/association and profile regeneration remain prerequisites.
- Documentation-only work; no app, entitlement, profile, cloud container, protected item, or deployed
  behavior changed.

### Follow-Up

- Resolve the recovery-authority, password policy, snapshot selection, retention, deletion, local
  update-key, and iCloud Documents versus CloudKit decisions in the draft plan.
- If approved, complete the tooling/container and cryptographic-format gates before backup UI or
  protected-source extraction work.

## 2026-09-04 - Push Notifications Changed To Arbitrary Address Watches

### Summary

- Revised `docs/wallet-backend-push-notifications-plan.md` so notifications monitor arbitrary public
  EVM addresses rather than requiring the user to own or import each address.
- Removed the proposed EIP-712 ownership challenge, wallet signature, protected-key read, and
  Face ID/passcode step from notification enrollment. Installation P-256 authentication now protects
  watchlist mutation, event-feed access, APNs token changes, and backend deletion.
- Made the watchlist independent of `WalletRegistry`: the flow is available with no wallet configured,
  a local wallet account is only an address-selection convenience, and deleting a wallet account does
  not delete a matching watch (or vice versa).
- Replaced wallet bindings with leased installation watches keyed by `(installationId, address,
  chainId)`, and added explicit anti-abuse requirements: App Attest where supported, hard per-installation
  quotas, rate limits, request replay protection, and upstream subscription reference counting.
- Updated API routes, D1 records, app flows, activity presentation, lifecycle acceptance gates, tests,
  metrics, and open decisions to match the watch-only authorization model.

### Why

- Supported EVM activity is public data, so receiving a notification for an address should not imply or
  require control of that address's private key.
- Wallet ownership proof would unnecessarily prevent users from following public wallets and would tie
  notification lifecycle to unrelated signing and wallet-deletion boundaries.

### Verification

- Re-read the current engineering handover and implementation notes and inspected the current plan.
- Confirmed the installed CLI is now `stupid-app 0.0.13` and updated the plan's reference snapshot.
- Inspected current `stupid-app` entitlement derivation and signing setup. Version `0.0.13` still passes
  source entitlements through profile authorization but auto-enables only App Groups and AutoFill
  Credential Provider; Push Notifications and App Attest capability work remains a prerequisite.
- Documentation-only planning work; no app, backend, entitlement, wallet, or deployed behavior changed.

### Follow-Up

- Review the revised open decisions, especially anonymous-installation quotas and App Attest enforcement,
  before approving the draft or updating `docs/engineering-handover.md`.

## 2026-09-01 - Empty-Popup-While-Pending Diagnostic And State Cleanup

### Summary

- Debugged a stalled wallet connect on `basepaint.xyz/mint` in the iOS simulator where the dapp saw
  the extension and created a native pending `eth_requestAccounts`, but the Safari wallet popup
  rendered "No pending requests" so nothing could be approved.
- Root cause: one retained legacy-format `PendingRequests` record (an older schema that predates the
  current required `revision` field) makes `PendingRequestStore.pending()` throw
  `PendingRequestStoreError.corrupt`, which failed closed the entire native `list`; the popup's
  `refresh()` collapses any failed `list` into the empty standby, so "No pending" was a false state.
- Proved it with temporary `os.Logger` instrumentation in `SafariWebExtensionHandler`'s `list` case
  (`ADOPT ok ... action=list`, then `LIST threw ... error=corrupt`) rather than guessing.
- Cleared the stale state on the development simulator: moved the incompatible legacy records plus
  leftover stale pending connects to a backup directory (not deleted), leaving an empty, decodable
  queue, then reconnected and verified the full flow end to end.

### Why

- One unreadable legacy record aborts the entire approval queue because every retained record must
  decode before any pending request can be listed, so a single stale file bricks the whole popup.
- `jq` parses the legacy JSON fine, which masked the problem: only the real `WalletPendingRequest`
  `Codable` rejects it (missing non-optional `revision`). `jq` is not a valid decode check.

### Verification

- Confirmed native `list` threw `error=corrupt` while registry adoption passed (`ADOPT ok`).
- After cleanup, reconnected to basepaint: `eth_requestAccounts` consumed, grant persisted, Privy
  SIWE `personal_sign` consumed, and the signature independently verified with
  `cast wallet verify` recovering the wallet account; the dapp reported success.
- All simulated-device records cleaned; instrumentation reverted before finishing.

### Follow-Up

- Recommend a product change (needs review): `list`/`summarize` should skip un-reviewable
  legacy records (not fail the whole queue) and let the individual record still fail closed on
  approve/sign; add a deterministic regression test using a legacy-format fixture.
- Consider pruning expired/terminal records so the pending directory stays small.

## 2026-08-31 - Wallet Backend And Push Notification Draft Plan

### Summary

- Added `docs/wallet-backend-push-notifications-plan.md`, a draft implementation plan for a separate
  first-party wallet backend that consumes signed Stupid Wallet Webhooks activity and fans out
  best-effort APNs notifications.
- Proposed a two-layer authentication model: one explicit EIP-712 wallet-ownership proof behind fresh
  device-owner authentication per enrolled account, followed by routine request authentication through
  a separate device-bound P-256 installation key that cannot sign Ethereum payloads.
- Kept App Attest as an additional integrity signal rather than the sole identity mechanism because
  Apple reports it unsupported for iOS/iPadOS apps running on Apple Silicon Mac.
- Specified backend APIs, D1 records, upstream subscription reference counting, cursor-based missed-push
  recovery, APNs environment separation, local account-deletion outbox behavior, observed-activity
  persistence, implementation gates, test coverage, operational metrics, and open product decisions.
- Marked the plan as a draft. It does not change the maintained architecture or claim that push
  notifications are approved or implemented.

### Why

- The wallet-webhooks customer API key and one-time webhook signing secret cannot be embedded in the
  app. A separate backend is required to hold those credentials, verify upstream deliveries, maintain
  device/address bindings, and communicate with APNs.
- APNs is best-effort and cannot be activity authority, so correctness requires a durable authenticated
  event feed and explicit reorg handling.
- Existing activity persistence is sender-centric and globally unique by transaction hash, which cannot
  safely represent one remote transaction observed for multiple tracked accounts or across chains.

### Verification

- Read the maintained engineering handover and complete implementation log, then inspected current
  wallet registry, account lifecycle, activity, app startup, entitlements, network, and signing-tool
  capability boundaries.
- Confirmed `stupid-app --version` reports `0.0.12` and that its current signing setup does not
  automatically enable Push Notifications or App Attest from source entitlements.
- Inspected Stupid Wallet Webhooks `main` at commit
  `781843eb18093a391870dbe67a94d228ff834891`, its public API, persistence, scanner, fanout, delivery,
  reorg, quota, and webhook-signature behavior.
- Confirmed current upstream source wires `activity.reverted` fanout, while older upstream
  implementation notes still call it deferred. Also identified that observed and reverted deliveries
  reuse the observation ID/header even though public documentation tells consumers to deduplicate only
  by that header; the draft makes resolving this contract a pre-production gate.
- Documentation-only planning work; no app, backend, entitlement, signing, or deployed behavior changed.

### Follow-Up

- Review and approve or revise the draft's eight open decisions before updating
  `docs/engineering-handover.md` or beginning implementation.
- If approved, begin with the upstream event-identity contract and `stupid-app` capability/profile work
  before adding wallet entitlements or production credentials.

## 2026-08-29 - No-Wallet Setup Screen Layout

### Summary

- Redesigned the `SetupView` "no wallet" initial screen. It now shows the app logo centered in the
  middle of the screen (the canonical upward-arrow identity, displayed from the bundled
  `Resources/AppIcon.png` as a rounded, shadowed image) and pins the Import Wallet / Create New Wallet
  buttons (and the optional Choose Existing Account action) to the bottom of the screen.
- Added `Resources/AppIcon.png` to the app-level `stupid-app.yml` `resources` so the icon is copied
  into the app bundle and is loadable at runtime; previously it was only consumed as the `iconPath`
  app icon and not present as a bundle resource. The app still references the raw resource via
  `UIImage(named: "AppIcon")`.

### Why

- Replace the previous centered symbol + welcome-text hero with a closer match to the product's visual
  identity (its own logo) and anchor the primary create/import actions to the bottom of the screen so
  the logo is the clear focus.

### Verification

- `stupid-app build` succeeded and the packaged `StupidWallet.app` contains `AppIcon.png`.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app.
- On a freshly erased iPhone 17e simulator, accessibility inspection showed the `stupid wallet logo`
  image centered horizontally (168-point square) and the Import Wallet / Create New Wallet buttons
  anchored near the bottom of the screen.
- `git diff --check` passed.

### Follow-Up

- None.

## 2026-08-29 - Internal To External TestFlight Build 97 (Face ID Declaration)

### Summary

- Published version 1.0.0 build 97 to external TestFlight after the internal 96 upload. Build 97
  carries the restored `NSFaceIDUsageDescription` in both the containing app and Safari extension.

### Why

- The current "What to Test" note for build 96 was retained verbatim on build 97. Releasing build 97
  externally distributes the Face ID usage declaration to fresh testers.

### Verification

- `stupid-app release preflight`: READY (app and extension locked at 1.0.0/97).
- `stupid-app release bump`: 96 -> 97 in app and extension plists, same as build 96.
- Direct IPA inspection of build 97 confirmed both the containing app and Safari extension carry the
  `NSFaceIDUsageDescription` value and build number 97.
- `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer stupid-app release archive` produced IPA
  SHA-256 `c61992865f5af293761ca3c36a3d7d0b040a9d056573a11968b4a21f31ee563a`; the post-sign verifier passed.
- `stupid-app release upload --wait` completed with `processing=VALID`, `internal=READY_FOR_BETA_TESTING`.
- `stupid-app release external-beta --whats-new "New approval flow, multi account, v1 import fixes"`
  created/added the build to external group `External Testers`, set the what's-to-test note, and created the
  external review submission. The CLI then timed out polling review approval even though the submission was
  created; live App Store Connect state confirmed the outcome directly.
- Live App Store Connect state for build 97: processing VALID, internal beta READY_FOR_BETA_TESTING,
  external beta BETA_APPROVED, and the beta build localization retains the preserved what's-to-test note.
- `stupid-app release status --live` confirms `external beta: BETA_APPROVED`.

### Follow-Up

- Retry/observe the external beta approval polling boundary so a future `release external-beta` exits on
  approval rather than timing out.

## 2026-08-29 - Face ID Usage Declaration Restored

### Summary

- Restored `NSFaceIDUsageDescription` to the containing app and Safari extension plists, including
  the tracked Apple Silicon Mac compatibility plists that package the same iOS code.
- The purpose string explains that Face ID authorizes signing and access to protected wallet keys.
  The existing `.userPresence` policy remains unchanged and continues to permit device-passcode
  fallback.
- Documented the fresh-install versus upgraded-install diagnostic: an upgraded production bundle can
  retain an older Face ID authorization entry, while a fresh installation needs the current usage
  declaration and a legitimate first protected operation before its per-app Settings control appears.

### Why

- The prior Dawn project declared Face ID usage for both executable bundles, but the rebuild's source
  and build-96 IPA omitted it. That could leave upgraded users with a retained Settings control while
  fresh users had no declared permission through which iOS could authorize Face ID.

### Verification

- `plutil -lint Info.plist SafariExtension/Info.plist Mac/Info-App.plist Mac/Info-Ext.plist` passed.
- `stupid-app doctor` completed with zero failures and zero warnings.
- `stupid-app build` succeeded. Direct inspection of the assembled app and nested extension confirmed
  both contain the expected `NSFaceIDUsageDescription` value.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app.
  Direct inspection of both installed bundles confirmed the purpose string, and accessibility
  inspection showed the retained wallet home.
- `git diff --check` passed before this implementation-note entry.

### Follow-Up

- On a fresh physical installation, trigger one legitimate protected operation and confirm the Face ID
  consent and per-app Settings control. An upgraded device with retained authorization is not
  sufficient first-use evidence.

## 2026-08-29 - Account Navigation And Copy Feedback

### Summary

- Removed disclosure chevrons from Add Account, Create New Wallet, and Import Wallet on the
  Accounts screen while preserving each navigation flow.
- Replaced the Accounts sheet's text Close button with the native close-role button on iOS 26 and
  retained the text control on older supported iOS versions where that role is unavailable.
- Changed the home Copy Address toolbar symbol directly, without a content-transition animation, to
  a checkmark for 1.5 seconds after copying, then restored the copy symbol.

### Why

- Keep the account switcher visually quieter and provide immediate confirmation that the address
  reached the pasteboard.

### Verification

- `swift test` passed all 303 tests in 34 suites.
- `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the
  app and extension.
- Simulator verification showed the checkmark immediately after copying and the copy symbol restored
  after 1.5 seconds. Accessibility inspection retained the `Copy Address` button label.
- Simulator inspection confirmed Add Account, Create New Wallet, and Import Wallet have no
  chevrons. Selecting each replacement Add Wallet button opened its correct destination.
- On the iOS 26 simulator, the close-role button rendered as the native X and dismissed Accounts.

### Follow-Up

- None.

## 2026-08-29 - Internal TestFlight Build 96 (Wallet Migration Reliability)

### Summary

- Archived and uploaded 1.0.0 (96) to App Store Connect / internal TestFlight, containing the
  resumable wallet-migration and legacy keychain access-group work described in today's Dawn
  upgrade entry.

### Why

- Publish the migration-retry and keychain lookup fixes to testers ahead of further Gate B work.

### Verification

- `stupid-app doctor`: 0 failures, 0 warnings (Xcode 26.6 in place, iOS SDK 26.5).
- `stupid-app release preflight`: READY (app and extension locked at 1.0.0/96).
- `stupid-app release archive`: signed single-pass Distribution IPY, IPA SHA-256
  `3729c0323812d9b2d3c4f8429ac1eb6fb11cb59543e0c20a5d8e9bdd769ec405`, post-sign verifier passed.
- `stupid-app release upload --wait` reported a client timeout, but a re-run resolved the build as
  already uploaded (build number 96 exists), confirming the first upload reached App Store Connect.
  Because the already-uploaded path does not rewrite the release manifest, the manifest was refreshed
  to point at build 96 and `stupid-app release status --live` confirmed live state.
- Live App Store Connect state for 1.0.0 (96): processing VALID, internal beta READY_FOR_BETA_TESTING,
  external beta READY_FOR_BETA_SUBMISSION. No external beta submission was made.

### Follow-Up

- The release-upload "already-uploaded" recovery path leaves the `release-manifest.json` pointing at
  the previous build; a stale manifest then makes `release status --live` and external-beta operate on
  the wrong build until it is refreshed. Consider teaching `release upload` to adopt the existing
  build and refresh the manifest instead of only erroring.
- Build 96 is internal-only; submit for external review when the migration work is ready for external
  distribution.

## 2026-08-29 - Dawn Upgrade Retry And Keychain Lookup Fix

### Summary

- Fixed a production upgrade failure that could stop before any Face ID/passcode prompt and leave the
  containing app without a ready wallet registry.
- Dawn ciphertext and Secure Enclave lookups now explicitly use the preserved production keychain
  access group. The ciphertext query also binds Dawn's empty generic-password service so a partially
  written new-format item for the same account cannot be selected as legacy ciphertext. Lookup and
  cleanup never remove the access-group constraint or wildcard across other entitled groups.
- New-format key and seed stores explicitly select the shared production access group on entitled
  device builds. Simulator and macOS package-test builds retain their ungrouped test behavior.
- Migration now resumes an already-persisted pending key directly at authenticated sign-and-recover
  verification. A duplicate item caused by interruption between the key write and pending-marker write
  follows the same proof path instead of failing before authentication. Existing items are never
  replaced or deleted by recovery.
- Setup now reports registry unavailability as an existing-wallet load failure rather than incorrectly
  claiming that a new wallet could not be saved.
- Device-owner cancellation, authentication failure, and interaction-unavailable keychain statuses now
  remain a retryable migration cancellation. The setup message explains that recovery authentication
  was cancelled or unavailable and that a device passcode must be enabled; wallet creation remains
  blocked so denying recovery cannot replace or obscure the old wallet.

### Why

- Both reported messages came from one startup failure: creation requires a ready registry, so its
  generic save message did not establish that key generation or keychain storage had run. Missing
  authentication localized the primary failure before legacy decryption or new-format verification.
- The migration's pending marker existed but was not previously read, and `errSecDuplicateItem` was
  treated as terminal. An interrupted protected-key write could therefore make every later launch fail
  before the recovery authentication prompt.

### Verification

- Inspected the old Dawn source and confirmed its shared access group, address-tagged Secure Enclave
  item, and empty-service generic-password ciphertext contract.
- Inspected the packaged release IPA entitlements and confirmed the containing app and Safari extension
  both carry the preserved shared keychain group.
- `swift test --filter MigrationTests` passed 17 tests, including pending-marker resume without another
  decrypt/save, pre-marker duplicate-item continuation through proof, ordinary save failure, and the
  exact legacy keychain query and authentication-status contracts.
- `swift test` passed all 303 tests in 34 suites.
- `swift format lint --recursive Sources Tests` and `git diff --check` passed.
- `stupid-app doctor` completed with zero failures and zero warnings.
- `stupid-app build` completed successfully. `stupid-app run --simulator --udid <preferred-simulator>`
  rebuilt, installed, and launched the app; accessibility inspection showed the retained wallet home.

### Follow-Up

- Reinstall over the affected physical installation and confirm the app presents authentication,
  preserves the existing address, completes registry adoption, and signs with the recovered account.
- Repeat a clean old-Dawn in-place upgrade before releasing; simulator keychain behavior is not
  acceptance evidence for production access-group continuity.

## 2026-08-27 - External Beta Review SDK-Metadata Fix

### Summary

- Diagnosed why external TestFlight submissions of Stupid Wallet builds 92, 93, and 94 failed even
  though the binaries were internally valid: the `stupid-app` release archiver omitted the
  build-system Info.plist keys `DTPlatformBuild` and `DTSDKBuild` (the SDK build number), and build
  93 also carried a wrong `DTXcode` encoding.
- Fixed `stupid-app` (source in `~/environments/personal/pus/stupid-ios-dev`) to emit
  `DTPlatformBuild`/`DTSDKBuild` from the SDK's `SystemVersion.plist` build number and to encode
  `DTXcode` canonically (`major*100 + minor*10 + patch`, e.g. Xcode 26.6 -> `2660`). The previous
  naive concatenation produced `266`, which App Store Connect could not map to a supported Xcode.
- Built, uploaded, and submitted version 1.0.0 build 95 for external beta review. The external
  submission was accepted and the build is live in external beta testing.

### Why

- Apple's external-beta gate rejects any build whose packaged metadata does not identify a supported
  SDK. Two stupid-app defects independently triggered it: missing SDK build keys, and a non-canonical
  `DTXcode` for Xcode 26.6. Genuine Xcode archives carry both, so a probe with an existing real-Xcode
  build proved the toolchain was not the blocker.

### Verification

- Verified the on-disk build 94 IPA metadata matched Xcode 26.6 GA (`DTXcode` `2660`,
  `DTXcodeBuild` `17F113`, `DTSDKName` `iphoneos26.5`) yet external submission still returned
  `BUILD_SDK_NOT_ALLOWED_FOR_EXTERNAL_TESTING`.
- Compared against a genuine Xcode 26.1.1 archive (another project, build 97) and found
  `DTPlatformBuild`/`DTSDKBuild` (`23B77`) and `BuildMachineOSBuild` present there. Submitting that
  genuine archive for external review returned HTTP 201 `WAITING_FOR_REVIEW`, while a same-SDK
  stupid-app-packaged build returned the SDK rejection.
- Confirmed the SDK build number source: the SDK's
  `System/Library/CoreServices/SystemVersion.plist` `ProductBuildVersion` (iOS 26.1 -> `23B77`,
  iOS 26.5 -> `23F81a`).
- `swift test` in stupid-ios-dev passed all 269 tests in 49 suites after the changes; `stupid-app`
  release build rebuilt and reinstalled to `~/.local/bin`.
- Build 95 archive inspection confirmed both the app and nested extension carry
  `DTXcode` `2660`, `DTXcodeBuild` `17F113`, `DTPlatformBuild`/`DTSDKBuild` `23F81a`.
- `stupid-app release status --live` for build 95 reports `internal=IN_BETA_TESTING`,
  `external=IN_BETA_TESTING`.

### Follow-Up

- The probe left another project's build 97 in `WAITING_FOR_REVIEW`; it cannot be cancelled through
  the public API (DELETE returned 403) and should be cancelled in App Store Connect if that build
  must not ship externally.
- Re-export any stale Linux-host iOS SDK bundles so their `sdk-manifest.json` records
  `iphoneosSDKBuild`; bundles exported before this fix will simply omit the two keys rather than
  failing.
- Consider a future GA Xcode to remove the beta-seed toolchain dependency once Apple's acceptance
  window moves forward again.

## 2026-08-27 - External Beta Review SDK Blocker

### Summary

- Preflighted version 1.0.0, build 92 for external beta review and confirmed its beta app
  descriptions, review contact information, and localized What to Test text are present.
- The public App Store Connect beta-review submission endpoint rejected the build with
  `BUILD_SDK_NOT_ALLOWED_FOR_EXTERNAL_TESTING`.
- Identified an installed supported toolchain for the replacement build: Xcode 26.6 with the iOS
  26.5 SDK at `/Applications/Xcode.app`.

### Why

- Build 92 was archived with Xcode 26.1.1 and the iOS 26.1 SDK. Apple accepts it for internal
  TestFlight but no longer permits that Xcode/SDK combination for external TestFlight review.
- Uploaded binaries are immutable, so changing the build's group or retrying submission cannot fix
  the SDK provenance.

### Verification

- The beta-review API returned HTTP 422 with the unsupported-Xcode/SDK error before creating a
  submission; build 92 remained in external state `READY_FOR_BETA_SUBMISSION`.
- Apple's current App Store Connect release notes list Xcode 26.6 with the iOS 26.5 SDK as accepted
  for internal and external TestFlight testing.
- `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer stupid-app doctor` selected Xcode 26.6,
  Swift 6.3.3, and the iOS 26.5 SDK successfully.

### Follow-Up

- Create and upload a new build number with Xcode 26.6, assign that build to external group `v2`,
  and submit the replacement for beta review.

## 2026-08-27 - External TestFlight Group Assignment

### Summary

- Added version 1.0.0, build 92 to the existing external TestFlight group `v2` through the public
  App Store Connect API.

### Why

- The installed `stupid-app` release commands upload builds and report beta state but do not yet
  manage TestFlight group relationships.

### Verification

- Resolved the exact app and the exact non-internal group named `v2`, then used Apple's
  `betaGroups/{id}/relationships/builds` endpoint to add build 92.
- A fresh relationship read confirmed the group contains build 92.
- The build remained internally available and reported external state `READY_FOR_BETA_SUBMISSION`.

### Follow-Up

- Submit the build for external beta review before expecting external testers to receive it.

## 2026-08-27 - Corrected Internal TestFlight Build 92

### Summary

- Bumped the containing app and Safari extension build numbers together from 91 to 92.
- Archived and uploaded version 1.0.0, build 92 to internal TestFlight with matching app and
  extension marketing versions.

### Why

- Builds 90 and 91 contained a Safari extension marketing version of `0.1.0` while the containing app
  used `1.0.0`, producing App Store Connect warning `ITMS-90473`. A new binary and build number were
  required because an uploaded binary cannot be replaced.

### Verification

- `stupid-app release new-build` identified 92 as the next available build number.
- `stupid-app release archive` signed the app and nested extension, packaged the IPA, and passed the
  project-owned post-sign verifier.
- Direct IPA inspection confirmed both the containing app and nested extension are `1.0.0 (92)` and
  the app declares `ITSAppUsesNonExemptEncryption=false`.
- `stupid-app release upload --wait` completed successfully. `stupid-app release status --live`
  confirmed `processing=VALID`, `internal=IN_BETA_TESTING`, and
  `external=READY_FOR_BETA_SUBMISSION`.

### Follow-Up

- None for internal TestFlight. External TestFlight submission remains a separate decision.

## 2026-08-27 - Safari Extension Marketing-Version Match

### Summary

- Changed the Safari extension `CFBundleShortVersionString` from `0.1.0` to `1.0.0` so it matches
  the containing app for the next App Store Connect delivery.
- Recorded that `stupid-app release bump` synchronizes `CFBundleVersion` build numbers but does not
  synchronize marketing versions, and added the `ITMS-90473` pre-archive check to the debugging
  workflow.

### Why

- App Store Connect accepted builds 90 and 91 but warned that the nested Safari extension's
  marketing version did not match the containing app. Inspection of the archived build 91 IPA
  confirmed the same `1.0.0` versus `0.1.0` mismatch.

### Verification

- `plutil -lint Info.plist SafariExtension/Info.plist` passed, and a direct source-plist comparison
  confirmed both marketing versions are `1.0.0`.
- `stupid-app doctor` completed with zero failures and zero warnings.
- `stupid-app build --configuration release` succeeded. Direct inspection of the assembled app and
  nested extension confirmed both are `1.0.0 (91)`.
- `git diff --check` passed.

### Follow-Up

- Upload a new build number after the corrected archive is created; previously uploaded binaries
  cannot be replaced.

## 2026-08-27 - Stale Build Export Compliance Fix

### Summary

- Patched the stale App Store Connect build 90 (from the first upload attempt) with
  `usesNonExemptEncryption=false` through the App Store Connect builds API instead of the CLI, since
  `stupid-app` has no single-build export-compliance command.

### Why

- The first upload lacked `ITSAppUsesNonExemptEncryption` in its Info.plist and landed with the build
  beta state `MISSING_EXPORT_COMPLIANCE`. The corrected build 91 already distributes internally; this
  cleared the stale build's compliance gate rather than leaving a permanently non-compliant build
  on record.

### Verification

- A JWT from the stored App Store Connect key (`cryptography` ES256) patched the build attribute, then
  re-fetch confirmed `usesNonExemptEncryption=false`.
- The build's beta detail resource then reported `internalBuildState=IN_BETA_TESTING` and
  `externalBuildState=READY_FOR_BETA_SUBMISSION`, matching build 91.

### Follow-Up

- None. Both build 90 and 91 are internal beta-eligible; 91 remains the current fixed build.

## 2026-08-27 - First Internal TestFlight Upload

### Summary

- Uploaded the merged rebuild to App Store Connect internal TestFlight as version 1.0.0, build 91
  (bundle ID `co.za.stephancill.stupid-wallet`, with the nested Safari extension
  `co.za.stephancill.stupid-wallet.extension`).
- Provisioned App Store distribution profiles through `stupid-app signing setup --kind distribution`
  (the archive step had failed for lack of a stored distribution profile).
- Added `ITSAppUsesNonExemptEncryption=false` to the app Info.plist after the first upload landed in
  `MISSING_EXPORT_COMPLIANCE`; the corrected build 91 reached `IN_BETA_TESTING`.

### Why

- The rebuild needs to reach internal testers through the existing production TestFlight pipeline and
  bundle ID, closing the "upload the rebuild through the existing iOS TestFlight pipeline" follow-up
  from the 2026-08-24 TestFlight-on-Mac direction entry.

### Verification

- `stupid-app release new-build` reported 90 as the next build from ASC (previous line ended at 89).
- `stupid-app release bump --build-number 90` then `--build-number 91` updated the app and extension
  plists in lockstep.
- `stupid-app release archive` signed the app and extension, packaged `.release/StupidWallet.ipa`, and
  passed the post-sign verifier.
- `stupid-app release upload --wait` reached `processing=VALID`, `internal=IN_BETA_TESTING`, and
  `external=READY_FOR_BETA_SUBMISSION`; `stupid-app release status --live` confirmed the same live
  states. The release manifest records build `1.0.0 (91)`.
- An intermittent network issue made `api.appstoreconnect.apple.com` hit a stale, unreachable
  endpoint; a temporary `/etc/hosts` pin to the live endpoint restored ASC access and was removed
  after the upload completed.

### Follow-Up

- Add the "What to Test" note for build 91 in App Store Connect if needed.
- External TestFlight submission remains a separate decision.

## 2026-08-26 - Multi-Account Build Network Installation

### Summary

- Installed the committed multi-account UI and initial wallet-state loading changes on the paired
  physical iPhone over Wi-Fi, including the nested Safari extension.

### Why

- Physical installation confirms the current development-signed app and extension still package and
  deploy together after the account-selection and startup-state changes.

### Verification

- `stupid-app device list` found the saved network pairing.
- `stupid-app run --network --udid <paired-device> --sudo /usr/bin/sudo` assembled and signed the app,
  signed the nested extension, packaged the IPA, then installed and launched the containing app.

### Follow-Up

- None.

## 2026-08-26 - Initial Wallet-State Loading Gate

### Summary

- Added an explicit initial-state loading flag to `WalletViewModel` and gated the containing app's
  root content and account toolbar on it.
- The app now renders a neutral loading indicator while registry adoption resolves, then chooses the
  wallet or setup surface from authoritative loaded state instead of treating default empty values as
  a real no-wallet result.
- Added the startup-state boundary to the project debugging skill.

### Why

- The asynchronous adoption task previously began after `ContentView` had already rendered, so an
  installed wallet briefly showed the create/import setup screen on every cold launch.

### Verification

- `swift test` passed all 297 tests across 34 suites.
- `stupid-app build` completed successfully, and `stupid-app run --simulator` rebuilt, installed, and
  launched the app on the preferred iOS simulator.
- Terminated and cold-launched the installed app, then inspected the Simulator accessibility state.
  The first observed app state contained the restored wallet controls and no create/import setup
  content.
- `git diff --check` passed.

### Follow-Up

- None.

## 2026-08-26 - Seed Import Account Selection Handoff

### Summary

- Changed wallet import to return the newly registered wallet group to the UI.
- A successful recovery-phrase import now pushes the existing Add Accounts discovery screen for that
  seed group instead of immediately returning to Accounts. Finishing or backing out of discovery then
  closes the import flow.
- Deferred the containing-app view-model reload for seed imports until discovery exits, preventing an
  initial wallet import from replacing its own navigation stack before the selector appears. The
  protected source and registry group remain durably committed during the selector step.
- Kept private-key imports on the immediate completion path because they expose exactly one account.

### Why

- Seed import should include account discovery in one continuous flow so users can select all known
  derived accounts before returning to the wallet-group list.

### Verification

- `swift test` passed all 297 tests in 34 suites, `stupid-app build` succeeded, and
  `git diff --check` passed.
- No additional seed wallet was created solely for simulator verification, avoiding leftover protected
  test material; the final build was reinstalled and launched on the preferred simulator.

### Follow-Up

- Exercise the complete import-to-selection transition during the next intentional seed import on a
  simulator or physical device.

## 2026-08-26 - Account Navigation Visual Consistency

### Summary

- Updated the home account-menu switcher row to use the shared squircle `BlockieView`, with the muted
  shortened address beneath the account label.
- Added the native trailing disclosure chevron to Add Account while retaining its blue additive tint
  and long-press Add Next Account shortcut.
- Applied the same blue tint to Create New Wallet and Import Wallet navigation labels.
- Renamed More to Load More and removed its inset-grouped pill background so it reads as a standalone
  pagination action. The action now sits directly beneath the final account row and is replaced by a
  centered spinner while another page is loading.

### Why

- Account identity and navigation actions should use one consistent visual language and clearly
  distinguish navigation from immediate actions.

### Verification

- `swift test` passed all 297 tests in 34 suites, and `git diff --check` passed.
- `stupid-app build` succeeded, and `stupid-app run --simulator --udid <clean-simulator>` rebuilt,
  installed, and launched the app.
- Live simulator inspection confirmed the squircle blockie and two-line account-menu identity row,
  Add Account disclosure chevrons, blue Add Wallet navigation labels, and standalone Load More action
  without a pill background.

### Follow-Up

- None.

## 2026-08-26 - Multi-Select Account Discovery

### Summary

- Inverted the seed-group Add Account interaction: a normal tap now navigates to an Add Accounts
  screen, while long press is the shortcut for immediately adding the monotonic next account.
- The discovery screen authenticated-loads ten blockie, default-label, and shortened-address previews,
  supports multiple selection, and uses More to load ten additional previews without clearing the
  current selection. It does not expose raw derivation paths.
- Added bulk derivation under one group claim and one authenticated seed read. Every selected child is
  sign-and-recover verified and the ascending selection is appended in one registry revision. The
  high-water mark advances past the highest selection, and the UI warns when lower unselected previews
  will be skipped.
- Expanded registry transition validation to accept a non-empty, strictly increasing batch of active
  derived accounts while preserving the existing monotonic and no-index-reuse constraints.

### Why

- Account discovery is easier to scan and extend on a full mobile screen, and multi-selection avoids
  repeating the import flow for several known accounts. Long press remains a fast path for the common
  next-account action.

### Verification

- The focused `WalletGroupManagerTests` suite passed all 17 tests. Its new regression derives indexes
  1, 3, and 5 with one protected seed load and one registry revision, verifies ascending labels and
  high-water advancement, and rejects duplicate selections.
- `swift test` passed all 297 tests in 34 suites. The first complete run hit a transient existing
  SQLite `database is locked` failure in one activity migration test; the complete ActivityStore suite
  and the subsequent full run both passed.
- `stupid-app build` succeeded, and `stupid-app run --simulator --udid <clean-simulator>` rebuilt,
  installed, and launched the app.
- Live simulator inspection confirmed that tap navigates to ten blockie/address rows, selecting two
  rows updates the toolbar to Add 2, More exposes the next ten rows without clearing selection, and the
  Add Next Account accessibility shortcut adds exactly the current next account. The multi-selection
  confirmation was not invoked, so the simulator wallet was changed only by that single shortcut.

### Follow-Up

- Physical-device acceptance remains required for LocalAuthentication behavior.

## 2026-08-26 - Long-Press Account Preview Menu

### Summary

- Added a long-press account chooser to each seed wallet group's Add Account row. After fresh native
  authentication, it shows the next five available accounts as blockies and shortened addresses,
  excludes indexes already registered in the group, and does not expose raw derivation paths.
- Preview generation derives only the public addresses needed for the transient menu, zeroizes each
  temporary child key and the loaded entropy, and persists neither previews nor extended public keys.
- Added explicit-index derivation to `WalletGroupManager` under the existing group lifecycle claim,
  authenticated entropy load, sign-and-recover proof, and atomic registry update.
- Kept a normal Add Account tap on the current monotonic next index. Selecting a preview performs a
  separate authenticated derivation and advances beyond it; stale or lower selections fail rather
  than reusing skipped or deleted indexes.

### Why

- Users need to recognize the account they want by its familiar visual identity and address without
  interpreting a raw derivation path or weakening the registry's monotonic allocation, concurrency,
  or protected-secret boundaries.

### Verification

- The focused explicit-derivation regression passed, proving candidate exclusion, selection of a
  future index, label assignment, monotonic advancement, and rejection of a stale lower index.
- `swift test` passed all 296 tests in 34 suites. `swift format lint --recursive Sources Tests`
  reported only the three pre-existing block-comment warnings in `SecurityWalletBackend.swift`, and
  `git diff --check` passed.
- `stupid-app build` succeeded, and `stupid-app run --simulator --udid <clean-simulator>` rebuilt,
  installed, and launched the app.
- A real held touch on a seed group's Add Account row completed the simulator's protected seed read
  and opened a popover with exactly five distinct blockies and shortened addresses. The accessibility
  tree retained each full address and exposed no derivation paths. The live group already contained
  indexes 0, 1, and 2, so the previews represented the next five available accounts. The popover was
  dismissed without selecting a preview or changing wallet state.

### Follow-Up

- None.

## 2026-08-26 - Native Import Wallet Form

### Summary

- Replaced Import Wallet's centered lowercase hero layout and custom gray input surface with the
  native inset-grouped list structure used by Accounts, Settings, and wallet backup.
- Split wallet-group label and secret input into labeled sections, added accepted-format guidance, renamed
  the action from `Save` to `Import Wallet`, and added an inline importing progress state.
- Kept the recovery phrase/private key visible for user review while marking it privacy-sensitive and
  retaining disabled capitalization and autocorrection.

### Why

- Wallet import should use the app's established native hierarchy and controls while making required
  input formats easier to understand on mobile.

### Verification

- `swift test` passed all 295 tests in 34 suites. `swift format lint --recursive Sources Tests`
  reported only the three pre-existing block-comment warnings in `SecurityWalletBackend.swift`, and
  `git diff --check` passed.
- The first `stupid-app build` exposed an iOS-only SwiftUI section-initializer mismatch that the
  macOS package-test build cannot compile. Converting the titled sections to explicit
  content/header/footer initializers fixed it; this boundary is now recorded in the project debugging
  skill.
- `stupid-app build` then succeeded, and
  `stupid-app run --simulator --udid <clean-simulator>` rebuilt, installed, and launched the app.
- Live simulator inspection confirmed the form uses title-case inline navigation, native grouped
  sections, readable field sizing and guidance, and a standard disabled Import Wallet row without
  clipping at the default phone size.
- Renamed the first field from Wallet Name to Wallet Group Label, including its placeholder and
  guidance, to match the registry terminology; live simulator inspection confirmed all three strings
  render without clipping at the default phone size.

### Follow-Up

- None.

## 2026-08-26 - Selected Account Settings Header

### Summary

- Added a display-only selected-account identity row at the top of Settings, with a 52-point blockie,
  editable account label, and muted shortened address.
- Kept navigation and destructive account management out of the header so Accounts remains the only
  account-selection and removal surface.

### Why

- The selected account should remain clear while viewing account-scoped settings, using the familiar
  identity hierarchy of the Apple Settings account row.

### Verification

- `swift test` passed all 295 tests in 34 suites. `swift format lint --recursive Sources Tests`
  reported only the three pre-existing block-comment warnings in `SecurityWalletBackend.swift`, and
  `git diff --check` passed.
- `stupid-app build` succeeded, and `stupid-app run --simulator --udid <clean-simulator>` rebuilt,
  installed, and launched the app.
- Live simulator inspection confirmed the selected account appears in a separate top Settings card
  with its large rounded blockie, label, muted shortened address, and a combined accessibility value
  containing the full address. The ordinary settings links remain in the section below.

### Follow-Up

- None.

## 2026-08-26 - Remove Settings Forget Account Action

### Summary

- Removed the separate destructive `Forget Account` / `Forget Wallet` section and its confirmation
  state from Settings.
- Kept account and wallet removal in the Accounts screen's edit-mode flow, which retains its scoped
  confirmation and recoverable deletion behavior.

### Why

- Destructive account management should have one clear entry point in the Accounts screen instead of
  a second button tied only to the currently selected home account.

### Verification

- `swift test` passed all 295 tests in 34 suites after one timing-sensitive expiry test transiently
  returned `unavailable`; that test passed in isolation and the complete rerun passed.
- `swift format lint --recursive Sources Tests` reported only the three pre-existing block-comment
  warnings in `SecurityWalletBackend.swift`; `git diff --check` passed.
- `stupid-app build` succeeded, and `stupid-app run --simulator --udid <clean-simulator>` rebuilt,
  installed, and launched the app.
- Live simulator inspection confirmed Settings contains only Networks, Authorizations, and Private
  Key, with no Forget Account/Wallet section.

### Follow-Up

- None.

## 2026-08-26 - Safari Account Picker Labels And Avatar Spacing

### Summary

- Extended the native available-account summaries with the editable wallet-group and account labels,
  and rendered those labels in the Safari popup's connect-account picker.
- Each picker row now mirrors the native selector: a 28-point blockie precedes a regular-sized account
  label, with the shortened address on a smaller muted line below. The full address remains canonical
  rebind data and hover metadata.
- Wallet-group headings preserve their editable capitalization instead of forcing uppercase.
- Bumped the WebExtension manifest to `0.1.53` so Safari reloads the modal resources.

### Why

- The account picker should use the same editable registry names as the containing app and sticky
  popup action, without obscuring the canonical address used by the native rebind boundary.

### Verification

- `node --test Tests/JavaScript/*.test.mjs` passed all 22 tests, including native-style account-row
  proportions, normal-case group headings, muted address text, and rendered blockies.
- `swift test` passed all 295 tests in 34 suites. `swift format lint --recursive Sources Tests`
  reported only the three pre-existing block-comment warnings in `SecurityWalletBackend.swift`.
- `PrototypeDapp/node_modules/.bin/oxlint SafariExtension/Resources/popup.js Tests/JavaScript/popup.test.mjs`
  and `git diff --check` passed.
- `stupid-app build` succeeded, and `stupid-app run --simulator --udid <clean-simulator>` rebuilt,
  installed, and launched the app with WebExtension manifest `0.1.53`.
- A fresh prototype-dapp connect request rendered live in simulator Safari. Its picker preserved the
  capitalization of multiple wallet-group labels and showed each account with a larger blockie,
  regular-sized label, and muted shortened-address subtitle. The test request was rejected normally.
- `stupid-app doctor` passed every host, toolchain, signing, pairing, project, and CoreDevice check.
  `stupid-app run --network --udid <paired-device> --sudo /usr/bin/sudo` then signed the app and nested
  extension, installed them over the saved network pairing, and launched the containing app.

### Follow-Up

- Confirm the native-style picker layout on a physical device.

## 2026-08-26 - Safari Popup Avatar-First Account Label

### Summary

- Changed the sticky popup action bar to render the account blockie followed by the editable label
  when one is available. The shortened address is now a fallback rather than additional visible text;
  the full address remains hover metadata and canonical request identity.
- Bumped the WebExtension manifest to `0.1.51` so Safari reloads the revised popup script.

### Why

- The label should replace the address as the readable account name without appearing before the
  account avatar or duplicating identity text in the constrained action bar.

### Verification

- `node --test Tests/JavaScript/popup.test.mjs` passed all 6 tests, including a regression proving the
  blockie precedes the label and the shortened address is absent when a label exists.
- `swift test` passed all 295 tests in 34 suites. `swift format lint --recursive Sources Tests`
  reported only the three pre-existing block-comment warnings in `SecurityWalletBackend.swift`.
- `node --check SafariExtension/Resources/popup.js`,
  `PrototypeDapp/node_modules/.bin/oxfmt --check SafariExtension/Resources/popup.js Tests/JavaScript/popup.test.mjs`,
  and `git diff --check` passed.
- `stupid-app build` succeeded, and `stupid-app run --simulator --udid <clean-simulator>` rebuilt,
  installed, and launched manifest `0.1.51`.
- A fresh prototype-dapp connect request rendered live in Safari with the blockie first, the edited
  label after it, no visible address text, and unchanged Reject/Connect actions. Test requests were
  rejected normally after inspection.

### Follow-Up

- Confirm the avatar-first label layout on a physical device.

## 2026-08-26 - Safari Popup Account Label Simulator Acceptance

### Summary

- Completed live Safari popup acceptance for the editable account label on a clean iOS simulator.
  A freshly edited label rendered in the active connect request's sticky action bar immediately
  before the blockie and shortened canonical address.
- Confirmed a longer label ellipsizes within the fixed popup width without displacing the Reject and
  Connect actions. The test request was rejected normally after inspection.

### Why

- The earlier verification covered native summary propagation and hermetic popup rendering but had
  not visually proved the installed WebExtension assets in Safari.

### Verification

- `stupid-app run --simulator --udid <clean-simulator>` rebuilt, installed, and launched the app with
  WebExtension manifest `0.1.50`.
- `npm run dev -- --host 0.0.0.0` served the local prototype dapp. Safari injected the provider, a
  fresh `eth_requestAccounts` request opened in the extension popup, and live inspection confirmed the
  edited label, blockie, shortened address, and decision actions rendered together.
- The preferred retained-state simulator could not be used for this visual check because it contains
  unsupported pre-binding-v2 request records from earlier rebuild development. Those records were not
  edited or deleted to force progress; acceptance continued on a clean simulator.

### Follow-Up

- Confirm the same label rendering and truncation behavior in a live Safari popup on a physical
  device.

## 2026-08-26 - Safari Popup Account Labels

### Summary

- Surfaced the editable account label in the Safari review popup. Native request summaries now resolve
  the current account label from the registry, the Safari handler serializes it as `accountLabel`, and
  the popup renders it in the sticky action bar ahead of the blockie and shortened address. An unknown
  account leaves the label absent and the bar unchanged.
- Bumped the WebExtension manifest to `0.1.50` for the popup JavaScript change.

### Why

- Account labels are non-authoritative display metadata, so showing them in the review surface helps
  the user recognize which account a request is bound to while the address remains the canonical
  identity.

### Verification

- `node --test Tests/JavaScript/*.test.mjs` passed all 21 tests, including a new regression proving the
  action bar renders the label and the shortened address together. `oxfmt`, `oxlint`, `node --check`,
  and manifest JSON validation passed.
- `swift test` passed all 295 tests in 34 suites, including a new summary regression that resolves the
  account's editable label. `swift format lint --recursive Sources Tests`
  reported only the three pre-existing block-comment warnings in `SecurityWalletBackend.swift`, and
  `git diff --check` passed.
- `stupid-app doctor` completed with zero failures and zero warnings; `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched manifest
  `0.1.50`; the app rendered the retained wallet home.

### Follow-Up

- Confirm the label rendering in a live Safari popup on a device.

## 2026-08-26 - Account Menu Row Blockie And Trailing Switch

### Summary

- Revised the home account-menu row to lead with a squircle account blockie beside the home account's
  editable label (falling back to the shortened address), followed by a small, muted trailing
  `arrow.left.arrow.right` switch symbol.
- This supersedes the earlier trailing-arrow-only and leading-arrow treatments; the row now reads like
  the other menu rows while keeping the blockie and a subtle trailing switch affordance.

### Why

- The blockie should stay the leading account identity, and a smaller, quieter trailing symbol avoids
  competing with the text while still signaling the switch action.

### Verification

- `swift format --in-place Sources/StupidWallet/ContentView.swift` completed; `git diff --check` passed.
- `swift test` passed all 294 tests in 34 suites. `swift format lint --recursive Sources Tests` reported
  only the three pre-existing block-comment warnings in `SecurityWalletBackend.swift`, and
  `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app.
  Live inspection confirmed the account-switch row leads with the squircle account blockie beside the
  home account label with a small muted trailing `arrow.left.arrow.right` symbol, and that selecting the
  row still opens the grouped Accounts picker. The app was returned to the home screen after acceptance.

### Follow-Up

- None.

## 2026-08-26 - Account Label Save Crash Fix

### Summary

- Fixed the Accounts picker crash when Done was pressed while an in-place wallet or account label
  field still owned keyboard focus. The picker now resigns all label fields and yields the main actor
  before saving labels or replacing the editable list hierarchy.
- Replaced edit-mode pencil indicators with dotted underlines on editable wallet and account labels.

### Why

- The crash report identified a UIKit collection-view first-responder assertion in
  `_resignOrRebaseFirstResponderViewWithIndexPathMapping`. Registry persistence had completed, but the
  observed registry refresh updated the SwiftUI list while its section-header text field remained the
  first responder.

### Verification

- `swift test` passed all 294 tests in 34 suites. `swift format lint --recursive Sources Tests`
  reported only the three pre-existing block-comment warnings in `SecurityWalletBackend.swift`, and
  `git diff --check` passed.
- `stupid-app doctor` completed with zero failures and zero warnings; `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app.
  Live reproduction edited a wallet section-header field and pressed Done while that field and keyboard
  remained active. The save succeeded twice, edit mode closed, the app process remained running, no new
  crash report appeared, and the restored label remained correct after app restart. A subsequent live
  inspection confirmed every unfocused pencil sits directly after its wallet/account label and only
  each wallet/account label uses the dotted editable-field treatment.

### Follow-Up

- Complete the existing Gate I account-deletion fault injection and physical-device acceptance.

## 2026-08-26 - Gate I Account Picker And Lifecycle Implementation

### Summary

- Advanced the wallet registry to schema 2 with strict persisted labels, account lifecycle, and
  retained seed identity. Schema 1 migrates through the existing projection-first journal in one
  revision with deterministic wallet/account labels; malformed schema-2 records fail closed.
- Added atomic wallet-group/account label edits and recoverable individual seed-account deletion.
  Deletion marks the registration inactive before terminalizing pending requests and removing grants,
  active/default mappings, and balance cache state. It preserves seed entropy, activity, account-zero
  identity, and the derivation high-water mark. Private-key and final-seed-account removal uses complete
  group deletion.
- Added picker Edit/Done mode using SwiftUI's native list edit state and standard red removal/Delete
  treatment. Wallet section headers and account labels edit in place with pencil indicators; Close is
  hidden during editing and destructive actions retain confirmation. Selection and derivation keep the
  sheet open. Named create/import flows return to the Accounts list and do not implicitly replace an
  existing home selection.
- Updated signer, connection, service, and containing-app account lookups so an account marked
  `.deleting` is not selectable, visible to a provider, or usable for protected operations.

### Why

- Labels are non-authoritative organization metadata, while account removal crosses several durable
  stores and therefore needs the same fail-closed, resumable lifecycle discipline as group deletion.
  Retaining seed identity and the derivation high-water mark prevents duplicate seed groups and index
  reuse after removing account zero or another derived registration.

### Verification

- `swift test` passed all 294 tests in 34 suites. New coverage verifies schema migration, strict
  schema-2 decoding, atomic trimmed label edits, final-seed-account rejection, pending/connection/cache
  cleanup, retained seed identity, and monotonic derivation after account removal.
- `swift format lint --recursive Sources Tests` reported only the three pre-existing block-comment
  warnings in `SecurityWalletBackend.swift`; `git diff --check` passed.
- `stupid-app doctor` completed with zero failures and zero warnings. `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app.
  Live inspection confirmed Close disappears in edit mode, wallet section headers and account labels
  are directly editable with pencil indicators, native red minus controls reveal the standard trailing
  Delete action, selection does not dismiss, and additive import requires a wallet name. The app was
  returned to its home screen after acceptance.

### Follow-Up

- Add deterministic fault injection across every individual account-deletion phase, including pending
  marker reconciliation, connection cleanup, cache removal, and final registration removal.
- Complete physical-device acceptance for protected derivation/removal, relaunch recovery, label
  persistence, and additive picker navigation before closing Gate I.

## 2026-08-26 - Account Picker Editing Scope

### Summary

- Approved a follow-up multi-account gate for editable wallet-group and account labels, with a
  top-right Edit/Done mode in the containing-app Accounts sheet.
- Changed home selection and derivation UX so the Accounts sheet remains open. Named create/import
  flows return to the Accounts list instead of dismissing the sheet or implicitly changing home.
- Approved individual seed-account registration deletion. It preserves the seed, retained activity,
  and monotonic derivation high-water mark while recoverably removing pending authority, grants,
  active/default mappings, and the account balance cache. A removed derivation index is never reused;
  a retained account-zero seed identity prevents duplicate group import after account-zero removal.
- Kept complete-group deletion for a private-key account and for the final account in a seed group.
  Labels remain display metadata and never enter signing, connection, migration, or canonical request
  identity.

### Why

- The account picker should support ongoing organization rather than acting only as a dismissing
  selector. Seed-derived keys cannot be erased independently from retained entropy, so account removal
  is explicitly registry removal with durable cleanup rather than a false key-deletion claim.

### Verification

- Reconciled the new behavior with the current registry, group lifecycle, connection cleanup, pending
  request, home-selection, and picker navigation design in the maintained handover and multi-account
  plan.
- Documentation-only scope update; no application behavior or tests changed.

### Follow-Up

- Implement Gate I with registry-schema migration, fault-injected account-deletion recovery, UI tests,
  the normal Swift verification ladder, and simulator reinstall/launch.

## 2026-08-26 - Gate H Cross-Profile And Device-Lock Acceptance

### Summary

- Installed and launched the latest development-signed app and nested Safari extension on the
  physical iPhone while preserving the existing multi-account wallet state.
- Completed exact-origin Safari profile isolation with Personal and a disposable second profile.
  Each profile retained a different active account, and switching profiles did not change the other
  profile's provider account.
- Queued a protected signing request in the disposable profile. Its page-menu badge and popup request
  were absent from Personal and remained available only in the requesting profile.
- Left a fresh protected signing request pending through a device auto-lock interval. No result was
  released while locked; the same review recovered after reconnection and rejected normally.
- Disconnected both test grants and deleted the disposable Safari profile after acceptance. Gate H is
  complete.

### Investigation

- The first post-install page reload retained a stale Safari extension context: the dapp had no
  provider and native showed no pending request even though the extension remained enabled for both
  profiles. Force-quitting and relaunching Safari loaded the newly installed content script and
  background worker; the same request then queued normally.
- A direct libimobiledevice sleep attempt could not see the CoreDevice-only network pairing. The
  accepted lock check instead closed Mirroring for the configured auto-lock interval and reopened it
  while the fresh canonical request was pending.

### Verification

- `stupid-app doctor` completed with zero failures and zero warnings.
- The initial sandboxed `stupid-app build` could not write SwiftPM/Clang caches outside the workspace;
  the unrestricted retry succeeded.
- `stupid-app run --network --udid <device> --sudo /usr/bin/sudo` rebuilt, signed, packaged, installed,
  and launched the current app and nested extension on the physical iPhone.
- Physical Safari proved per-profile account/grant persistence, cross-profile badge and pending-popup
  isolation, lock-without-completion, post-lock recovery, and normal rejection. No secret, complete
  address, request identifier, signature, device identifier, or profile identifier is recorded here.

### Follow-Up

- Repeat `SFExtensionProfileKey` acceptance on every other supported iOS version before treating the
  tested runtime behavior as universal.
- Broader backup reveal timeout/screen-capture and passcode-fallback checks remain release hardening;
  they are not multi-account Gate H blockers.

## 2026-08-26 - Account Switch Menu Icon

### Summary

- Replaced the main screen account submenu row's repeated blockie with a trailing
  `arrow.left.arrow.right` symbol. The toolbar button retains the selected account blockie, and the
  menu uses an anchored SwiftUI popover so the switch icon can occupy the trailing edge.

### Why

- `UIAction` always rendered its image in the leading slot on the supported iOS runtime. An anchored
  popover preserves the compact menu interaction while allowing the directional symbol to be aligned
  at the requested trailing edge.

### Verification

- `swift format` and `swift format lint` passed for `ContentView.swift`; `git diff --check` passed.
- `swift test` passed all 289 tests in 34 suites.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app.
  Live inspection confirmed the switch symbol occupies the account row's trailing edge, and selecting
  that row dismissed the popover and opened the grouped Accounts sheet.
- `stupid-app run --network --udid <paired-device> --sudo /usr/bin/sudo` built, signed, packaged,
  installed, and launched the app and nested Safari extension on the paired iPhone.

### Follow-Up

- None.

## 2026-08-26 - Prototype Result-State Borders

### Summary

- Removed the filled backgrounds from the prototype dapp's result messages. Success and failure are
  now distinguished by green and red borders while retaining the current page background.

### Verification

- `bun run build` passed for `PrototypeDapp`.

### Follow-Up

- None.

## 2026-08-26 - Mac Safari Multi-Account Acceptance

### Summary

- Completed the Apple Silicon Mac portion of multi-account Gate H using the production-identity
  TestFlight app, the tracked Xcode compatibility project, and Safari Technology Preview.
- Regenerated the tracked XcodeGen project so current multi-account Swift sources belong to the Mac
  targets. Upgraded a real disposable Dawn installation in place, verified registry adoption without
  setup fallback or identity replacement, then added a separate seed group and derived account.
- Fixed the Safari popup account picker so all grouped accounts remain reachable inside the fixed
  viewport without wheel input falling through to the dapp. Manifest version is now `0.1.49` and the
  Mac compatibility build number is 7.
- Fixed a provider completion race: a status poll arriving while approval owns the request claim now
  remains pending after profile/binding validation instead of reporting the request missing. Added a
  deterministic regression test for that lock overlap.
- Added an `eth_blockNumber` action to the local prototype dapp for explicit generic-passthrough
  acceptance.

### Why

- TestFlight can replace the production PlugInKit registration and leave multiple Safari rows, so
  visible version labels and exact appex paths must be reconciled before runtime conclusions.
- The popup must own its account-list scroll region on Mac, and durable provider polling must
  distinguish a temporarily claimed record from a genuinely absent record.

### Verification

- Safari Technology Preview exposed only the current extension after stale TestFlight/local
  registrations were removed. EIP-6963 discovery, grouped account rendering and rebind, connection
  completion, rejection and badge clearing, same-origin bootstrap, and generic `eth_blockNumber`
  passthrough succeeded without Mac-specific web code.
- Native protected signing produced a consumed 65-byte signature. Independent recovery with
  `cast wallet verify` matched the persisted request account. No seed phrase, private key, complete
  address, request identifier, or signature is recorded here.
- `swift test` passed 289 tests, including the new decision-claim status regression.
- `node --test Tests/JavaScript/*.test.mjs` passed 20 tests, including the popup overflow check.
- `bun run build` passed for `PrototypeDapp`.
- `stupid-app doctor` completed with zero failures and zero warnings; `stupid-app build` produced the
  arm64 iOS debug app.
- `xcodegen generate --spec Mac/project.yml` regenerated the tracked compatibility project, and
  `xcodebuild -project Mac/StupidWalletMac.xcodeproj -scheme StupidWallet -destination
  'platform=macOS,arch=arm64' -derivedDataPath /tmp/StupidWalletMacDerivedData build` succeeded with
  only the existing orientation and launch-configuration warnings.
- Safari's temporary “Press Tab to highlight each item on a webpage” setting was restored to its
  original disabled value, and the temporary diagnostic log was removed.

### Follow-Up

- Gate H now retains only cross-profile and device-lock acceptance. Mac transaction broadcast and a
  network receipt remain separate transaction-release evidence, not a multi-account Gate H blocker.

## 2026-08-26 - Gate B Physical Seed And Account-Lifecycle Acceptance

### Summary

- Completed Gate B physical-iPhone acceptance through iPhone Mirroring plus on-device Face ID. The
  containing app canceled a generated backup before registration, derived the next monotonic account
  from an existing protected seed group, exported that derived account's private key, and cleared the
  reveal on navigation without retaining secret material in project documentation.
- Connected a separate Safari origin through the popup's grouped account picker, rebound the plain
  connect request from the private-key proposal to the derived seed account, approved it, and completed
  a canonical `personal_sign` request with Safari foregrounded. Mirroring alone could not satisfy the
  protected release; the request completed only after Face ID on the physical phone.
- Permanently deleted the seed group after explicit owner confirmation. All three derived accounts
  disappeared, the seed-backed Safari origin became disconnected on return, and the independent
  private-key group remained registered and became the surviving home account.
- Imported a public, never-funded BIP-39 test vector through the physical app. On-device authentication
  completed protected storage and account-zero derivation, and the new seed group appeared alongside
  the retained private-key group. No phrase, private key, full address, or device identifier is recorded
  here.
- Recorded the reusable iPhone Mirroring/physical Face ID boundary in the wallet debugging skill.

### Why

- Hermetic and simulator coverage cannot prove the physical keychain access-control boundary, actual
  Face ID behavior while Safari remains foregrounded, or complete cleanup across the app/extension
  shared state. These checks close Gate B without weakening the native approval or one-time pending
  request protocol.

### Verification

- Physical UI inspection proved generated-backup cancellation left no partial group; derivation added
  exactly the next account; seed-derived export transitioned only after protected release and cleared
  on navigation; and deletion removed the complete seed group while retaining the other group.
- Physical Safari displayed the canonical connect card for a distinct origin, listed the private-key
  group plus all seed accounts, rebound to the selected seed account, committed the connection, and
  displayed that account as active. A subsequent canonical message-signing request completed after
  on-device Face ID while Safari stayed foregrounded.
- Returning to the seed-connected origin after deletion showed no connected account. A diagnostic
  reconnect request proposed the surviving private-key account and was rejected without changing the
  connection default.
- `stupid-app --version` reported 0.0.8 with Swift 6.2.1 before device acceptance. No source, package,
  entitlement, or project-configuration change was required.
- `git diff --check` passed for the resulting documentation and debugging-skill updates.

### Follow-Up

- Gate H still requires cross-profile and device-lock acceptance plus the Mac compatibility Safari
  account model. Focused backup timeout/screen-capture checks also remain release hardening work.

## 2026-08-26 - Gate G Provider Account Lifecycle

### Summary

- Added provider-owned account state initialized from native `visibleAccounts`. Connect,
  `eth_accounts`, and disconnect responses update that state directly, while duplicate snapshots are
  suppressed so `accountsChanged` fires only for an actual one-account-or-empty transition.
- Added a sender-scoped account bootstrap route and payload-free same-origin tab refresh after
  successful connect or disconnect. Tabs for another top-level origin receive no refresh; each
  receiver resolves its own native snapshot under Safari's authoritative profile context.
- Added bridge refresh on initial injection, `pageshow`, window focus, and visible
  `visibilitychange`. No interval polling was added. WebExtension manifest `0.1.48` carries the new
  provider, bridge, and worker resources.
- Fixed physical-device injection on LAN-hosted HTTP fixtures. Safari does not expose
  secure-context-only `crypto.randomUUID` there, so provider initialization now generates the same
  RFC 4122 v4 session identity from `crypto.getRandomValues` when necessary.

### Why

- The containing app cannot dispatch directly into iOS Safari after account removal. Refreshing one
  atomic native snapshot on proven page lifecycle signals converges provider state without leaking
  another origin's account or running a permanent poller.

### Verification

- `node --test Tests/JavaScript/*.test.mjs` passed all 19 tests. New coverage proves provider
  deduplication, connect/disconnect transitions, native bootstrap, same-origin versus cross-origin tab
  delivery, return-to-page lifecycle refresh, and provider injection without `crypto.randomUUID`.
  Oxc formatting/linting, JavaScript syntax checks, manifest JSON validation, and `git diff --check`
  passed.
- `swift test` passed all 288 tests in 34 suites. `stupid-app 0.0.8 doctor` completed with zero failures
  and warnings, `stupid-app build` succeeded, and `stupid-app run --simulator --udid
  <preferred-simulator>` installed and launched; the final manifest `0.1.48` was installed and launched
  on both the preferred simulator and the physical iPhone over Wi-Fi.
- Live simulator Safari bootstrapped an existing connection after extension relaunch. Disconnecting
  that exact account/site grant from the containing app and returning to the existing Safari page
  changed the dapp to disconnected immediately without a reload, proving focus/visibility lifecycle
  refresh and showing that polling is unnecessary.
- Wi-Fi installation and launch of manifest `0.1.48` succeeded on the physical iPhone. The first LAN
  fixture attempt reproduced provider-not-found despite enabled website access; the insecure-origin
  UUID regression above fixed it. After reinstall and reload, Connect opened the canonical wallet
  request normally.
- Physical Safari acceptance passed: approving Connect in one of two same-origin tabs updated the
  other tab without reload; containing-app Connected Apps revocation disconnected the existing page
  immediately on return; force-quitting and reopening Safari restored the retained connected account
  without approval; and changing only the containing-app home account left the dapp's active account
  unchanged.
- A final reconnect attempt was not used as acceptance evidence: repeated test taps created separate
  deliberate pending calls, and the opened popup instance did not list them. The canonical records
  were not edited or deleted and were left to expire under normal policy; Gate F's successful
  simulator connection proof and the later physical `0.1.48` connection both provide current
  connect-approval evidence.

### Follow-Up

- Gate H retains physical-device and Mac Safari multi-account acceptance, including concrete
  cross-profile event isolation. Gate B physical protected-seed acceptance also remains open.

## 2026-08-26 - Gate F Revisioned Connect Account Selection

### Summary

- Added grouped public account summaries and a sticky popup account picker for the active plain-connect
  request. The picker lists only available existing registry accounts and routes both direct-native and
  background-fallback selection through revisioned native messages.
- Added claimed connect rebinding that preserves page intent and retry identity while replacing the
  selected account, account-inclusive binding digest, and request revision. Approve and reject now
  require the popup's reviewed revision, so stale decisions fail closed.
- Made connect completion recoverable: one connection-state revision writes the exact grant, active
  origin/profile account, future connection default, and `ConnectCommit` before pending consumption.
  Status, later decisions, and group deletion reconcile a valid marker to the committed result and
  preserve conflicts for fail-closed diagnosis.
- Changed retained provider retry identity to cover terminal records and separated its scan from
  explicit request transitions. Unsupported pre-v2 bindings are not decoded as retry inputs, while an
  explicit decision for a decodable unsupported record still fails as a binding mismatch. WebExtension
  manifest `0.1.45` carries the popup and worker changes.

### Why

- Popup account choice must not create partial connection authority or let another stale popup approve
  a different account. A durable marker is required because connection state and pending files cannot
  be committed atomically together.
- Retained unsupported rebuild records are outside migration scope and must not block a new Gate F
  connect, but hiding them from explicit request-ID handling would incorrectly turn a binding conflict
  into a not-found result.

### Verification

- `swift test` passed all 288 tests in 34 suites, including revision races, stale decisions, marker
  recovery/conflicts, deletion reconciliation, terminal polling after account removal, and unsupported
  retry-record isolation.
- `node --test Tests/JavaScript/*.test.mjs` passed all 14 tests. Oxc formatting/linting, JavaScript
  syntax checks, manifest JSON validation, and `git diff --check` passed.
- `swift format lint --recursive Sources Tests` reported only the three pre-existing block-comment
  warnings in `SecurityWalletBackend.swift`.
- `stupid-app 0.0.8 doctor` completed with zero failures and warnings, `stupid-app build` succeeded, and
  `stupid-app run --simulator --udid <preferred-simulator>` installed and launched manifest `0.1.45`.
- Live simulator Safari acceptance prepared a connect request despite retained unsupported pre-v2
  records, rendered the sticky account button, listed grouped private-key and seed accounts with no
  creation controls, rebound to a different seed account, rerendered the selected account, approved,
  and returned that account to the dapp.

### Follow-Up

- Implement Gate G's origin/profile-scoped provider account state and `accountsChanged` lifecycle.
- Gate B physical protected-seed acceptance and Gate H physical/Mac multi-account Safari acceptance
  remain separate.

## 2026-08-26 - Gate E Account-Specific Safari Policy

### Summary

- Replaced Safari's separate home-account and grant reads with one native `visibleAccounts` operation
  backed by a validated registry/connection snapshot. `eth_accounts` and existing plain-connect
  short-circuiting now expose only the active account for the authoritative origin/profile.
- Injected the registry-backed account resolver into production `WalletService`. Every non-connect
  wallet-owned prepare resolves the active origin/profile account, validates standard personal-sign,
  typed-data, transaction, and batch account fields, and persists that account in binding version 2.
- Approval now re-resolves the active account, rejects disconnect or active-account replacement, and
  selects the protected private-key or seed-derived signer from the persisted request account. SIWE and
  all other non-connect records remain immutable rather than following home/default/active changes.
- Kept one deterministic creation-time-plus-UUID queue across accounts. Added recovered-signer tests
  for two connected accounts, mismatch and active-replacement regressions, SIWE immutability coverage,
  atomic visible-account coverage, and a JavaScript regression proving `eth_accounts` makes one native
  account-state request. WebExtension manifest `0.1.44` carries the worker change.

### Why

- The home-selected account is containing-app state, not dapp authority. Resolving account and grant in
  separate calls could combine different snapshots, and retaining one home signer could sign a request
  for the wrong connected account after a home or active-account change.

### Verification

- `swift test` passed all 276 tests in 34 suites. Focused Gate E coverage proves two account-specific
  requests coexist in the global queue and each signature recovers to its persisted account; mismatched
  standard account fields fail before persistence; and active-account replacement terminalizes ordinary
  signing and SIWE requests.
- `node --test Tests/JavaScript/*.test.mjs` passed all 12 tests. Oxc formatting/linting, `node --check`,
  manifest JSON validation, and `git diff --check` passed.
- `swift format lint --recursive Sources Tests` reported only the three pre-existing block-comment
  warnings in `SecurityWalletBackend.swift`.
- `stupid-app 0.0.8 doctor` completed with zero failures and warnings, `stupid-app build` succeeded, and
  `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app and
  extension resources. Accessibility inspection confirmed the retained wallet home rendered.

### Follow-Up

- Implement Gate F's revisioned popup connect-account picker and recoverable connect commit before
  changing the future connection default. Gate G provider account events and Gate H physical/Mac
  multi-account Safari acceptance remain separate.

## 2026-08-26 - Gate D Containing-App Account UX

### Summary

- Added a grouped account picker opened from the home account-menu address. It selects existing
  accounts, derives the next account only for seed groups, and links to additive seed/private-key
  wallet flows without exposing creation or key operations to Safari.
- Replaced containing-app singleton provisioning with registry-backed group operations. New wallet
  creation now generates a BIP-39 phrase, requires explicit backup confirmation before registration,
  clears the visible phrase on cancellation/backgrounding/completion, and stores protected entropy
  rather than an address-keyed child key.
- Added journaled home-account selection with protected-source availability validation. Selection
  updates only registry/home state and the fail-closed downgrade projection; it does not mutate the
  connection default, grants, or active provider accounts.
- Made account-scoped destinations stable across selection changes. Balance, Activity, Connected Apps,
  Settings, EIP-7702 authorizations, group-aware forgetting, and private-key export now resolve the
  selected home account, including seed-derived accounts through `WalletAccountResolver`.

### Why

- Gate D makes the existing multi-account registry usable without weakening the separation between
  containing-app home state and Safari authorization state. Generated wallets must remain seed-backed
  so sibling derivation does not depend on persisted child keys.

### Verification

- `swift test` passed all 271 tests in 34 suites. New manager coverage proves persisted home selection,
  fail-closed seed/private-key compatibility projection changes, unavailable-source rejection, and
  unchanged connection authority.
- `node --test Tests/JavaScript/*.test.mjs` passed all 11 tests. `stupid-app doctor` completed with zero
  failures and warnings, and `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app.
  Accessibility-driven acceptance created a generated seed wallet after confirmation, derived its next
  account, switched between private-key and seed accounts, proved selection persisted after relaunch,
  observed empty account-scoped Activity and Connected Apps for the new account, confirmed seed-group
  `Forget Wallet` wording, and successfully exercised seed-derived private-key reveal without recording
  secret material.
- The simulator accessibility audit reported no critical issues; its seven warnings are missing-trait
  warnings on the current Settings hierarchy.

### Follow-Up

- Complete Gate B's physical-device protected-seed/signing/export/deletion acceptance.
- Proceed to Gate E account-specific Safari request policy. Gate F popup connect selection and Gate G
  provider account events remain intentionally separate.

## 2026-08-26 - Gate C Account-Scoped Connections And Activity

### Summary

- Completed the Gate C runtime transition to account-scoped connection authority. Authorization reads
  now validate registry membership while holding registry then connection locks; multiple accounts can
  retain grants for one origin/profile while active and default selections remain independent.
- Split provider disconnect from exact connected-app-row deletion. Provider disconnect removes the
  effective same-account hostname fallback as well as its exact grant, while exact-row deletion retains
  separately persisted hostname grants. The JavaScript route now propagates native structured failures
  instead of resolving failed durable revocation as success. WebExtension manifest `0.1.43` carries the
  corrected worker.
- Routed containing-app Forget Account through recoverable group deletion and scoped app activity,
  connected-app details, authorization reads, and cleanup to the selected account.
- Serialized activity migration with `BEGIN IMMEDIATE`, retained Dawn versions 1/2 and shipped rebuild
  versions 3/4/6/7/8/9, and made unknown or malformed schemas fail before mutation. Validation now
  covers exact canonical columns, type/nullability/primary-key shape, app foreign keys, signature
  uniqueness by version, and the complete current-version index set.
- Added deterministic coverage for every shipped activity schema, near-valid malformed current schemas,
  provider disconnect envelopes, and a real child-process grant update retained by the next mutation.
  Recorded the native-envelope failure pattern in the wallet debugging skill.

### Why

- Gate C requires account identity to remain consistent across registry, connection, activity, deletion,
  and provider boundaries. Silent schema repair or a false-success disconnect could expose stale account
  authority even when the UI or dapp believed it had been removed.

### Verification

- `swift test` passed all 269 tests in 34 suites. The focused `ActivityStoreTests` run passed 12 tests,
  including eight historical-version migration cases and four malformed-version-9 cases.
- `node --test Tests/JavaScript/*.test.mjs` passed all 11 tests. `oxfmt`, `oxlint`, and `node --check`
  passed for the changed extension JavaScript and manifest.
- `swift format lint --recursive Sources Tests` reported only the three pre-existing block-comment
  warnings in `SecurityWalletBackend.swift`; `git diff --check` passed.
- `stupid-app 0.0.8 doctor` completed with zero failures and warnings. `stupid-app build` succeeded,
  and `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app
  and extension resources. Accessibility inspection confirmed the retained wallet home rendered.

### Follow-Up

- Complete Gate B's physical protected-seed/signing/deletion acceptance, then proceed to Gate D. Gate E
  account-specific Safari request policy, Gate F connect account selection, and Gate G provider account
  lifecycle remain intentionally separate.

## 2026-08-25 - Private-Key Reveal Lifecycle Fix

### Summary

- Changed private-key reveal clearing to react to the SwiftUI `.background` scene phase rather than
  every phase other than `.active`. Navigation away and the 60-second timeout still clear the value.
- Recorded the LocalAuthentication scene-phase behavior in the wallet debugging skill.

### Why

- On a physical iPhone, the system user-presence prompt temporarily moved the app to `.inactive`.
  Authentication succeeded and the key briefly rendered, but the broad lifecycle handler immediately
  erased it and restored the Reveal button.

### Verification

- `swift test` passed all 256 tests in 34 suites. `stupid-app doctor` completed with zero failures and
  warnings, and `git diff --check` passed.
- `stupid-app run --usb --udid <connected-device> --sudo /usr/bin/sudo` rebuilt, signed, installed,
  and launched the app and nested extension on the connected iPhone. Physical-device verification
  confirmed the key remains visible after authentication, while navigation away and actual app
  backgrounding still clear it.

### Follow-Up

- None.

## 2026-08-25 - Gate B Bootstrap, Signing, And Deletion

### Summary

- Added idempotent empty-install bootstrap under the registry-adoption claim. A fresh installation now
  persists an empty complete registry and revision-zero connection state while keeping the compatibility
  projection absent. Current-rebuild registration remains an unsupported exclusion signal and is not
  adopted.
- Added `WalletAccountResolver` and registry-backed signers. Private-key groups load their address-keyed
  item; seed groups load one protected entropy item and derive the registered child only in memory under
  the group lifecycle claim. Signing and private-key export revalidate active membership and the derived
  address, then clear transient buffers. Safari home-account signing and Settings export now use this
  resolver.
- Added recoverable group deletion. The registry first commits `.deleting` and a deterministic surviving
  home selection through the projection journal. Cleanup then terminalizes matching pending requests,
  deletes and verifies absence of the protected source, removes matching connection grants/active state,
  repairs the connection default, removes account caches and exact migration material, and finally
  removes the group. Adoption resumes retained `.deleting` groups before publishing ready state.
- Future connect-commit markers are deliberately preserved and make deletion fail loudly. Their
  reconcile-to-consumed protocol remains coupled to Gate F, before runtime code can create markers.

### Why

- Empty authority must exist before the first seed group can register without reviving unsupported
  singleton state. Protected operations and deletion must share one cross-process group claim so a
  signature already holding the claim may finish, while no operation beginning after `.deleting`
  commits can release the removed group's secret.

### Verification

- `swift test` passed all 256 tests in 34 suites. New coverage proves interruption-safe empty bootstrap
  at every existing persistence fault point, seed account-one sign/recover and export from one entropy
  item without child-key persistence, private-key-group derivation rejection, complete account-state
  cleanup, and recovery after secret deletion fails with the group already marked `.deleting`.
- `swift format lint --recursive Sources Tests` reported only the three pre-existing block-comment
  warnings in `SecurityWalletBackend.swift`. `git diff --check` passed before this documentation update.
- `stupid-app 0.0.8` doctor completed with zero failures and warnings, and `stupid-app build` succeeded
  against the iOS 26.1 SDK.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched on the
  preferred iOS 26.3 simulator. Accessibility inspection confirmed the retained wallet home screen
  rendered after launch.
- `stupid-app run --usb --udid <connected-device> --sudo /usr/bin/sudo` rebuilt, development-signed,
  installed, and launched the containing app and nested Safari extension on the connected iPhone. The
  first unprivileged attempt installed successfully but could not create the CoreDevice TUN needed for
  launch. This proves current artifact installation and launch, not the remaining seed-keychain flows.

### Follow-Up

- Complete Gate B on a physical device by proving protected seed creation/import, derivation,
  seed-backed signing and export, authentication cancellation/device-lock behavior, and complete group
  deletion.
- Gate D must replace the singleton setup/forget UI with generated-seed backup confirmation and group
  operations. Gate F must reconcile connect markers during deletion before enabling marker writes.

## 2026-08-25 - Gate B Seed And Derivation Foundation

### Summary

- Began Gate B with canonical BIP-39 entropy generation and entropy/mnemonic round trips for every
  supported English word count. Generalized BIP-32 derivation from account zero to
  `m/44'/60'/0'/0/{index}` and return the actual valid index when an invalid child must be skipped.
- Added `KeychainSeedStore`, storing one entropy item per lowercase wallet-group UUID under the
  dedicated seed service with user-presence access control, ThisDeviceOnly accessibility, a fresh
  authentication context per release, a noninteractive existence probe, and no child-key persistence.
- Added suspension-safe group lifecycle coordination through synchronous `NSFileCoordinator` claims.
  This avoids retaining an App Group `flock` while a containing app may be suspended.
- Added `WalletGroupManager` operations that import verified seed and private-key groups into an
  already complete registry and derive the next seed account under the group claim. Registration
  rejects duplicate addresses, advances indexes monotonically, preserves home selection, and removes
  a newly inserted secret when authenticated verification fails before registration.
- Extended registry readiness validation so every active seed group must have its exact protected
  entropy item, just as each active private-key group must have its address-keyed item.
- Kept these APIs out of the current singleton setup and Safari paths. Fresh-install bootstrap,
  seed-backed signing/export, recoverable group deletion, and account UI remain separate work.

### Why

- Seed provenance and serialized derivation must exist before account UI or Safari account selection
  can safely expose additional accounts. Persisting only account-zero child keys would make sibling
  derivation impossible and violate the approved one-entropy-item model.
- Secret-bearing derivation may span interactive authentication, so it needs the same suspension-safe
  coordination lesson proven during Gate A rather than a long-lived App Group advisory lock.

### Verification

- `swift test --filter SeedPhraseTests` passed 6 tests, including independent Hardhat account-zero and
  account-one vectors, all supported entropy sizes, generation, checksum, vocabulary, and boundary
  rejection.
- `swift test --filter WalletGroupManagerTests` passed 6 tests covering seed/private-key registration,
  duplicate seed rejection, authenticated rollback, account-one derivation, no child-key persistence,
  and concurrent monotonic allocation of indexes one and two.
- The seed-source readiness regression proves an active seed group fails closed without its exact
  entropy item and becomes ready when that group ID is present.
- `swift test` passed all 252 tests in 34 suites.
- `swift format lint --recursive Sources Tests` reported only the three pre-existing block-comment
  warnings in `SecurityWalletBackend.swift`. `git diff --check` passed.
- `stupid-app 0.0.8` doctor completed with zero failures and warnings, and `stupid-app build` succeeded
  against the iOS 26.1 SDK.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app on
  the preferred iOS 26.3 simulator.

### Follow-Up

- Add fresh-install registry and connection-state bootstrap so generated seed creation can become the
  default setup path only after backup confirmation.
- Add seed-backed signer and private-key export resolution under the group lifecycle claim, verifying
  the derived address against the registry before use.
- Implement and fault-test resumable `.deleting` cleanup before declaring Gate B complete, then prove
  seed entropy protection and derivation on a physical device.

## 2026-08-25 - Shared Call Detail Tables

### Summary

- Extracted the popup's bordered request-detail table into one reusable renderer.
- Changed each `wallet_sendCalls` call from a filled card to the same detail-table presentation used
  by `eth_sendTransaction`, retaining optional Value and Data rows and expandable calldata.
- Removed the obsolete batch-card styles and bumped the WebExtension manifest to `0.1.42`.

### Why

- Single transactions and atomic calls should present the same canonical call fields with one visual
  language and one DOM implementation.

### Verification

- Extension `oxfmt`, `oxlint`, `node --check`, manifest JSON validation, and `git diff --check`
  passed. `node --test Tests/JavaScript/*.test.mjs` passed all 10 tests, including two batch calls
  rendered through the shared bordered detail table with omitted zero/empty fields.
- `swift test` passed all 181 tests in 28 suites.
- `stupid-app doctor` completed with zero failures and warnings, and `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app
  and extension resources with manifest `0.1.42`.
- `stupid-app run --network --udid <paired-device> --sudo /usr/bin/sudo` assembled, signed,
  packaged, installed, and launched the app and nested Safari extension on the paired iPhone.

### Follow-Up

- Confirm the shared table layout in a live multi-call Safari popup.

## 2026-08-25 - Compatible Request Blockies

### Summary

- Replaced the popup's approximate identicon generator with the exact `blo` 2.0 Ethereum blockies
  algorithm: lowercase seed hashing, signed-shift xorshift PRNG, `2^31` random scale, upstream
  random-call order, background/main/spot palette mapping, and mirrored 4x8 source pixels.
- Kept the project-owned DOM renderer and squircle clipping rather than adding a runtime package.
- Rendered exact address values in generic request-detail tables as block containers, removing the
  same inline baseline padding previously corrected in atomic-call cards.
- Pinned upstream commit `bb15b6309bb5903601adab83d049c53a5a6852d2`, provenance, adaptation,
  copyright, and complete MIT terms in `THIRD_PARTY_NOTICES.md`.
- Bumped the WebExtension manifest to `0.1.41`.

### Why

- The previous popup implementation used the wrong shift semantics, random scale, and palette order,
  so its output did not match standard Ethereum blockies or the referenced `blo` implementation.

### Verification

- Added a full deterministic palette and 64-pixel vector for a fixed address, plus a rendered
  `eth_sendTransaction` To-address regression. `node --test Tests/JavaScript/*.test.mjs` passed all
  10 tests.
- Extension `oxfmt`, `oxlint`, `node --check`, manifest JSON validation, and `git diff --check`
  passed.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  manifest `0.1.41`.
- `stupid-app doctor` completed with zero failures and warnings.
- `stupid-app run --network --udid <paired-device> --sudo /usr/bin/sudo` assembled, signed,
  packaged, installed, and launched the app and nested Safari extension on the paired iPhone.
- Live Safari inspection confirmed the corrected blockie in a transaction To row and sticky footer
  without the prior address baseline padding. The transaction was left unapproved.

### Follow-Up

- Recheck the same deterministic address against the referenced `blo` SVG in Mac Safari before
  release.

## 2026-08-25 - Home Account Squircle

### Summary

- Changed the top-trailing 28-point account-menu blockie button and its generated icon clip from a
  circle to an 8-point continuous-corner squircle, matching request-preview blockies.

### Why

- Address identity should use one consistent shape across the home screen and Safari confirmations.

### Verification

- `swift format --in-place Sources/StupidWallet/ContentView.swift` completed, `git diff --check`
  passed, and `swift test` passed all 181 tests in 28 suites.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app.
  Simulator inspection confirmed the top-right account blockie is a squircle without clipping.

### Follow-Up

- None.

## 2026-08-25 - Labeled Call Fields

### Summary

- Matched the sticky signing-account text to the action buttons' 14-point text and retained centered
  vertical alignment across the account, Reject, and primary action.
- Added compact uppercase To, Value, and Data headings to every atomic-call card. The fields stack
  vertically at full width, including zero values and empty `0x` calldata.
- Removed the address row's inline-baseline line box so To-to-address spacing matches the compact
  Value and Data label/value rhythm.
- Restored the original 3-point spacing between every field label and value after correcting the
  address baseline, and changed popup blockies from circles to 18-point squircles.
- Increased spacing between call fields, omitted zero Value and empty `0x` Data fields, and removed
  the sticky account's remaining inline baseline box so it centers with both action buttons.
- Shortened the batch introduction to "Review the calls that will execute." and bumped the
  WebExtension manifest to `0.1.39`.

### Why

- The signing account and actions are one authorization bar, and call fields need explicit,
  consistently spaced labels without a side-aligned Value column.

### Verification

- Extension `oxfmt`, `oxlint`, `node --check`, manifest JSON validation, and `git diff --check`
  passed. `node --test Tests/JavaScript/*.test.mjs` passed all 10 tests, including ordered To,
  Value, and Data labels across two calls and account placement inside the action bar.
- `swift test` passed all 181 tests in 28 suites before the CSS-only baseline correction.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the
  request-review resources through manifest `0.1.39`.
- `stupid-app doctor` completed with zero failures and warnings.
- Live Safari inspection confirmed vertically stacked non-empty call fields with even label and
  inter-field spacing, squircle blockies, omitted zero values, and the account text centered on the
  same vertical coordinate as both sticky action buttons. The two-call request was left unapproved.

### Follow-Up

- Recheck the labeled call cards at the Mac Safari popup width before release.

## 2026-08-25 - Multi-Call Card And Action Bar Polish

### Summary

- Reduced atomic-call card vertical padding from 12 to 8 points while preserving 12-point
  horizontal alignment.
- Moved the non-connect signing account out of the scrolling request body and into the sticky action
  bar, where its blockie and shortened address sit to the left of Reject and the primary action.
- Changed the prototype `wallet_sendCalls` action and native/popup regressions to use two distinct
  calls. The second prototype call includes long calldata so the real popup exercises three-line
  clamping and expansion.
- Bumped the WebExtension manifest to `0.1.32`.

### Why

- Single-line call cards had excess vertical space, the authorizing account should remain visible
  with the approval controls, and multi-call layout needed real Safari verification rather than
  relying on a one-call fixture.

### Verification

- `bunx oxfmt --write <changed JavaScript, TypeScript, CSS, and manifest files>`, extension and
  prototype `oxlint`, `node --check SafariExtension/Resources/popup.js`, and `git diff --check`
  passed. `node --test Tests/JavaScript/*.test.mjs` passed all 10 tests.
- `swift test` passed all 181 tests in 28 suites. The EIP-5792 service fixture now summarizes and
  estimates a two-call batch.
- `bun run build` passed for `PrototypeDapp`. `stupid-app run --simulator --udid
  <preferred-simulator>` rebuilt, installed, and launched manifest `0.1.32`.
- `stupid-app doctor` completed with zero failures and warnings.
- A live Safari request displayed `Details (2 calls)` with two compact cards and distinct address
  blockies. Long calldata rendered as three lines with an ellipsis and expanded to its full wrapped
  content when selected. The signing account remained visible in the sticky action bar while the
  details scrolled. The request was left unapproved.

### Follow-Up

- Recheck the same compact card and action-bar layout at the Mac Safari popup width before release.

## 2026-08-25 - Expandable Request Preview Data

### Summary

- Replaced transaction and atomic-call calldata digests with the exact canonical raw calldata. The
  popup clamps calldata to three wrapped lines by default and expands or collapses it when selected.
- Made every exact 20-byte address value in the popup use a deterministic round blockie followed by
  `0x1234...abcd`; the full address remains attached as title metadata.
- Made queued request cards start collapsed and expand from their keyboard-accessible heading. Queue
  order and native approval authority are unchanged, and queued approval remains disabled.
- Removed redundant Execution and Authorization batch rows and retained one regular foreground
  treatment for call targets, values, and calldata.
- Added pre-authorization batch fee estimation with an RPC state override. Undelegated accounts use
  reviewed runtime code, including runtime extracted from the pinned deployment artifact only when
  its hash matches the pinned runtime hash. The display-only estimate overrides balance so call
  value does not block estimation; approval still resolves against real account state.
- Bumped the WebExtension manifest to `0.1.30`.
- Moved the canonical SIWE test vector's expiration into the durable future after its fixed expiry
  made the otherwise deterministic full suite fail; production SIWE validation did not change.

### Why

- Request previews should expose the data a user is authorizing, make addresses quickly
  distinguishable, and keep inactive queued requests compact without changing canonical signing or
  queue policy.

### Verification

- `swift format --in-place <changed Swift files>` and `bunx oxfmt --write <changed extension and
  JavaScript test files>` completed. `bunx oxlint SafariExtension/Resources/popup.js
  Tests/JavaScript/popup.test.mjs`, `node --check SafariExtension/Resources/popup.js`, `jq empty
  SafariExtension/Resources/manifest.json`, and `git diff --check` passed.
- `node --test Tests/JavaScript/*.test.mjs` passed all 10 tests, including rendered blockie,
  collapsed-queue, and calldata-expansion behavior.
- `swift test` passed all 181 tests in 28 suites, including raw single-send and atomic-call calldata
  summary regressions and pre-authorization state-override estimation coverage.
- `stupid-app doctor` completed with zero failures and warnings. `stupid-app build` succeeded, and
  `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app
  and extension.
- A live two-request Safari run showed blockie-prefixed `0x1234...abcd` call targets and a second
  card containing only its heading and Queued badge by default; selecting that heading revealed its
  details while approval remained disabled. Both requests were left unapproved. The prototype's
  built-in batch uses empty calldata, so long-data clamping was verified by the rendered DOM test.

### Follow-Up

- Exercise long calldata and multiple queued requests in both iPhone and Mac Safari popup widths
  before release.

## 2026-08-25 - Request Review And Account Menu Polish

### Summary

- Changed transaction and atomic-call value summaries from hexadecimal wei quantities to trimmed
  native-currency amounts, and changed explicit add-network Chain IDs from hexadecimal to decimal.
- Replaced flattened atomic-call rows with the old app's compact rounded per-call card hierarchy.
  The popup still does not decode calldata; each card uses the canonical target, formatted value,
  and calldata digest supplied by native code.
- Removed popup monospace overrides so request fields use regular system typography.
- Removed the separator bullet from expanded aggregate-balance rows. Rounded the account-menu
  blockie and changed its shortened address from disabled/muted text to regular text that keeps the
  menu presented when selected.
- Bumped the WebExtension manifest to `0.1.28` so Safari reloads the popup resources.

### Why

- These surfaces now match the established old-app layout and human-readable quantity presentation
  without introducing deferred ABI decoding or changing canonical approval/signing inputs.

### Verification

- `swift format --in-place <changed Swift files>`, `node --check
  SafariExtension/Resources/popup.js`, `jq empty SafariExtension/Resources/manifest.json`, and
  `git diff --check` passed.
- Added summary regressions for decimal add-network Chain IDs and native-currency single/batch call
  values. `swift test` passed all 180 tests in 28 suites.
- `stupid-app doctor` completed with zero failures and warnings, and `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app
  and extension. Simulator inspection confirmed the account menu's rounded blockie and regular
  address text, plus expanded network-balance rows without separator bullets.

### Follow-Up

- Exercise a live multi-call Safari request before release to confirm the final popup card layout at
  both iPhone and Mac popup widths.

## 2026-08-25 - Add-Network RPC Fallback

### Summary

- Changed approved `wallet_addEthereumChain` handling to validate the chain-specific Stupidtech
  endpoint with `eth_chainId`. When that endpoint does not serve the requested chain, the wallet
  validates and persists the first supplied `rpcUrls` entry as the fallback.
- Added the fallback candidate to the canonical popup summary and preserved any existing
  user-selected override instead of replacing it with the dapp suggestion.
- Kept the existing HTTPS-or-loopback, reachability, and exact-chain validation policy. Invalid,
  unreachable, insecure, and wrong-chain fallbacks fail loudly.

### Why

- Local development chains such as Anvil are not necessarily available through the universal
  Stupidtech endpoint, even though the dapp supplies a reachable loopback RPC URL.

### Verification

- `swift format --in-place Sources/StupidWalletCore/WalletService.swift
  Tests/StupidWalletCoreTests/RPCClientTests.swift` completed.
- Added hermetic regressions for default-endpoint success and first-URL fallback persistence.
- `swift test --filter RPCClientTests` passed 17 tests in 2 suites in a clean detached worktree
  containing only this add-network change.
- Direct `eth_chainId` probes reproduced the reported boundary: the Stupidtech endpoint for chain
  31337 returned an HTTP 530 error while the local loopback Anvil endpoint returned `0x7a69`.
- The targeted `swift test --filter RPCClientTests` build was blocked by a concurrent, unrelated
  EIP-7702 worktree edit that references an undefined `shouldCacheDeployment(chainID:)`; the new
  tests did not execute in the shared worktree attempt.
- `git diff --check` passed before the documentation update.

### Follow-Up

- Run the full shared-worktree verification ladder and exercise the Anvil add-chain flow after the
  concurrent EIP-7702 edit type-checks.

## 2026-08-25 - Dedicated Monochrome Safari Toolbar Icon

### Summary

- Deterministically converted the existing hand-drawn arrow with ImageMagick into transparent,
  black Safari action icons at 16, 19, 32, and 38 pixels. The app icon, general extension
  icons, provider metadata, and in-page hint remain unchanged.
- Added the dedicated files to `action.default_icon` and the `stupid-app` extension resource list.
- Bumped the WebExtension manifest to `0.1.25` to invalidate Safari's cached action icon.

### Why

- Dedicated action sizes avoid using the padded general extension icon as Safari's toolbar fallback.
  Safari can still apply its blue active-state tint to monochrome artwork; preserving the requested
  black-and-white identity takes precedence over avoiding that platform behavior.

### Verification

- ImageMagick inspection confirmed exact 16x16, 19x19, 32x32, and 38x38 PNG dimensions, alpha
  transparency, and black arrow pixels.
- `jq empty SafariExtension/Resources/manifest.json` and `git diff --check` passed.
- `stupid-app doctor` completed with zero failures and zero warnings.
- `stupid-app build` succeeded. Inspection of the assembled extension confirmed manifest `0.1.25`,
  all four `action.default_icon` mappings, and all four transparent PNG resources at the appex root.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the
  app and extension on iOS 26.3. Safari's Page Menu displayed the hand-drawn arrow with its expected
  system-blue active-state tint, confirming the installed monochrome action icon is current and that
  the blue appearance is Safari rendering rather than stale or colored source artwork.

### Follow-Up

- Confirm the same platform tint on a physical-device surface before release if icon rendering
  differs across supported Safari versions.

## 2026-08-24 - Safari Request Identity And Diff Cleanup

### Summary

- Corrected the request-retry model introduced during the Mac propagation investigation. Native
  preparation no longer treats canonical intent equality alone as retry identity: the provider now
  assigns each call a stable page-session `requestKey`, retries reuse it, and native deduplication
  requires both that key and the canonical `intentDigest`.
- Added regression coverage proving a transport retry converges while two deliberate identical
  requests remain distinct, including concurrent app/extension store access.
- Made failure to acquire the cross-process prepare lock an explicit error instead of silently
  degrading to an in-process check.
- Removed obsolete background-worker completion callbacks and popup routes. The worker now owns
  preparation and best-effort badge state; the originating bridge completes requests by polling the
  durable native record.
- Kept the direct-native Mac popup path and iOS-compatible background fallback. A successful popup
  decision synchronizes the worker set, and zero pending requests render as an empty badge string.
- Bumped the WebExtension manifest to `0.1.24` and the local Mac app/extension build to `5`, then
  regenerated the tracked Xcode project.
- Updated the maintained handover, focused Mac handovers, and debugging skill to remove superseded
  assumptions about the Xcode project, unresolved propagation, retry identity, and completion
  routing.

### Why

- Two intentional transactions can have identical canonical parameters. Collapsing them solely by
  intent would lose a user action; retry identity must originate with the provider call and remain
  stable only across transport retries of that call.
- Completion already survives service-worker suspension through the native pending store and bridge
  polling, so retaining worker callbacks created a second stale model with no authoritative role.

### Verification

- `swift test -q` passed all 128 tests in 21 suites.
- `node --check` passed for all four JavaScript files.
- `node --test Tests/JavaScript/*.test.mjs` passed all 6 tests.
- `xcodegen generate` regenerated `Mac/StupidWalletMac.xcodeproj` successfully.
- `stupid-app doctor` completed with zero failures and zero warnings.
- `stupid-app build` succeeded and packaged the iOS app and Safari extension. The first sandboxed
  attempt could not write Swift's user cache; the required rerun with normal cache access passed.
- `git diff --check` passed.
- Live Safari rejection on the preceding `0.1.23` diagnostic install proved the badge's one-to-zero
  transition and returned the expected user-rejection error without signing. `0.1.24` retains that
  path and adds retry-identity cleanup; it has not been reinstalled for a second live run.

### Follow-Up

- Verify Mac `eth_sendTransaction` broadcast with a network-confirmed receipt.
- Repeat the complete flow from a TestFlight distribution install for Gate 8.

## 2026-08-24 - Mac Safari Stale Native Plugin Image

### Summary

- Reproduced Relay waiting on a wallet approval while the Safari toolbar popup showed no pending
  requests.
- Disproved the leading Safari-profile-asymmetry hypothesis on this host: once the current native
  build actually ran, the popup logged `list profile=nil`.
- Found that Safari had been launching an old monolithic extension inode even though `.XCInstall`
  contained current instrumented code. Fresh records from the stale process lacked the newly added
  intent identity, and the expected diagnostic log was absent.
- Updated the gitignored Mac XcodeGen project to disable Xcode's debug-dylib split and bumped its
  diagnostic build number. Quitting Safari before Xcode Run was required to release the stale
  plugin image. Reopening Safari then launched the current monolithic extension and produced the
  expected popup diagnostic.

### Verification

- `xcodegen generate` succeeded.
- `xcodebuild -project Mac/StupidWalletMac.xcodeproj -scheme StupidWallet -configuration Debug
  -destination 'platform=macOS,arch=arm64' build | xcpretty` succeeded.
- `stupid-app doctor` completed with zero failures and warnings.
- `pgrep` plus `lsof` distinguished the stale 3,110,335-byte plugin image from the current
  258,256-byte image after the clean Safari lifecycle.
- Semantic toolbar activation produced `list profile=nil` in the temporary App Group diagnostic.
  The list was empty because the prior records had expired during installation diagnosis.

### Follow-Up

- Trigger one fresh Relay approval with the current native image, open the popup semantically, and
  capture adjacent `prepare`, `get`, and `list` diagnostics before changing request policy.
- Remove temporary native file diagnostics after the fresh-request boundary is resolved.

## 2026-08-24 - Request-Propagation Handover Created

- Added `docs/macos-safari-request-propagation-handover.md` as the focused handover for the
  ongoing Mac Safari defect where the popup shows no pending requests despite valid pending
  records. It records: fixed causes (duplicate extension registration, disable-on-reinstall,
  idempotent `prepare`, bridge backoff/retry), the current Safari-profile-asymmetry hypothesis,
  the temporary `handle-diag.log` instrumentation and how to read it, the resume path, and the
  outstanding verification (prompt popup listing, no duplicates after window switching, and
  network-verified `eth_sendTransaction` on the Mac).
- The engineering handover points to this document for the Mac popup defect.

## 2026-08-24 - Idempotent Prepare And Request-Delivery Resilience

### Summary

- Reported that switching away from the dapp window duplicated pending requests (relay.link
  `eth_sendTransaction` records appeared every few seconds). The dapp's SDK logged
  "Execution aborted" and re-issued the transaction when its request channel was interrupted;
  each re-issue created a fresh pending record.
- Made native `prepare` **idempotent**: a request re-sent while an identical intent is still
  pending now resolves to that existing record instead of enqueueing a duplicate. A new stable
  `intentDigest` (normalized method + origin + chain + profile + canonical params, independent
  of the record ID) is persisted on each record; `prepare` scans pending records for a match
  and returns the existing ID. Completion still reaches the original requester via durable
  status polls.
- Made the JS bridge resilient to worker suspension/contention: `ethereum.request` now retries
  (twice, with backoff) on a transport rejection before surfacing an error, so a dapp does not
  abort and re-issue a duplicate. `busy` status polling already backs off (1s → 4s) to stop the
  page's `get` polls saturating the native plugin and delaying the popup's `list`.
- Updated tests that had modelled simultaneous identical pending requests as distinct queue
  entries: distinct intents still queue; identical simultaneous intents dedupe. The
  quick-successive-nonce test now prepares the second identical send only after the first is
  consumed (the realistic "nonce too low" flow).
- Fix-up within the same work: the first idempotent `prepare` used a non-atomic read-then-insert,
  which still duplicated under truly concurrent re-sends (two identical `eth_sendTransaction`
  with the same `intentDigest` were observed). The check-and-insert now runs atomically inside
  the `PendingRequestStore` actor via `insertIfAbsent`, returning the existing ID when an
  identical intent is already pending. A concurrent-prepare regression test was added.

### Why

- The duplication was a dapp-retry artifact: an interrupted request channel causes the dapp to
  re-issue the exact request. Idempotent `prepare` converges those re-issues to one canonical
  pending card while preserving the one-active-approval queue for genuinely different requests.

### Verification

- New tests: "re-sent identical request converges to one pending record" and "concurrent
  identical prepares converge to one pending record" (the latter covers the atomic
  check-and-insert). `swift test`: 126 tests in 21 suites pass.
- `xcodebuild ... -destination 'platform=macOS,arch=arm64'` rebuild succeeds; the extension
  resources carry the updated bridge/popup scripts.

### Follow-Up

- Reinstall on the Mac (Xcode Run) and confirm switching away no longer duplicates requests, and
  that the popup lists the single pending card promptly.
- Watch for pending records without `intentDigest` (written before this change); requests
  matching those are not deduplicated until they are consumed.

## 2026-08-24 - Duplicate Safari Extension Registration Fix

### Summary

- On newest dapps (Uniswap, OpenSea), `eth_requestAccounts` prepared a canonical pending record
  and the in-page notice appeared, but the Safari toolbar popup showed "No pending requests".
- Root cause: **two `stupid wallet` extensions were registered in Safari** for the same display
  name. A stale registration from the old `ios-wallet` reference install
  (`co.za.stephancill.stupid-wallet.dev.extension`) remained alongside the production
  `co.za.stephancill.stupid-wallet.extension` installed to `My Mac (Designed for iPad)` by the
  XcodeGen project. The page and the popup could resolve to different instances, so the popup
  never listed the page's pending requests. Instrumentation (temporary popup + handler logging)
  showed the popup's `popup.list` never reached native code at all.
- Fix: unregistered the stale `ios-wallet` appex with `pluginkit -r <path>`; verified exactly one
  production registration in `pluginkit -m -v`; restarted Safari Technology Preview to drop the
  cached duplicate; and re-enabled the production extension.
- A second gotcha: an Xcode **Run** re-install re-registers the plugin and can reset the extension
  to **disabled** in Safari, which also makes the popup appear empty. After any reinstall, check
  `~/Library/Containers/com.apple.SafariTechnologyPreview/.../WebExtensions/Extensions.plist` and
  re-enable the single extension in Safari settings.
- Reverted all temporary diagnostics after confirming the flow; the clean working tree carries no
  instrumentation.

### Why

- Native messaging and signing were already proven; the empty popup was a registration/
  enablement issue, not a request-path defect. Recording the exact external symptoms and the
  duplicate-registration remediation avoids re-diagnosing the same multi-install mess.

### Verification

- `pluginkit -m -v` lists exactly one `co.za.stephancill.stupid-wallet.extension`
  (the `.XCInstall` path).
- Safari Technology Preview `WebExtensions/Extensions.plist` shows
  `co.za.stephancill.stupid-wallet.extension … Enabled=True`.
- Connect + sign confirmed working again after re-enabling the single extension.

### Follow-Up

- Consider having the project clean stale extension registrations before a new install, and
  documenting that Xcode re-runs may require re-enabling the extension in Safari.

## 2026-08-24 - Mac Safari Native Messaging And Signing Proven Via Entitled Install

### Summary

- Owner decision confirmed: local Mac testing routes through Xcode's "My Mac (Designed
  for iPad/iPhone)" install using the gitignored XcodeGen project at `Mac/`. Re-running the
  scheme in Xcode performed the **entitled install**, which now spawns the
  `StupidWalletSafari.appex` plugin as its own process, so Safari's `sendNativeMessage` reaches
  the native handler (previously `Launchd job spawn failed`).
- Verified end to end on the Mac: EIP-6963 discovery, `eth_requestAccounts` connect consumed,
  `personal_sign` prepared → approved in the Safari popup → native device-owner authentication →
  signature returned, and the returned signature **independently recovered to the registered
  account** via `cast wallet verify` ("Validation succeeded").
- A re-imported wallet on the Mac is required: new-format keys are `ThisDeviceOnly` and do not
  synchronize from the iPhone; the old-format same-device migration has no material on the Mac.

### Why

- The previous entries recorded the launchd-plugin-spawn boundary. The entitled install closes
  it: macOS can launch the appex plugin for native messaging, so the full request/approval/signing
  path now works on Apple Silicon Safari instead of requiring TestFlight.

### Verification

- `personal_sign` pending record moved to `consumed` with a 65-byte signature; recovering the
  signer returned the registered account.
- Keychain note for future debugging: `.userPresence` keychain items are ACL-protected and are
  **not visible to the `security` CLI** (reports item-not-found) even when signing succeeds; do
  not treat that probe as a missing key.
- Also fixed in the generated project: XcodeGen was overwriting `entitlements.path` files with
  empty plists, so the signed app lacked the App Group and keychain groups (the app did not see
  the pre-existing wallet, and wallet creation failed to "share with the Safari extension"). The
  project now keeps gitignored entitlements under `Mac/` and sets `CODE_SIGN_ENTITLEMENTS` per
  target; the signed app and appex carry `com.apple.security.application-groups` and
  `keychain-access-groups`. The API-created development identity (`P6ZUM5V6TP`) used by the
  Mac-native-messaging profiles was imported into the login keychain from the `stupid-app`
  credential store so xcodebuild can sign.

### Follow-Up

- Transaction broadcast (`eth_sendTransaction`) on the Mac still needs network-verified proof.
- `stupid-app run --mac` remains web-content-only; the full Mac flow uses the Xcode project.

## 2026-08-24 - Gitignored Xcode Project For Mac Testing

### Summary

- Owner decision: route local Mac testing/install through `xcodebuild` so Apple's entitled
  installer performs the placement and creates the launchd/RBS plugin registration that enables
  Safari native messaging (see the native-messaging launch boundary entry below). This is a
  Mac-testing-only exception; `stupid-app` remains the build/sign/release authority elsewhere.
- Added a **gitignored** Xcode project under `Mac/` (not tracked): `Mac/project.yml`
  (XcodeGen spec) generating `Mac/StupidWalletMac.xcodeproj`. It uses the existing source and
  package directly:
  - App target `StupidWalletApp` compiles `Sources/StupidWallet` (the existing `@main` SwiftUI
    app).
  - Extension target `StupidWalletSafariExt` compiles `Sources/StupidWalletSafari`
    (`NSExtensionRequestHandling` handler), embeds the `SafariExtension/Resources` at the appex
    root via a copy script, and carries the `NSExtension` (`com.apple.Safari.web-extension`)
    info.
  - `StupidWalletCore` is built as a project-local framework compiling `Sources/StupidWalletCore`
    plus the `Sources/CSecp256k1` C sources, with project-local module glue
    (`Mac/CSecp256k1Module`, gitignored) that mirrors the package's cSettings
    (`ENABLE_MODULE_RECOVERY`/`ENABLE_MODULE_ECDH`).
- No new product source was added to the repository, and no existing source file was modified.
  The project targets are named `StupidWalletApp`/`StupidWalletSafariExt` to avoid colliding with
  the package's library products (`StupidWallet`, `StupidWalletSafari`).

### Why

- The iOS-compat extension's web content runs under `stupid-app run --mac`, but native messaging
  requires the appex to be spawnable as a launchd/RBS plugin, which only the entitled installer
  creates. Routing the Mac run through Xcode's "My Mac (Designed for iPad/iPhone)" destination
  uses that installer. The project must use the existing package source with no Mac-specific
  product code, so it references `Sources/` via XcodeGen and the shared package.
- Early XcodeGen experiments rewrote tracked plists when `info.path`/`entitlements.path` pointed
  at repo files; the final spec copies entitlements and generates Info plists inside `Mac/`
  (gitignored) and the tracked files were restored unchanged.

### Verification

- `xcodegen generate` produces `Mac/StupidWalletMac.xcodeproj`; `git status` shows `Mac/`
  ignored and no tracked file modified by the project.
- `xcodebuild -project Mac/StupidWalletMac.xcodeproj -scheme StupidWallet -destination
  'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build` succeeds.
- The same build succeeds for `-destination 'platform=macOS,arch=arm64'` (My Mac, Designed for
  iPad/iPhone), producing `StupidWallet.app` with `PlugIns/StupidWalletSafari.appex` containing
  the handler executable, `Info.plist` with `NSExtension` (point
  `com.apple.Safari.web-extension`, principal class `StupidWalletSafari.SafariWebExtensionHandler`),
  and the Safari resources (`manifest.json`, scripts, popup, icons) at the appex root.
- Bundle identifiers verified: app `co.za.stephancill.stupid-wallet`, extension
  `co.za.stephancill.stupid-wallet.extension`.

### Follow-Up

- `xcodebuild build` with `-destination 'platform=macOS,arch=arm64'` signs and produces the
  Designed-for-iPad app, but the entitled install to the Mac happens on Xcode's **Run** action
  (GUI), not on an `xcodebuild` build. Open `Mac/StupidWalletMac.xcodeproj`, select
  "My Mac (Designed for iPad/iPhone)", and Run once; that installs via the entitled installer and
  creates the launchd/RBS plugin registration. Then re-verify Safari native messaging end to end:
  `eth_requestAccounts` creates a canonical pending request, popup approval, fresh device-owner
  authentication, and recovered-signer verification.
- Signing for xcodebuild uses the API-created development identity (`P6ZUM5V6TP`) that the
  Mac-native-messaging profiles were created with; that identity was imported into the login
  keychain from the `stupid-app` credential store (reversible with `security delete-certificate`).
- `stupid-app run --mac` continues to support iOS-compat web content only.

## 2026-08-24 - macOS Native Messaging Plugin Launch Boundary

### Summary

- Investigated the connect failure on macOS Safari Technology Preview at a test dapp
  (`networked.art/auth/connect`): the dapp listed `stupid wallet` via EIP-6963 and showed
  `Waiting for stupid wallet confirmation...`, but no canonical pending request was created.
- Root cause found by surfacing the raw `sendNativeMessage` error end to end: Safari routes the
  message to the extension host app but **cannot spawn the iOS-compat appex plugin**:
  `Invalid call to runtime.sendNativeMessage(). RBSLaunchRequest error trying to launch plugin
  …: Launch failed … Launchd job spawn failed`.
- Conclusion: on Apple Silicon Mac, `run --mac`'s LaunchServices + `pluginkit` registration lets
  Safari load the extension's **web content** (background page, content scripts, EIP-6963
  announce) but does **not** create the launchd/RBS plugin registration required to spawn the
  `StupidWalletSafari.appex` process for native messaging. The entitled installer
  (Xcode/TestFlight `.XCInstall`) creates that registration; the `sendNativeMessage` application
  ID is not the cause.
- The old `../ios-wallet` used the identical mechanism — `sendNativeMessage("co.za.stephancill.stupid-wallet")`
  to a `SafariWebExtensionHandler` (`NSExtensionRequestHandling`) with the plain bundle ID — and
  signed on desktop because it was installed via Xcode, which creates the launchd plugin
  registration. The new app uses the same plain bundle ID, confirming the ID is correct.
- Reverted all temporary diagnostic instrumentation (JS logging, Swift `os_log`/marker files,
  manifest version bumps) and the experimental Team-ID-prefixed application ID; restored the
  original plain bundle ID and manifest version.

### Why

- Needed to distinguish a signing/persistence bug from an installation/platform boundary. The
  definitive error separated "native messaging delivers but the app handler cannot start" from
  "the handler runs but rejects the request".
- Recording that macOS native messaging for an iPhone/iPad-compat Safari extension requires the
  launchd plugin registration that only Apple's entitled installer creates, so future work does
  not chase the application ID.

### Verification

- EIP-6963 discovery and provider injection work in Tech Preview without manual event injection.
- Reproduced: click `stupid wallet` → dapp hangs (`Waiting for stupid wallet confirmation...`) or
  reports `Active chain unavailable`. The surfaced raw error named `RBSLaunchRequest … Launch
  failed … Launchd job spawn failed` while trying to launch `co.za.stephancill.stupid-wallet.extension`.
- Neither the plain bundle ID nor the Team-ID-prefixed application ID changed delivery; the
  handler's `beginRequest` did not execute (no marker file, no response reaching it).
- Both plain and composite application IDs produce the same launchd-spawn failure, confirming the
  application ID is not the fix.

### Follow-Up

- To prove signing/native messaging on an Apple Silicon Mac, use the TestFlight build (or an
  Xcode-installed build) whose install creates the launchd plugin registration, per the acceptance
  workflow in `docs/macos-safari-extension-install-handover.md`.
- `stupid-app run --mac` supports the extension's web content on this host but cannot deliver
  native messaging; keep the iOS simulator/device path for the full connect/approval/signing flow.

## 2026-08-24 - macOS Safari Installation Problem Handover

### Summary

- Added `docs/macos-safari-extension-install-handover.md` as a focused handover for the local
  macOS Safari extension failure.
- Consolidated the observed failure signatures, InstallCoordination evidence, rejected signing
  hypotheses, retained CLI behavior, completed verification, TestFlight verification sequence,
  and closure criteria.

### Why

- The main engineering handover describes the whole wallet and the chronological notes preserve
  the investigation, but the unresolved cross-repository installation problem needed one
  operational document that a future engineer can follow without reconstructing the diagnosis.

### Verification

- Cross-checked the handover against the current wallet and CLI handovers, implementation notes,
  source locations, test count, release build result, doctor result, and fail-fast error.
- `git diff --check` passed.

### Follow-Up

- Execute the documented TestFlight-on-Mac acceptance sequence; do not treat an Xcode-controlled
  diagnostic build as proof of the `stupid-app` artifact.

## 2026-08-24 - macOS Extension Installation Boundary

### Summary

- Traced the macOS Safari launch failure past signing and provisioning to the installation layer.
- Confirmed that Xcode creates app and PlugInKit placeholders through its entitled
  `IDEInstallService`, while direct wrapper copy plus LaunchServices registration does not create
  the nested extension's MobileInstallation record.
- Changed the CLI to reject extension-bearing `run --mac` projects before build; this wallet must
  use Xcode or TestFlight for local macOS Safari verification.
- Removed the rejected profile/signature experiments from the CLI so ordinary iOS development and
  distribution signing keep their previously qualified profile and signature formats.

### Why

- The extension executable itself runs and its development profile authorizes the Mac, but Safari's
  managed launch still reports no matching profile after a LaunchServices-only install.
- macOS explicitly rejects non-Apple clients of InstallCoordination for missing the private allowed
  entitlement. Using Xcode's test-host path would require Xcode to modify and sign the app, violating
  the project's single source of build truth and one-signing-pass rules.

### Verification

- Unified logs captured Xcode's complete `.XCInstall` transaction and the direct CLI entitlement
  rejection.
- `xcodebuild test` invoked the entitled install helper on the Designed for iPad/iPhone destination;
  `xcodebuild install` did not perform device-style installation.
- The CLI's 262-test suite passed, its release build succeeded, and `doctor` completed with zero
  failures and warnings. Running the release binary with `run --mac` in this project returned the
  extension-specific failure before profile lookup, build, signing, or installation.

### Follow-Up

- Install a current TestFlight build or use Xcode for the remaining macOS Safari provider, native
  messaging, popup, shared-storage, and authenticated-signing checks.

## 2026-08-24 - Immediate Persisted Activity

### Summary

- Changed global Activity and connected-app details to read and render their persisted activity
  before refreshing transaction receipts.
- Receipt polling still runs when either screen opens or is manually refreshed, and the visible
  rows are replaced afterward with any updated transaction statuses.

### Why

- The previous load order awaited serial RPC polling for every unresolved transaction before reading
  SQLite, leaving Activity behind a spinner even though its persisted rows were local. The initial
  connected-app-only fix did not address the same ordering in the global Activity screen; testing
  with a copied production-shaped database made that remaining delay clear.

### Verification

- `swift format --in-place Sources/StupidWallet/ConnectedAppsView.swift` and
  `git diff --check` passed.
- `swift test`: 124 tests in 21 suites passed, including connected-app activity filtering.
- The repository debugging skill passed `quick_validate.py`.
- `stupid-app build` succeeded, and `stupid-app run --simulator --udid
  <preferred-simulator>` rebuilt, installed, and launched the app and extension.
- A consistent SQLite backup of the Mac compatibility app's activity database was restored into
  the stopped simulator app's App Group for realistic testing. Source and destination row counts
  matched, the simulator database passed `PRAGMA integrity_check`, and the app relaunched.
- With that production-shaped database containing multiple unresolved transactions, simulator
  accessibility inspection found persisted Activity rows within 0.6 seconds of selecting Activity;
  receipt polling continued without holding the list behind the loading indicator.

### Follow-Up

- None.

## 2026-08-24 - Local Apple Silicon Mac Run

### Summary

- Added and exercised `stupid-app run --mac` against this unchanged iOS app and bundled
  Safari Web Extension. No native macOS/Catalyst target or Xcode project was added.
- The CLI retained the ordinary iOS build and production identities, development-signed
  the app and extension for the Mac provisioning UDID, created macOS's compatibility
  wrapper, registered it with LaunchServices, and launched it through UIKitSystem.
- This supplements the TestFlight-on-Mac distribution direction with a local development
  workflow; it does not change release packaging or imply cross-device keychain sync.

### Verification

- `stupid-app run --mac` built, signed, packaged, installed, and launched the containing
  app as a live iOS process on Apple Silicon Mac.
- LaunchServices classified the installed wrapper as platform iOS and registered the
  nested Safari Web Extension under the production extension identity.
- `swift test` passed 124 tests in 21 suites; `stupid-app doctor` completed with zero
  failures and warnings; and `git diff --check` passed.

### Follow-Up

- Enable the extension in macOS Safari and complete provider injection, native messaging,
  popup review, shared App Group/keychain, and authenticated-signing verification.

## 2026-08-24 - Regular Activity Typography

### Summary

- Removed every monospaced font override from Activity details, including account addresses and
  EIP-712 domain hex values.
- Transaction hashes and signatures continue to use regular UIKit label typography with middle
  truncation and their existing compact long-press Copy interaction.

### Verification

- `swift format --in-place Sources/StupidWallet/ActivityView.swift` completed, and source inspection
  found no remaining monospaced typography in that file.
- `swift test`: 124 tests in 21 suites passed.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the
  app and extension with the regular activity typography.
- `stupid-app build` succeeded. After refreshing uniquely named development profiles,
  `stupid-app run --network --udid <paired-device> --sudo /usr/bin/sudo` signed, installed, and
  launched the app and nested extension on the paired iPhone.

### Follow-Up

- This change is intentionally scoped to Activity screens; typography in import, network, and
  private-key settings screens is unchanged.

## 2026-08-24 - Complete Signatures In Activity

### Summary

- Extended signature activity persistence to retain the complete resulting signature alongside the
  signed content and existing digest metadata.
- Added a middle-truncated Signature row to signature details. A held touch opens the same compact
  Copy edit menu used by transaction hashes and copies the complete signature.
- Folded From, Network, and Timestamp into the Signature section with Method, Status, and Signature,
  removing the separate Verification section.
- Advanced the in-place activity schema to version 7. Existing rebuild-era signature rows with an
  empty `signature_hex` are backfilled from a retained consumed pending-request result when it is a
  valid 65-byte signature; old-app rows that already contain signatures remain unchanged.

### Verification

- `swift format --in-place <changed Swift files>` completed.
- `swift test`: 124 tests in 21 suites passed, including direct signature persistence,
  deterministic-row enrichment, and retained-result migration.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the
  app and extension. Schema inspection confirmed version 7 with zero linked empty signatures. OCR
  showed Method, Status, the middle-truncated signature, From, Network, and Timestamp in one
  Signature section with no Verification section; a real held touch on the signature opened Copy.
- `stupid-app build` succeeded. Fresh uniquely named development profiles avoided the existing App
  Store Connect duplicate-name conflict, and `stupid-app run --network --udid <paired-device>
  --sudo /usr/bin/sudo` signed, installed, and launched the final app and nested extension on the
  paired iPhone.

### Follow-Up

- Rows without either an existing signature or a retained canonical request result cannot be
  reconstructed.

## 2026-08-24 - Structured Typed-Data Activity

### Summary

- Replaced the raw EIP-712 JSON blob in signature activity details with the old app's structured
  Domain and Message hierarchy.
- Domain name, version, chain, and verifying contract use a fixed familiar order. Root message keys
  are alphabetized, scalar values remain readable, and nested objects or arrays use sorted,
  pretty-printed JSON.
- Implemented parsing through the shared typed `JSONValue` representation instead of copying the
  old app's lossy `[String: Any]` casts. Malformed or unsupported typed-data content falls back to
  the exact persisted JSON.
- Attached one compact long-press Copy edit menu to the entire structured EIP-712 content area.
  Copy uses the original persisted JSON string, not an individual formatted field; no permanent
  copy row or field-level selection UI is shown.

### Verification

- `swift format --in-place Sources/StupidWallet/ActivityView.swift` and `git diff --check` passed.
- `swift test`: 124 tests in 21 suites passed.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the
  app and extension. OCR of an existing EIP-712 activity showed the structured Domain labels and
  values followed by readable Message fields, including pretty-printed nested content.
- A real 1.5-second held touch inside that structured content opened the compact Copy edit menu.
  Selecting Copy placed the complete 592-byte test JSON on the simulator clipboard.
- `stupid-app build` succeeded. After refreshing uniquely named development profiles to avoid the
  existing App Store Connect duplicate-name conflict, `stupid-app run --network --udid
  <paired-device> --sudo /usr/bin/sudo` signed, installed, and launched the app and nested extension
  on the paired iPhone.

### Follow-Up

- The structured view intentionally mirrors the old app's root-field presentation rather than
  recursively expanding every nested EIP-712 type into separate UI rows.

## 2026-08-24 - MIPD Provider Re-Announcement

### Summary

- Investigated why the wallet did not appear on a public Wagmi sign-in page. The deployed page
  enables multi-injected-provider discovery, listens for `eip6963:announceProvider`, and
  dispatches `eip6963:requestProvider`; manually announcing the existing wallet provider made
  its button appear immediately.
- Fixed the wallet's EIP-6963 implementation to re-announce in response to every provider
  request instead of announcing only once during injection. This removes the initialization
  race that caused late MIPD consumers to miss the wallet.
- Replaced the fixed non-v4 provider identifier with a page-session UUIDv4 and froze the
  announced provider metadata as specified by EIP-6963.
- Added a dependency-free Node regression for discovery when the consumer starts after the
  wallet, and bumped the WebExtension manifest to `0.1.20` to invalidate Safari's cached script.

### Verification

- Live bundle and event inspection confirmed the public page uses Wagmi 3.4.6 with
  `multiInjectedProviderDiscovery` enabled and performs the EIP-6963 request/announce handshake.
- Loading the exact updated `provider.js` before that page initialized produced a visible
  `stupid wallet` connector through the real MIPD flow.
- `oxfmt`, `oxlint`, `node --check`, and `node --test Tests/JavaScript/provider.test.mjs` passed.
- The updated repository debugging skill passed `quick_validate.py`.
- `swift test` passed 124 tests in 21 suites. `stupid-app doctor` completed with zero failures
  and warnings, and `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the
  app and manifest `0.1.20` extension.
- Opening the public sign-in page in simulator Safari after installation showed
  `stupid wallet` in its connector list between MetaMask and Base Account.

### Follow-Up

- None.

## 2026-08-24 - Current Build Installed On iPhone

### Summary

- Refreshed development provisioning for the containing app and Safari extension, then built,
  signed, installed, and launched the current activity-detail build on the paired iPhone.
- Used a distinct profile-name prefix because App Store Connect rejected the default name while
  duplicate historical profiles existed.

### Verification

- `stupid-app signing setup --kind development --udid <paired-device> --profile-name
  <unique-prefix>` created app and extension profiles provisioning the selected iPhone.
- `stupid-app run --network --udid <paired-device> --sudo /usr/bin/sudo` signed the app and nested
  extension, packaged the IPA, installed it over the saved network pairing, and launched the app.
- The first network attempt encountered a transient Pair-Verify rejection; an immediate retry
  completed without changing the pairing record.

### Follow-Up

- App Store Connect still contains duplicate historical profiles using the default development
  profile name. They can be cleaned up separately; the uniquely named current profiles are valid.

## 2026-08-24 - Activity Signed Content Details

### Summary

- Extended the existing shared activity schema in place to version 6 with nullable transaction
  calldata. Newly recorded transactions persist the canonical `data` value that was approved and
  signed.
- Restored signed-message persistence for `personal_sign` and `eth_signTypedData_v4` activity.
  Personal messages retain their exact hex bytes, typed-data requests retain their exact JSON, and
  resulting signatures remain redacted.
- Added selectable multiline Data and Message sections to transaction and signature details.
  UTF-8 personal messages render as readable text; non-UTF-8 messages remain in exact hex form.
- Added a one-time upgrade backfill for rebuild-era activity rows that initially rendered without
  the new sections. It joins each empty row to its retained canonical pending request by request ID
  and restores the exact transaction calldata or signed content. Rows without retained linkage stay
  readable and unchanged.
- Re-signing content whose deterministic signature collides with an older redacted row now enriches
  that row with the signed message instead of silently keeping it empty.

### Why

- Activity details need to identify the transaction payload and the exact content the account
  signed, not only method and status metadata.

### Verification

- `swift format --in-place <changed Swift files>` and `git diff --check` passed.
- `swift test`: 124 tests in 21 suites passed, including personal-message bytes, typed-data JSON,
  transaction calldata, deterministic-signature enrichment, retained-request backfill, and unified
  activity reads.
- `stupid-app doctor` completed with 0 failures and 0 warnings; `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the
  app and extension. Before opening Activity, the existing version-5 database had one linked
  transaction and one linked signature with empty content. Opening Activity migrated to version 6
  and reduced both missing-content counts to zero without inspecting the payloads.
- Simulator OCR confirmed the existing signature detail now contains a Message section and the
  existing transaction detail contains a Data section.
- `stupid-app build` succeeded, and `stupid-app run --network --udid <paired-device> --sudo
  /usr/bin/sudo` development-signed, installed, and launched the schema-v6 build and nested Safari
  extension on the paired iPhone. App Store Connect again had duplicate historical names, so setup
  used a fresh distinct profile prefix before the successful install.

### Follow-Up

- Signed message content and calldata are sensitive App Group data. A later activity-retention or
  deletion control should remove them together with their activity rows.
- Activity rows without a retained canonical request ID cannot be backfilled.

## 2026-08-24 - Descending Balance Breakdown

### Summary

- Changed the home balance breakdown to order non-zero network balances from largest to
  smallest using their full-width raw wei bytes rather than formatted strings or floating-point
  conversion.
- Replaced the wide spacer between each network and balance with a compact bullet separator,
  rendering each row as `Network • Balance`, and explicitly kept the compact rows left-aligned
  within the full popover width.
- Equal balances use the network name as a deterministic secondary ordering key.

### Verification

- `swift format --in-place <changed Swift files>` and `git diff --check` passed.
- `swift test`: 121 tests in 21 suites passed. Full-width comparison coverage includes values of
  different byte lengths, leading zeroes, and numeric equality with different encodings.
- `stupid-app build` succeeded, and
  `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the
  app and extension.
- `stupid-app run --network --udid <paired-device> --sudo /usr/bin/sudo` development-signed the
  app and nested Safari extension, installed them on the paired iPhone, and launched the app.

### Follow-Up

- The preferred simulator had no non-zero included-network balances during this run, so the
  breakdown remained correctly disabled and the revised row presentation was not visually
  exercised there.

## 2026-08-24 - Connected-App Activity Navigation

### Summary

- Added an Activity section to each connected-app detail. It uses the existing activity row and
  detail presentation but queries SQLite for that app rather than filtering the global capped
  result in memory.
- Modern grants filter by exact normalized origin and Safari profile. Legacy hostname-only grants
  retain domain-level aggregation.
- Added reciprocal navigation from activity details to the matching currently connected app.
  Activity opened from an app detail carries that exact grant forward; globally opened activity
  resolves it from the connected-sites store.
- Changed Connected Apps list timestamps to the regular row text size and removed the leading
  icon from the Open App action.
- Extended the existing SQLite schema in place to user version 4 with nullable `profile_id`
  columns for transactions and signatures. Existing rows remain readable without inventing a
  profile assignment.

### Verification

- `swift format --in-place <changed Swift files>` and `git diff --check` passed.
- `swift test`: 121 tests in 21 suites passed, including exact origin/profile filtering, legacy
  domain aggregation, and activity-to-grant matching.
- `stupid-app doctor` completed with 0 failures and 0 warnings; `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the
  app and extension.
- `stupid-app run --network --udid <paired-device> --sudo /usr/bin/sudo` development-signed the
  app and nested Safari extension, installed them on the paired iPhone, and launched the app.
- With a temporary localhost simulator grant, the app detail showed only its two existing
  activity records. Opening a record exposed an App navigation row, and selecting it returned to
  the same connected-app detail and filtered Activity section. The temporary grant was then
  disconnected through the app, restoring the simulator's original empty Connected Apps state.

### Follow-Up

- Activity created before profile persistence has no trustworthy profile identity. It remains
  available globally and through legacy domain filtering, but is not attributed to a non-default
  profile-specific grant.

## 2026-08-24 - iOS TestFlight-On-Mac Direction

### Summary

- Confirmed that the old production iOS TestFlight build installs on Apple Silicon Mac and
  exposes its bundled Safari Web Extension to macOS Safari.
- Selected that compatibility path for the rebuild. A separate native macOS or Mac
  Catalyst target is not required and must not be added without a concrete failed
  compatibility requirement.
- Removed the exploratory native Mac target, metadata, configuration, local installation,
  and associated `stupid-app` native-target changes.

### Verification

- The old production TestFlight build provides the existing-device proof for the selected
  deployment model.
- Source and worktree inspection confirmed the exploratory native target and CLI changes
  were removed while unrelated implementation work remained intact.
- `swift test` passed 121 tests in 21 suites; `stupid-app doctor` reported zero failures
  and warnings; and `stupid-app build` produced the unchanged ARM64 iOS app and extension.
- The restored CLI passed 259 tests in 47 suites after clearing stale SwiftPM objects, and
  its release binary rebuilt successfully.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and
  launched the iOS app and bundled extension after the native-target removal.

### Follow-Up

- Upload the rebuild through the existing iOS TestFlight pipeline and repeat installation,
  Safari extension enablement, provider/native messaging, popup approval, shared storage,
  and authenticated signing on Apple Silicon Mac before closing Gate 8.

## 2026-08-24 - Home Copy Address Icon

### Summary

- Moved Copy Address out of the account blockie menu into a dedicated
  `square.on.square` toolbar icon immediately beside the blockie.
- Kept the existing full-address pasteboard behavior and left Activity, Connected Apps,
  and Settings in the account menu.
- Added a non-interactive first menu row showing the account blockie and shortened address.
- Updated the blockie accessibility hint to describe the remaining account menu.

### Verification

- `swift format --in-place Sources/StupidWallet/ContentView.swift` completed.
- `swift test`: 120 tests in 21 suites passed.
- `stupid-app doctor` completed with 0 failures and 0 warnings; `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and extension.
- Simulator accessibility inspection exposed adjacent Copy Address and Wallet address toolbar
  buttons. The blockie menu began with a non-focusable shortened-address row followed by
  Activity, Connected Apps, and Settings, with no duplicate copy action. Visual inspection
  confirmed the informational row uses the account blockie, and tapping the copy icon placed a
  valid 20-byte Ethereum address on the simulator clipboard.

### Follow-Up

- None.

## 2026-08-24 - Lowercase Home Screen Name

### Summary

- Changed the containing app's `CFBundleDisplayName` from `StupidWallet` to `stupid wallet`
  so the iOS Home Screen follows the locked user-facing product name.
- Internal Swift products, targets, modules, and bundle identifiers remain unchanged.

### Verification

- `plutil -lint Info.plist` passed.
- `stupid-app doctor` completed with 0 failures and 0 warnings; `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app. The installed bundle reports `CFBundleDisplayName = stupid wallet`.

### Follow-Up

- None.

## 2026-08-24 - Refreshed Upward-Arrow Artwork

### Summary

- Replaced the canonical app icon with the newly supplied hand-drawn upward-arrow artwork.
- Regenerated the Safari extension's 48px and 128px icons and the EIP-6963 provider data URI
  from the same opaque 1024px source so every wallet surface retains one identity.
- Bumped the WebExtension manifest to `0.1.19` to invalidate cached icon resources.

### Verification

- Image inspection confirmed opaque 1024x1024, 48x48, and 128x128 PNG outputs.
- The EIP-6963 data URI decoded to the same bytes as the packaged 48px extension icon.
- `bunx oxfmt`, `bunx oxlint`, and `node --check` passed for the changed extension files.
- `stupid-app doctor` completed with 0 failures and 0 warnings; `stupid-app build` succeeded
  and retained `CFBundleIconName = AppIcon` in the assembled app.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and manifest `0.1.19` extension.

### Follow-Up

- None.

## 2026-08-24 - Reinstall-Safe Private-Key Import

### Summary

- Fixed raw private-key and seed import when a protected new-format keychain item survived
  app uninstall but the App Group active-wallet registration did not.
- `errSecDuplicateItem` no longer becomes a generic save failure. Provisioning now presents
  device-owner authentication, requires the retained key bytes to exactly match the imported
  secret, repeats the sign-and-recover proof, and restores only the shared address registration.
- Existing retained items are never deleted or replaced on cancellation, mismatch, proof
  failure, or registration failure. Newly inserted items retain the existing rollback behavior.
- Added a specific secure-storage error message for genuine keychain-add failures and recorded
  the no-prompt failure boundary in the debugging workflow.

### Why

- iOS keychain items can survive uninstall while App Group files are removed. Importing the
  same key then failed before the verification prompt even though the protected key was intact.

### Verification

- `swift format --in-place <changed Swift files>` and `git diff --check` passed.
- `swift test`: 120 tests in 21 suites passed, including matching retained-item recovery and
  mismatch preservation without deletion.
- The repository debugging skill passed `quick_validate.py`.
- `stupid-app doctor` completed with 0 failures and 0 warnings.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and extension.
- `stupid-app run --network --udid <paired-device> --sudo /usr/bin/sudo` signed the app and
  nested extension, installed them in place, and launched the app on the physical iPhone.
- Retrying the same previously failing private-key import on the iPhone succeeded, confirming
  that the retained protected item authenticated, verified, and restored wallet registration.

### Follow-Up

- Confirm Safari signing with the recovered account as part of the remaining Gate 6 device
  acceptance work.

## 2026-08-24 - Lowercase User-Facing Product Name

### Summary

- Changed rendered instances of `Stupid Wallet` to `stupid wallet` across the containing app,
  Safari extension identity and request hint, EIP-6963 provider metadata, provider-facing
  errors, and prototype app UI.
- Replaced user-facing `dapp` wording with `app` while retaining the protocol term in code
  comments, tests, directory names, and technical documentation.
- Kept internal Swift target/module names, bundle identifiers, source comments, historical
  documentation, and signing-domain strings unchanged. The extension manifest is now `0.1.18`
  to invalidate cached UI resources.

### Verification

- `swift format`, `oxfmt`, `oxlint`, `node --check`, and plist linting passed for the changed
  Swift, extension, prototype-app, manifest, HTML, and plist files.
- The prototype app's `bun run build` succeeded.
- `swift test`: 118 tests in 21 suites passed.
- `stupid-app doctor` completed with 0 failures and 0 warnings; `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and manifest `0.1.18` extension.
- `stupid-app run --network --udid <paired-device> --sudo /usr/bin/sudo` signed the app and
  nested extension, installed them on the physical iPhone, and launched the containing app.
- Source searches confirmed remaining `Stupid Wallet` and `dapp` matches are limited to
  non-UI signing-domain values, comments, technical documentation, identifiers, and tests.

### Follow-Up

- None.

## 2026-08-24 - Public Repository README

### Summary

- Added a root README describing the product, implemented features, security model,
  architecture, requirements, `stupid-app` build and simulator workflows, prototype dapp, and
  maintained project documentation.
- Added an explicit experimental/not-independently-audited warning and documented deferred
  functionality without claiming a license that the repository does not currently provide.

### Verification

- Checked every linked repository path and command against the current tree and project
  configuration.
- `git diff --check` passed.

### Follow-Up

- Add licensing terms only after the project owner selects a repository license.

## 2026-08-24 - Unified Upward-Arrow Identity

### Summary

- Added the final supplied hand-drawn upward-arrow artwork as the canonical 1024x1024,
  non-alpha `Resources/AppIcon.png` and configured `stupid-app.yml` to compile it as the
  containing app icon.
- Regenerated the Safari WebExtension's 48px and 128px icons from the same asset, replaced the
  in-page hint's separate CSS glyph with the packaged 48px image, and exposed that image as a
  read-only web-accessible resource.
- Added the same 48px PNG to EIP-6963 provider metadata as a data URI because the MAIN-world
  provider cannot use WebExtension runtime URLs. Its decoded bytes are identical to the
  packaged extension icon.
- Bumped the WebExtension manifest to `0.1.17` for Safari resource-cache invalidation.

### Why

- The app had no configured icon, the extension used placeholder artwork, provider discovery
  announced an empty icon, and the page hint drew an unrelated mark. One generated asset set
  now provides a consistent identity without adding runtime image processing.

### Verification

- Image inspection confirmed 1024x1024, 48x48, and 128x128 PNG outputs with no alpha channel.
- `bunx oxfmt --write <changed extension resources>`,
  `bunx oxlint SafariExtension/Resources/bridge.js SafariExtension/Resources/provider.js`, and
  `node --check` for both changed scripts passed.
- `swift test`: 118 tests in 21 suites passed.
- `stupid-app doctor` completed with 0 failures and 0 warnings; `stupid-app build` succeeded and
  produced `Assets.car` plus `CFBundleIconName = AppIcon` metadata.
- Source and packaged extension-icon SHA-256 values matched, and the EIP-6963 data URI decoded
  to the same bytes as `icon-48.png`.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and manifest `0.1.17` extension. Simulator screenshots confirmed the final arrow on
  the home-screen app icon, Safari Page Menu extension row, and pending-request page hint. The
  test request was rejected without signing or broadcasting, and the hint disappeared.
- Safari applies its system blue template tint to the monochrome icon in the Page Menu; the
  source files, compiled app icon, and in-page image remain black and white.

### Follow-Up

- None.

## 2026-08-24 - Cleaner In-Page Popup Hint

### Summary

- Replaced the long dark pending-request pill with a compact system-style banner containing
  a small wallet mark, the title `Open Stupid Wallet`, and the instruction
  `Tap the extension in Safari to continue`.
- Kept the banner non-interactive and non-authoritative. It still appears only while a
  canonical request is pending; review and approval remain in Safari's extension popup.
- Made the banner respect the top safe area and narrow viewports, and bumped the WebExtension
  manifest to `0.1.16` so Safari invalidates cached resources.

### Why

- The previous single-line pill was visually heavy, overly wordy, and contained a typo in the
  wallet name. The new hierarchy is shorter and easier to scan without implying that the page
  notice can approve the request.

### Verification

- `bunx oxfmt --write SafariExtension/Resources/bridge.js
  SafariExtension/Resources/manifest.json`,
  `bunx oxlint SafariExtension/Resources/bridge.js`, and
  `node --check SafariExtension/Resources/bridge.js` passed.
- `swift test`: 118 tests in 21 suites passed.
- `stupid-app doctor` completed with 0 failures and 0 warnings; `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and manifest `0.1.16` extension.
- Simulator Safari/OCR and screenshot inspection confirmed the compact two-line banner rendered
  above the dapp. Opening the real extension popup and rejecting the request removed the banner;
  the request was not signed or broadcast.

### Follow-Up

- None.

## 2026-08-24 - macOS Safari Popup Propagation Resolved

### Summary

- Reproduced the Mac-only state where a canonical pending send existed while the Safari toolbar
  popup displayed no requests.
- Found two enabled `stupid wallet` rows in Safari Settings with the same production extension
  identity but different manifest versions. Disabled only the stale row, kept the current row
  enabled, and restored the current toolbar item through Safari's toolbar customization UI.
- Changed popup `list`, `approve`, and `reject` operations to contact native directly on macOS so
  page status polling cannot block the review surface. The established background-worker route is
  retained as a transport fallback for Safari environments where direct native messaging fails.
- Bumped the WebExtension manifest to `0.1.22` and the Mac diagnostic app/extension build number to
  `3`. Kept `ENABLE_DEBUG_DYLIB: NO` for the compatibility-extension Xcode build.
- Added JavaScript regression coverage for both the direct native list and its background fallback.
- Removed the temporary App Group `handle-diag.log` instrumentation after it proved the boundary.

### Why

- PlugInKit showed one current registration and the running native plugin was current, but Safari
  could still select stale page/popup resources from its duplicate enabled version row. The popup
  also shared the busy MV3 worker used by request-status polling, making its security-critical
  review path unnecessarily dependent on worker responsiveness.

### Verification

- Xcode 26.1.1 Run installed app and extension build `3`; the installed manifest was `0.1.22`, and
  Safari launched the current monolithic extension executable.
- With only the current Safari Settings row enabled, the toolbar popup immediately rendered the
  canonical send card. Native diagnostics recorded `list profile=nil` and a non-empty pending
  result for the same current build. The current pending record contained `intentDigest`.
- Both diagnostic requests were rejected through the popup. No transaction was signed or
  broadcast.
- `node --check SafariExtension/Resources/popup.js` passed; `node --test
  Tests/JavaScript/*.test.mjs` passed 4 tests; `swift test` passed 127 tests in 21 suites.
- `stupid-app doctor` completed with 0 failures and 0 warnings. `stupid-app build` succeeded and
  packaged manifest `0.1.22`. The Xcode 26.1.1 `StupidWallet` Debug build for the Mac compatibility
  destination succeeded; it retained the existing orientation/launch-screen warnings.
- `git diff --check` passed.

### Follow-Up

- Prove a Mac `eth_sendTransaction` approval with system authentication and a network-verified
  receipt. This propagation investigation intentionally stopped before signing.
- Continue the physical-device Safari signing acceptance gate; the background fallback preserves
  the previously proven iOS popup route.

## 2026-08-24 - Safari Rejection Badge Synchronization

### Summary

- Fixed the toolbar badge remaining after a successful popup rejection.
- Added a `popup.didDecide` worker message. A successful direct popup decision now synchronizes the
  decided request ID back to the worker before Safari destroys the popup document.
- Centralized worker badge updates so a zero-size request map clears Safari's badge with an empty
  string instead of setting the visible text `0`.
- Applied the same normalized badge update to preparation, polling cleanup, rejection, resolution,
  expiry, failure, and reject-all paths.
- Bumped the WebExtension manifest to `0.1.23` and the Mac Xcode diagnostic app/extension build to
  `4` to prevent Safari from reusing the faulty resources.

### Why

- macOS popup decisions now reach native directly to avoid worker contention. That intentionally
  bypassed the worker's non-authoritative routing map, but the toolbar badge was still derived from
  that map. The decision completed durably while the stale ID remained counted until later polling.
- Safari treats `"0"` as badge content; clearing requires `""`.

### Verification

- `node --check` passed for `background.js` and `popup.js`; the JavaScript suite passed 5 tests,
  including a deterministic one-request to empty-badge regression.
- Xcode 26.1.1 Run installed manifest `0.1.23`, containing-app build `4`. Safari Settings was
  verified with only the current manifest-version row enabled.
- In Safari Technology Preview, a local prototype connect request changed the toolbar item to
  `1 item`. Rejecting that exact request immediately removed the badge and returned the expected
  EIP-1193 4001 rejection to the page. No request was approved or signed.

### Follow-Up

- The badge remains worker-local routing status rather than an authoritative total of every native
  pending record. If product behavior requires recovery of badge counts after worker suspension,
  derive it from the native list in a separate reviewed change.

## 2026-08-23 - Popup Request Renderer Parity

### Summary

- Reworked the Safari toolbar popup to follow the old app web components' request hierarchy:
  request title and context, two-column site/details summary, request-specific Domain, Message,
  and transaction Details sections, account context, and Connect/Sign/Send/Add action labels.
- Expanded the native display-safe typed-data summary with primary type, domain version and
  chain, and ordered root message fields. The popup still receives no signing authority or
  raw approval params and submits only the persisted request ID.
- Kept transaction review deliberately undecoded: destination, value, a display-only estimated
  Network Fee, and a complete calldata hash plus byte count are shown without simulation or
  ABI/calldata decoding. Nonce, gas limit, gas price, max fee, and priority fee rows are hidden.
  The estimate uses `eth_estimateGas` and the effective fee cap through the shared resolver,
  never mutates canonical params, and reports an explicit unavailable state on RPC failure.
- Removed the generic emoji/card treatment, retained queue ordering, and made failed actions
  restore their original disabled state without allowing structured errors to render as
  `[object Object]`.
- Removed the duplicate in-content wallet header and fixed the active request's Reject and
  primary action footer to the bottom of the popup so long review details scroll behind an
  always-available decision surface.
- Replaced the popup body's fixed 360-point width with a 360-point minimum so request tables
  fill Safari's wider popup viewport with equal side padding.
- Removed the popup approval path's obsolete summary lookup for approval-era network switches,
  avoiding a duplicate fee-estimation round trip before signing. Bumped the WebExtension
  manifest to `0.1.14` for worker/resource cache invalidation.
- Resolved ordinary request and typed-data domain Chain rows through the shared persisted
  `NetworkStore`, showing names such as Ethereum instead of bare IDs. Unknown metadata falls
  back to `Chain N`, while add-network `Chain ID` details remain explicit. Bumped the
  WebExtension manifest to `0.1.15`.
- Documented the display-estimate versus signing-time-resolution boundary in the repository
  debugging skill.

### Verification

- `swift test`: 118 tests in 21 suites passed, including typed-data primary type/domain/message
  summaries and a hermetic network-fee estimate with low-level gas rows absent.
- `bunx oxfmt --write <changed extension resources>`,
  `bunx oxlint SafariExtension/Resources/popup.js`, and
  `node --check SafariExtension/Resources/popup.js` passed.
- `stupid-app doctor` completed with 0 failures and 0 warnings; `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and manifest `0.1.15` extension.
- Simulator Safari/OCR verified real popup rendering for personal message, typed-data, and
  transaction requests. Domain/message fields and long transaction details scrolled within
  the popup. A long typed-data request kept Reject and Sign at the same bottom position before
  and after scrolling, showed no duplicate in-content wallet header, and rendered its Domain
  table with equal left and right popup padding. Every verification request was rejected
  without signing or broadcasting.
- A live simulator transaction review showed Chain, Network Fee, and destination only; the fee
  was formatted in the active chain's native currency, and nonce/gas/fee-detail rows were
  absent. The request was rejected without signing or broadcasting.
- The simulator transaction popup rendered `Ethereum` for chain 1 instead of the decimal ID;
  the request was rejected without signing or broadcasting. Typed-data regression coverage
  verifies the same name resolution for its domain chain.
- The repository debugging skill passed `quick_validate.py`.
- `git diff --check` passed.

### Follow-Up

- Simulation and ABI/calldata decoding remain deferred by design.

## 2026-08-23 - Stale-While-Revalidate Total Balance

### Summary

- Added an atomic App Group cache for the last successfully aggregated native balance, bound
  to the active account so one account's total is never shown for another.
- Hydrated the cached total when the wallet view model initializes and stopped clearing the
  visible total at the start of a refresh.
- Successful refreshes replace and persist the total. Complete network or store failures keep
  an existing stale total visible; only a wallet without any cached or successful total shows
  Unavailable.
- Account deletion removes the matching cached total, and an in-flight response cannot restore
  state after the active account changes.

### Verification

- `swift format --in-place <changed Swift files>` completed.
- `swift test`: 118 tests in 21 suites passed, including account binding, case-insensitive
  lookup, mismatch rejection, persistence, and removal for the balance cache.
- `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and Safari extension.
- A successful simulator refresh created the App Group balance-cache file. An immediate app
  terminate and relaunch exposed the formatted total balance instead of a progress indicator
  while revalidation ran.
- `git diff --check` passed.

### Follow-Up

- None.

## 2026-08-23 - Account Menu Navigation Consolidation

### Summary

- Removed the standalone Settings cog and added a Settings item to the account menu.
- Moved Connected Apps out of the Settings list and added it directly to the account menu.
- Added familiar icons to Copy Address, Activity, Connected Apps, and Settings.
- Preserved Settings as a sheet and Connected Apps as a direct navigation push.

### Verification

- `swift format --in-place Sources/StupidWallet/ContentView.swift
  Sources/StupidWallet/SettingsView.swift` completed.
- `swift test`: 117 tests in 21 suites passed.
- `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and Safari extension.
- Simulator accessibility inspection found Copy Address, Activity, Connected Apps, and Settings
  in the account menu. Settings opened as a sheet containing Networks, Private Key, and Forget
  Account, with no duplicate Connected Apps row.
- `git diff --check` passed.

### Follow-Up

- None.

## 2026-08-23 - Activity Moved Into Account Menu

### Summary

- Moved the account blockie from the leading toolbar position into the former trailing
  Activity-button position beside Settings.
- Removed the standalone Activity clock button and added Activity to the account menu while
  retaining Copy Address and its shortened address subtitle.
- Preserved Activity as a navigation push rather than changing its presentation.

### Verification

- `swift format --in-place Sources/StupidWallet/ContentView.swift` completed.
- `swift test`: 117 tests in 21 suites passed.
- `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and Safari extension.
- Simulator accessibility inspection found the account button at the former trailing Activity
  position and no standalone clock button. Opening the account menu exposed Copy Address and
  Activity; selecting Activity pushed the existing activity list.
- `git diff --check` passed.

### Follow-Up

- None.

## 2026-08-23 - Legacy Wallet Reinstalled On iPhone

### Summary

- Reinstalled and launched the previously validated legacy wallet build on the paired
  physical iPhone under the production app and Safari extension bundle identities.
- Installed in place rather than uninstalling first so the production App Group and
  keychain state remain available for upgrade and migration testing.

### Verification

- Verified the legacy app and nested Safari extension signatures, production bundle IDs,
  App Group and keychain entitlements, unexpired development profile, and target-device
  provisioning before installation.
- `xcrun devicectl device install app --device <paired-device> <legacy-app>` acquired the
  device tunnel and reported the production app bundle installed successfully.
- `xcrun devicectl device process launch --device <paired-device> --terminate-existing
  co.za.stephancill.stupid-wallet` launched the installed legacy app successfully.

### Follow-Up

- A future rebuild migration test can upgrade this installation in place without first
  deleting the legacy app.

## 2026-08-23 - Signing-Time Transaction Nonce And Gas Resolution

### Summary

- Changed `eth_sendTransaction` preparation to persist only normalized, validated dapp intent.
  Missing nonce, gas limit, and legacy or EIP-1559 fee values are now fetched through the
  active shared RPC resolver immediately before authenticated signing.
- Kept the original params and payload digest immutable. Resolved signing params are stored
  separately on the terminal pending record and drive serialization and activity nonce
  persistence. Explicit dapp-provided nonce and gas caps remain unchanged.
- Changed transaction summaries to identify unresolved fields as latest, estimated, or
  resolved at signing rather than displaying a stale snapshot.
- Added a regression that prepares two sends before either is approved and proves their
  approvals fetch consecutive pending nonces after the first broadcast.

### Why

- Preparing requests in quick succession previously fetched the same pending nonce for each
  canonical record. Approving the first advanced the account nonce, so approving the second
  broadcast a stale nonce and failed with `nonce too low`.

### Verification

- `swift format --in-place <changed Swift files>` completed.
- `swift test`: 117 tests in 21 suites passed.
- The repository debugging skill passed `quick_validate.py` after documenting the
  `resolvedParams` diagnosis path.
- `stupid-app doctor` completed with 0 failures and 0 warnings; `stupid-app build`
  succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and
  launched the app and Safari extension. The containing app remained running after launch.
- `stupid-app run --network --udid <paired-device> --sudo /usr/bin/sudo` signed the app and
  nested extension, packaged the IPA, installed it over the saved network pairing, and
  launched the containing app on the physical iPhone.

### Follow-Up

- Repeat a quick-successive-send flow against a live dapp/RPC on the simulator or physical
  device before treating network behavior as independently proven.

## 2026-08-23 - Persisted Networks And Aggregate Balance

### Summary

- Added shared, locked `NetworkStore` persistence. Successful
  `wallet_switchEthereumChain` calls now make their target visible in Settings; chain 137 is
  recognized as Polygon, while unknown switched chains receive a generic decimal name.
- Confirmed `wallet_addEthereumChain` requests persist their chain ID and supplied name
  without turning dapp RPC suggestions into user overrides.
- Added Default Networks and Custom Networks sections, a separate Add... action, and a manual
  network form for name, decimal/hex chain ID, and RPC URL. Manual RPC endpoints must pass
  HTTPS, reachability, and exact `eth_chainId` validation before persistence.
- Restored the per-network Include in Total Balance toggle. Existing `customChains` names and
  `excludedFromBalance` choices are read from the production App Group, and inclusion changes
  continue to mirror the old preference key for upgrade continuity.
- Changed the home balance to fetch every included network concurrently and add full-width wei
  quantities without a BigInt dependency. Network metadata and the total refresh when the app
  returns to the foreground, and the total also refreshes after Settings closes.
- Expanded balance details now retain and display one named row per included network from the
  same RPC results used to calculate the aggregate. Zero and unavailable balances are omitted;
  if no non-zero rows remain, the chevron is hidden and the balance control is disabled.
- Extended the wagmi fixture with Polygon so the direct switch path can be exercised against
  chain 137.

### Why

- Active-chain persistence alone made switched networks usable but invisible to users. One
  shared metadata store now drives dapp additions, manual additions, Settings, activity names,
  and aggregate-balance selection without accepting untrusted RPC preferences.

### Verification

- `swift format --in-place <changed Swift files>` completed.
- `swift test`: 116 tests in 21 suites passed. Regressions cover direct Polygon switching and
  visibility, legacy network/include import, manual metadata persistence, include mirroring,
  ordered per-network results, and full-width aggregation across two RPC responses.
- `PrototypeDapp`: `bunx oxfmt --write src/App.tsx src/wagmi.ts`, `bunx oxlint .`, and
  `bun run build` passed with Polygon in the configured chain set.
- `stupid-app doctor` completed with 0 failures and 0 warnings; `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and extension. The Add... sheet exposed name, decimal/hex chain ID, and RPC URL
  fields, and Polygon details exposed chain ID 137, the Include toggle, and the shared default
  RPC endpoint. The home balance detail reported five included networks after Polygon was
  added, with separate Ethereum, Base, Arbitrum One, Optimism, and Polygon balance rows.
- Simulator verification with all five balances at zero showed no chevron, no popover, and an
  accessibility-disabled balance button. Unit coverage also distinguishes non-zero, zero, and
  unavailable native balance results.
- The connected wagmi fixture switched directly from Base to Polygon with no popup or
  authentication, reported chain 137, and Settings then listed Polygon under Custom Networks.
- `git diff --check` passed.

### Follow-Up

- Repeat network-addition visibility and aggregate-balance behavior on the physical device as
  part of the broader Gate 6 acceptance pass.

## 2026-08-23 - Immediate Authorized Network Switching

### Summary

- Removed `wallet_switchEthereumChain` from the Safari popup approval queue. A connected
  origin now receives an immediate native switch with no popup or biometric authentication.
- Native code remains authoritative: it requires the active wallet and exact origin/profile
  grant, validates standard `[chainObject].chainId` params, serializes persistence under the
  global switch lock, and returns `null` before the worker broadcasts `chainChanged`.
- `wallet_addEthereumChain` remains confirmation-based and dapp-supplied RPC URLs still never
  replace user preferences.
- Native preparation rejects new switch requests so a stale or modified worker cannot put
  them back into the approval queue. Recovery support remains for switch records persisted by
  older installed workers.
- Bumped the WebExtension manifest to `0.1.10` to invalidate Safari's cached worker.
- Updated the wagmi fixture's network control to toggle between Ethereum and Base and its
  busy copy to avoid claiming that every wallet response requires popup approval.

### Why

- The product owner chose immediate switching for already-connected sites; changing active
  chain state does not require private-key access or device-owner authentication.

### Verification

- `swift format --in-place <changed Swift files>` and
  `bunx oxfmt --write SafariExtension/Resources/background.js SafariExtension/Resources/manifest.json`
  completed.
- `swift test`: 114 tests in 21 suites passed, including immediate persistence,
  authorization/revocation, malformed params, no pending switch record, stale prepare
  rejection, stale approval invalidation, and approval-era journal recovery.
- `bunx oxlint SafariExtension/Resources/background.js` and
  `node --check SafariExtension/Resources/background.js` passed.
- `PrototypeDapp`: `bunx oxfmt --write src/App.tsx`, `bunx oxlint .`, and `bun run build`
  passed after correcting the toggle target to retain wagmi's `1 | 8453` chain-ID type.
- `stupid-app doctor` completed with 0 failures and 0 warnings; `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and manifest `0.1.10` Safari extension.
- The connected wagmi fixture switched Base -> Ethereum -> Base immediately. Its displayed
  chain changed from 8453 -> 1 -> 8453, the button target toggled accordingly, no popup or
  authentication appeared, and no switch pending record was created. Reload retained the
  connected account on chain 8453.
- The repository debugging skill passed `quick_validate.py` after recording the iOS 26
  compact-toolbar Page Menu location used to open the extension popup.
- `stupid-app run --network --udid <device> --sudo /usr/bin/sudo` signed, installed, and
  launched the final current app and nested manifest `0.1.10` extension on the paired iPhone.
- `git diff --check` passed.

### Follow-Up

- Repeat on the physical iPhone before closing the Gate 6 device acceptance work.

## 2026-08-23 - Current Build Installed On iPhone

### Summary

- Built, development-signed, installed, and launched the current app and nested Safari
  extension on the paired physical iPhone over the saved network connection.

### Verification

- `stupid-app doctor` completed with 0 failures and 0 warnings.
- `stupid-app device list` found the saved network pairing.
- `stupid-app run --network --udid <device> --sudo /usr/bin/sudo` signed the app and nested
  extension, packaged the IPA, installed it, and launched the production app bundle.

### Follow-Up

- Exercise the physical-device Gate 6 checklist, especially the modal Forget Account flow
  with a securely backed-up throwaway account.

## 2026-08-23 - Muted Read-Only RPC URL

### Summary

- Changed the effective RPC URL text on network details to the secondary foreground style.
- The separate Change action remains the only way to edit the endpoint.

### Why

- Muted text makes the displayed endpoint read as a non-editable value rather than an input.

### Verification

- `swift format --in-place Sources/StupidWallet/NetworksView.swift` completed.
- `swift test`: 113 tests in 21 suites passed.
- `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and Safari extension.
- Simulator visual inspection of Base network details confirmed that the endpoint text uses
  the muted secondary color while Change remains a blue action.
- `git diff --check` passed.

### Follow-Up

- None.

## 2026-08-23 - Modal Forget Account Confirmation

### Summary

- Replaced the adaptive Forget Account confirmation dialog with a modal SwiftUI alert.
- The destructive confirmation, cancellation, warning text, and deletion behavior are
  otherwise unchanged.

### Why

- `confirmationDialog` adapted to a popover presentation in the tested environment. Account
  deletion requires an explicitly modal confirmation surface.

### Verification

- `swift format --in-place Sources/StupidWallet/SettingsView.swift` completed.
- `swift test`: 113 tests in 21 suites passed.
- `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and Safari extension.
- Simulator accessibility inspection confirmed a centered modal alert containing the title,
  warning, destructive Forget Account action, and Cancel action. Cancel dismissed it without
  modifying the funded simulator wallet.

### Follow-Up

- Physical-device verification remains part of the Gate 6 acceptance pass.

## 2026-08-23 - Confirmed Forget Account Flow

### Summary

- Added a separate destructive Settings section containing Forget Account and a native
  confirmation dialog warning that the private key will be removed.
- Confirming removes the expected active new-format keychain item and shared account
  registration, clears matching retained migration material so the account is not
  automatically restored on relaunch, and revokes that account's legacy and normalized
  connected-site grants.
- The operation restores the active-account registration if keychain deletion fails and
  rejects stale account mismatches. Activity history and network preferences remain.
- Successful deletion dismisses Settings and returns the app to its setup screen; failures
  remain visible and produce an actionable alert.

### Why

- Simulator reprovisioning and user-directed account removal need an in-app path that does
  not leave the protected key behind or create a partial wallet registration.

### Verification

- `swift format --in-place <changed Swift files>` completed.
- `swift test`: 113 tests in 21 suites passed, including account-bound registration removal
  and account-scoped grant revocation regressions.
- `stupid-app doctor`: 0 failures and 0 warnings. `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and Safari extension. Accessibility inspection confirmed the separate destructive
  section and confirmation dialog.
- A disposable simulator completed create -> Settings -> Forget Account -> confirm and
  returned to setup. A metadata-only keychain query reported zero items under the wallet's
  new-format key service afterward. The disposable simulator was then deleted; the funded
  preferred simulator wallet was not modified.
- `git diff --check` passed.

### Follow-Up

- Repeat account forgetting on a physical device as part of the Gate 6 provisioning and
  keychain lifecycle acceptance pass.

## 2026-08-23 - Long-Press Transaction Hash Copy

### Summary

- Removed the persistent copy icon from the transaction hash row in Activity details.
- Long-pressing the hash now opens the compact system edit menu with a Copy action, without
  selecting the text or showing a context-menu preview.
- Recorded the reliable simulator held-touch command in the repository debugging skill;
  the existing simulator helper's long-press option performs only a tap plus host delay.

### Why

- Keeps the detail row visually quiet while preserving full-hash copying through the same
  compact menu treatment used by text selection, without exposing selection handles.

### Verification

- `swift format --in-place Sources/StupidWallet/ActivityView.swift` completed.
- `swift test`: 111 tests in 21 suites passed.
- `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and
  launched the app and Safari extension.
- Simulator visual/OCR inspection confirmed the hash row had no inline copy icon and an
  actual held touch opened the compact Copy edit menu without text selection or a context
  preview. Selecting Copy placed a complete 32-byte transaction hash on the simulator
  clipboard.
- The first iOS-target build exposed an `NSObject` property-name collision and missing Swift
  actor metadata on the Objective-C edit-menu delegate. Renaming the stored value and using
  an explicit pre-concurrency delegate conformance resolved both; the final build succeeded.

### Follow-Up

- None.

## 2026-08-23 - Activity Detail Number Formatting

### Summary

- Changed transaction hashes in Activity details from monospaced to the regular system
  body font.
- Converted persisted hexadecimal RPC block quantities to decimal integers for display.

### Why

- Activity details should use ordinary readable typography and present block heights as
  familiar decimal numbers rather than JSON-RPC quantities.

### Verification

- `swift format --in-place Sources/StupidWallet/ActivityView.swift` completed.
- `swift test`: 111 tests in 21 suites passed.
- `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and
  launched the app and Safari extension.
- Simulator visual/OCR inspection confirmed the transaction hash used the regular system
  font and a confirmed transaction's hexadecimal RPC block quantity rendered as a decimal
  integer.

### Follow-Up

- Activity persistence continues to retain the node's original block-number string.

## 2026-08-23 - Anchored Balance Details Popover

### Summary

- Replaced the balance disclosure menu with an anchored popover that opens beneath the
  balance button.
- The balance button remains visible while its selected-chain balance detail is shown.
- The detail uses the regular system body font rather than monospaced text.

### Why

- The system toolbar-style menu expanded in place and visually replaced the large balance
  control instead of presenting its detail below it.

### Verification

- `swift format --in-place Sources/StupidWallet/ContentView.swift` completed.
- `swift test`: 111 tests in 21 suites passed.
- `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and
  launched the app and Safari extension.
- Simulator visual/OCR inspection confirmed the large balance button remained visible,
  its chevron changed direction, and the selected-chain balance detail appeared in a
  separate anchored popover directly beneath it.

### Follow-Up

- None.

## 2026-08-23 - Home Address Menu

### Summary

- Moved the wallet address affordance from beneath the centered balance to a top-leading
  account blockie.
- Pressing the blockie now opens a native menu containing a Copy Address action with the
  shortened wallet address as a native secondary subtitle; the action copies the full
  address.
- Rendered the toolbar blockie at its actual 28-point control size so the UIKit menu button
  does not clip its top and bottom edges.

### Why

- Keeps the balance screen focused on the selected chain balance while retaining quick
  access to the wallet address.

### Verification

- `swift format --in-place Sources/StupidWallet/ContentView.swift` completed.
- `swift test`: 111 tests in 21 suites passed.
- `stupid-app doctor`: 0 failures and 0 warnings. `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and
  launched the app and Safari extension.
- Simulator visual/OCR inspection confirmed the centered address was absent, the
  top-leading blockie rendered without edge clipping, and pressing it exposed the Copy
  Address action with a shortened native secondary subtitle. Selecting it copied a valid
  20-byte Ethereum address to the simulator clipboard.

### Follow-Up

- None.

## 2026-08-23 - Single RPC Endpoint Network UI

### Summary

- Removed the misleading multi-RPC list and Add RPC URL action from network details.
- Each chain now displays exactly one effective RPC URL. The user can replace it through a
  Change RPC URL sheet or restore the Stupidtech default when an override is active.
- The endpoint uses the standard system body font rather than monospaced text.
- The RPC section uses a plain Change action with no icon or explanatory footer.
- Kept the existing one-value-per-chain persistence, chain-ID validation, HTTPS policy, and
  shared app/extension resolver unchanged.

### Verification

- `swift format --in-place Sources/StupidWallet/NetworksView.swift` completed.
- `swift test`: 111 tests in 21 suites passed.
- `stupid-app doctor`: 0 failures and 0 warnings. `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and Safari extension.
- Simulator accessibility inspection of Base network details exposed only the Chain ID and
  Change RPC URL actions; Add RPC URL and multi-endpoint controls were absent.

### Follow-Up

- None.

## 2026-08-23 - Normalized And Safari-Profile-Bound Grants

### Summary

- Added a V2 connected-site grant store keyed by normalized scheme, hostname, effective
  port, and Safari profile identifier when native Safari supplies `SFExtensionProfileKey`.
- New grants also mirror the legacy hostname-only `connectedSites` dictionary so the old app
  can continue reading and disconnecting sites.
- Bound canonical pending requests to the native Safari profile. Pending list, summary,
  status, approval, and rejection operations filter or reject across profile boundaries;
  profile identity never comes from page JavaScript.
- Implemented the product owner's compatibility choice: pre-existing hostname-only grants
  remain authorized. Once a domain reconnects and receives any V2 grant, authorization for
  that domain requires an exact normalized origin/profile match and no longer falls back to
  the mirrored hostname entry.
- Updated Connected Apps disconnection to remove the selected normalized profile/origin
  grant while preserving the old screen presentation.

### Verification

- Added regressions proving scheme/port separation, Safari-profile separation, cross-profile
  approval rejection, normalized reconnect behavior, and continued legacy authorization.
- `swift test`: 111 tests in 21 suites passed.
- `stupid-app doctor`: 0 failures and 0 warnings. `stupid-app build` succeeded.
- `git diff --check` passed.

### Follow-Up

- Verify the concrete runtime type and stability of `SFExtensionProfileKey` on physical
  iOS 17+ devices and exercise two Safari profiles end to end.
- The retained hostname fallback is intentionally weaker. Removing it requires a later
  product decision and user-visible reconnect path.

## 2026-08-23 - BIP-39 Seed Import And Verified Provisioning

### Summary

- Implemented English BIP-39 vocabulary/checksum validation, NFKD normalization,
  PBKDF2-HMAC-SHA512 seed derivation, and BIP-32 private derivation for the old app's first
  Ethereum account path, `m/44'/60'/0'/0/0`.
- Added compressed public-key serialization and private-key tweak-add through the existing
  vendored libsecp256k1 target. No BigInt, CryptoSwift, Dawn, MnemonicSwift runtime package,
  or general wallet SDK was added.
- Vendored only MnemonicSwift 2.2.5's BIP-39 English vocabulary with retained copyright and
  MIT provenance in `THIRD_PARTY_NOTICES.md`; all validation and derivation code is
  project-owned.
- Wired seed phrases into the old-app-compatible import screen and added specific word-count,
  unknown-word, checksum, and derivation errors.
- Unified create, raw-key import, and seed import provisioning. A new key is saved under
  `.userPresence`, authenticated back out with a fresh context, used for a sign-and-recover
  self-test, and only then registered in the App Group. Failure or cancellation removes the
  newly saved key. App Group registration is now throwing instead of silently ignoring a
  failed write.
- Updated migration saving to use the same loud App Group registration behavior and remove
  a newly saved key if registration fails.

### Verification

- The standard Hardhat mnemonic derived private key
  `ac0974...ff80` and first address `0xf39F...2266`, matching independent ecosystem vectors.
- Regression coverage rejects an unknown BIP-39 word and a valid-vocabulary phrase with an
  invalid checksum.
- `swift test`: 109 tests in 21 suites passed.
- `stupid-app build` succeeded, and
  `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and Safari extension.
- `git diff --check` passed.

### Follow-Up

- Prove create, private-key import, seed import, cancellation rollback, backup, and Safari
  signing on a physical device. Hermetic tests do not prove LocalAuthentication/keychain
  lifecycle behavior.
- Complete the normalized origin + effective port + Safari profile grant migration without
  breaking the legacy hostname store.

## 2026-08-23 - Gate 6 Old-App Screen Parity And Wallet Settings

### Summary

- Replaced the diagnostic containing-app shell with the shipped app's Gate 6 SwiftUI screen
  hierarchy and presentation: welcome, import, wallet home, Settings, Connected Apps,
  Networks/RPC editor, authenticated Private Key reveal, Activity, and activity details.
- Restored the old home treatment including the large diamond-prefixed balance, disclosure
  menu, deterministic address blockie, shortened copyable address, and clock/gear toolbar.
- Added strict raw private-key import, operation-specific authenticated private-key export,
  selected-chain native balance reads, full-width quantity formatting, and atomic persisted
  RPC overrides shared by the app and Safari extension.
- RPC overrides are validated for transport security, reachability, and exact chain identity
  before persistence. Backup plaintext is privacy-sensitive and clears after 60 seconds,
  when the scene becomes inactive, or when the view disappears; pasteboard copies are local
  and expire.
- The containing app now attempts the already-proven old-format migration only when old
  material exists and no active new-format wallet is registered. Fixed the production
  migration backend's new-wallet check to include the shared WalletStore file.
- Preserved the new privacy and RPC boundaries instead of copying old behavior: the home
  shows only the selected chain's native balance, signature activity stays redacted, and
  dapp RPC suggestions are not silently saved.

### Verification

- `swift format --in-place --recursive Sources Tests` completed.
- `swift test`: 107 tests in 20 suites passed, including new persisted-RPC and full-width
  native-balance formatting coverage.
- `stupid-app doctor`: 0 failures and 0 warnings. `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched
  the app and Safari extension.
- Simulator accessibility inspection confirmed the wallet home toolbar/address, Settings
  actions, and the Networks list containing Ethereum, Base, Arbitrum One, and Optimism.

### Follow-Up

- BIP-39 seed-phrase import and BIP-32 derivation are still unimplemented; the matching old
  import screen currently reports this limitation rather than accepting an unvalidated
  phrase.
- Complete authenticated provisioning verification/rollback and physical-device tests for
  create, raw import, backup reveal/cancellation/timeout, and automatic migration launch.
- Migrate hostname-only legacy grants to normalized scheme + effective port + Safari profile
  identity without breaking installed-wallet compatibility.
- Reviewed wallet deletion/logout, custom chain metadata, ENS/avatar resolution, aggregate
  balances, and richer activity details remain later work.

## 2026-08-23 - SQLite Activity And Base Receipt Polling

### Summary

- Added `ActivityStore`, extending the existing shared App Group `Activity.sqlite` schema
  in place so installed transaction and signature history remains readable.
- Transaction activity binds the canonical request, chain, account, origin, nonce, and
  returned hash. Receipt refresh uses the shared RPC resolver and persists submitted,
  pending, confirmed, reverted, dropped, and replaced lifecycle states.
- Missing transactions remain non-terminal during a propagation grace period. Afterward,
  the latest account nonce distinguishes a dropped broadcast from a replacement.
- Signature activity stores only a digest plus request metadata; new rows do not persist
  plaintext messages or signatures.
- Added a minimal app activity list with cancellable foreground polling and explicit refresh.

### Verification

- `swift test`: 105 tests in 19 suites passed, including SQLite reopen, unified transaction
  and signature reads, broadcast binding, receipt confirmation, and dropped/replaced
  classification.
- `stupid-app doctor`: 0 failures and 0 warnings. `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` installed and launched the app
  and extension.
- A funded Base simulator wallet completed a zero-value self-transfer through the dapp,
  canonical Safari popup, authenticated signer, and broadcast path. The dapp received the
  same hash persisted in SQLite. Configured and independent RPCs both returned receipt
  status `0x1`; recovered sender and destination matched the simulator wallet and gas used
  was 21,000.
- Relaunching the app and selecting Refresh moved the durable row from `submitted` to
  `confirmed`, persisted the block number, and visibly rendered the confirmed Base activity.

### Follow-Up

- Continue Gate 6 with wallet import/backup, balance and RPC-override screens, and the
  connected-apps list/disconnect UI.
- Add richer activity details after the core wallet-management screens.

## 2026-08-23 - Repository-Wide Debugging Skill

### Summary

- Added `skills/stupid-wallet-debugging/SKILL.md`, an evidence-first workflow covering the
  dapp/provider, isolated bridge, background worker, toolbar popup, native extension
  handler, WalletCore, App Group state, keychain authentication, RPC routing, signing,
  broadcast, and independent chain verification.
- Added project `opencode.json` registration for the root `skills/` directory so OpenCode
  discovers the repository skill after restart.
- Added an `AGENTS.md` requirement to read the skill for relevant investigations and to
  update it whenever debugging reveals a reusable command, failure signature, stack
  boundary, simulator interaction, or safety rule.
- The skill records known operational sharp edges without exposing user-linked wallet
  activity: Safari worker caching, exact passthrough method casing, durable request-state
  interpretation, popup scrolling, multi-request dapp flows, structured errors, EIP-712
  width handling, and safe on-chain verification.

### Verification

- The skill creator's `quick_validate.py` reported `Skill is valid!`.
- `git diff --check` passed and no generated placeholder resources remain.

### Follow-Up

- Keep the skill current as the app gains activity storage, receipt polling, additional
  wallet methods, and macOS Safari support.

## 2026-08-23 - Permit2 Typed-Data And Popup Error Fix

### Summary

- Investigated `[object Object]` appearing above Uniswap's Permit2 approval card. The
  popup stringified a structured native error instead of reading its `message` property.
- The preceding on-chain token allowance transaction had succeeded; the subsequent
  Permit2 `eth_signTypedData_v4` request failed because EIP-712 integer parsing converted
  values through host `Int`. Permit2 uses maximum `uint160` allowance plus `uint48` fields.
- Added full-width unsigned decimal/hex parsing into 32-byte EIP-712 words with declared
  width enforcement, fixed popup error-message extraction, and bumped the extension
  manifest to `0.1.9`.

### Verification

- A Permit2 digest vector with maximum `uint160` and `uint48` values matches viem
  byte-for-byte.
- `swift format` and `oxfmt` completed; `oxlint` and `node --check` passed.
- `swift test`: 100 tests in 18 suites passed.
- `stupid-app run --simulator --udid <preferred-simulator>` installed and launched the
  `0.1.9` extension.

### Follow-Up

- The user redirected the session to documentation work before the post-fix live
  USDC-to-ETH Permit2 approval could be retried. Complete that simulator verification
  before claiming the reverse swap works end to end.

## 2026-08-23 - Permit2 Typed Data Fix And Reverse Swap

### Summary

- Reproduced `[object Object]` above a Uniswap Permit2 approval card. The popup stringified
  a structured native error instead of reading its `message`; it now displays structured
  errors correctly.
- The underlying `eth_signTypedData_v4` request failed because EIP-712 integer parsing used
  host `Int`. Permit2 supplied a maximum `uint160` allowance plus `uint48` expiration and
  nonce fields. Unsigned integers now parse decimal or hex into 32-byte values and reject
  values outside the declared `uintN` width.
- Bumped the extension manifest to `0.1.9`, completed the authorized Permit2 signature, and
  completed a small USDC-to-ETH swap on Base.

### Verification

- Pinned the exact Permit2 digest against viem `hashTypedData`; the new `uint160`/`uint48`
  vector passed.
- Added a service-level regression proving the standard `[address, jsonString]` Permit2
  request signs and reaches `consumed`.
- `swift test`: 101 tests in 18 suites passed.
- Extension `oxfmt`, `oxlint`, and `node --check` passed.
- `stupid-app run --simulator --udid <preferred-simulator>` installed and launched the
  `0.1.9` extension. The live popup signed Permit2 without an error toast, then reviewed
  and broadcast the swap transaction.
- The first broadcast returned a hash but was absent from the configured and independent
  Base nodes; latest and pending nonces were equal, proving it had not propagated. A fresh
  canonical replacement used the same nonce and mined successfully. The receipt status was
  `0x1`, transfer logs showed the exact authorized USDC input, and balances reflected the
  expected token decrease and native output net of gas.

### Follow-Up

- Durable activity and receipt polling should distinguish a returned broadcast hash from
  observed network propagation and surface dropped transactions instead of treating the
  immediate RPC response as final lifecycle success.

## 2026-08-22 - Uniswap Passthrough Casing Fix And Live Swap

### Summary

- Superseded the earlier cache-only diagnosis. Repeated Uniswap attempts showed that the
  failure was deterministic when the app needed a fresh `eth_blockNumber` read: the
  background worker lowercased the method for classification and forwarded
  `eth_blocknumber` to the case-sensitive Base RPC.
- Changed generic passthrough to forward the page's original method spelling unchanged.
  Wallet-owned classification remains case-insensitive. Bumped the WebExtension manifest
  to `0.1.8` to ensure Safari loads the corrected worker, and removed all temporary
  diagnostics.
- Executed the authorized small ETH-to-USDC Base swap through Uniswap, canonical popup
  review, authenticated key release, raw transaction broadcast, and dapp completion.

### Verification

- Before the fix, live diagnostics showed `eth_blockNumber` returning an upstream error
  and Uniswap never called a send method or created a pending record.
- `oxfmt`, `oxlint`, and `node --check` passed for the extension resources.
- `swift test`: 99 tests in 17 suites passed.
- `stupid-app run --simulator --udid <preferred-simulator>` installed and launched the
  corrected `0.1.8` extension.
- The same Base ETH/USDC URL and input immediately created a canonical type-2 transaction.
  Approval consumed the request and returned a transaction hash. Independent Base RPC
  checks confirmed the expected sender and native value, receipt status `0x1`, and a USDC
  transfer of approximately the quoted output to the simulator wallet.

### Follow-Up

- Add a dependency-free JavaScript routing test harness so exact method preservation is
  covered automatically; the current live Uniswap regression and syntax/lint checks cover
  this fix operationally.
- `wallet_requestPermissions` and `wallet_getCapabilities` remain unsupported probes and
  pass through unchanged. Uniswap tolerates their errors and uses `eth_sendTransaction`.

## 2026-08-22 - Uniswap Base Swap Worker Cache Invalidation

### Summary

- Reproduced an immediate Uniswap ETH-to-USDC swap failure on Base. The failing attempt
  created no native pending request, so it failed before canonical review, signing, or
  broadcast.
- Reopened the swap with Base ETH and USDC selected through URL parameters and captured
  the provider behavior without retaining request data. Uniswap's actual swap request was
  a standard EIP-1559 `eth_sendTransaction` already supported by the current native core.
- A fresh install under a new WebExtension manifest version made the same amount and
  transaction reach the canonical Safari popup immediately. Bumped the final manifest to
  `0.1.5` so Safari invalidates the stale `0.1.3` service worker; temporary diagnostics
  were removed before the final build.

### Verification

- `swift test`: 99 tests in 17 suites passed.
- Extension resources: `oxfmt`, `oxlint`, and `node --check` passed with no
  warnings or errors.
- `stupid-app doctor`: 0 failures and 0 warnings.
- `stupid-app run --simulator --udid <preferred-simulator>` installed and launched the
  versioned extension.
- Simulator Safari loaded
  `https://app.uniswap.org/swap?chain=base&inputCurrency=NATIVE&outputCurrency=<base-usdc>`;
  entering `0.0001` ETH and confirming Uniswap's review created a canonical Base send
  request and displayed the native transaction popup. The request was cancelled rather
  than approved, so verification spent no funds.

### Follow-Up

- Uniswap also probes `wallet_requestPermissions` and `wallet_getCapabilities`; these are
  not required for its ordinary `eth_sendTransaction` fallback and remain outside the
  currently handled method subset. Add them only with reviewed EIP-2255/EIP-5792 behavior,
  not as dapp-specific stubs.

## 2026-08-22 - Persisted Active Chain And Approved Switching

### Summary

- Added `ChainStore`, which persists the normalized decimal active chain in the shared App
  Group and defaults only a genuinely missing first-run file to mainnet. Malformed or
  unavailable persistence fails loudly.
- Native state now authoritatively answers `eth_chainId`/`net_version` and selects the chain
  for prepare and passthrough; JavaScript-supplied chain metadata is ignored.
- Approved `wallet_switchEthereumChain` persists its target, while
  `wallet_addEthereumChain` remains consent-only. Chain changes require a connected origin
  at both preparation and approval.
- Added stale-request rejection (`4901`), a global advisory switch lock, and a write-ahead
  journal that recovers the previous or target chain from durable request consumption after
  interruption. This prevents readers from observing an uncommitted switch.
- Added canonical cross-tab `chainChanged` delivery, initial provider bootstrap from native
  state, and recovery-time rebroadcast. The provider no longer announces a guessed chain.
- Restored the wagmi fixture to mainnet + Base and bumped the extension manifest to `0.1.3`.

### Verification

- `swift test`: 99 tests in 17 suites passed, including persistence/normalization,
  add-versus-switch semantics, unauthorized preparation, authorization revocation before
  approval, stale queued requests, switch journal recovery, and lock exclusion.
- `PrototypeDapp`: `oxlint` and `bun run build` passed; extension `oxfmt`, `oxlint`, and
  `node --check` passed.
- `stupid-app doctor`: 0 failures and 0 warnings.
- `stupid-app run --simulator --udid <preferred-simulator>` installed and launched the app
  and manifest `0.1.3` extension.
- Simulator Safari started the connected dapp on chain 1, rendered a canonical Ethereum
  “Switch network” popup for Base, approved without key access, updated wagmi to chain 8453,
  and persisted decimal `8453` in the shared App Group.
- After Safari reload, reconnect used the existing grant and reported chain 8453, confirming
  extension restart/bootstrap reads native persisted state rather than a worker constant.

### Follow-Up

- Add SQLite transaction activity and receipt polling.
- The legacy hostname-only grant remains a locked compatibility limitation: it does not yet
  separate scheme, effective port, or Safari profile for chain-change authorization.

## 2026-08-22 - Live Base Transaction Accepted

### Summary

- Temporarily switched the injected provider and wagmi fixture from hardcoded mainnet to
  Base (`8453` / `0x2105`) for a funded simulator send proof; bumped the WebExtension
  manifest to `0.1.2` to invalidate stale worker state.
- Changed the dapp transaction to a zero-value self-transfer and removed its deterministic
  nonce, gas, and gas-price fields so native RPC preparation supplied all three.
- Completed the full simulator flow through Safari popup review and keychain-backed signing.
  The wallet broadcast the signed transaction and the dapp resolved to the node-returned
  transaction hash.

### Verification

- Base RPC showed the simulator test account had sufficient native ETH before the test.
- `swift test`: 91 tests in 16 suites passed.
- `PrototypeDapp`: `oxfmt`, `oxlint`, and `bun run build` passed.
- Extension resources: `oxfmt`, `oxlint`, and `node --check` passed.
- `stupid-app run --simulator --udid <preferred-simulator>` assembled, installed, and
  launched the Base-configured app and extension.
- The native pending record contained canonical Base fields populated by RPC preparation:
  nonce `0x0`, gas limit `0x5208`, and a node-provided legacy gas price. The popup displayed
  Base, the self-transfer destination, nonce, gas limit, and gas price before approval.
- `cast tx <tx-hash> --rpc-url https://evm.stupidtech.net/v1/8453 --json` confirmed chain
  `0x2105`, zero value, empty calldata, the expected recovered simulator signer, and the
  returned hash.
- `cast receipt <tx-hash> --rpc-url https://evm.stupidtech.net/v1/8453 --json` returned
  status `0x1` and gas used `0x5208` (21,000).

### Follow-Up

- Replace the temporary Base compile-time constant with persisted active-chain state and
  make approved chain switches update it.
- Add SQLite transaction activity and receipt polling now that the live receipt path is
  proven. Physical-device broadcasting remains a separate optional verification.

## 2026-08-22 - Gate 6 Transaction Preparation And Broadcast

### Summary

- Added canonical `eth_sendTransaction` preparation through the shared RPC resolver:
  missing nonce, gas limit, and legacy or EIP-1559 fees are fetched before the pending
  request is persisted and bound.
- Added complete signed legacy and type-2 serialization. Approval now submits the raw
  transaction through `eth_sendRawTransaction` and returns the node's 32-byte transaction
  hash instead of returning signature bytes.
- Corrected the EIP-1559 signing preimage to contain the nine unsigned fields only. The
  previous implementation incorrectly appended empty `yParity`, `r`, and `s` fields.
- Added nonce, gas limit, and fee rows to the canonical popup summary. Malformed or
  account/chain-mismatched transactions fail before persistence.
- Added durable terminal failure state and structured error persistence so a node or
  transport submission failure reaches the polling dapp instead of leaving it pending.
- Added cross-process advisory locking for approve/reject, signer-to-record account
  revalidation, approval-time semantic revalidation, strict supported-field and alias
  handling, explicit contract-creation review text, and returned-hash verification.
- Structured RPC error data is preserved through immediate preparation failures and
  persisted broadcast failures; expired requests now terminate browser polling.
- Removed unused worker bindings surfaced by JavaScript linting.

### Why

- Gate 6 requires `eth_sendTransaction` to prepare, sign, broadcast, and return a
  transaction hash through the same resolver used by generic RPC traffic. Preparation
  must happen before approval so the displayed and signed transaction are identical.

### Verification

- `swift test`: 91 tests in 16 suites passed, including missing-field preparation,
  legacy and EIP-1559 fee handling, malformed-input rejection, successful broadcast,
  durable structured submission errors, signer replacement, atomic claims, unsupported
  fields, alias conflicts, hash mismatch, persisted-request revalidation, and signed raw
  transaction vectors.
- viem `serializeTransaction`, `keccak256`, and `signTransaction` independently matched
  the corrected EIP-1559 preimage/hash and complete legacy/type-2 signed bytes.
- `swift format` completed for changed Swift files. `swift format lint --recursive Sources
  Tests` reported only pre-existing warnings in unrelated files.
- `oxfmt`, `oxlint`, and `node --check` passed for the changed extension worker.
- `stupid-app doctor` completed with 0 failures and 0 warnings; `stupid-app build`
  succeeded.
- `stupid-app run --network --udid <device> --sudo /usr/bin/sudo` signed the app and nested
  extension and installed the final build on the physical iPhone. The first final run
  verified installation but CoreDevice returned no launch output; an immediate retry
  installed and launched the same current build successfully.

### Follow-Up

- Deliberately submit a funded physical-device transaction and confirm recovered signer,
  returned hash, network acceptance, and receipt. This verification was not triggered
  automatically because it spends gas.
- Add SQLite activity logging and receipt polling, then continue the remaining Gate 6 app
  flows.

## 2026-08-22 - Gate 5 Physical-Device Proof Completed

### Summary

- Completed the Gate 5 wagmi approval flow on the physical iPhone through the Safari
  toolbar popup: connect, message, typed-data, transaction, and chain approvals.
- Confirmed reconnect after an existing grant did not enqueue a duplicate approval,
  rejection returned EIP-1193 `4001`, and concurrent requests followed creation-order
  queueing.
- Gate 5 is now complete; the maintained next work advances to Gate 6.

### Verification

- Served the wagmi dapp from Bun/Vite on the local network and loaded it in iPhone Safari.
- Manually exercised the complete popup flow on the physical device and confirmed the
  expected approval, rejection, reconnect, and queue behavior.

### Follow-Up

- Begin Gate 6 with transaction preparation and broadcast, wallet import/backup, and the
  connected-sites app UI.

## 2026-08-22 - Current Build Deployed To Physical iPhone

### Summary

- Built, development-signed, installed, and launched the current app and nested Safari
  extension on the paired physical iPhone over the network.

### Verification

- `stupid-app doctor` completed with 0 failures and 0 warnings.
- `stupid-app device list` found the saved network pairing.
- `stupid-app run --network --udid <device> --sudo /usr/bin/sudo` assembled and signed
  the app and extension, packaged the IPA, installed it, and launched the production app
  bundle successfully.

### Follow-Up

- Drive the physical-device wagmi approval flow to finish Gate 5.

## 2026-08-22 - Wagmi Dapp Simulator E2E Completed

### Summary

- Completed the new wagmi dapp flow on the preferred iOS simulator: connect,
  `personal_sign`, `eth_signTypedData_v4`, `eth_sendTransaction`, chain rejection and
  approval, `wallet_disconnect`, and reconnect authorization.
- Fixed the post-connect upstream failure: `background.js` lowercased methods but compared
  chain ID against mixed-case `eth_chainId`, so wagmi's follow-up chain query incorrectly
  reached RPC passthrough. The comparison now uses `eth_chainid`.
- Added `Hex.quantityData(hex:)` and routed transaction quantity fields through it. This
  accepts canonical odd-nibble JSON-RPC quantities such as viem's `0x0` while retaining
  strict even-length parsing for calldata and byte fields. Existing legacy/EIP-1559
  cross-implementation vectors now use canonical no-leading-zero quantities.
- Updated the test dapp to await and report connect results, skip wagmi's optional
  permissions probe, provide deterministic complete legacy transaction fields, and call
  `wallet_disconnect` before clearing wagmi state. Bumped the WebExtension manifest to
  `0.1.1` to invalidate stale simulator service-worker state after resource changes.

### Verification

- `swift format --in-place` completed for the changed Swift files.
- `swift test`: 75 tests in 15 suites passed, including unchanged transaction preimage
  bytes and digests with canonical odd-nibble quantity inputs.
- `stupid-app doctor`: 0 failures and 0 warnings.
- Repeated `stupid-app run --simulator --udid <preferred-simulator>` runs assembled,
  installed, and launched the app and Safari extension successfully.
- `PrototypeDapp`: `bunx oxfmt --write src/App.tsx`, `bunx oxlint .`, and `bun run build`
  passed. `node --check` passed for the extension scripts.
- Simulator popup/OCR results:
  - connect resolved to the account and wagmi reported chain 1;
  - message and typed-data approvals each returned a 65-byte signature;
  - the complete legacy transaction returned a signed raw payload (broadcast remains
    intentionally unimplemented);
  - rejecting chain switch returned EIP-1193 `4001`, then approving it resolved chain 1;
  - `wallet_disconnect` returned true and restored the Connect button;
  - reconnect created a fresh canonical connect request, proving grant revocation.
- Failed/incomplete transaction attempts were rejected through the popup's normal Cancel
  path before retrying; persisted pending files were never edited to bypass policy.

### Follow-Up

- Repeat the complete flow on the physical iPhone to close Gate 5's authoritative popup,
  authentication, keychain-group, and lifecycle proof.
- Gate 6 must prepare missing transaction fields from RPC and broadcast the signed payload;
  the dapp currently supplies deterministic fields only to exercise canonical signing.

## 2026-08-22 - Wagmi Dapp Simulator E2E Blocked After Connect Approval

### Summary

- Rebuilt, installed, and launched the current app and extension on the preferred iOS
  simulator, then served the new wagmi dapp on loopback and exercised connect through the
  Safari toolbar popup.
- Native preparation and review worked: the popup rendered the canonical connect card,
  approval consumed the matching App Group pending record, and a repeat account request
  did not create another pending record, consistent with a persisted connection grant.
- The dapp did not enter wagmi's connected state after approval. Updated its connect
  button to await `connectAsync` through the existing result/error reporter; this exposed
  an EIP-1193 `-32603` upstream RPC failure instead of leaving the failure invisible.
- An orphaned earlier localhost request initially occupied the queue head. It was rejected
  through the normal popup path; no persisted files were edited to bypass policy.

### Verification

- `stupid-app doctor`: 0 failures and 0 warnings.
- `stupid-app run --simulator --udid <preferred-simulator>`: app and extension assembled,
  installed, and launched successfully.
- `swift test`: 75 tests in 15 suites passed.
- `PrototypeDapp`: `bunx oxfmt --write src/App.tsx`, `bunx oxlint .`, and `bun run build`
  passed; Vite served the dapp at `http://127.0.0.1:5173/`.
- Simulator OCR confirmed the canonical connect card, normal rejection of the orphaned
  request, approval of the active loopback request, and removal of the pending notice.
  The consumed record contained the approved account-array result.
- The awaited wagmi mutation displayed `eth_requestAccounts failed: -32603 All upstrea…`;
  the remaining text was clipped by the simulator viewport. UI automation was stopped
  after the subsequent scroll interaction stalled.

### Follow-Up

- Capture the complete connector error and determine whether wagmi's
  `wallet_requestPermissions` probe is incorrectly reaching generic RPC passthrough and
  contaminating connect. Connection must not depend on an upstream node implementing a
  wallet-owned permissions method.
- Re-run personal-sign, typed-data, transaction, chain-switch, reject, and disconnect only
  after the dapp reaches connected state. `eth_sendTransaction` is still expected to
  return a signed raw payload rather than broadcast in the current Gate 6 implementation.

## 2026-08-22 - Connected-Site Grants + EIP-1193 Standard Params + Wagmi Dapp

### Summary

- **Connected-site grants (Gate 6 head start):** added `ConnectedSitesStore` +
  `ConnectedSite` to `StupidWalletCore`, persisting dapp connection grants in the SAME
  shared App Group `UserDefaults` key the legacy app used (`connectedSites`,
  `[hostname: {address, connectedAt}]` ISO-8601 with fractional-seconds tolerance). The
  shipped new app therefore sees entrenched users' existing connections with no migration.
  Persisted identity is the lowercased hostname (legacy shape); `Origin.normalize`
  (scheme+port) remains available in memory for review/validation.
- **Approval flow now establishes the grant:** `WalletService.approve` records a
  connection when a `.connect` kind (`eth_requestAccounts`/`wallet_connect`) is approved.
  Added `WalletService.isConnected/connect/disconnect/connectedSitesList`, native handler
  actions `isConnected`, `listSites`, `disconnectSite`, and background.js gating:
  - `eth_accounts` returns `[]` when the origin has no grant (rather than always the
    account).
  - `eth_requestAccounts`/`wallet_connect` short-circuit to the account when a grant
    exists — fixes "the popup shows a connect card ahead of my signature request" on the
    physical device, which was the queued duplicate connect from the dapp's unconditional
    `eth_requestAccounts` re-call.
  - `wallet_disconnect` revokes the grant.
- **Standard EIP-1193 param shapes accepted natively:** `personal_sign` params are
  `[messageHex, address]` (message first) as viem/wagmi and MetaMask send them; the
  signable digest, summary message row, and tests were corrected to this order.
  `eth_signTypedData_v4` accepts `[address, jsonString]` (unwraps to the EIP-712 object
  the hasher consumes; bare-object canonical form still accepted for hermetic tests).
  `wallet_addEthereumChain`/`wallet_switchEthereumChain` summaries accept `[chainObject]`
  and read the standard `chainId` key. This unblocks driving typed-data/send/chain through
  a real dapp.
- **Test dapp rewritten:** `PrototypeDapp` is now a wagmi (v3) + viem + React + Vite app
  scaffolded with `bun create wagmi --template vite-react --bun`, with hooks for connect
  (`injected()` connector through the Safari-extension provider), `personal_sign`,
  `eth_signTypedData_v4`, `eth_sendTransaction` (value 0n to a burn address),
  `wallet_switchEthereumChain` (→ chain 1), and disconnect. Dev server runs `--host` on
  port 5173 for the physical iPhone. oxlint/oxfmt clean; `tsc && vite build` passes.
- Extension JavaScript was formatted with oxfmt (no repo formatter was configured) and
  re-checked with `node --check`.

### Why

- The physical-device Gate 5 proof surfaced a UX blocker: after connecting, every signing
  button in the old dapp re-called `eth_requestAccounts`, enqueueing a second connect
  approval ahead of the signature. The wallet had no durable notion of "connected", so it
  could not skip the duplicate approval. The old app solved this with App Group
  `UserDefaults` "connectedSites" grants gated in the extension; the product decision was
  to replicate that system (shared key, shared shape) rather than invent a new store.
- viem/wagmi send standard EIP-1193 params; the prototype's non-standard shapes would have
  failed typed-data, chain, and message flows when driven from the real dapp.

### Verification

- `stupid-app build`: clean; app + extension signed in place.
- `swift test`: 75 tests / 15 suites pass, including new standard-param approval tests and
  ConnectedSitesTests (grant, idempotent disconnect, refresh-on-reconnect, grant after
  connect approval, no grant after message approval, service-level disconnect).
- `PrototypeDapp`: `bun run build` (tsc + vite) passes; oxlint 0 warnings / 0 errors;
  dev server served at `http://<localhost>:5173` and `http://192.168.111.114:5173`.
- `node --check` passes on all `SafariExtension/Resources/*.js`.
- `stupid-app run --network` installed + launched the app and extension on the physical
  iPhone.

### Follow-Up

- Drive the wagmi dapp end-to-end on the physical device: connect once, then
  personal_sign / typed-data / send / switch should each show exactly one approval card
  with no duplicate connect, and `wallet_disconnect` should revoke so
  `eth_accounts` returns `[]`.
- Gate 6 app-side connected-apps list/disconnect UI is still outstanding (native
  `listSites`/`disconnectSite` actions exist and are ready to back it).
- Connection grants are hostname-keyed to preserve the legacy format; Safari profile
  binding and scheme/port separation remain open (documented risk).
- `eth_sendTransaction` still returns the signed raw transaction rather than broadcasting;
  real submission is Gate 6 work.

### Summary

- Two fixes were needed to run the complete Gate 5 approval flow on the iOS simulator:
  1. `UserDefaults(suiteName:)` for `sw2.walletAddress` wrote into each process's own
     sandbox on the simulator, so the app set it but the Safari extension read an empty
     place. Introduced `WalletStore`, which persists the active EIP-55 address as a small
     file (`wallet-address.conf`) in the shared App Group container via
     `containerURL(forSecurityApplicationGroupIdentifier:)` — the same mechanism the
     pending-request store already uses — and routed `WalletFactory`, `KeychainSigner`,
     the migration's `SecurityWalletBackend`, and the extension handler through it
     (with a UserDefaults fallback for pre-existing wallets).
  2. The extension handler now builds the `WalletService`/signer lazily per native
     message instead of once at init, so a wallet created/migrated after the extension
     process was launched is picked up (previously it froze with "no wallet key").

### Verification (iOS simulator, fresh install)

- After the CLI entitlements fix plus these, "Connect" drove the toolbar popup "Stupid
  Wallet / Ethereum / Connect site" and **Approve resolved eth_requestAccounts** to the
  account array, with no Face ID.
- "Personal sign" surfaced the canonical "Sign message" card (From/Account/Chain/Message +
  warning); **Approve triggered a single Face ID/passcode prompt** and resolved to a real
  65-byte EIP-191 signature in the dapp Result, consumed from the App Group pending store.
- The shared App Group pending records (`PendingRequests/*.json`) are written by the
  extension and readable on the host, confirming cross-process persistence.
- `swift test`: 66 tests / 14 suites pass; `stupid-app` build and doctor clean.

### Follow-Up

- Typed-data, send, add/switch chain, and reject paths are implemented and unit-tested;
  driving the remaining kinds through the simulator popup is additional manual exercising.
- The physical device remains the authoritative surface for provisioning/keychain
  continuity, but the simulator now exercises the full approval loop.

## 2026-08-22 - Simulator Keychain Fix (stupid-app ad-hoc entitlements)

### Summary

- Root-caused why keychain on the iOS simulator failed with `-34018 (errSecMissingEntitlement)`
  for signing/self-test and "Create a wallet": `stupid-app`'s simulator ad-hoc signing used
  plain `codesign --sign -` with no `--entitlements`, so the installed app had no
  `com.apple.security.application-groups` and no default keychain access. On the
  simulator the security daemon refused the read/write.
- Fixed in the `stupid-app` CLI (`Sources/stupid-app/RunCommand.swift`): the simulator
  ad-hoc pass now substitutes project entitlements with `$(AppIdentifierPrefix)` removed,
  keeps `com.apple.security.application-groups`, and drops `keychain-access-groups`
  entirely (a team-less keychain group triggers `SBMainWorkspace` launch denial; the
  simulator grants the default bundle-id keychain group without that entitlement).
- Rebuilt `stupid-app`, reinstalled it to `~/.local/bin`, and reinstalled the app on the
  preferred simulator.

### Verification

- On a fresh-not-erased simulator, tapping "Run keychain proof" now logs PASS (address,
  save ok, load ok — "Face ID/passcode released the key", re-derived address matches).
- "Create a wallet" saves a real `.userPresence` key and logs `Created wallet <address>`.
- `swift test`: 66 tests / 14 suites pass.
- Without these simulator entitlements the same flows fail with `saveFailed` and the
  underlying reason was `errSecMissingEntitlement` (`-34018`).

### Follow-Up

- The Safari extension injection on the simulator still requires a manual enable (Settings
  → Safari → Extensions), which is a user-driven iOS step rather than a code path.
- The physical device (real signing) embeds full entitlements already and remains the
  authoritative Gate 3/5 surface.

### Summary

- **Two Face ID prompts on one signature** were traced to the `.userPresence` keychain
  access control firing on two separate reads: `prepare` → `Signer.hasKey()` →
  `KeychainKeyStore.contains()`, and `approve` → `signDigest` → `KeychainKeyStore.load()`.
  Both are `SecItem*` reads of a `.userPresence` item, so iOS presents Face ID twice.
  Fix: `KeychainSigner.hasKey()` no longer touches the keychain at all — it resolves the
  wallet's existence from the non-secret App Group default (`sw2.walletAddress`, written
  by create and migration). Only `signDigest` → `load()` (actual signing) presents the
  single Face ID prompt. Connect / chain-change requests never sign, so they show no Face
  ID; only message/typed-data/send show exactly one prompt.
- **`accounts.join is not a function` / `sig.slice is not a function`** were the real,
  reproducible root cause: `background.js` lower-cased the JSON-RPC method
  (`eth_requestAccounts` → `eth_requestaccounts`) but `APPROVAL_METHODS`/`DENIED_METHODS`
  held mixed-case strings, so every approval method fell through to RPC passthrough and
  the dapp received a node error object where it expected an array/string. The sets are
  now lowercase, matching the casing fix already applied to native `MethodPolicy`.
- **`[object Object]` errors**: native structured errors (`{code,message}`) were wrapped
  a second time (`message: prepared.error` nests the object) and the bridge resolved the
  non-pending branch as `ok:true`. Background now replies through a stable envelope
  `{ __envelope:true, ok, result|pendingId|error }`; `bridge.js` decodes it and surfaces
  structured EIP-1193 `{message,code}` to the page provider. Native errors now reach the
  dapp as readable messages.
- Added `WalletFactory` (create a brand-new wallet in the new format) so a fresh install
  has a key for `KeychainSigner` and a "Create a wallet" button in the app. Reuses the
  same keychain service and App Group default key as migration.

### Verification

- `swift test`: 66 tests / 14 suites pass (added `WalletFactoryTests`; all Approval core).
- `node --check` passes for all four extension scripts.
- `stupid-app build` produces the app + extension appex; `stupid-app run --network`
  installs and launches on the physical iPhone.
- **Simulator (fresh install, current extension):** connect stays pending awaiting the
  toolbar popup (no `accounts.join`), native errors (`[object Object]` / HTTP 530)
  surface as readable messages, and the eth_blockNumber passthrough round-trips provider
  → bridge → worker → native → RPC with structured transport errors preserved.

### Follow-Up

- The `.userPresence` signing step initially failed on the simulator with `-34018`; this
  was the missing simulator entitlements (fixed in the CLI and verified, see the
  "Simulator Keychain Fix" entry above), not a lack of passcode. On the simulator the
  keychain self-test and wallet creation now both work through Face ID / passcode.
- Simulator egress to `evm.stupidtech.net` returns HTTP 530 (sim network/edge), unrelated
  to the extension; the failure is propagated correctly.

## 2026-08-22 - Gate 5: Canonical Approval Protocol + Real Signing

### Summary

- Replaced the fixed mock signer and the mock account with an injected `Signing`
  protocol. Production uses `KeychainSigner`, which loads the new-format key from the
  shared keychain (via `KeychainKeyStore`) and signs with the vendored secp256k1;
  `UnavailableSigner` reports `notReady` when no key exists so the wallet fails loudly.
- Added `RequestKind` (connect, message, typed-data, send, chain, denied, passthrough)
  and per-kind canonical summaries (`ApprovalSummary.title/rows`); `WalletService.Summary`
  now carries `kind`, `title`, ordered `rows`, and a `queued` flag.
- Pending requests now persist under the shared App Group
  (`PendingRequestStore.defaultAppGroup`) so the app and extension share durable records
  and approvals survive service-worker suspension.
- Approval is bound to request ID, kind, method, origin, chain, `payloadDigest`, expiry,
  and unconsumed state. On approve, native code recomputes the canonical digest
  (`CanonicalRequest` = keccak of request ID + canonical sorted-keys params) and rejects
  any mutation; it rejects expired/queued/already-handled cases and recomputes the
  signable digest (EIP-191, EIP-712, or transaction signing payload) before signing.
- One active approval at a time in creation order (oldest approvable); the rest are
  `queued`. `reject` maps to EIP-1193 `4001` and never signs.
- Handler error mapping now covers 4100/4001/-32000/-32602/4200/4900. Background worker
  classifies connect/sign/send/chain as approvals, denies unsafe methods with 4200, and
  passes everything else through.
- Popup renders canonical per-kind cards from native summaries (icon, title, host, rows,
  queued state, danger warning) and submits only request ID + decision.
- Added `EIP712` (v4 typed-data hashing) and `RequestExecutor` (pure digest/result
  derivation per kind).

### Verification

- `swift test`: 63 tests / 13 suites pass. New `ApprovalTests` cover approve+consume,
  duplicate approval, method-not-approved, max-with-unwanted deny, payload mutation
  (bindingMismatch), expiry, queue order (oldest approvable, queued rejected), reject
  (never consumed, 4001), and per-kind summaries.
- `swift format --in-place --recursive Sources Tests` succeeded.
- `stupid-app build` produces `StupidWallet.app` including the vendored C target and the
  extension appex (arm64 ios min 17.0 sdk 26.1).
- `node --check` passes for all four extension scripts.
- All Route/tests for the JSON/RPC core still pass unmodified.

### Follow-Up

- Run the physical-device Gate 5 proof: drive each approval kind through the Safari
  popup on an iPhone with a migrated wallet present, confirm popup > Face ID > sign /
  reject binds to the canonical record, `4001` on reject, and queueing.
- Wire wallet create/import (Gate 6) so a brand-new install has a key for the
  `KeychainSigner` to sign with, and add transaction submission.

## 2026-08-22 - Scoped macOS Safari Surface

### Summary

- Added macOS into the product scope: a macOS host app (`StupidWalletMac`) shares the
  SwiftPM package, the `SafariExtension/Resources` web code, and `WalletCore` with the iOS
  app; one wallet / identity / approval / RPC-resolver across platforms.
- Recorded decisions: same SwiftPM package (no separate Xcode build source); the native
  handler reuses the same envelope and `WalletService` with only the macOS
  `SFSafariExtensionHandler` entry point differing; Touch ID/system-passcode replaces Face
  ID; app-to-extension messaging (`SFSafariApplication.dispatchMessage`) is in scope for
  status/hints only (never approval).
- Added Gate 8 (macOS Safari surface) and a corresponding step in Recommended Next Work.

### Why

- The existing extension JS/approval model is shared; only the containing app target and the
  macOS extension entry protocol differ, so scoping is cheap and keeps one source of truth.

### Verification

- Documentation-only scoping decision; no build or code change was made in this entry.

### Follow-Up

- Implement Gate 8 as a host target + `SFSafariExtensionHandler` and set the macOS minimum
  target when the target is added.

## 2026-08-22 - Removed Native Mock Signing Flow

### Summary

- Deleted the SwiftUI `personal_sign` prototype mock (`Sources/StupidWallet/Prototype/`) that
  was used to explore the native review surface before the Safari extension flow was proven.
- The app's root view reverted to a minimal placeholder; the real signature and Face ID now
  happen only through the Safari extension (`popup -> background -> native -> Face ID`).

### Why

- The Safari Web Extension flow became the proven primary signing path, so the in-app mock
  would be redundant and could be mistaken for a real surface. Keep one authoritative flow.

### Verification

- `stupid-app build` succeeded after clearing the stale build scratch that still referenced
  the deleted prototype sources.
- `stupid-app run --simulator` launched the app showing the placeholder:
  "Stupid Wallet / Signing happens in the Safari extension when you use a dapp."

## 2026-08-22 - Gate 4 Migration: State Machine + Security Backend

### Summary

- Added `WalletMigration` (Gate 4), a hermetic-testable state machine over an
  `OldWalletBackend` abstraction, plus `SecurityWalletBackend`, the production backend
  that reads the old app's persisted format:
  - checksummed address in App Group defaults (`"walletAddress"`)
  - ECIES ciphertext in a generic-password keychain item keyed by the address
  - a Secure Enclave P-256 key tagged by the address, decrypted with
    `.eciesEncryptionCofactorVariableIVX963SHA256AESGCM` (presents the device-owner
    prompt automatically).
- The orchestrator runs only when no new-format wallet exists, derives the address from
  the decrypted key and requires case-insensitive equality with the persisted address,
  saves in the new format (pending), then requires an authenticated sign-and-recover
  self-test before marking completion. Old keychain material is retained until an
  explicit idempotent cleanup. Failed and cancelled attempts never complete.

### Why

- Gate 4 is the identity-continuity release blocker: the rebuild must migrate an
  installed old wallet to the new format in place, without re-import.

### Verification

- `swift test`: 54 tests / 12 suites pass, including 11 migration tests (success +
  re-derived address match; no old wallet; idempotency; skip when new wallet exists;
  malformed ciphertext; wrong address; user cancellation; save failure; self-test
  failure; idempotent cleanup).
- `stupid-app build` produces the app including the new core.

### Follow-Up

- The on-device half of Gate 4 was proved: an old-format wallet was installed and created
  on the iPhone, then the new app upgraded in place and migrated it, with the recovered
  address equal to the old wallet's address. During the live run the migrator presented
  three Face ID/passcode prompts; investigation showed the orchestrator decrypted the old
  ciphertext twice (the second decrypt before persisting was superfluous). Removed the
  duplicate decrypt so a successful run now shows exactly two prompts: one to decrypt the
  old key and one to reload the new-format `.userPresence` key for the self-test. All 54
  tests and the app build still pass after the fix.

## 2026-08-22 - Gate 3 Complete: Keychain User-Presence Proved On-Device

### Summary

- Added an on-device keychain self-test to the app (`ContentView` → "Run keychain
  proof") that generates a random key, saves it under a `.userPresence` + `ThisDeviceOnly`
  access control, reloads it, re-derives the address, and signs + recovers a digest.
- Deployed over the network to the physical iPhone and confirmed: the system Face
  ID/passcode prompt appeared during the reload, and the log returned PASS (address,
  save ok, load ok, address matches, sign+recover verify OK).

### Why

- Closes the last Gate 3 exit condition: new-format key storage must require the device
  owner on a physical device, with no preflight/plaintext persistence.

### Verification

- `stupid-app run --network` installed and verified the app on the device.
- Manual on-device run: Face ID prompt presented; self-test PASS.

### Follow-Up

- Gate 4 (upgrade migration) is the next gate. A shared-access-group read/write
  round-trip between the app and the Safari extension remains a runtime integration
  check to fold into the real signing path (Gate 5), since the self-test used the app's
  default group.

## 2026-08-22 - Gate 3 Cross-Implementation Transaction Vectors

### Summary

- Verified legacy and EIP-1559 transaction signing preimages against independent
  implementations.
- Legacy: the canonical signing preimage for the EIP-155 example tx matched a
  cross-implementation vector byte-for-byte, and its hash `daf5a779…` agreed across viem
  and `cast keccak`.
- EIP-1559: produced the canonical 12-field preimage (empty access list `c0`); hashing it
  with `cast keccak` independently reproduces the pinned digest. (viem's `toRlp` renders an
  empty array as `80` rather than `c0`, so it is not a reliable EIP-1559 access-list
  oracle; the canonical bytes were cross-checked via `cast keccak` instead.)
- Fixed a real encoding bug found by the vectors: integer zero must be RLP-encoded as an
  empty byte string (`0x80`), not a single `0x00` byte, in quantity fields such as nonce.

### Why

- Gate 3 requires every serialization primitive to pass cross-implementation vectors.

### Verification

- `swift test`: 43 tests / 11 suites pass. Legacy payload bytes and digest and the
  EIP-1559 payload bytes/digest are pinned against `cast keccak`; the legacy vector also
  matches viem exactly.

### Follow-Up

- Gate 3's only outstanding item is physical: prove `KeychainKeyStore` user-presence key
  release + shared-access-group continuity for app and extension on a device.

## 2026-08-22 - Gate 3 Primitives: Vendored secp256k1 + Ethereum Core

### Summary

- Vendored `libsecp256k1` at tag `v0.5.1` (commit `642c885b`) into `third-party/` and
  added a `CSecp256k1` SwiftPM C target. SwiftPM cannot run the upstream autotools
  configure, so the three needed translation units are `#include`d through thin shims
  (`shim_secp256k1.c`, `shim_precomputed_ecmult*.c`); `ENABLE_MODULE_RECOVERY` and
  `ENABLE_MODULE_ECDH` are set. Public headers are copied to the target's `include/`.
  Provenance and adaptation recorded in `THIRD_PARTY_NOTICES.md`.
- Added project-owned primitives in `StupidWalletCore`:
  - `Keccak` (Keccak-256; fixed a rho/pi destination-index bug).
  - RLP encoder (`RLP`), `Hex`, EIP-55 checksum, `EthereumKeypair`/`EthereumSigner`
    (recoverable sign + address recovery), `MessageHash` (EIP-191, EIP-712 struct hash),
    and legacy + EIP-1559 transaction serialization (`Transaction`).
  - `KeychainKeyStore`: new-format keys in the shared keychain with
    `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` + a `.userPresence` access control.

### Why

- Gate 3 is the key/Ethereum core required before any real signing can be trusted.

### Verification

- `swift test` (41 tests / 11 suites pass) including independent vectors:
  - Keccak-256 of `""` and `"abc"` match `cast keccak`.
  - secp256k1 private key 1 derives the generator point and the known address
    `0x7E5F4552091A69125d5DfCb7b8C2659029395Bdf`.
  - EIP-55 known vector, EIP-191 empty-digest matched via `cast keccak`.
  - RLP spec vectors; zero/invalid keys rejected; sign->recover round-trips the address.
  - Legacy and EIP-1559 payloads encode and sign->recover the sender.
- `stupid-app build` produces `StupidWallet.app` including the vendored C target.

### Follow-Up

- Gate 3 remainder is device-bound: pin cross-implementation legacy/EIP-1559 transaction
  hash vectors, then prove `KeychainKeyStore` user-presence key release + the shared
  keychain access group on a physical device. The mock signer in `WalletService` stays
  until Gate 5 wires the real `KeychainKeyStore` + `EthereumSigner` into the approval
  path.

## 2026-08-22 - Live RPC Passthrough Sweep Verified

### Summary

- Wired the Gate 2 native passthrough into the Safari extension. Previously the
  background worker returned `-32601` for every generic `eth_*`/`net_*`/`web3_*` method;
  it now dispatches unhandled methods to a new native `passthrough` action, which
  `WalletService` routes through the single `RPCResolver`/`RPCClient` to
  `https://evm.stupidtech.net/v1/{chainId}`. Structured node results and errors return
  untouched.
- Extended `PrototypeDapp` with per-call buttons plus a `Sweep all RPCs` button that
  fires a batch of read methods and prints the composite JSON.

### Why

- Demonstrate that the JSON-RPC core from Gate 2 actually passes arbitrary node methods
  through in the live extension rather than failing as unsupported.

### Verification

- On the simulator the `Sweep all RPCs` button returned live data through the extension:
  `eth_chainId → 0x1`, `net_version → 1`, `eth_blockNumber → 0x189d444`, `eth_gasPrice →
  0x8733869`, `eth_getBalance → 0x0`, `eth_getTransactionCount → 0x0`, and a full
  `eth_getBlockByNumber` block object (parent beacon block root, hashes, validator
  indexes, withdrawals) — all JSON-RPC pass-through from `evm.stupidtech.net`.

### Follow-Up / Notes

- iOS Safari caches extension service workers across app reinstall and even simulator
  uninstall, so JS changes sometimes need an extension re-toggle or a clean simulator to
  pick up. Recording this so it is not mistaken for a packaging regression.
- `personal_sign` still uses the mock signer; Gate 3 replaces it with real secp256k1 and
  shared-keychain storage.

## 2026-08-22 - Gate 2 Simulator Smoke Test

### Summary

- Rebuilt and reinstalled the app on the preferred simulator after Gate 2 and drove the
  prototype dapp end to end: provider + EIP-6963 injection, `eth_requestAccounts`
  returning the native account, `personal_sign` creating a native pending record, the
  Safari toolbar popup rendering the native canonical card (Stupid Wallet / Ethereum /
  Sign message / origin localhost:8080 / account / `personal_sign • 0x1`), **Approve &
  Face** followed by the authentic `LAContext` device-owner prompt, and the signature
  returning to the dapp.

### Why

- Confirm the Gate 2 refactor (added `RPCClient`/`RPCResolver`/`MethodPolicy` and test
  target + platform) did not regress the Safari request, popup, or authentication path.

### Verification

- OCR of simulator screenshots confirmed injection, native account connect, the
  canonical popup card, the Face ID prompt, and a resolved `personal_sign` signature in
  the dapp (`Result` + log `[personal_sign] 0x…`).
- Provider/EIP-6963 `isStupidWallet=true`; full loop closed on-device.

### Follow-Up

- Gate 3 next (vendored `libsecp256k1` + Ethereum primitives + shared-keychain
  user-presence storage).

## 2026-08-22 - Gate 2 Complete: JSON And RPC Core

### Summary

- Added a unit-test target (`StupidWalletCoreTests`) and set a macOS 14 test platform so
  the shared core compiles on the host for hermetic tests.
- Fixed a real bug in `MethodPolicy.classify`: it lowercased the input but compared
  against mixed-case literals, so `eth_requestAccounts`, `eth_chainId`, and every
  camelCase signing/sending/chain method silently fell through to passthrough. Literals
  are now normalized to lowercase; `eth_signTypedData_v3` is denied, not signable.
- Added `RPCClient` (dependency-free JSON-RPC 2.0): preserves arbitrary results, `null`,
  and the full node error object; distinct `transport` / `invalidResponse` / `httpStatus`
  errors.
- Added `RPCResolver` (`https://evm.stupidtech.net/v1/{chainId}` default + per-chain
  overrides) and `RPCOverrideValidator` (rejects malformed, insecure non-loopback
  non-HTTPS, unreachable, and wrong-chain endpoints; compares `eth_chainId` decimal/hex
  numerically).
- `WalletService.passthrough` now tunnels unhandled methods through the one resolver.

### Why

- Gate 2 is the JSON-RPC and classification core required before wallet features. The
  resolver keeps reads, sends, polling, and passthrough on one hierarchy.

### Verification

- `swift test`: 24 tests across 5 suites pass (JSON round-tripping incl. nested null,
  method classification, origin normalization, default routing for chains 1/10/137/8453/
  42161, override validation, and result/error/transport preservation via a stubbed
  URLProtocol). The stub-based client suite is serialized to avoid shared-mutable
  cross-test races under Swift Testing.
- `swift format --in-place --recursive Sources Tests` succeeded.
- `stupid-app build` still produces `StupidWallet.app` (arm64 ios min 17.0 sdk 26.1).

### Follow-Up

- Gate 3: vendored `libsecp256k1` target, Ethereum primitives with independent vectors,
  and shared-keychain user-presence storage. The override `overrides` dictionary is
  in-memory; persist validated overrides under the App Group during the Secure Wallet
  Core persistence work.

## 2026-08-22 - Gate 1 Passed on Physical Device

### Summary

- Proved the Safari Web Extension stack end to end on a physical iPhone: extension
  enabled in Safari, the prototype dapp on the LAN received the injected provider,
  MAIN-world EIP-6963 discovery rendered `Stupid Wallet ·
  co.za.stephancill.stupid-wallet · isStupidWallet=true`, the toolbar popup opened under
  user control and showed the native request card, personal_sign signed, and the iPhone
  system Face ID prompt appeared while Safari remained foregrounded.
- This closes Gate 1. The logged risk of the FAce-lifecycle with real Safari was also
  resolved: the LAContext device-owner prompt presents over Safari on-device.

### Why

- Gate 1 is the spike gate that proves the Safari popup + native auth interaction under
  real operating-system lifecycle constraints before wallet signing is implemented.

### Verification

- Manual on-device walk-through of the prototype dapp: enabled the extension, loaded
  `http://<mac-lan>/index.html`, requested accounts (native card), and approved a
  `personal_sign` with the Face ID system prompt; the dapp resolved to a signature.
- The app and nested extension each signed `co.za.stephancill.stupid-wallet` and
  `...extension`.

### Follow-Up

- Begin Gate 2 (JSON-RPC core). This follows the observed on-device behavior; observed
  Safari/LA behavior is now recorded in the handover, so the remaining risk is now in
  JSON/vector and RPC-proxy coverage.

## 2026-08-22 - Device Launch Confirmed

### Summary

- The installed rebuild launched on the physical iPhone (icon tap), closing the
  "launch over tunnel" caveat recorded earlier the same day. The device now runs the
  `Stupid Wallet` foreground app with the Safari extension appex installed and signed.

### Why

- The physical device is the only credible surface for the Gate 1 popup + Face ID proof.

### Verification

- Confirmed manually on-device that the app opens.

### Follow-Up

- Continue Gate 1: enable the Safari extension in device Settings, drive
  `PrototypeDapp`, and verify EIP-6963 discovery, the toolbar popup, `LAContext`
  prompt, and signature completion while Safari stays foregrounded.

## 2026-08-22 - Device Signing Unblocked (Entitlement Fix)

### Summary

- After Gate 0, attempted to deploy the rebuild to a physical iPhone over the network.
  `stupid-app` device signing failed with `Entitlement 'keychain-access-groups value
  mismatch'`: the source uses `$(AppIdentifierPrefix)<bundle>.` keychain groups, but the
  `stupid-app` `EntitlementDeriver` passed that Xcode token through literally and did a
  rigid array-equality reconciliation against the development profile's `TEAM.*` wildcard.
- Fixed in the CLI: `EntitlementDeriver` now expands `$(AppIdentifierPrefix)` to the
  concrete `<teamID>.` prefix and wildcard-matches `TEAM.*` authorizations (tree
  `802631f` in `../stupid-ios-dev`). On the Mac host I rebuilt and reinstalled the CLI
  binary, and my storage then contains development profiles targeting the physical
  device's UDID.
- The app then **packaged, installed, and was verified** on the iPhone over the network
  tunnel. The post-install auto-launch could not run because the remote device does not
  offer the CoreDevice launch service (`com.apple.coredevice.appservice`) over the
  network tunnel.

### Why

- This was the Gate 1 login dev risk that blocking the physical-device debut explained in
  the handover's Recommended Next Work and the phys-device test strategy.

### Verification

- `stupid-app signing setup --kind development` registered production app and extension
  bundle IDs + App Group capability and minted development profiles for the target device
  UDID.
- `stupid-app run --network` reported `Installed and verified the application over the
  network.` The IPA packaged with both nested appex and app signed.
- Launch over the tunnel failed with a CoreDevice launch-service error; trusting the
  app's first manual open on the device or a USB launch is still required.

### Follow-Up

- Launch the installed app on the device (tap the icon or attach over USB) to complete the
  Gate 1 physical proof of the toolbar popup + Face ID flow.
- When the DeviceType is audited, prefer a USB run for the documented Gate-1 launch step.

## 2026-08-22 - Gate 0 Complete: Production Identities Restored

### Summary

- Restored production identities, closing the Gate 0 exit conditions in
  `docs/engineering-handover.md`:
  - App bundle ID: `net.stupidtech.stupid-wallet-2` -> `co.za.stephancill.stupid-wallet`
    in `Info.plist` and `stupid-app.yml`.
  - Extension bundle ID: `net.stupidtech.stupid-wallet-2.extension` ->
    `co.za.stephancill.stupid-wallet.extension` in `stupid-app.yml`.
  - `App.entitlements` gained the production App Group
    (`group.co.za.stephancill.stupid-wallet`) and the two team-prefixed keychain access
    groups (`co.za.stephancill.stupid-wallet` and `.safari`), matching `../ios-wallet`.
  - `SafariExtension.entitlements` gained the shared keychain access group so the
    extension and app share key material.
- Updated the handover: removed the temporary-bundle-id status, added a Gate-0-complete
  status line, and renumbered Recommended Next Work (Gate 1 is now the next step).
- Committed the initial repository (git) with the scaffold.

### Why

- Identity continuity is a release blocker. The rebuild must launch under the same
  production app, extension, App Group, and keychain access groups so an installed
  wallet can migrate in place without re-import.

### Verification

- `stupid-app doctor`: 0 failures, 0 warnings; project config accepted for
  `co.za.stephancill.stupid-wallet`.
- `stupid-app build` produced `StupidWallet.app` (Mach-O arm64 ios min 17.0 sdk 26.1) with
  `PlugIns/StupidWalletSafari.appex` and the full extension resource set at the appex root.
- `stupid-app run --simulator` installed and launched `co.za.stephancill.stupid-wallet` on
  the preferred simulator.

### Follow-Up

- Device/release signing reconciles keychain-access-groups via `EntitlementDeriver`, which
  passes `$(AppIdentifierPrefix)` through literally (Xcode expands it, `stupid-app` does
  not). Confirm the physical-device run (Gate 1) reconciles against the provisioning
  profile, or substitute the concrete team prefix for device/release signing. Simulator
  `build`/`run` use ad-hoc signing, so this does not affect Gate 0.
- Proceed to Gate 1: prove the real Safari popup + Face ID lifecycle on a physical
  device.

## 2026-08-22 - Rebuild Planning Baseline

### Summary

- Created `docs/engineering-handover.md` as the maintained source of truth for the
  Stupid Wallet rebuild.
- Recorded the existing app's feature inventory and the architectural weaknesses the
  rebuild must not reproduce.
- Locked the primary signing flow to a Safari toolbar popup followed by native Face ID
  or device-passcode authentication while Safari remains foregrounded.
- Defined explicit wallet-method handling, intentional denial of unsafe signing methods,
  and generic passthrough of every other JSON-RPC method.
- Defined universal stupidtech RPC defaults with validated per-chain user overrides.
- Defined a minimal dependency direction using Apple frameworks plus a pinned, vendored
  secp256k1 implementation.
- Defined an in-place old-key migration requirement because the rebuild preserves the
  existing production app identity.
- Added ordered implementation and verification gates rather than timeline estimates.

### Why

- The repository was only a generated SwiftUI scaffold and had no durable record of the
  agreed architecture, security boundaries, feature scope, migration requirements, or
  acceptance criteria.
- The handover and implementation log follow the documentation model used by the
  `stupid-app` CLI project so future work begins with current context and leaves an
  auditable public-safe history.

### Verification

- Compared the documentation responsibilities and file roles with the maintained
  `stupid-app` CLI project.
- Cross-checked the old wallet's app/extension structure, request flow, production
  identity pattern, key-storage format, method routing, network configuration, and
  dependency surface.
- `stupid-app doctor` completed with zero failures and zero warnings; it recognized the
  current `StupidWallet` project configuration.
- `stupid-app build` succeeded and produced an ARM64 iOS application with minimum iOS
  17.0 and SDK 26.1 metadata.
- No application behavior was modified in this documentation-only entry.

### Follow-Up

- Complete Gate 0 by restoring production configuration and defining app, shared core,
  Safari extension, and cryptographic target boundaries.
- Prove the Safari toolbar popup, native messaging, and LocalAuthentication lifecycle on
  a physical device before implementing wallet signing.

## 2026-08-22 - Full-Stack Signing Confirmation Prototype

### Summary

- Added the four-owner package layout behind the existing `StupidWallet` app: a shared
  `StupidWalletCore` target and a native `StupidWalletSafari` Safari Web Extension handler.
- Added the Safari WebExtension resources (compiled into the appex root, not nested):
  `manifest.json`, MAIN-world `provider.js` (EIP-1193 + EIP-6963), isolated-world
  `bridge.js`, MV3 `background.js`, and the toolbar `popup.html/css/js`.
- Wired the extension into `stupid-app.yml` with the Safari Info.plist, entitlements, and
  appex-root `resources:`, matching Safari's flat appex bundle layout.
- Kept the previous interactive SwiftUI `personal_sign` confirmation surface in the app as
  a native review path: request -> review (origin, chain, account, message) -> Face
  ID/passcode mock -> signed/rejected.
- Added `PrototypeDapp/index.html` as a local test dapp and a serve command.

### Why

- The milestone is to feel the confirmation flow end to end, so it must include the real
  Safari Web Extension plumbing rather than only a SwiftUI sketch. The extension is the
  Safari-owned review surface; native code must remain the approval authority.
- Value types and boundaries follow the handover: policy, JSON round-tripping, pending
  request state, and authentication live in `StupidWalletCore`; the handler only
  orchestrates native messages; JavaScript never sees keys.

### Decisions

- `JSONValue` is a `Codable, Sendable, Equatable` enum with `Double` numbers; JSON-RPC
  quantities pass as hex strings so integer precision is preserved without a BigInt.
- `PendingWalletRequestStore` persists to the extension process Application Support
  directory for the prototype because prepare/summary/approve run in the same handler
  process. Production should move it under the shared App Group container.
- The registered account is a fixed public address; `personal_sign` returns a deterministic,
  clearly-mock signature. The Face ID/passcode step is a real `LAContext` device-owner
  prompt on both device and simulator; the simulator shows the genuine system prompt. It was
  later confirmed on the simulator as the "Enter iPhone Passcode" system sheet.

### Verification

- `swift format --in-place --recursive Sources` succeeded.
- `stupid-app build` succeeded and packaged `PlugIns/StupidWallet.appex` with
  `manifest.json`, the four JavaScript files, `popup.*`, icons, and the extension
  executable all at the appex root.
- `stupid-app run --simulator` built, installed, and launched the app on the preferred
  simulator.
- **iOS Simulator drive:** after enabling the extension, the test dapp at
  `http://localhost:8080/index.html` received the injection: the OCR/accessibility and
  page log showed `Provider detected`, EIP-6963 announce
  `Stupid Wallet · co.za.stephancill.stupid-wallet · isStupidWallet=true`, and the
  `eth_requestAccounts` promise resolved to the native account `0xD8d6F226E874..c1d0`,
  which proves the background->native messaging bridge round-trips. The toolbar popup
  opens through the Safari page menu and renders the `Stupid Wallet`/`Ethereum` header.
  On this simulator the popup's own content round-trip (`popup -> background getPending`)
  did not complete, so approval rendering is not proven on iOS simulator; this requires a
  physical iPhone (matches the existing Gate 1 gate).
- `node --check` passed for all four JavaScript files; `manifest.json` parsed as valid JSON.
- The installed app container contains the nested signed appex with the expected resource set.

### Limitations And Follow-Up

- **Correction (this session):** `browser.runtime.sendNativeMessage` from the background
  DOES work on the iOS simulator — it returned the native account to the test page. The
  earlier "device only" note was overstated. The injected provider, EIP-6963, the
  background->native round-trip, and a real `LAContext` device-owner prompt (the "Enter
  iPhone Passcode" system sheet) all demonstrated on the simulator.
- The popup's request list now reads the **native pending store** (`WalletService.list` /
  `list` native action) so review cards survive MV3 service-worker suspension instead of
  depending on the in-memory background `Map`. Completion routing back to the requesting
  tab still depends on the worker's live routing state (Gate 5).
- The final "tap toolbar popup Approve -> Face ID -> signature back to the dapp" button
  chain was not completed on the simulator because automated coordinate taps of the iOS
  Safari popup are flaky. This is the physical-device gate; the native `list` change
  removes the pending-visibility flakiness that blocked the popup rendering.
- The mock signer is not a real secp256k1 implementation; Gate 3 adds the pinned
  vendored libsecp256k1 and real keychain-backed signing.
- **Completion routing is now poll-based.** The bridge no longer depends on a live
  worker sendResponse; for approval methods the background returns a `pending` id and the
  bridge polls native status (`background -> native get`) until the popup's native approve
  lands a result in the store. This makes the dapp promise close even across service-worker
  suspension.
- **Popup reaches native through the background worker.** Direct popup->native messaging is
  unreliable on iOS; the popup now forwards `list`/`approve`/`reject` via
  `browser.runtime.sendMessage` and the worker performs the (proven) native calls. This
  fixed the "No pending signatures" symptom: the review card is read from the durable
  store.
- **Verified end to end on the iOS simulator** (no device): `eth_requestAccounts` ->
  `personal_sign` -> Safari toolbar popup showed the native "Sign message" card ->
  "Approve & Face ID" -> real system Face ID prompt -> "Matching Face" -> the dapp's
  `Result` resolved to a `0x…` signature, and the pending record was atomically consumed
  with that result.
- **Primary request prompt:** added an in-page, non-authoritative notice (top-center pill,
  injected from the isolated bridge, `pointer-events:none`) shown while a signature is
  pending and auto-removed on resolution, plus the toolbar badge count (set/unset in the
  worker). Both are status/instruction surfaces only and can never approve or alter a
  request. Verified on the simulator: the pill appears on pending and disappears once the
  Face-matched signature resolves.
- Pending routing stays in-memory in the service worker plus the native store; durable
  cross-suspension routing remains for Gate 5.

## 2026-08-25 - Gate 7 SIWE, Atomic Calls, And Wallet Authorizations

### Summary

- Added canonical SIWE support for `wallet_connect`, including ERC-7846 version 1 and the
  shipped legacy `chainIds` request shape. Native code persists and signs the exact EIP-4361
  message and returns the matching account, signature, and message response.
- Added EIP-5792 `wallet_sendCalls`, `wallet_getCallsStatus`, and
  `wallet_getCapabilities`, with strict native validation, atomic `executeBatch` encoding,
  durable call-bundle ownership/status, structured errors, and Safari popup review.
- Added EIP-7702 authorization and type-4 transaction encoding with vectors independently
  cross-checked against viem 2.55.19. Added wallet-owned enable, replace, revoke, receipt,
  and status operations plus the Settings authorization surface.
- Extended the local protocol fixture with SIWE, capability, batch, status, and
  Ethereum/Base/Arbitrum controls. Result JSON now wraps at arbitrary characters so complete
  responses can be read through simulator OCR.

### Security Decisions

- Dapps have no arbitrary authorization-signing method. Automatic batching delegates only
  an account with empty code; foreign delegations and malformed code fail and direct the user
  to the wallet-owned Authorizations surface.
- The only allowed implementation is the reviewed eth-infinitism `Simple7702Account` at
  `0xe6Cae83BdE06E4c305530e199D7217f42808555B`. Its runtime hash is pinned to
  `0xcc7b633aef4b2543cb8f37522adf1a401f910f0f6b2430c1eecc11f401ccfcf3` for chains 1,
  8453, and 42161. Nonempty code alone is not accepted.
- First-delegation gas estimation applies the verified runtime to the account through an RPC
  state override and adds authorization overhead locally. It does not disclose a signed,
  reusable authorization to the RPC before the outer transaction is ready to broadcast.
- SIWE requires HTTPS except for `localhost`, `127.0.0.1`, and `::1`; unsupported
  `wallet_connect` capabilities fail instead of silently becoming plain connection grants.
- App-provided call-bundle IDs are checked under the cross-process prepare lock while an
  identical provider retry still converges on the original pending request.

### Verification

- `swift test` passed 166 tests across 28 suites after the security review fixes.
- `node --check SafariExtension/Resources/background.js`,
  `node --check SafariExtension/Resources/popup.js`, and
  `node --test Tests/JavaScript/*.test.mjs` passed; 9 JavaScript tests ran.
- Prototype `oxfmt`, `oxlint`, TypeScript compilation, and Vite production build passed.
- `stupid-app doctor` completed with 0 failures and 0 warnings; `stupid-app build` and
  simulator install/launch succeeded on the preferred simulator before the final security
  tightening and are repeated as the final verification step.
- Simulator Safari proved provider connection, SIWE review and signature completion,
  capability reporting on Ethereum, Base, and Arbitrum, and atomic batch review/rejection.
  The rejection path made no transaction.
- Read-only RPC checks confirmed nonzero simulator-account balances on all three networks.
  Independent `cast code ... | cast keccak` checks returned the pinned runtime hash on all
  three chains. Ethereum also accepted an `eth_estimateGas` request using the verified runtime
  as a state override.

### Remaining Work

- Coordinate Settings authorization operations and Safari transaction approvals under one
  account/chain nonce lock.
- Preserve queryable call-bundle status if SQLite activity persistence fails after a
  successful broadcast.
- With explicit spend approval, prove first-delegation type-4 and already-delegated type-2
  batches against live networks and independently verify their receipts.
- Prove the two-authentication first-delegation flow on a physical device while Safari
  remains foregrounded.

## 2026-08-25 - Live Base Just-In-Time Authorization And Batch Proof

### Summary

- Executed the local Safari protocol fixture against Base with explicit approval to spend the
  simulator wallet's funded balance.
- The account began with empty code and pending nonce zero. The first `wallet_sendCalls`
  approval displayed the atomic call and possible authorization, completed the protected
  authorization and outer-transaction signatures, and returned a transaction hash.
- The durable canonical record resolved to transaction type `0x4`, outer nonce zero, the
  expected self-targeted `executeBatch((address,uint256,bytes)[])` calldata, and a single
  authorization for the pinned `Simple7702Account` at authorization nonce one.
- After confirmation, account code was exactly the canonical EIP-7702 designator for the
  reviewed implementation and the account nonce was two. A second identical batch resolved
  to type `0x2` at nonce two, confirmed successfully, preserved the designator, and advanced
  the nonce to three.
- `wallet_getCallsStatus` returned status `200`, Base chain ID `0x2105`, and the corresponding
  successful receipt for both call-bundle hashes.

### Independent Verification

- `cast tx <hash> --rpc-url https://evm.stupidtech.net/v1/8453 --json` independently showed
  type `0x4` with the expected authorization tuple for the first transaction and type `0x2`
  without an authorization list for the second.
- `cast receipt <hash> --rpc-url https://evm.stupidtech.net/v1/8453 --json` returned status
  `0x1` for both transactions. The first used less gas than its conservative limit and the
  second used less gas than its separately estimated limit.
- Direct `eth_getCode`, `eth_getTransactionCount`, and `eth_getBalance` responses were saved
  outside the repository before and after each transaction. Total balance reduction across
  both zero-value calls was approximately `0.00000038061 ETH`, entirely transaction fees.
- No wallet address, transaction hash, signature, or account-linked raw response is recorded
  in this public engineering log.

### Remaining Work

- Coordinate Settings authorization operations and Safari transaction approvals under one
  account/chain nonce lock.
- Preserve queryable call-bundle status if SQLite activity persistence fails after a
  successful broadcast.
- Repeat the live type-4/type-2 proof on Ethereum and Arbitrum only when cross-network release
  evidence is required; Base now proves the end-to-end implementation path.
- Prove physical-device authentication and Safari foreground behavior for the two protected
  signatures used by first-time delegation.

## 2026-08-25 - Arbitrary-Network Atomic Batching And Deployment

### Summary

- Removed the Ethereum/Base/Arbitrum allowlist from EIP-5792 canonicalization, Settings
  authorizations, and capability reporting. Atomic calls and wallet-owned EIP-7702 operations now
  apply to every default or manually recorded network.
- Pinned the original Simple7702Account creation code, zero salt, canonical CREATE2 factory,
  factory runtime hash, calldata hash, and derived target address. The Authorizations screen now
  offers deployment when that exact implementation is absent and refuses foreign implementation
  or factory code.
- An approved batch now deploys a missing implementation first, waits for a successful receipt,
  verifies the resulting runtime, and only then obtains a fresh nonce and signs the authorization
  batch. A dapp still cannot select deployment code or a delegate.
- Added a positive-only deployment cache containing the verified runtime. RPC override changes
  invalidate the chain entry. Loopback endpoints bypass persistent caching so a reset local chain
  cannot inherit stale deployment state.
- Extended the protocol fixture with explicit `wallet_addEthereumChain` and switch controls for a
  local Anvil chain.

### Verification

- `swift test -q` passed 171 tests across 28 suites, including custom-chain deployment-before-
  batch ordering, fresh nonces, exact type-2/type-4 serialization, cache behavior, RPC-override
  invalidation, and refusal of missing or mismatched deterministic factories.
- Prototype `oxfmt`, `oxlint`, TypeScript compilation, and Vite production build passed.
- `stupid-app doctor` completed with zero failures and warnings. `stupid-app build` succeeded, and
  `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the
  app and extension.
- Started Anvil with chain ID 31337 and Prague rules, installed the canonical CREATE2 factory
  runtime, and funded the simulator wallet through `anvil_setBalance`. The dapp added Anvil via
  `wallet_addEthereumChain`; the containing app deliberately selected the loopback RPC override;
  and the provider switched to the new chain.
- The first approved `wallet_sendCalls` produced a successful type-2 implementation deployment,
  then a successful type-4 authorization batch. Runtime code matched the pinned hash, account code
  became the canonical delegation designator, and the account nonce advanced by three. A second
  approved batch used type 2 at the next nonce and also produced a successful receipt.

### Follow-Up

- Settings deployment and Safari sends still need one cross-process account/chain nonce allocation
  boundary so two independently initiated operations cannot reserve the same pending nonce.
- Physical-device proof is still required for the three protected signatures in the fresh-chain
  deployment plus authorization-batch path while Safari remains foregrounded.

## 2026-08-25 - Deployment And Submission Race Hardening

### Summary

- Bound every positive Simple7702Account deployment-cache entry to both decimal chain ID and the
  exact resolved RPC URL. An entry written concurrently with an RPC override change is therefore
  ignored by services resolving the new endpoint even before explicit invalidation is observed.
- Applied the existing loopback cache bypass to the Settings authorization service as well as the
  Safari batch path, preventing reset local chains from displaying stale verified status.
- Added a nonblocking App Group file claim per normalized account and chain. Safari sends and
  batches and Settings deployment, enable, and revoke actions hold that claim from preparation
  through broadcast, so a competing operation fails as busy instead of signing a duplicate nonce.
- Approved add-chain handling now fails before recording network metadata when the default endpoint
  is unusable, no existing override exists, and the request has no valid fallback RPC URL; the
  canonical request is persisted as failed so provider polling receives a terminal error.
- Prevented an older overlapping Authorizations refresh from replacing newer on-screen state.
- Capability reporting now treats a missing implementation as supported only when the pinned
  canonical factory is present, allowing capable dapps to reach just-in-time deployment. Settings
  continues to expose revocation when implementation status is missing, unsafe, or unavailable.
- The just-in-time batch deployment path reuses the outer Safari submission claim instead of
  reacquiring the non-reentrant lock.
- Deployment receipt RPC failures are translated into wallet errors and terminalize the canonical
  batch instead of leaving a retryable pending request after the deployment broadcast.

### Why

- Cache invalidation alone had a race where an in-flight verification against the old endpoint
  could repopulate the chain entry after removal. Endpoint identity makes the cache safe regardless
  of operation ordering.
- Settings and Safari previously fetched pending nonces independently, allowing concurrent
  user-approved operations to sign the same account nonce.

### Verification

- `swift format --in-place <changed Swift files>` completed.
- `swift test -q` passed 179 tests across 28 suites, including endpoint-bound cache behavior,
  loopback cache bypass, terminal add-chain fallback refusal, deployable capability reporting,
  unsafe-code capability omission, deployment receipt failure terminalization, first-batch
  deployment ordering, and account/chain submission exclusivity.
- Prototype `oxfmt`, `oxlint`, TypeScript compilation, and Vite production build passed.
- `stupid-app doctor` completed with zero failures and warnings. `stupid-app build` succeeded, and
  `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app.
- The repository debugging skill passed `quick_validate.py`; `git diff --check` passed.

### Follow-Up

- Physical-device proof remains required for the protected fresh-chain deployment and authorization
  signatures while Safari remains foregrounded.

## 2026-08-25 - Pre-Seeded Network Terminology

### Summary

- Removed the runtime and UI notion of default networks. The four bundled entries are now modeled
  as pre-seeded networks; user- or dapp-added entries remain equally configured networks.
- Renamed `WalletNetwork.defaults` and `isDefault` to `preseeded` and `isPreseeded`, and changed the
  Networks screen sections to `Pre-seeded Networks` and `Added Networks`.
- Preserved installed data compatibility by decoding the old persisted `isDefault` field while
  encoding all subsequently written records with `isPreseeded`.
- Updated current architecture documentation and internal name lookup to use pre-seeded terminology.

### Why

- The bundled list describes initial data, not privileged or exclusive network behavior. Atomic
  calls, authorizations, balances, switching, and RPC configuration apply to every configured
  network regardless of how it entered the store.

### Verification

- `swift format --in-place <changed Swift files>` completed.
- `swift test -q` passed 180 tests across 28 suites, including legacy provenance decoding and
  current-key encoding.
- `stupid-app build` succeeded. `stupid-app run --simulator --udid <preferred-simulator>` rebuilt,
  installed, and launched the app; accessibility-driven navigation opened Settings > Networks and
  exposed the four pre-seeded entries plus added Anvil and Polygon entries.
- `git diff --check` passed.

### Follow-Up

- None.

## 2026-08-25 - Unified Network Model

### Summary

- Superseded the preceding provenance rename by removing network provenance entirely from
  `WalletNetwork`. A network now contains only its chain ID, display name, and balance-inclusion
  preference.
- Moved the four initial records to `NetworkStore.initialNetworks`, where they are used only to
  seed the configured list. Returned records are not marked or treated differently based on origin.
- Replaced the separate pre-seeded and added UI sections with one unified Networks list.
- Existing persisted records containing obsolete `isDefault` or `isPreseeded` keys remain readable
  because those unknown JSON fields are ignored, and new writes contain neither key.
- Added persistent deletion for every configured network. Removed chain IDs suppress initial and
  legacy records until an explicit add or successful switch records the chain again.
- Added a destructive Delete Network action to network details. Successful deletion clears its
  custom RPC override and deployment verification cache. If the deleted network was selected, the
  app selects the first remaining configured network instead of blocking deletion.
- Removed the conditional `Use Default RPC` action from network details. The effective endpoint
  remains visible and can be replaced through the existing validated Change flow.

### Why

- Initial seeding is a store construction detail, not persistent network identity or behavior.
  Every configured network should follow the same capability, balance, switching, and RPC paths.

### Verification

- `swift format --in-place <changed Swift files>` completed.
- `swift test -q` passed 180 tests across 28 suites, including decoding records with obsolete
  provenance fields, confirming new records encode without either field, persistent removal of
  initial and added networks, and explicit restoration.
- `stupid-app build` succeeded. `stupid-app run --simulator --udid <preferred-simulator>` rebuilt,
  installed, and launched the app. Accessibility-driven testing confirmed one unified list, a
  detail screen with Change and Delete Network but no Use Default RPC action, successful deletion
  of an ordinary network, and successful deletion of the currently selected local Anvil network.
- `git diff --check` passed.

### Follow-Up

- None.

## 2026-08-25 - Multiple-Account Architecture Plan

### Summary

- Added `docs/multi-account-implementation-plan.md` with the approved product behavior, persistence
  models, migration rules, account and signer resolution, containing-app flows, Safari popup account
  selection, provider semantics, concurrency boundaries, file-level work, ordered gates, and
  verification matrix for multiple wallet groups and accounts.
- Locked seed-backed groups to one protected BIP-39 entropy item with in-memory child derivation at
  `m/44'/60'/0'/0/{index}`. Private-key groups contain exactly one account, and existing installed
  wallets migrate to that one-account form because shipped formats did not retain their seed phrase.
- Separated the home-selected account, the default account proposed for future new connections, and
  the active granted account for each normalized origin/Safari profile.
- Scoped the planned home balance, Activity, Connected Apps, Settings, authorizations, and private-key
  export to the home-selected account.
- Restricted Safari popup account selection to the active plain-connect sticky bar. The popup lists
  existing accounts only; native code owns the canonical rebind, and only successful Connect updates
  the future default while preserving every existing account grant.
- Completed the consistency audit by separating immutable provider retry identity from the
  account-inclusive approval binding, specifying an authoritative connect commit marker and recovery
  path, terminalizing pending legacy-binding requests before they can sign, fixing the cross-process
  lock order, and defining commit-forward registry/projection recovery.
- Tightened the final crash/race boundaries with a durable `.migrating` adoption barrier, locked
  registry-plus-connection snapshots, one-revision connection cleanup during group deletion, marker
  inspection before any pending mutation, and durable pending retry records with no cleanup race in
  this scope.
- Locked registry adoption to remove the rebuild-era `sw2.walletAddress` fallback before any
  multi-account operation. New code projects only a private-key home account through
  `wallet-address.conf`; a seed-backed home removes that file so downgraded code fails closed.
- Updated the maintained engineering handover to mark the design as approved next-scope but not yet
  implemented.
- Added a migration-test prerequisite: prepare legacy Dawn-format state through the old app UI on a
  dedicated physical test device and current singleton-rebuild state on the preferred simulator, then
  install the new build in place without clearing shared persistence. Synthetic fixtures remain unit
  coverage rather than acceptance proof.

### Why

- The current one-address registration, signer construction, origin/profile-only grant key, global
  activity query, singleton balance cache, and noninteractive popup account cannot safely implement
  multiple accounts as isolated UI changes.
- Separate home, default-connection, and per-origin active-account state prevents a containing-app
  selection or another site's connection from silently changing an existing dapp's signing account.
- A detailed migration and recoverability design is required before writing key, grant, pending-request,
  or deletion code across the app and Safari extension processes.

### Verification

- Read the maintained handover and implementation history and traced the current wallet store,
  provisioning, BIP-39/BIP-32, keychain, signing, pending-request, activity, connected-site, app UI,
  Safari handler, popup, background, bridge, provider, and relevant tests.
- Inspected the old application and confirmed that it persisted only one derived private key for seed
  imports, so existing installations cannot be upgraded automatically to expandable seed groups.
- Inspected the installed iOS 26.1 SafariServices SDK and confirmed it exposes profile/message keys but
  no containing-app `dispatchMessage` equivalent; macOS exposes that API separately.
- Repeated the cross-document consistency audit after resolving retry, marker, legacy, projection,
  deletion, adoption, and lock-order findings; no remaining design blocker was identified. This is
  documentation verification only and does not claim implementation or device proof.
- `git diff --check` is run after the final documentation edits.

### Follow-Up

- Implement Gate A from the plan: versioned registry, explicit migration/adoption, connection-state
  authority, and fault-injected recovery tests before adding account UI or popup selection.
- Preserve the now-fixed lock order while adapting the current approval, prepare, and
  transaction-submission paths; add pairwise concurrency tests before protected-secret or
  pending-request mutation ships.

## 2026-08-25 - Gate A Barrier Wiring

### Summary

- Wired the `.migrating` barrier into request entry points. `SafariWebExtensionHandler` now runs the
  idempotent `WalletRegistryAdoption().ensureAdopted()` before every native message and dispatches
  through a registry-gated `WalletService`; a throwing barrier responds with a structured `4900`
  not-ready error. The app `WalletViewModel` runs the same adoption at startup and after create/import
  so the registry tracks a freshly provisioned singleton wallet, while the projection file drives the
  visible account.
- `WalletService` gains an optional `registryStore`. When supplied, `ensureRegistryReady()` fails
  request handling closed while the registry is `.migrating` (mapped to `notReady`), and
  `permanentLegacyBinding` terminalizes any retained pending legacy-binding record (binding version
  not 2) with JSON-RPC code `-32000` and message `Wallet account state changed; retry request` before
  queue checks, expiry, signing, grant mutation, or RPC submission. `prepare`/`list`/`summarize` also
  gate on readiness; `status` still returns the terminalized record's failed state so polling pages
  converge. With no `registryStore`, hermetic single-account behavior is unchanged.
- `ensureAdopted()` now runs the whole-pending legacy-terminalization scan only on the `.adopted`
  transition; records it misses are terminalized lazily by the request paths that encounter them, so
  per-message adoption stays cheap.
- Confirmed Dawn/rebuild adoption never deletes old key material: the Dawn path retains ciphertext and
  Secure Enclave material under the existing cleanup policy, and the rebuild keychain item is preserved
  in place.

### Why

- This closes the remaining Gate A barrier exit condition: app and extension request handling is
  refused until singleton registry, connection, fallback, and cache adoption validate as `.complete`,
  and retained legacy pending bindings can never reach authentication, signing, grant mutation,
  broadcasting, or a later rebind.

### Verification

- `swift format --in-place` and `swift format lint` passed for all changed Swift.
- `swift test --filter WalletRegistryAdoptionTests` passed all 14 focused tests, including new
  coverage: a `.migrating` registry fails `prepare`/`list` closed, an adopted service terminalizes a
  retained legacy binding on approve with the structured retry error and exposes it as failed, an
  adopted service still approves canonical v2 records, adoption recovers an interrupted
  projection-first transition journal, no-wallet creates no authority files, and no-creation on empty
  installs.
- `swift test` passed all 229 tests in 32 suites (224 previously).
- `stupid-app build` succeeded, `stupid-app doctor` reported zero failures, and `git diff --check`
  passed.

### Follow-Up

- Fault injection at the claim/journal/projection/registry/connection/cache/fallback boundaries plus a
  real app/extension process-exclusion test before Gate A is declared closed.
- Gate B begins seed/private-key group lifecycle; the app create/import flows still provision the
  singleton (adopted into one private-key group on the next require) until those production flows are
  given registry-backed group creation, and forgetting an adopted account leaves an inert stale
  registry group that the Gate B deletion protocol will reconcile.

## 2026-08-25 - Pending Request Binding Version 2

### Summary

- Added the approved account-inclusive approval binding as the default for new pending records.
  `WalletPendingRequest` now carries `bindingVersion` (`nil` for retained legacy records) and a
  monotonic `revision` starting at zero that later increments only on the single permitted
  plain-connect account rebind. Both decode safely from retained legacy JSON.
- Added `CanonicalRequest.bindingDigestV2`: Keccak-256 of the sorted-key canonical JSON object of
  version, lowercase request ID, kind, persisted method, normalized origin, profile ID or `null`,
  normalized decimal chain ID, lowercase account, canonical params, and UTC Unix-millisecond decimal
  string timestamps. Any mutation to a listed field invalidates approval.
- Added `CanonicalRequest.intentDigestV2`: a sorted-key canonical JSON object of version, normalized
  lowercase method, normalized origin, profile ID or `null`, normalized decimal chain ID, and canonical
  page params. It excludes the request ID, timestamps, and any wallet-selected account, so transport
  retry identity survives a future popup rebind while a genuinely new request mints a new provider
  request key.
- `WalletService.prepare` now persists account-inclusive v2 digests with `bindingVersion: 2` and
  `revision: 0`. `WalletService.approve` dispatches digest revalidation by binding version: v2 records
  re-derive the account-inclusive digest, retained legacy records re-derive the prior
  request-ID-plus-params digest and remain approvable in the current hermetically-tested service.
- New records still create the canonical intent through the existing prepare path; dedup continues on
  provider `requestKey` plus the v2 `intentDigest`.

### Why

- The plan requires an account-inclusive, immutable approval identity before any popup account rebind
  or post-adoption legacy-terminalization policy can land. Adding the versioned bytes and record
  fields now keeps retained v1 records decodable and lets later slices add popup rebind (revision
  guard), adoption-gated legacy terminalization, and prepare convergence across all retained statuses
  as isolated changes.

### Verification

- `swift format --in-place` and `swift format lint` passed for the changed sources and tests.
- `swift test --filter ApprovalTests` passed all 20 tests, including new coverage: prepare records
  carry binding version 2 and revision zero with a stable recomputed digest, persisted-account
  mutation is rejected, origin and timestamp mutation are rejected, retained legacy records decode
  with nil binding version and remain approvable, and the v2 intent digest excludes the wallet-selected
  account and request identity while changing canonical intent fields.
- `swift test` passed all 224 tests in 32 suites (219 tests previously). The previously passing
  mutation/expiry/queue/reject/signer-replacement approval tests still pass under the v2 default.
- `stupid-app build` succeeded after the Swift change.
- `git diff --check` passed.

### Follow-Up

- Adoption-gated lazy terminalization: after `ensureRegistryAdopted`, every status/list/rebind/
  approve/reject path must terminalize a pending legacy-binding record with `-32000` and the retry
  message and never sign, reject differently, or rebind it. Gate it behind the registry and wire
  app/extension entry points through adoption.
- Prepare convergence across all retained statuses plus the transport-integrity error for a reused
  `requestKey` with a different `intentDigest`, then the popup connect-account rebind that increments
  `revision` and preserves `requestKey`/`intentDigest`.

## 2026-08-25 - Registry Adoption Orchestration

### Summary

- Added `WalletRegistryAdoption` in `Sources/StupidWalletCore/WalletRegistryAdoption.swift`: the
  idempotent `ensureAdopted()` operation that converts a singleton rebuild wallet or an old Dawn-format
  wallet into one private-key registry group behind the durable `.migrating` barrier.
- Acquisition order follows the plan: recover the registry, resolve the single proven account from
  `wallet-address.conf`, the `sw2.walletAddress` fallback, or the authenticated Dawn migration state
  machine, adopt the registry as `.migrating`, adopt connection state, adopt the account-bound balance
  cache, remove and verify `sw2.walletAddress`, validate registry/connection/cache, and then atomically
  commit `.complete`.
- Conflicting nonempty sources (`wallet-address.conf`, `sw2.walletAddress`, old `walletAddress`) fail
  loudly. A registered address without a matching protected secret fails loudly rather than adopting
  an un-signable group. The authenticated Dawn path reuses the Gate-4 `WalletMigration` state machine
  through the `OldWalletBackend` protocol, so it is hermetically testable.
- An existing `.migrating` registry is resumed (including connection, fallback, and cache steps) rather
  than rebuilt; an existing `.complete` registry returns immediately. A second call converges to
  committed state.
- `ensureAdopted` takes the cross-process registry-adoption claim for the composed registry/connection
  operations, releases it, then terminalizes every pending legacy-binding request to `.failed` with
  JSON-RPC code `-32000` and message `Wallet account state changed; retry request`, preserving the
  record for status/activity backfill.
- Added the narrow `ProtectedSecretProbing` existence-probe protocol over a protected item, with
  `KeychainKeyStore` conformance through its existing non-releasing `contains` check.

### Why

- This is the durable barrier that prevents app and extension request handling from using registry,
  connection, fallback, and balance state until all of them adopt and validate as `.complete`. It is
  the piece the registry, connection-state, and balance-cache foundations were built for.

### Verification

- `swift format --in-place` and `swift format lint` passed for the new source and tests.
- `swift test --filter WalletRegistryAdoptionTests` passed all 9 focused tests: rebuild adoption,
  no-wallet no-creation, Dawn migration adoption, conflicting sources, missing secret, interrupted
  migration resume, fallback removal, legacy pending terminalization, and migration failure mapping.
- `swift test` passed all 219 tests in 32 suites (210 tests in 31 suites previously).
- `stupid-app build` succeeded after the Swift change.
- `git diff --check` passed.

### Follow-Up

- The adoption claim serializes composed registry/connection adoption; strict hold-registry-lock-while-
  acquiring-connection-lock composition for concurrent runtime reads (`visibleAccounts` and revocations)
  arrives with the entry-point wiring slice, which also switches every app and extension request entry
  through `ensureRegistryAdopted` and adds the lazy legacy-binding check at prepare/approve/reject.
- Fault injection across the adoption boundaries (claim, journal, projection, registry, connection,
  cache, fallback) plus a real app/extension process-exclusion test before Gate A exits.

## 2026-08-25 - Account-Bound Balance Cache

### Summary

- Replaced the single-snapshot `native-balance-cache.json` payload in `BalanceCache` with a versioned
  dictionary keyed by normalized address in the same atomic App Group file.
- Each entry retains the account, formatted aggregate balance, last successful `updatedAt`, and the
  registry revision captured when the refresh that produced it began.
- Preserved the existing `balance(account:)`, `save(balance:account:)`, and `remove(account:)` API so
  the single-account containing app continues to read and write the same file unchanged.
- Added `entry(account:)`, `load() -> BalanceCacheSnapshot?`, `removeAll()`, and an internal
  `revision()` for multi-account hydration and stale-write detection.
- Migration preserves a stored singleton `{account, balance}` snapshot for its recorded account,
  rewriting the payload once in the versioned shape; missing files return nil and corrupt payloads
  fail loudly.
- Persistence uses the same durable same-directory temporary write, file synchronization, and atomic
  rename as the registry and connection-state stores.

### Why

- The plan requires account-bound balance caches so switching home accounts hydrates the correct
  cached total and forgetting one account removes only that account's entry. Keeping the singleton
  read/write API working means the cache can be adopted without touching the containing app's
  read path, then extended for account switching later.

### Verification

- `swift format --in-place` and `swift format lint` passed for the changed source and new tests.
- `swift test --filter BalanceCacheTests` passed all 6 focused tests: multi-account coexistence and
  single-account removal, case-insensitive lookups with full-entry metadata, monotonic cache revision,
  singleton migration that preserves only the recorded account, corrupt/absent failure modes, and
  `removeAll`.
- `swift test` passed all 210 tests in 31 suites (204 tests in 30 suites previously). The pre-existing
  `Gate6AppCoreTests.cachedTotalBalance` still passes against the migrated API.
- `stupid-app build` succeeded after the Swift change.
- `git diff --check` passed.

### Follow-Up

- Continue Gate A adoption: reconcile current rebuild and Dawn migration states into one private-key
  group under the registry-adoption claim, adopt connection grants, remove and verify
  `sw2.walletAddress`, migrate the balance cache under the proven account, terminalize legacy pending
  bindings, and switch every app and extension entry through `ensureRegistryAdopted`.

## 2026-08-25 - Atomic Connection-State Authority

### Summary

- Added the second Gate A persistence foundation: `ConnectionState` and `ConnectionStateStore` in
  `Sources/StupidWalletCore/ConnectionState.swift`, replacing normalized-grant authority in
  `UserDefaults` with one versioned, atomic `connection-state.json` App Group file guarded by an OS
  advisory lock.
- Defined the plan's value types: account-specific `ConnectionGrant` (exact origin/profile precision
  and hostname-only legacy precision), one `ActiveConnection` per origin/profile, a separately
  persisted `defaultAccount`, and durable `ConnectCommit` markers that travel with the same atomic
  revision that holds grant/active/default fields.
- Added strict validation: canonical EIP-55 accounts, unique grant identities, exact-origin grants
  that match their normalized origin and derived hostname, hostname-precision grants that carry no
  origin, at most one active account per origin/profile that must be backed by an exact grant, a
  canonical default, and unique connect-commit request IDs.
- Added a locked, revision-checked `getOrCreate`/`update` API with durable same-directory atomic
  writes, plus an idempotent `initialMigratedState` that reads shipped V2 normalized grants
  (`connectedOriginsV2`, default `Date` encoding) and legacy hostname grants (`connectedSites`) into a
  revision-zero state. V2 grants become exact grants and restore their origin/profile active mapping;
  legacy hostname grants keep hostname precision and are skipped per domain when an exact grant
  already exists (preserving the fail-closed policy).
- Every authoritative write mirrors the legacy `connectedSites` hostname dictionary
  (best-effort downgrade compatibility) after the file commit; the mirror cannot represent multiple
  accounts for one domain, so the most recently connected account wins.

### Why

- Connection grants are the other half of the approved state that must move behind a durable,
  cross-process, account-aware authority before multi-account UI, signer switching, or active-account
  request policy can be enabled. The registry owns group/account identity; connection state owns
  who is granted, which granted account is active per origin/profile, and which account future plain
  connects propose. Building it as a tested foundation lets the later adoption orchestration switch
  app and extension readers together without temporarily splitting state.

### Verification

- `swift format --in-place` and `swift format lint` passed for the new source and tests.
- `swift test --filter ConnectionStateTests` passed all 11 focused tests: persistence across
  independent store instances, revision monotonicity and concurrent-update exclusion, empty-state
  idempotency, active-without-grant rejection, duplicate-active rejection, exact/legacy grant shape,
  address/default validation, duplicate connect-commit rejection, V2/legacy migration that preserves
  each stored account and precision, and the legacy mirror write.
- `swift test` passed all 204 tests in 30 suites (193 tests in 29 suites previously).
- `git diff --check` passed.

### Follow-Up

- Next Gate A steps remain: reconcile current rebuild and Dawn migration states with
  `initialMigratedState` under the adoption claim, remove and verify `sw2.walletAddress`, migrate the
  singleton balance cache, terminalize legacy pending bindings, and switch every app and extension
  entry through `ensureRegistryAdopted`. The connection store is not yet authority until those
  readers switch together.
- Add fault injection around the connection-state boundary (file write, lock interruption, corrupt
  payload) and marker/request reconciliation coverage once connect commits are produced.

## 2026-08-25 - Wallet Registry Foundation

### Summary

- Started Gate A on branch `feat/multi-account` with versioned `WalletRegistry`, `WalletGroup`, and
  `WalletAccount` models for seed-backed and private-key-backed groups, independent home selection,
  adoption state, lifecycle state, and monotonic revisions.
- Added strict validation for canonical EIP-55 addresses, global case-insensitive uniqueness,
  private-key group cardinality, ordered seed derivation indexes below the BIP-32 boundary, active
  home membership, and the legacy-fallback barrier.
- Added monotonic transition validation so adoption/fallback state cannot regress, deleting groups
  cannot reactivate or mutate, active groups cannot disappear before deletion, seed accounts append
  one registered derivation at a time without index reuse, and multi-account state cannot appear
  before fallback removal.
- Added `WalletRegistryStore` with a dedicated advisory lock, revision-checked create/update, durable
  same-directory temporary writes, file and parent-directory synchronization, and durable removals.
- Implemented the approved projection-first `wallet-registry-transition.json` protocol. Recovery
  validates the complete journal relationship, commits an interrupted transition forward, rejects
  conflicts, repairs stale projections left by a downgraded build, projects only a private-key home
  account to `wallet-address.conf`, and removes that projection for a seed-backed home account.
- Kept the registry unused by production app and extension flows in this slice. Existing singleton
  behavior is unchanged until the rest of Gate A can migrate registry, connection, fallback, and
  balance state behind one readiness barrier.

### Why

- Multi-account UI or signer changes cannot safely precede a durable cross-process registry. Building
  the model, lock, revision, projection, and recovery boundary first gives later adoption and account
  lifecycle work one tested authority without temporarily splitting app and extension state.

### Verification

- `swift format --in-place Sources/StupidWalletCore/WalletRegistry.swift
  Tests/StupidWalletCoreTests/WalletRegistryTests.swift` and `swift format lint` completed without
  findings.
- `swift test --filter WalletRegistryTests` passed all 12 focused tests, covering both group kinds,
  validation failures, readiness, revisions, independent-store exclusion, projection repair,
  commit-forward recovery, inconsistent-journal refusal, monotonic transitions, and persisted date
  precision.
- `swift test` passed all 193 tests in 29 suites.
- `stupid-app doctor` completed with zero failures and warnings, and `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app
  and extension on the preferred simulator. Accessibility inspection found the existing wallet home
  controls, confirming this unused foundation did not change the current single-account UI.
- `git diff --check` passed.

### Follow-Up

- Complete Gate A adoption rather than wiring this store piecemeal: add the registry-adoption claim,
  reconcile current rebuild and Dawn migration states, remove and verify `sw2.walletAddress`, migrate
  connection and balance authority, terminalize legacy pending bindings, and switch every app and
  extension entry through `ensureRegistryAdopted`.
- Add exhaustive fault injection around journal, projection, registry, fallback, connection, and cache
  boundaries plus a real app/extension process-exclusion test. Current independent-store tests prove
  advisory-lock serialization in one host process but are not device migration acceptance.

## 2026-08-25 - Gate A Fail-Closed Adoption Validation

### Summary

- Tightened the Gate A readiness barrier so an absent registry, a `.migrating` registry, a missing
  private-key source, corrupt or missing connection authority, mismatched active/default membership,
  an invalid account-bound cache, a stale compatibility projection, or a retained malformed pending
  record prevents app and extension operations.
- Removed optimistic containing-app projection reads. Wallet state is published only from a validated
  complete registry, and the Safari signer is constructed from that registry rather than the removed
  `sw2.walletAddress` fallback.
- Made retained legacy-binding terminalization conditional and per-request claimed. Every adopted
  entry scans the production `PendingRequests` directory, and status fails closed when terminalization
  cannot be persisted.
- Made balance-cache read-modify-write operations cross-process locked and corruption preserving.
  Concurrent account saves no longer lose another process's entry.
- Made V2 and legacy connection migration reject malformed stored containers and entries. A legacy
  hostname grant is preserved even when an exact grant shares its domain, retaining the original
  account and authorization precision.

### Why

- `.complete` must mean that wallet identity, protected-key availability, connection authority,
  compatibility projection, fallback removal, cache state, and retained request state all validate.
  Returning from adoption based only on the registry flag allowed corrupt or interrupted state to
  bypass the intended migration barrier.

### Verification

- `swift format` completed for changed Swift. Recursive `swift format lint` reported only three
  pre-existing block-comment warnings in `SecurityWalletBackend.swift`.
- `swift test` passed all 237 tests in 32 suites. New regressions cover absent-registry refusal,
  complete-state revalidation, corrupt migration sources, same-domain exact/legacy grant retention,
  claimed legacy request terminalization, and concurrent balance-cache saves.
- `stupid-app doctor` completed with zero failures and zero warnings, and `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app.
  Accessibility inspection found the expected setup actions with no wallet state exposed before
  adoption.
- `git diff --check` passed.

### Follow-Up

- Gate A is not yet declared complete. Add deterministic interruption injection across every
  journal, projection, registry, connection, cache, and fallback persistence step, then prove the
  fixed lock boundary in real app/extension processes.
- Perform in-place acceptance upgrades from a production-shaped rebuild installation and a real old
  Dawn-format installation. Synthetic fixtures do not prove App Group, keychain, Secure Enclave, or
  shipped-format behavior.

## 2026-08-25 - Gate A Fault Matrix And Rebuild Upgrade Investigation

### Summary

- Added deterministic one-shot persistence interruption seams and recovery coverage across registry
  journal, compatibility projection, registry authority, connection authority, account-bound cache,
  fallback removal, fallback-state commitment, completion-state commitment, and the adoption claim.
- Added a separate child-process proof that `wallet-registry.lock` excludes another process. Changed
  the test worker from the shared dispatch pool to a dedicated thread after full-suite contention
  demonstrated that dispatch scheduling latency was not a valid lock timeout signal.
- Performed a clean in-place simulator upgrade from the pre-multi rebuild commit. The old app UI
  created a disposable wallet, populated the singleton balance cache, connected a loopback test site,
  and produced one signed-message activity row before the current build was installed without an
  uninstall or state reset.
- The first upgraded launch exposed a concrete persisted-format bug: retained consumed request files
  predated the non-optional `revision` field, so the fail-closed pending-store scan reported `corrupt`
  after registry adoption and the app showed setup. `WalletPendingRequest` now decodes an absent
  revision as zero, matching the shipped binding format, and a regression removes all later optional
  binding fields plus revision before decoding.
- After the fix, the upgrade produced one complete private-key registry group, preserved the exact
  compatibility projection, migrated the singleton cache to one account entry, retained the activity
  rows, removed the rebuild fallback commitment, and displayed the existing wallet again.

### Simulator Limitation

- The ad-hoc simulator could not provide valid grant-migration acceptance. Immediately after Safari
  connected successfully under the old build, the old containing app itself displayed no connected
  apps. Inspection showed App Group files were shared but the app and extension used separate
  process-container `UserDefaults` suite files; replacing the extension removed the old process
  container before Gate A could read it.
- No simulator-only recovery or preference copying was added. A properly signed physical-device
  upgrade must prove legacy grant preservation. Real app/extension simultaneous-process exclusion and
  the old Dawn-format in-place device upgrade also remain outstanding, so Gate A is not closed.

### Verification

- `swift format --in-place` completed for changed Swift files. Recursive `swift format lint` reported
  only the three pre-existing block-comment warnings in `SecurityWalletBackend.swift`.
- The focused shipped-record compatibility test and separate-process lock test passed.
- The first full `swift test` run exposed the dispatch-pool scheduling flaw in the new lock test. After
  using a dedicated worker thread, `swift test` passed all 244 tests in 32 suites.
- `stupid-app doctor` completed with zero failures and zero warnings. `stupid-app build` succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` installed and launched the current app;
  accessibility inspection found the existing wallet home with address and balance controls.
- `git diff --check` passed.

### Follow-Up

- Prove the registry/adoption lock boundary with the real containing app and Safari extension running
  concurrently.
- On a properly signed disposable physical installation, prepare a rebuild grant and activity before
  upgrading and verify exact identity, grant, activity, cache, and signing continuity afterward.
- Perform the separate in-place upgrade from a real old Dawn-format installation. Never use personal
  wallet state for either acceptance run.

## 2026-08-25 - Multi-Account Migration Scope Narrowed To Dawn V1

### Decision

- Narrowed the approved multi-account migration scope to old Dawn v1 installations only.
- Current single-account rebuild v2 installations are explicitly unsupported migration sources. Their
  `wallet-address.conf`, `sw2.walletAddress`, `connectedOriginsV2`, singleton balance cache, and
  `PendingRequests` records receive no upgrade-preservation guarantee and must not be silently adopted.
- Retained fail-closed `wallet-address.conf` projection for downgrade safety. Downgrade compatibility
  is a separate boundary and does not make v2 an accepted upgrade source.

### Plan Changes

- Replaced the dual-source startup sequence with direct authenticated Dawn migration into a
  `.migrating` registry.
- Kept Dawn's actual persisted compatibility requirements: old address/ciphertext/Secure Enclave key
  proof, `connectedSites` hostname grants, Activity, installation-wide network preferences, and old-key
  retention until authenticated sign-and-recover succeeds.
- Removed v2 singleton balance, normalized-grant, and pending-request migration from Gate A and upgrade
  acceptance. Dawn starts with an empty account-bound balance cache and has no supported
  `PendingRequests` source format.
- Made deletion of the already-implemented superseded v2 migration paths the first recommended work in
  `docs/engineering-handover.md`, followed by real app/extension exclusion proof and the physical Dawn
  upgrade.

### Verification

- Reviewed the current implementation and the Dawn reference source to distinguish Dawn
  `connectedSites`, Activity, and network preferences from rebuild-only v2 formats.
- `git diff --check` passed after the documentation changes.

### Follow-Up

- Remove the superseded implementation and tests before claiming Gate A matches the approved plan.
- Refactor Dawn migration so authenticated key proof commits directly into registry adoption instead
  of staging through current-rebuild registration artifacts.

## 2026-08-25 - Dawn-Only Registry Adoption Implemented

### Summary

- Removed `wallet-address.conf` and `sw2.walletAddress` as pre-registry identity sources. A
  current-rebuild-only installation now remains unsupported and creates no registry.
- Changed authenticated Dawn key migration to persist only the protected key and a Dawn-specific proof
  marker before `WalletRegistryAdoption` commits the account directly into a `.migrating` registry.
- Removed `connectedOriginsV2` ingestion, singleton balance-cache conversion, adoption-time pending
  request terminalization, retained-request activity backfill, and missing-revision request decoding.
- Kept Dawn `connectedSites` hostname grants, old-key retention, runtime account-bound connection and
  balance stores, binding-version-2 request handling, and fail-closed downgrade projection cleanup.
- Unsupported pending bindings are omitted from list, summary, and status results and cannot be
  approved or rejected.

### Why

- Gate A now implements the approved Dawn-v1-only migration boundary instead of carrying unshipped
  current-rebuild compatibility into the multi-account registry.

### Verification

- Formatted all changed Swift source and tests with `swift format --in-place`.
- Targeted migration, registry-adoption, connection-state, balance-cache, activity, approval, and
  wallet-factory tests passed: 80 tests in 7 suites.
- `swift test` passed all 239 tests in 32 suites.
- Recursive `swift format lint` reported only the three pre-existing block-comment warnings in
  `SecurityWalletBackend.swift`.
- `stupid-app --version` reported 0.0.8 with Swift 6.2.1. The project remains on manifest version 1.
- `stupid-app doctor` completed with zero failures and zero warnings, and `stupid-app build`
  succeeded.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the app
  on the preferred simulator. Accessibility inspection found the wallet home address, balance, and
  copy-address controls.

### Follow-Up

- Prove the registry/adoption lock boundary in the real containing app and Safari extension, then
  perform a real in-place Dawn v1 physical-device upgrade before closing Gate A.

## 2026-08-25 - Physical Dawn Upgrade And Protected-Probe Fix

### Summary

- Performed an in-place physical-device upgrade from TestFlight Dawn build 89 using a newly created
  disposable wallet. After the required authenticated migration prompts, the current app preserved
  and reopened the old wallet; no persisted files were edited to force migration.
- The first attempted fixture was intentionally rejected because it still contained a rebuild
  `wallet-address.conf`. Deleting the disposable app installation and preparing Dawn first produced
  the required uncontaminated source and confirmed the v2 exclusion policy works.
- Fixed a repeating Face ID loop in Safari after migration. Registry validation called
  `KeychainKeyStore.contains`, and `SecItemCopyMatching` evaluated the protected item ACL even with
  `kSecReturnData=false`. The existence query now uses a fresh `LAContext` with
  `interactionNotAllowed=true` and treats `errSecInteractionNotAllowed` as proof that the exact item
  exists, without releasing key bytes or presenting authentication UI.

### Process-Exclusion Finding

- A DEBUG-only 45-second hold after the app acquired `wallet-registry-adoption.lock` showed that the
  Safari extension could not return from adoption while the app owned the claim.
- When the user switched to Safari, RunningBoard terminated the suspended containing app with
  `0xDEAD10CC` specifically because it retained a shared App Group file lock. The extension proceeded
  only after process termination released the lock.
- This confirms OS-level exclusion but fails the production safety gate. Gate A remains open until the
  adoption claim is suspension-safe, followed by a real app/extension proof that completes without
  killing either process. All temporary hold and diagnostic logging code was removed.

### Verification

- TestFlight metadata identified the migration source as version 1.0, build 89; the installed current
  development build was version 1.0.0, build 1.
- Signed app and extension entitlements both contained the production App Group; device logs confirmed
  successful shared-container lookup and a complete registry in the current extension.
- Before the fix, bounded `idevicesyslog --process StupidWalletSafari` output showed
  `LocalAuthentication evaluateAccessControl` during the readiness probe. After the fix and a device
  restart, the containing app reopened the migrated wallet and the Safari popup loaded normally with
  no Face ID loop.
- `KeychainKeyStoreTests` passed the new status-classification regression, and all 17 focused
  `WalletRegistryAdoptionTests` continued to pass.
- Final `swift test` passed all 240 tests in 33 suites. Recursive `swift format lint` reported
  only the three pre-existing block-comment warnings in `SecurityWalletBackend.swift`.
- `stupid-app doctor` completed with zero failures and zero warnings. `stupid-app build` succeeded,
  and the final diagnostic-free development build installed over USB.
- After a final device restart, the containing app loaded the migrated wallet and the current Safari
  popup opened normally without authentication.

### Follow-Up

- Replace the long-lived App Group adoption `flock` with a suspension-safe coordination boundary, or
  prove bounded containing-app background execution that always releases it before suspension.
- Repeat the real app/extension exclusion test without a watchdog termination before declaring Gate A
  complete.

## 2026-08-25 - Suspension-Safe Adoption Coordination And Gate A Closure

### Summary

- Replaced the outer registry-adoption `flock` with synchronous `NSFileCoordinator` write coordination
  on the same stable App Group claim URL. Registry, connection-state, cache, journal, projection, and
  fallback recovery boundaries remain unchanged.
- Added a macOS child-process regression that compiles a coordinator helper and proves a second process
  cannot enter its accessor before the first process releases the claim.
- Kept coordination cancellation fail-closed: an app or extension that does not receive its accessor
  cannot inspect, prepare, decide, or expose wallet state.

### Physical Verification

- Temporarily held the containing app's coordinated accessor for 45 seconds in a DEBUG build, then
  foregrounded Safari and opened the wallet popup. Device logs showed `filecoordinationd` grant the app
  a RunningBoard `File Coordination Claim` suspension assertion for the full interval.
- The Safari extension did not enter its accessor during the app claim. The popup attempt returned to
  its no-request state rather than handling wallet state. The app released normally after 45 seconds;
  neither process was terminated and no `0xDEAD10CC` occurred.
- After release, closing and reopening the popup launched a fresh extension process. Device logs showed
  its write claim granted, `StupidWalletSafari` enter and leave the coordinated accessor, and the
  native `list` request complete normally without an authentication prompt.
- Removed all temporary hold and coordination logging from source after collecting the result.

### Outcome

- Gate A exit conditions are complete: deterministic persistence interruption and cross-process tests,
  Dawn-v1-only adoption, the real in-place Dawn build-89 physical upgrade, non-interactive protected
  key existence validation, and suspension-safe real app/extension exclusion are proven.
- Continue with Gate B seed groups and account lifecycle. Gate A does not enable deferred runtime
  multi-account selection or connection behavior by itself.

### Final Verification

- Strengthened the child-process coordination regression after the full parallel suite exposed a test
  timing race in its fixed-duration hold. The helper now remains inside its coordinated accessor until
  an explicit release marker, and the test verifies adoption has not completed before that release.
- `swift test --filter crossProcessCoordination` passed, followed by all 241 tests in 33 suites.
- Recursive `swift format lint` reported only the three pre-existing block-comment warnings in
  `SecurityWalletBackend.swift`.
- `stupid-app 0.0.8` doctor completed with zero failures and zero warnings, and `stupid-app build`
  succeeded against the iOS 26.1 SDK.
- `stupid-app run --simulator --udid <preferred-simulator>` rebuilt, installed, and launched the
  diagnostic-free app. Accessibility inspection found the wallet-address, copy-address, and balance
  controls.
- `stupid-app run --usb` signed and installed the diagnostic-free app and extension over the physical
  migrated installation. Its known CoreDevice TUN launch step failed after installation; a direct
  `devicectl` launch of the installed bundle then succeeded.

## 2026-09-02 — eth_signTypedData signature cross-check against a txlink request

Investigated a report that the wallet produced an incorrect `eth_signTypedData` signature for a
USD Coin `TransferWithAuthorization` payload (Base, chain 8453) submitted through a txlink
`wallet_sign` request.

Verification work (no production code changed):
- Fetched the request/result JSON and reconstructed the EIP-712 digest for the stored message
  exactly; the correct digest (`0x9c898140e7ba…311c0`) agrees between this repo's `EIP712`
  hasher, `ethers`, and `viem` (domain separator `0x02fa7265…` also agrees across implementations).
- `ethers.verifyTypedData` and `viem` `recoverAddress` against that digest recover to
  `0x0D6ED4E…`, NOT the recorded account `0x8d2560…`, for both the account-`from` and the
  raw-request proxy-`from` message variants (all `v` recovery ids). The stored signature therefore
  does not correspond to the account under any reconstruction of this request's EIP-712 data.
- Added a deterministic regression vector (`USDC TransferWithAuthorization cross-checks viem`)
  asserting the canonical digest for this exact payload. The initial version of that test failed
  only because a hand-transcribed `to` address introduced a nibble typo; with the exact address it
  passes and proves the wallet `EIP712` hasher is correct.

Conclusion: the wallet's EIP-712 hashing is not the source of the bad signature. The divergence is
in the runtime signed payload/identity (what the signer actually hashed, or which account key it
used) and must be reproduced on-device — capture the exact digest the live signer seals and compare
against `hashTypedData` before changing any signing code. Follow-up: instrument the live approval
path to log (for public-safe analysis) the digest it seals for a matching request and diff against
the canonical EIP-712 digest.

## 2026-09-02 — Root cause: eth_signTypedData produced a non-standard digest (implicit EIP712Domain)

Reproduced and fixed the reported "wallet produces incorrect eth_signTypedData signature".

Live reproduction (txlink `wallet_sign` -> native `eth_signTypedData_v4`, USDC
`TransferWithAuthorization`, Base/8453):
- Created a txlink stored request scoped to the simulator wallet account
  `0xE8F6A3ebeBb34315750466797f8D00C1Ad59e15F`, opened it, connected the site, and
  signed in the wallet popup. The txlink request completed with a signature; the wallet's
  pending record status was `consumed` with no error.
- The signature recovers to the account under the wallet's own digest, but a standard
  verifier (viem/ethers) computes a different digest from the same message, so the
  signature does not recover to the account under a standard EIP-712 implementation.

Root cause (in `Sources/StupidWalletCore/EIP712.swift`):
- EIP-712 treats the domain type as implied: a compliant dapp normally omits
  `EIP712Domain` from the request's `types` map. The wallet's domain hash reads its field
  list from `types["EIP712Domain"]`, so when omitted it hashed the domain as an EMPTY
  struct, producing a self-consistent but non-standard digest. External verifiers recover
  a different signer -> "incorrect signature".

Fix: in `EIP712.prefixedHash`, when `types` has no `EIP712Domain`, synthesize its field
list from the domain keys actually present, in the canonical order
`name, version, chainId, verifyingContract, salt`, before hashing. If the dapp supplies
`EIP712Domain` explicitly, it is used as given (unchanged behaviour).

Verification: added a regression test asserting the digest for a real
`TransferWithAuthorization` payload whose `types` omit `EIP712Domain` equals the
viem cross-checked value `0xebd605c0...7a`. Previously the wallet produced `0xdd9ffd… `
for this exact payload; after the fix it matches viem. All host tests pass
(`swift test`, 305 tests). A full `stupid-app build` for the iOS SDK is still pending;
the change is pure host-testable Swift logic.

On-device verification (2026-09-02): rebuilt with `stupid-app run --simulator --udid
6552DF1D-95CE-48E3-801F-8F80F0AA8D29` and re-signed the same `wallet_sign` typed-data request
from the fixed build. The txlink request completed and `viem recoverAddress` returns the wallet
account for the signature; the wallet now computes the canonical EIP-712 digest it produced and
which matches viem/ethers byte-for-byte. Before the fix the identical request produced a
signature that only recovered under the wallet's non-standard digest. Fix confirmed on-device.


## 2026-09-05 — Chrome-on-macOS feasibility investigation

Investigated whether the Safari wallet can support Google Chrome on macOS without weakening its
native key-protection, canonical approval, origin-binding, or fresh-authentication invariants. This
was documentation-only architecture work; Chrome has not been added to product scope and no app,
extension, signing, or release configuration changed.

Findings:

- A secure implementation is feasible with an installed, signed, and notarized native messaging
  host. It can be a narrow helper bundled inside a desktop Stupid Wallet app rather than a separate
  user-facing product. Chrome still requires a registered stdio executable, and the current
  iOS-on-Mac/TestFlight app and Safari extension cannot supply that endpoint unchanged. Apple's iOS
  package rules do not permit adding an arbitrary standalone macOS helper to the existing iOS/iPadOS
  binary. A Catalyst/native Mac app may share source and App Store identity but is a separate macOS
  build/archive; a smaller helper-only macOS package could instead coexist with the current app. A
  Chrome-extension-only implementation is rejected because wallet key material and signing would
  enter JavaScript, WebAssembly, or browser-managed state without the existing native per-operation
  keychain and LocalAuthentication boundary.
- The current Manifest V3 provider, isolated bridge, canonical popup, service-worker request routing,
  and most `StupidWalletCore` policy and signing code are reusable. `StupidWalletCore` already declares
  macOS 14 support.
- Chrome native messaging requires a registered stdio executable, exact extension ID in
  `allowed_origins`, native-endian length-prefixed JSON, and separate installation. The existing
  Safari app/extension process cannot act directly as that host. The current Safari native app name
  contains a hyphen and is invalid under Chrome's host-name grammar, so Chrome needs a distinct name.
- Chrome gives the helper the extension origin but not dapp origin, tab, or browser profile. The
  service worker must derive dapp origin from `runtime.MessageSender.origin`, generate an
  extension-owned profile ID in profile-local storage, and persist those bindings natively. Initial
  scope rejects incognito.
- Chrome approval actions should route popup -> service worker -> a `connectNative()` port rather than
  using Safari's direct popup-to-native preference. This keeps authentication independent of popup
  focus/lifetime while native pending records remain authoritative across worker or host restarts.
- `SafariWebExtensionHandler.Server` should become a transport-neutral native dispatcher rather than
  duplicating privileged policy. The Chrome helper must explicitly configure the production keychain
  access group because the current macOS default is `nil`.
- Existing JavaScript uses `browser.*` while declaring Chrome 111. Chrome's `browser` namespace starts
  at Chrome 148, so a Chrome artifact must use a small `browser ?? chrome` API adapter or raise its
  actual minimum version.
- Chrome Web Store distribution does not install a native helper. Production therefore needs a
  signed/notarized companion package, a reserved stable Web Store extension ID, missing-host and
  protocol-version UX, and `stupid-app` release support or an explicitly approved release-authority
  exception.

Added `docs/chrome-extension-feasibility.md` with the threat boundary, reusable and new components,
distribution constraints, and ordered proof gates for transport lifecycle, shared Apple storage,
profile/canonical authority, physical-Mac authentication, end-to-end wallet behavior, and release.
Windows and Linux were explicitly excluded from the proposal. No runtime claim was made from an
inconclusive headless Chrome extension-load experiment.

Packaging decision: if Chrome implementation is approved, retain the current iOS-on-Mac wallet app
and ship a minimal Developer-ID-signed helper-only macOS package plus Chrome registration manifest.
Do not add a second wallet UI or desktop wallet app solely to carry the helper. Shared App Group and
keychain access remains subject to the physical-Mac proof gate.

Verification: documentation was checked with `git diff --check`; no app build was required because no
source, resource, package, entitlement, or project configuration changed.

## 2026-09-05 — Chrome-on-macOS scope approval

The product owner approved Chrome-on-macOS implementation as product scope and retained the selected
helper-only packaging direction: keep the current iOS-on-Mac wallet app, add a minimal
Developer-ID-signed macOS native-messaging package and Chrome extension, and do not add a second
wallet UI solely for Chrome integration.

Implementation remains ordered behind the proof gates in `docs/chrome-extension-feasibility.md`.
Scope and packaging decisions complete part of Gate 0; stable Chrome extension/native-host identity
and required `stupid-app` native-host build, signing, packaging, and release support remain. Priority
relative to unfinished multiple-account Gate I acceptance was not established by the scope approval.
No source, target, entitlement, signing, or release configuration changed.

Verification: `git diff --check` passed. No app build was required for the documentation-only scope
change.


## 2026-09-05 — Chrome transport foundation and Arc acceptance preparation

Started the approved Chrome-on-macOS implementation at the owner's direction, with Arc selected for
acceptance. Preserved the pre-existing documentation edits and unrelated untracked server work.

Implemented:

- Extracted the Safari dispatch switch into `StupidWalletCore.NativeWalletDispatcher` and its typed
  `NativeWalletEnvelope`. Safari retains its property-list boundary, native profile extraction and
  adoption barrier. A comparison against HEAD verified that dispatch policy was byte-identical after
  the required type/visibility renames.
- Added `ChromeNativeFrames` with exact reads, native-endian UInt32 framing, 256-KiB input/output
  limits, and truncated/empty/oversized frame rejection. `ChromeNativeSession` requires a version-1
  handshake, a port-bound Chrome profile UUID and action-specific field validation. Decisions accept
  exactly canonical request ID plus reviewed revision; unknown decision parameters are rejected.
- Added the `StupidWalletChromeHost` SwiftPM proof entry point. It validates the exact development
  caller origin and answers the handshake. Every wallet operation returns 4900 without opening any
  production store. This is deliberately not a functional wallet host or a signed installation.
- Added a generated Chrome artifact from the shared Safari resources. The public development key
  fixes unpacked identity to `pnefobbcijpfceblkkcbfklpldfhmbof`; no corresponding private key was
  written to disk. Chose valid host name `net.stupidtech.stupid_wallet`. Production store reservation
  remains separate. Retained Chrome 111 through a namespace adapter and disabled incognito.
- Added a service-worker-owned native port with correlated responses, bounded waits, clear unavailable
  and incompatible-host errors, and reconnect on a subsequent call without replaying mutations.
  Profile initialization is serialized; corrupt identity fails closed. Non-authoritative completion
  routes bind request ID to profile, origin, tab and document. Page-originated popup actions fail.
- Chrome popup requests use only the worker and display missing-helper errors explicitly. Safari's
  direct-native preference remains intact. Shared Safari resource version advanced to 0.1.54.
- Added a non-signing local acceptance fixture and documented the required `stupid-app` native-host
  build/sign/package/doctor contract in `ChromeExtension/README.md`. No independent signing or
  release pipeline was introduced.

Verification:

- `swift test --filter ChromeNativeProtocolTests`: five tests passed. An initial test macro nesting
  error was corrected by requiring the second frame separately before parsing it.
- `swift test`: all 310 tests in 35 suites passed.
- `node --test Tests/JavaScript/*.test.mjs`: all 29 tests passed, including profile initialization,
  spoofed page metadata, incognito/frame rejection, document routing, host absence/version skew,
  crash/reconnect without mutation replay and Chrome popup worker-only missing-helper rendering.
- `PrototypeDapp/node_modules/.bin/oxfmt` and `oxlint` on changed JavaScript passed. `node --check`
  validated the Chrome transport and generated worker/background. Changed Swift passed strict
  `swift format lint`; `git diff --check` passed.
- `node ChromeExtension/build.mjs` produced `.build/chrome-extension` with the fixed public identity.
- `stupid-app doctor`: version 0.0.16, zero failures and warnings.
- `stupid-app build`: built the app and Safari extension for arm64 iOS 17 with SDK 26.5.
- `stupid-app run --simulator --udid <preferred-simulator>`: rebuilt, installed and launched.
- Arc Browser Control connected successfully and reported Chromium 152. Navigating its attached
  page to `chrome://extensions` detached the debugger. Native UI reached Load unpacked, but its Go
  To Folder sheet repeatedly reset the resolved artifact path to `/` on confirmation. The owner then
  loaded the artifact. A fresh Arc fixture tab passed EIP-6963 discovery, `eth_sign` rejection with
  4200, and fail-closed native reads without a helper. Computer Use opened the actual toolbar popup
  and verified the rendered “Wallet helper unavailable” install/repair message. The owner requested
  that Browser Control no longer be used; subsequent acceptance used native Arc Computer Use only,
  including reopening the fixture checks after closing the popup.
  Signed-host lifecycle and authentication acceptance remain unproven.

Limitations and next gates:

- The local signing keychain has no Developer ID Application identity. The selected helper-only
  package cannot be signed yet; Apple Development is not substituted for the chosen packaging model.
- `stupid-app` 0.0.16 does not support a native-host build/sign/package target. Its required contract
  is defined, but implementation in the tooling project remains before a native helper installation.
- Gate 1 is not closed. Real native-port lifecycle, popup destruction, worker/browser restart and
  durable native operation recovery remain unproven. The proof host has no durable operation runner.
- Gates 2 through 6 remain: shared Apple stores, explicit production keychain group, native review and
  fresh authentication, canonical signing/transaction acceptance, and signed/notarized distribution.
  Browser routing tests alone do not establish native approval safety after navigation or lifecycle
  loss. Keep wallet access disabled until those boundaries have real proof.
- Updated the debugging skill and a public-safe Browser Control follow-up with the observed relay and
  internal-page/file-picker failures. No wallet key material, migration state or production data was
  touched by the Chrome host.


## 2026-09-05 — Apple Development local Chrome host signing proof

The owner requested reuse of existing signing credentials and explicitly prohibited modifications to
`stupid-app`. Corrected the earlier overbroad Developer ID prerequisite: Apple Development can sign
a local macOS executable; Developer ID remains required for the selected independent release.
Apple documents unified development certificates in its certificates overview and Mac development
signing guidance. The existing development certificate has a matching keychain identity, so no
private key export or import was necessary. No sibling tooling files were changed by this work.

As an explicit local exception, copied the SwiftPM-built proof host to
`.build/chrome-native-proof/StupidWalletChromeHost` and invoked
`codesign --force --sign <existing-development-identity> --identifier net.stupidtech.stupid_wallet
--timestamp=none <proof-host>`. `codesign --verify --strict <proof-host>` passed. Direct subprocess
execution received exactly two framed responses: hello advertised protocol version 1 and disabled
wallet access; list returned 4900. stderr was empty. No production stores were opened.

Registered only the exact development extension origin in the Arc user-level
`NativeMessagingHosts/net.stupidtech.stupid_wallet.json` manifest. Native Computer Use reopened the
Arc toolbar popup; it still displayed the install/repair error. A temporary diagnostic launcher
produced no launch marker and was removed from the registration, restoring the signed executable.
Automatic approval review rejected adding a Google Chrome-directory registration because it would
expand browser access beyond Arc. No Chrome registration was written. Browser launch, full lifecycle,
shared-store access, authentication and distribution remain unproven.


## 2026-09-05 — Google Chrome signed-host acceptance

The owner explicitly switched testing to the Google Chrome app, authorizing the previously blocked
Chrome registration. Registered the same signed executable and exact extension allowlist in Chrome's
user-level NativeMessagingHosts directory; no broader origins or wallet access were enabled.
Native Computer Use opened the already-loaded extension's real toolbar popup. It displayed the
host-generated disabled-wallet response, proving that Chrome launched the Apple Development-signed
helper and completed its versioned handshake. Dismissing and reopening the popup produced the same
host response. The loopback fixture passed EIP-6963 discovery, denied `eth_sign` with 4200, and native
read failure with -32603. That latter result does not establish end-to-end preservation of the host's
4900 code. Full worker/browser restart, durable recovery, shared-store access, authentication and
release remain separate gates. No Browser Control skill or stupid-app modifications were used.


## 2026-09-05 — Provisioned macOS shared-storage read proof

Continued the owner-authorized Apple Development proof without modifying stupid-app. Inspected current
key stores, the installed iOS-on-Mac wallet's exact shared-entitlement matches, SDK SecItem declarations,
and Apple TN3137. Native macOS SecItem defaults to the file-based keychain; the Chrome path needs
`kSecUseDataProtectionKeychain=true` as well as the exact production group. Current core defaults
remain unchanged pending the complete integration proof.

Added the opt-in diagnostic `ChromeExtension/proofs/storage-access.swift` and its procedure. An
unentitled Apple Development-signed negative control returned -34018 for a random nonexistent item
in the exact group. No cached macOS profile was present, but a read-only Apple API lookup using the
existing credentials found one existing MAC_APP_DEVELOPMENT profile. Private inspection confirmed the
shared group, matching certificate and expiry. Downloaded it only to ignored private proof output;
no certificate, device, App ID or profile was created or modified in the Apple account.

Bundled the probe with that profile and its authorized identity, signed with the existing certificate,
and verified strictly. The provisioned negative-item control returned -25300, then the real App Group
resolved, its registry decoded, and exact registered key/seed-source existence queries succeeded.
Every query prohibited interaction and requested no data or attributes. Output contained only booleans
and status codes; exit was zero and stderr empty. No wallet records, key material, installed apps,
Chrome registration, or migration state were changed.

Verification: `xcrun swiftc -swift-version 6 -module-cache-path <proof-cache>
ChromeExtension/proofs/storage-access.swift -o <probe>`, strict Swift formatting,
`codesign --verify --strict <provisioned-proof-bundle>`, and direct bundled execution.
`stupid-app doctor` (0.0.16) reported zero warnings/failures; `stupid-app build` passed for iOS 17 /
SDK 26.5 after rerunning with compiler-cache access. Initial sandboxed compiler/build attempts failed
on the user-level module cache; no product compilation defect was found.

Gate 2 is partial: shared read/existence access is proven for the provisioned diagnostic, not enabled
in the Chrome host. A minimal app-like helper bundle is required to embed the profile; this preserves
the no-second-wallet-UI direction. Coordinated writes, process interruptions, canonical native review,
fresh authenticated key release and recovered-signer verification remain required.


## 2026-09-05 — Chrome checkpoint coordination and lifecycle proof

Added a separate SwiftPM diagnostic executable under `ChromeExtension/proofs/LifecycleHost`, reusing
the strict Chrome framing/session parser. It never constructs wallet services or performs keychain
operations. A stable NSFileCoordinator claim serializes bounded synthetic checkpoint records and
atomic replacement. Repeated IDs recover the committed revision only for the same profile; corrupt
state fails without replacement. CLI fault injection kills only its own process before/after commit.

`python3 ChromeExtension/proofs/test-lifecycle.py <proof-host>` passed 40 concurrent subprocess commits,
SIGKILL before commit with unchanged state, SIGKILL after commit with idempotent recovery, changed-
profile rejection and corrupt-state refusal. The initial sandboxed run failed because the coordinator
service was unavailable; normal user-context execution passed. An initial manifest-edit placement
error was corrected before the successful proof build.

Signed a minimal bundle using the existing profile/certificate, omitting the explicit keychain group
claim, and temporarily registered its exact executable for Chrome. Native Computer Use observed
checkpoint 1 on opening the toolbar, 2 after dismissal/reopening, 3 after SIGKILL of the exact isolated
helper, and 4 after a full `chrome://restart`. Restored the original signed transport registration and
reloaded the extension. Only dedicated synthetic App Group proof records were written; production
wallet records, secrets, and stupid-app source were untouched.

Verification: `swift build --product StupidWalletChromeProofHost`, the subprocess proof above, strict
Swift formatting, `swift test` (310 tests / 35 suites), JavaScript tests (29 passed), `stupid-app doctor`
(zero failures/warnings), and `stupid-app build` (iOS 17 / SDK 26.5) passed. Native stdout was protocol
framing in browser mode; CLI diagnostic mode is separate.

Limits: this is checkpoint persistence, not a durable authenticated signing runner or a power-loss
proof. Natural worker suspension and mixed installed-app/Safari/host coordination remain unproven.
Native canonical review, fresh authentication, cancellation/lock handling and independently recovered
signatures remain required before enabling Chrome wallet operations.


## 2026-09-05 — Local Chrome wallet integration and authenticated acceptance

Replaced the disabled transport entry point with a provisioned local helper using the existing ready
wallet registry, shared WalletService and production App Group. Native key/seed stores explicitly
select the macOS data-protection keychain only for this host; existing iOS defaults remain unchanged.
Chrome performs no registry adoption, migration, wallet creation or secret export. Installed through
`uv run --no-project python ChromeExtension/install-local.py --profile <private-macos-profile>` using
the existing compatible profile and signing identity. Strict codesign verification passed. No Apple
account resource or stupid-app source was changed. The unpacked extension is now named stupid wallet.

Protocol 2 adds a nonce-bound original-document challenge after independent native canonical-summary
review. Chrome's webNavigation permission verifies the top-level document and cancels stale routes.
Native control responses and cancellation bypass ordinary request saturation; port EOF invalidates
active authentication. A request-scoped cancellation token attaches only the fresh LAContext, prevents
new protected loads and checks signature delivery after derivation. No context or unlocked key is
cached. Chrome profiles cannot inherit old Safari hostname grants. Added deterministic coverage for
that isolation, strict native control envelopes and cancellation before protected entropy access.

Pinned Zod 4.5.4 and esbuild 0.28.2 with Bun 1.1.29 as a Chrome-only dependency/build exception under
the owner's Zod requirement. Zod validates privileged popup and native context-check envelopes;
esbuild bundles that transport. Shared browser resources remain framework-free. Added a local
message/typed-data fixture using the prototype's viem solely for independent signature recovery.

With explicit owner authorization, native Computer Use in Google Chrome connected the current
selected account to the loopback fixture and passed chain/block RPC reads. Personal message and
EIP-712 signatures independently recovered to the connected account after native authentication.
Toolbar rejection and native-review cancellation both returned 4001. A visibly pending request
vanished after same-origin page reload. The connection survived extension/helper reload and a full
Chrome restart. No transfers or token approvals were requested. Broader authentication-failure,
lock/sleep, multi-profile and in-flight-signing interruption acceptance remain separate release gates.

Verification:

- `swift test`: 314 tests / 36 suites passed.
- `swift build --product StupidWalletChromeHost`: passed.
- `node --test Tests/JavaScript/*.test.mjs`: 31 passed.
- `swift format --in-place <changed-swift-files>` and configured prototype `oxfmt`/`oxlint` on
  changed JavaScript passed; `node ChromeExtension/build.mjs` generated the unpacked artifact.
- `stupid-app doctor`: zero warnings/failures; `stupid-app build`: passed.
- `stupid-app run --simulator --udid <preferred-simulator>`: reinstalled and launched after shared
  signing changes. `git diff --check` passed.

Updated the handover, feasibility status, local installation README and debugging skill to distinguish
working local signing from distribution readiness. The installed helper is Apple Development-signed;
Developer ID, notarization, clean-machine packaging and Web Store identity/review remain release work.
Actual Chrome transaction/batch network acceptance still requires a separately authorized request.

Final installed-helper acceptance also passed a fresh authenticated message signature after full
Chrome restart; the fixture independently recovered it to the connected account.


## 2026-09-05 — Automatic Chrome toolbar review

Chrome artifact 0.0.3 invokes action.openPopup after persisting a newly prepared request's routing
record. Rechecks the exact current document, active tab and focused window; repeated route registration
and background requests do not reopen it. Chrome's official API supports ordinary extensions from
127 onward. Existing minimum-111 manual toolbar behavior remains; missing/refused presentation does
not reject or discard a durable request. Safari and native signing code are unchanged.

Verified using native Computer Use in Google Chrome: clicking the authorized local fixture's message
button automatically opened the actual toolbar popup without a toolbar click. Rejected that request;
no authentication or signature was needed. The first attempt was still running extension 0.0.2 because
user interaction interrupted reloading; confirmed the loaded version and reloaded before the passing
check. No external dapp approval or transaction was performed.

`node --test Tests/JavaScript/*.test.mjs`: 32 passed, including foreground-only opening, no duplicate
reopening, stale-document refusal and route retention if Chrome refuses the popup. Configured oxfmt,
oxlint, node syntax checks and `node ChromeExtension/build.mjs` passed. Updated installation guidance
and handover. Reference: https://developer.chrome.com/docs/extensions/reference/api/action#method-openPopup.


## 2026-09-05 — One-time Chrome pairing and authenticated approval proofs

The owner accepted a browser-profile trust boundary to remove duplicate per-request native review.
Implemented protocol 3 and extension/helper 0.0.4: pairing enrolls an independent P-256 browser signing
key, persisted as a non-exportable CryptoKey in extension-origin IndexedDB. Native stores only the
public key in a dedicated entitled data-protection keychain service with device-only accessibility.
Ethereum key storage, native cryptographic operations and fresh user-presence authentication remain
unchanged. The browser credential is not a wallet key. Non-exportability limits browser APIs; it does
not establish hardware protection or prevent malware controlling Chrome/profile storage.

Setup runs in an extension-owned tab opened from Manage Chrome pairing. A two-minute native nonce,
profile and public key form a domain-separated pairing transcript. The browser proves possession and
both surfaces display its 48-bit SHA-256 comparison code; native confirms before persisting trust.
The pairing nonce is removed before confirmation, preventing replay. Native-confirmed unpairing
removes only the public pairing credential and cancels active operations in that helper; wallet keys
and connected-site grants remain. Lost browser storage requires pairing again. Native records are
loaded for every approval rather than cached as trust across processes.

Canonical summaries now expose their binding digest. Chrome's popup retains the digest associated
with its displayed ID/revision, and its adapter submits that exact binding on approval. Native
compares it with the persisted summary, issues a ten-second nonce, and verifies a one-use raw P-256
ECDSA/SHA-256 proof over the domain, profile, nonce, request ID, revision and digest. The worker signs
only for its matching outstanding popup approval and current original top-level document. Native
rechecks pairing at challenge consumption; existing WalletService canonical/replay/expiry checks
still govern signing. Older protocol versions are rejected; no second-review compatibility path
was retained. Shared-resource build transforms now fail if their expected source marker changes.

Verification:

- `swift test`: 317 tests / 37 suites passed, including an independent Node Web Crypto public-only
  signature vector checked by CryptoKit, changed profile/nonce/request/revision/digest rejection,
  wrong key, expired challenge and replay refusal, and pairing proof of possession.
- `node --test Tests/JavaScript/*.test.mjs`: 33 passed. The new test loads a non-exportable credential,
  verifies the signed native challenge independently and refuses a mutated reviewed binding.
- Configured `oxfmt`/`oxlint`, Swift formatting, JavaScript syntax checks, generated browser artifact
  and `git diff --check` passed. Test-only initial failures were Swift Testing's immutable macro
  capture of a mutating struct method and Node's absent webcrypto.CryptoKey export; corrected the
  harnesses to store the result and use global CryptoKey. No weakened product checks were needed.
- `swift build --product StupidWalletChromeHost`, `stupid-app doctor` (zero warnings/failures),
  `stupid-app build`, and `stupid-app run --simulator --udid <preferred-simulator>` passed.
- Local helper installed with `uv run --no-project python ChromeExtension/install-local.py --profile
  <private-macos-profile>` and strict signature verification. No stupid-app or Apple account changes.

Native Computer Use in Google Chrome verified matching setup codes and successful pairing. The owner
confirmed the message-signing UX contained only normal macOS authentication after extension approval;
viem independently recovered the signature to the connected wallet. Automatic approval review first
blocked temporary unpairing; after explicit owner authorization the live test removed approval
controls, then re-pairing restored readiness. A full Chrome restart retained pairing; a subsequent
EIP-712 signature independently recovered correctly. No transfer or token approval was requested.
The installed profile is left paired and ready. Updated handover, feasibility, installation guidance
and debugging skill. Distribution and broader transaction/lock/sleep/multi-profile gates remain open.


## 2026-09-05 — Light Chrome toolbar icon

Added Chrome-only #f2f2f2 arrow variants at 16/19/32/38 pixels, preserving the existing transparent
shape and edge alpha. Generated with ImageMagick from the corresponding original toolbar PNGs using
`-channel RGB -fill '#f2f2f2' -colorize 100 +channel`. Chrome artifact 0.0.5 maps action.default_icon
to these files. General app/discovery and Safari icons are unchanged; native helper remains 0.0.4
and protocol 3. This is a static light variant for dark browser themes.

Verification: inspected the original and light assets on contrasting backgrounds, checked alpha-mask
preservation, ran configured oxfmt/oxlint and node syntax checks on build.mjs, and generated the artifact
with `node ChromeExtension/build.mjs`. Reloaded the extension in Google Chrome and visually confirmed
the light arrow in the actual dark toolbar on the local fixture. `git diff --check` passed.


## 2026-09-05 — Chrome review without an in-page banner

Chrome artifact 0.0.6 removes the shared Safari notice implementation during the checked build
adaptation, retaining no-op notice hooks so pending polling and completion stay unchanged. The
existing active-document, focused-window automatic toolbar opening remains the review entry point.
Browser refusal still leaves the pending badge and manual toolbar access. Safari is unchanged.

Added a generated-Chrome-bridge regression test that rejects any DOM creation, exercises a pending
poll and verifies rejection completion. Verification: repository oxfmt and oxlint passed;
`node --test Tests/JavaScript/*.test.mjs` passed all 34 tests; `node ChromeExtension/build.mjs` passed.
Live Google Chrome acceptance confirmed automatic popup opening for a local message request, no
in-page banner after closing the popup while still pending, and manual reopening for rejection.
No signature or transaction was needed for this presentation check.

Also restored this append-only log after the preceding icon documentation update accidentally
overwrote it with README content. Recovery used the committed baseline and the exact earlier
recorded note additions/edits from this task. The baseline is preserved and prior Chrome foundation,
local installation, storage/lifecycle, acceptance, automatic popup, pairing and icon entries are
restored. The restored diff contains additions only.


## 2026-09-05 — Developer ID Chrome beta distribution

The owner requested a signed helper and packaged Chrome extension on GitHub while the containing
app remains in TestFlight, authorizing repository-local beta release tooling without changes to
stupid-app. Explicit approval covered creation of a Developer ID Application certificate through
Xcode and a MAC_APP_DIRECT profile for the existing helper identity and existing App Group/keychain
capabilities. The profile creation initially stopped at automatic approval review; after explicit
owner approval the API operation succeeded. Existing Apple resources and protected wallet data were
not replaced. Apple's API cannot create Developer ID certificates, but can create their profiles.

Added package-release.py to reject development/device-limited or mismatched profiles and require
the exact Developer ID identity, then assemble an optimized Apple Silicon helper with hardened
runtime and secure timestamp. Apple accepted notarization; finalize-release.py staples and validates
the ticket, requires Gatekeeper acceptance, and packages only the signed app, per-user installer
and public guide. Extension 0.0.6 and helper 0.0.4 retain protocol 3 and the existing fixed Chrome ID.
Release ZIPs include runtime license notices and SHA-256 checksums. Private credentials, API responses,
profile source files and staging metadata remain excluded from Git. The distribution app embeds its
required direct-distribution profile, which is not a development/device profile.

The installer checks the expected Apple Developer ID signature and Gatekeeper before installing,
retains a previous helper bundle, and registers only the exact Chrome host origin at user scope.
It does not modify the wallet app, Safari installation, shared wallet data, or pairing. Tested
installation from the actual helper ZIP and reloaded Chrome against the distribution-signed helper.

Verification: `swift build -c release --product StupidWalletChromeHost` passed; `stupid-app doctor`
reported zero failures/warnings; `node ChromeExtension/build.mjs` passed; 34 JavaScript tests and
317 Swift tests / 37 suites passed. Python compilation and shell syntax checks passed. Apple
notarization, staple validation, strict codesign verification and Gatekeeper assessment passed.
This is a prerelease: clean-machine, broader transaction/batch, interruption, lock/sleep, multiple
physical profiles and mixed-process acceptance remain open.

Live Chrome acceptance of the installed distribution artifact also passed an authenticated local
message signature independently recovered to the connected wallet. The existing profile remained
paired across the Apple Development → Developer ID helper replacement. No transfer was requested.

Published GitHub prerelease `chrome-v0.0.6-beta.1` from source commit `278c9bf` on
`codex/chrome-beta-release`, with the two ZIPs, installation guide and SHA256SUMS. Verified all four
uploaded asset sizes and GitHub SHA-256 digests against the local tested files. Release:
https://github.com/stephancill/stupid-wallet-v2/releases/tag/chrome-v0.0.6-beta.1.

## 2026-09-05 — External TestFlight build 100

The owner requested a new external TestFlight build after the Chrome beta release. Bumped the
containing app and Safari extension together from 1.0.0 (98) to 1.0.0 (100), using Apple's next
available build number. This release follows the Chrome-integration branch based on external build
98; the separate internal build 99 notification branch is not merged into this release.

`stupid-app release preflight` reported READY and `stupid-app doctor` reported zero failures or
warnings. `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer stupid-app release archive
--output .release/testflight-100` produced an IPA whose native post-sign verifier passed. Direct
archive inspection confirmed both bundles have version 1.0.0/build 100, Face ID usage declarations,
and SDK provenance DTXcode 2660, DTXcodeBuild 17F113 and DTPlatformBuild/DTSDKBuild 23F81a.
IPA SHA-256: `e491934353413d0e9ad36853b100b79df228da4c9af4fabd6a50c0733cad5845`.
`stupid-app run --simulator --udid <preferred-simulator>` reinstalled and launched successfully.
The unchanged core and browser implementation had already passed 317 Swift and 34 JavaScript tests
for the preceding Chrome release. No stupid-app source or wallet storage identity changed.

`stupid-app release upload --output .release/testflight-100 --ipa
.release/testflight-100/StupidWallet.ipa --wait` completed with processing VALID and internal
IN_BETA_TESTING. `stupid-app release external-beta --output .release/testflight-100 --group-name
External --whats-new <public-test-note> --no-wait` added build 100 to the existing external group,
saved the Safari/Chrome test note and submitted review. A subsequent
`stupid-app release status --live --output .release/testflight-100` verified external
IN_BETA_TESTING. Release is available to external testers; no pending review remains.


## 2026-09-05 — Idle popup account management

Added an always-present idle account bar to the shared Safari/Chrome popup. It displays the current
page's connected account, reuses the grouped account picker for connecting/switching, and offers
Disconnect. A disconnected page can connect through the same picker. Existing button styling and
pending request review remain intact. The worker validates popup ownership and active-tab identity,
including an isolated per-document token and Chrome documentId, and rejects stale page contexts.
Switching still prepares/rebinds/approves a native canonical connect request with Chrome's existing
paired approval challenge; it does not introduce an alternate grant authority. Queued switches
reject their own prepared request. Disconnect conditionally revokes the displayed account under
the connection-store lock, preserving other grants/profiles and rejecting stale account selections.
Successful changes trigger origin-scoped account refresh and native profile-bound provider snapshots.

Added worker tests for canonical switch approval, same-origin navigation, unauthorized page senders,
queued cleanup, account-bound disconnect and origin-scoped events; popup tests cover the persistent
bar, selecting an account and disconnected state. Native tests cover stale-account disconnect and
profile/grant isolation plus strict new protocol envelopes. Safari manifest is 0.1.55, Chrome is
0.0.7, helper is 0.0.5; protocol 3 remains in use and new APIs require the updated helper.

Verification so far: 38 JavaScript tests passed; 318 Swift tests passed before the additional
protocol-envelope test, followed by all 7 protocol tests passing. Configured JavaScript formatting/
linting, Swift formatting, Chrome build, optimized helper build, stupid-app build, doctor (zero
warnings/failures) and preferred simulator reinstall/launch passed. Release signing with the existing
Developer ID identity succeeded. Automatic approval review paused notarization of this new artifact
for explicit owner approval of the Apple upload; live account-switch testing also awaits the owner’s
approval for the additional local-fixture account connection. No new release has been published.

Final regression coverage reproduced a connection-store `invalidCommit` failure when disconnecting
immediately after a committed connection. Store mutations now validate the prospective next revision,
matching the revision that the locked state store persists, while retaining historical connect
commits. The regression verifies the grant is removed and its commit remains. All 320 Swift tests
and 38 JavaScript tests pass after this correction; the optimized helper and iOS builds also pass.
The final helper must be notarized and installed before live Chrome acceptance can be completed.

The corrected build was reinstalled and launched on the preferred simulator. Developer ID signing
and strict signature verification passed for the rebuilt helper 0.0.5, and extension 0.0.7 was
packaged. These artifacts remain local pending notarization approval and live Chrome acceptance.

## 2026-09-05 — Stale Chrome worker diagnosis

The owner reported a popup discriminator error listing only the older message types. Chrome's
extension manager confirmed the running version was 0.0.6 despite generated files being 0.0.7.
Reloaded the extension to 0.0.7 and restarted the stalled local acceptance fixture. The discriminator
error disappeared in the real popup; it now reports helper unavailable. The installed helper is
still 0.0.4, so the prepared 0.0.5 helper must complete notarization and installation before the
new controls can be accepted live. No account grant or signature was requested during this check.

After explicit owner approval, Apple accepted notarization of helper 0.0.5. Ran
`uv run --no-project python ChromeExtension/finalize-release.py`: stapling, staple validation,
strict codesign verification and Gatekeeper assessment passed. Extracted the resulting helper ZIP
and ran its `install-release.command`, preserving the prior installation. Reloaded Chrome 0.0.7 and
the local fixture. Live popup verification now shows the connected account and Disconnect button;
the grouped picker opens with the current account marked and closes successfully. Existing pairing
and connection were retained. No account was switched or disconnected during this check; live
mutation acceptance remains pending. No GitHub release was published.

## 2026-09-05 — Chrome 0.0.7 release and TestFlight build 101

Committed the idle account controls as `c499181` and pushed main. Published GitHub prerelease
`chrome-v0.0.7-beta.1` from that commit with extension 0.0.7, notarized helper 0.0.5,
RELEASE-INSTALL.md and SHA256SUMS. All four GitHub asset SHA-256 digests match local files.
GitHub rejected the abbreviated target SHA; retrying with the full pushed SHA succeeded.
Release notes disclose that live account-switch/disconnect mutation acceptance remains pending.

`stupid-app release new-build` selected 101; `stupid-app release bump --build-number 101`
synchronized both bundles. Preflight reported READY and doctor reported zero warnings/failures.
`DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer stupid-app release archive --output
.release/testflight-101` passed native signature verification. IPA SHA-256:
`6aaa6ff20facf03ae5aba1c0c36e92ced6a95eb3a0cb0cc6ecaa636ffe09294f`.
Both packaged bundles contain version 1.0.0 (101), DTXcode 2660, DTXcodeBuild 17F113,
and DTPlatformBuild/DTSDKBuild 23F81a. Preferred simulator reinstall/launch passed.
The implementation previously passed 320 Swift and 38 JavaScript tests. Upload to Apple is
in progress; external availability will be recorded after live status verification.

`stupid-app release upload --output .release/testflight-101 --ipa
.release/testflight-101/StupidWallet.ipa --wait` completed with processing VALID and internal
IN_BETA_TESTING. `stupid-app release external-beta --output .release/testflight-101 --group-name
External --whats-new <public-test-note> --no-wait` added the build to the existing group, saved
account-control test notes and submitted review. `stupid-app release status --live --output
.release/testflight-101` then verified external IN_BETA_TESTING. Build 101 is available to external
testers. No stupid-app source or wallet storage identities changed.

## 2026-09-06 — Agent-facing Chrome release workflow

Documented the Chrome extension and helper build/release flow in AGENTS.md, which previously
contained only the general stupid-app build invariant. Clarified the existing owner-authorized
repository-local helper exception and retained stupid-app ownership of iOS/Safari. Added version
locations, build/test commands, Developer ID/profile requirements, notarization and staging rules,
finalized-package installation, browser reload and acceptance requirements, the four public assets,
full-SHA GitHub publication/checksum verification, and the separate external TestFlight sequence.
Checked the instructions against the current build, packaging, finalization and installer scripts
and the preceding verified releases. Documentation-only change; no build or release was executed.

## 2026-09-06 — Clear-signing popup rendering, reject error mapping, TestFlight build 102

Rendered a legacy before/after simulator run to confirm clear signing in the Safari review popup:
- When a dapp submits an ERC-7730 clear-signable `eth_sendTransaction`, the review popup now hides
  the raw `Data` calldata row whenever a decoded intent is present, so `Intent`/`Amount`/`To` carry
  the review. Raw rows remain the fail-safe when decoding yields no intent. Applied in `popup.js`
  for sends and per-call for batches; extension manifest bumped to 0.1.56 so Safari reloads it.
- `ClearSigningFormatter` now emits full address values for `address`/`addressName` fields instead
  of abbreviating at the source, so review surfaces can render a deterministic leading blockie and
  shorten for display; updated the formatter vector expectation accordingly.
- `NativeWalletDispatcher.reject` now maps `expired` and `notFound` errors to structured codes
  (4001 "Request expired", 4101 "Request no longer exists") instead of leaking the generic "reject
  failed" catch-all; `approve` already covered these. Regression tests cover both dispatcher paths.
- `stupid-app release bump` set Apple CFBundleVersion 101→102 across the app and Safari extension;
  `release archive` produced `.release/StupidWallet.ipa` and `release upload --wait` was accepted by
  App Store Connect with build state VALID and internal IN_BETA_TESTING.

## 2026-09-20 — Manually tracked ERC-20 balances

Implemented the approved token-balances scope in the clean `feat/token-balances` worktree, based on
committed source `448bc36c2b4a97976f099a217c4e3fd298b303d6` (Apple build 104). The starting worktree's
uncommitted interface work was excluded. Runtime dependencies and deployment target are unchanged;
verification used `stupid-app` 0.0.17, Swift 6.4, Xcode 27.0 and iOS SDK 27.0.

Product behavior:

- Home shows symbol, configured network name, and balance below the native total, with Add Token at
  the bottom. Settings → Tokens manages the same initially empty shared watchlist. Token details show
  the exact full-width amount, contract/copy action, decimals, last successful update, refresh, and
  removal. Zero balances remain visible; sorting is by symbol then network and stable token identity.
- Import selects a configured network and contract address, fetches required symbol/decimals, validates
  contract code and a uint256 `balanceOf` response, rejects duplicates, and seeds the selected account's
  cache. Missing metadata blocks import. Symbols use standard bounded UTF-8 ABI strings; no manual
  metadata or bytes32-symbol adaptation was added. Amount formatting reuses the existing exact integer
  formatter, with compact six-place list display and a tiny-positive indicator.
- Include in Total Balance continues to govern native aggregation only. ERC-20 tokens on excluded
  networks still display and refresh. Network deletion removes its tracked tokens and token balances
  for every account. Account/group removal clears only those accounts' cached balances and retains
  shared token definitions.

Implementation:

- Added `WalletToken`, `ERC20Reader`, `TokenStore`, `WalletBalanceService`, `WalletBalanceModel`, and
  native token list/import/detail views. Home and Settings share one main-actor observable balance
  coordinator rather than running independent requests. Existing account/lifecycle refresh entry
  points now use it; selecting another account immediately hydrates that account's own cache.
- Added JSON-RPC read batching to `RPCClient`. Included native reads and ERC-20 balance reads share
  per-network arrays, with 50 calls per chunk and four concurrent chunks. Results match numeric IDs,
  preserve independent structured errors/null, reject ambiguous IDs, and handle a missing response as
  that read's error. Batch refusal fails visibly rather than silently retrying individual calls.
- SWR publishes saved raw amounts before network waits, persists/publishes successful rows as each
  chunk finishes, retains cached amounts and timestamps during failures, and stores successful zeros.
  Native-total success/failure is independent of token success. Overlapping refreshes with the same
  context await one task. Registry revision/membership, networks, override map, watchlist revision,
  refresh ID, and current selected account prevent stale persistence or UI publication.
- Token definitions, account caches, and refresh IDs share one versioned, locked, durably replaced
  `tokens.json`. Removing a token and all its account balances is one commit. Network removal has a
  durable `network-removal.json` journal; network-store entry resumes it before returning a network
  snapshot or accepting restoration. RPC override mutations now serialize with commits through their
  own advisory lock. The lock order is registry → networks → overrides → tokens → native cache, with
  no lock held across an await/RPC. Reused existing registry durable-file helpers internally.
- Extended the existing recoverable account/group deletion lifecycle to clear token caches. Malformed
  token persistence fails without replacement; late reads cannot repopulate removed state.

Verification:

- `git ls-files --modified --others --exclude-standard -z -- '*.swift' | xargs -0 swift format --in-place`
  and the corresponding `swift format lint --strict` command passed.
- `swift test`: all 346 tests passed. Added coverage includes response reordering/partial errors/
  missing and ambiguous IDs, metadata and balance validation, 0/6/8/18/255 decimals and maximum uint256,
  account/network isolation, cache reload and corruption, failures retaining successes, cold failures,
  zero persistence, excluded networks, 102-token chunking, progressive network publication,
  coalescing, account switching during a suspended read, token removal during a suspended read,
  RPC configuration changes, removal-journal recovery/readdition, and account/group cache cleanup.
  Initial new-fixture failures were corrected to use a valid multi-group registry transition;
  an unnecessary URLProtocol Sendable conformance was removed. The final suite passed without those
  failures or compiler warnings.
- `cast calldata 'balanceOf(address)' <synthetic-test-account>` independently matched the Swift
  selector and padded account vector; `cast to-unit 1250000 6` agreed with the exact 1.25 amount.
- `stupid-app build`: app and Safari extension build passed for iOS 17 / SDK 27.
- `stupid-app doctor`: zero failures and warnings.
- `stupid-app run --simulator --udid <preferred-simulator>`: latest sources reinstalled and launched.
  Simulator UI acceptance imported USDC from Ethereum and Base using live metadata/balance reads,
  showed separate zero balances on Home and Settings → Tokens, displayed exact token details and
  timestamps, removed Base while preserving Ethereum, then reinstalled/relaunched and confirmed that
  state remained. Both temporary tokens were removed through the UI after acceptance.
- `git diff --check`: passed.

Simulator investigation: IDB accepted typing commands without updating the focused field. Its flat
accessibility output also omitted toolbar controls. A simulator restart initially left launch and
screenshot operations hanging; restarting the stale CoreSimulator service restored reinstall/launch,
and disconnecting the stale IDB companion restored navigation. AXe 1.8.0 supplied working text input
and recursive accessibility inspection. Homebrew installation was blocked by its Command Line Tools
version check; the already-downloaded release was SHA-256 checked against the formula and run from
ignored `.build/` with the formula's local-tool signing steps. Updated the repository debugging skill
with these failure signatures and the token-read/cache boundaries. No wallet records were edited to
force a test outcome.

Remaining acceptance: token-specific physical-device UI/foreground/offline behavior and mixed
app/Safari/Chrome lifecycle checks. This work produced local development artifacts; release versions
and external-beta availability are not advanced by this implementation.

## 2026-09-20 — Hide zero-balance Home rows and restore the empty-state layout

Updated Home to omit tracked tokens whose last successful raw balance is zero. The filter uses
the full-width raw amount, so tiny positive amounts remain visible; uncached loading/unavailable
rows are not treated as zero. Settings → Tokens retains every tracked token for management.
When the filtered Home list is empty, flexible spacers center the native total in the available
content area and place Add Token at the bottom. The layout uses the actual viewport height;
Home keeps its compact top-aligned layout when token rows are visible.

Verification: `swift format --in-place Sources/StupidWallet/ContentView.swift`,
`swift format lint --strict Sources/StupidWallet/ContentView.swift`, and `stupid-app build` passed.
`stupid-app run --simulator --udid <preferred-simulator>` reinstalled and launched the updated app.
Accessibility inspection confirmed the centered native total with an empty watchlist. Importing
a live Ethereum USDC zero balance kept Home centered with no token row; Settings → Tokens still
displayed the tracked zero-balance row. This is a presentation-only change; the prior core test
results remain applicable. Updated the engineering handover with the revised visibility policy.

## 2026-09-20 — Automatic token paste and metadata loading

Add Token now prefills a valid contract address from the clipboard once when the sheet opens and
automatically loads metadata. Removed Check Token. Complete addresses trigger the existing validated
batch lookup after a 350 ms debounce; address, network, and account changes cancel the previous task,
clear its preview, and start a fresh lookup. Partial input makes no RPC request. The form displays
loading/errors and supports pull-to-refresh for retries. Add remains disabled until validation
succeeds. Clipboard reads use the standard iOS paste permission behavior, and later input changes
do not repaste or overwrite the edited field.

Verification:

- `swift format --in-place Sources/StupidWallet/TokensView.swift` and
  `swift format lint --strict Sources/StupidWallet/TokensView.swift`: passed.
- `stupid-app build`: app and Safari extension build passed.
- `stupid-app doctor`: zero failures and warnings.
- `stupid-app run --simulator --udid <preferred-simulator>`: reinstalled and launched.
- Simulator accessibility acceptance: after the system Allow Paste prompt, an Ethereum WETH address
  was prefilled and its symbol, 18 decimals, and balance loaded with Add enabled, without any Check
  Token action. Switching that address to Base automatically cleared the preview, disabled Add,
  and reported no contract on that network. A previously tracked USDC address automatically produced
  the duplicate-token error. These were metadata previews and did not add tokens to the watchlist.
- `git diff --check`: passed. Core validation and persistence were unchanged by this UI workflow.

Clipboard test setup initially read a different value because Device Hub synchronized the host
clipboard over the simulator pasteboard. Synchronizing the same public contract address to both
resolved the test setup. Updated the debugging skill with that boundary and the system paste prompt,
and updated the handover with the automatic import workflow.

## 2026-09-20 — Token row and detail polish

Removed the "Cached" text from tracked-token rows; the retained-value state remains in the row model
and is still covered by tests, but the list no longer labels it. Token details are now titled Token
and show only the stored symbol, network, decimals, and contract address plus Remove Token. The
Balance section (exact amount, update timestamp, retained-value note, per-row error, and Refresh) was
removed; balances remain in the Home and Settings token lists, which refresh on launch, foreground
return, token management, and pull-to-refresh.

The contract address is no longer a tap-to-copy control with a separate Copy Address button. It uses
the existing middle-truncated long-press text control already used for activity hashes and signatures,
so a long press shows the standard iOS edit menu and its Copy action copies the full stored address.
Reused the existing `CopyableText` control by widening it from file-private to module-internal instead
of duplicating it.

Verification:

- `swift format --in-place` and `swift format lint --strict` on the changed Swift files: passed.
- `stupid-app build`: app and Safari extension build passed.
- `stupid-app run --simulator --udid <preferred-simulator>`: reinstalled and launched.
- Simulator accessibility acceptance on a tracked USDC row: the detail screen's only heading is
  Token, its Token Information section shows Symbol, Network, Decimals, and Contract, there is no
  Balance section, and no Copy Address control inside the form. A held touch on the contract value
  presented the native edit menu with a Copy action; choosing it placed the full 20-byte contract
  address on the simulator pasteboard. These were metadata-only checks; no wallet or token state
  changed beyond the tracked list.

Updated the engineering handover to describe the revised detail contents, the long-press copy
behavior, and the retained-value state that is no longer labelled in the UI.

## 2026-09-20 — Token detail section naming

Renamed the token detail information section from Token Information to Details and removed the
Remove Token section footer that explained cross-account removal. The removal action, its destructive
role, and the confirmation-free single-row behavior are unchanged.

Verification: `swift format --in-place` and `swift format lint --strict` on the changed file passed,
`stupid-app build` passed, and `stupid-app run --simulator --udid <preferred-simulator>` reinstalled
and launched. Simulator accessibility inspection of a tracked token confirmed the only headings are
Token and Details, the Details rows remain Symbol, Network, Decimals, and Contract, Remove Token is
still present, and no footer text renders. Updated the engineering handover to match.

## 2026-09-20 — Remove Token confirmation prompt

Remove Token now requires confirmation before it deletes the token and every account's cached
balance for it. The prompt is a modal alert titled `Remove <symbol>?` with the previous footer
explanation as its message, a cancel role action, and a destructive Remove Token action. A
confirmation dialog was tried first but placed the action sheet away from the reviewed row, so the
modal alert is used instead. Cancelling leaves the token tracked and the detail screen in place.
Removal behavior after confirmation is unchanged, including dismissal once the row disappears.

Verification: `swift format --in-place` and `swift format lint --strict` on the changed file passed,
`stupid-app build` passed, and `stupid-app run --simulator --udid <preferred-simulator>` reinstalled
and launched. Simulator accessibility inspection confirmed the modal alert renders centered with the
title, message, Cancel, and destructive Remove Token actions. Cancelling kept the token tracked, and
confirming removed it, dismissed the detail screen, and left the Tokens list empty. Updated the
engineering handover with the confirmation behavior.

## 2026-09-20 — Extracted iOS UI design rules into a reusable skill

The copyable-value and destructive-action decisions made during the token UI work were generalised
into a new global skill, `stupid-ios-design`, kept outside this repository alongside the other
Stupid skills. It records two rules so far: identifier-like values are middle-truncated and copied
through the native long-press edit menu, which always copies the complete stored value; and every
destructive action is confirmed with a centered modal alert rather than an action sheet, with a
cancel path and a message stating the scope. The skill also documents how to add further rules.

No wallet source changed for this entry. The token screens in this repository already follow both
rules, which is where they were established.

## 2026-09-20 — Token search with the Stupid Tokens catalog

Add Token is now a search screen instead of a network picker plus contract field. It accepts a token
name, symbol, or contract address and adds the selected result directly. The clipboard address
prefill is retained; the debounced auto-search, loading state, and error reporting are unchanged in
spirit, and there is still no manual check step.

Search uses the public, keyless `https://tokens.stupidtech.net` catalog documented at
`tokens.stupidtech.net`: `GET /v1/search?q=&chainId=&limit=`. Only the search endpoint is used.
Requests are issued once per configured network, bounded to four concurrent requests and 20 results
per network, and identical searches are cached in memory for 60 seconds because the service asks
callers to cache responses and avoid tight polling. Envelope validation is strict; unusable entries
are dropped, a response in which nothing is usable fails loudly, responses are size-bounded, 400 is
treated as a client error, and transport or server failures surface as an unavailable search. A
single unreachable network still returns the other networks' matches.

Results are ordered by USD market cap descending, with unknown caps last, and the catalog's own
ranking is interleaved across networks so each configured network's best match appears near the top
instead of one network's long tail. Market caps are scaled from the exact decimal string (for
example `74228944289` becomes `$74.2B`) without floating point. Rows show the catalog icon when the
catalog provides one, the symbol, the name when it differs from the symbol, the network name, and the
market cap; already tracked tokens show Added and cannot be selected again.

A complete contract address is not sent to the catalog. It is validated on chain against every
configured network, which preserves importing tokens that the catalog does not list and returns each
network where the address is a valid ERC-20. Selecting any result performs the existing on-chain
validation (code, symbol, decimals, balance) before the import is persisted, so catalog metadata
remains display-only and is never stored. As part of this, address normalization now accepts an
uppercase `0X` prefix, which previously made a pasted address fall through to a catalog search.

Implementation: added `StupidTokensClient` (an actor with the short-lived search cache and strict
decoding), `MarketCapFormatter`, and `TokenCandidate`; extended `WalletBalanceService` with
`searchTokens`, a per-network catalog fan-out, and a bounded on-chain address probe. The address
probe treats a non-contract as a normal miss and only counts transport or response failures.

Verification:

- `swift test`: 356 tests passed, including new coverage for catalog parsing and normalization,
  request scoping and caching, dropped unusable entries, unusable/oversized/400/5xx/offline
  responses, invalid arguments, per-network partial failure, complete catalog failure, market-cap
  ordering with unknown caps last and cross-network interleaving, market-cap formatting, the
  on-chain address probe (importable, already tracked, not a contract, unreachable), and empty
  queries. Existing token-balance and deletion tests were unchanged and still pass.
- `swift format --in-place` and `swift format lint --strict` on all changed Swift files passed;
  `stupid-app build` passed; `git diff --check` passed.
- `stupid-app run --simulator --udid <preferred-simulator>` reinstalled and launched. Live simulator
  acceptance searched `usdc` and rendered catalog icons, symbols, names, network names, and compact
  market caps, with the Ethereum USDC match first and Base, Arbitrum, and Optimism matches interleaved
  behind it. The metadata previews were not added to the watchlist.

No new dependency, endpoint override, or persisted format was introduced; the catalog URL is fixed
and catalog responses are never stored.

## 2026-09-20 — Market cap display in add-token results

Add-token results show the catalog market cap when the catalog provides one, alongside the icon,
symbol, name, and network. A row that is already tracked shows Added as well rather than replacing
the market cap, and the value stays visible while a row is importing.

The catalog changed its `marketCapUsd` representation from a decimal integer to a decimal string with
a fractional part (for example `74090707373.5601`), which the integer-only parser rejected and which
therefore silently removed the market cap from every row. Market cap parsing and the compact
formatter now accept an optional fractional part and truncate it, so the value is exact, never
rounded through a floating-point type, and still ordered correctly. The results empty state and the
"search by name, symbol, or address" guidance text were also removed; the search field placeholder
already communicates the accepted input, and an empty query now shows nothing.

Verification:

- `swift test`: 357 tests passed, including market-cap formatting for integer, fractional, padded,
  and unusable inputs, and catalog parsing of a fractional market cap.
- `swift format --in-place` and `swift format lint --strict` on the changed Swift files passed;
  `stupid-app build` passed; `git diff --check` passed.
- `stupid-app run --simulator --udid <preferred-simulator>` reinstalled and launched. A live `usdc`
  search rendered `$74B` for the Ethereum USDC match with its icon, while catalog entries without a
  market cap showed none. Nothing was added to the watchlist.

The catalog remains discovery-only: the displayed market cap is never persisted and never
participates in on-chain validation.

## 2026-09-20 — Inline search progress on the add-token screen

The add-token search indicator moved into the search field itself: while a search is in flight a
small progress indicator sits at the trailing edge of the input row, and the separate "Searching…"
row was removed. The field's own placeholder and results list now carry the whole screen, so an empty
query shows nothing at all.

Verification: `swift format --in-place` and `swift format lint --strict` on the changed file passed,
`stupid-app build` passed, and `stupid-app run --simulator --udid <preferred-simulator>` reinstalled
and launched. A simulator screenshot captured immediately after typing showed the inline indicator in
the input row with no separate searching row, and the completed search rendered market-cap-ordered
results with caps and icons.

## 2026-09-20 — Add-token flow: confirmation, tracked state, and the address fallback

Reworked the add-token screen after the search work:

- Selecting a result no longer imports immediately. It opens a modal alert naming the token and its
  network; confirming performs the existing on-chain validation and import, and cancelling changes
  nothing.
- The sheet stays open after a successful import so several tokens can be added in one session, and
  the added row flips to a tracked state in place: a checkmark, disabled, and the market cap still
  shown when the catalog has one.
- The per-row import spinner was removed, along with the sheet dismissal that followed an import.
- The search field gained a clear control, and the inline progress indicator remains the only
  search-progress affordance.
- A contract address now goes through the catalog first, like any other query. Only when the catalog
  has no match on any configured network does the screen reveal a network picker and validate the
  address on chain on the selected network; changing the network reloads that single-chain
  validation. This replaces the previous behavior, which probed every configured network at once for
  an address, and preserves importing tokens the catalog does not list. The section footer that
  explained the fallback was removed; the picker and the not-found message carry it.
- The unused multi-network address probe and its outcome flag were deleted from
  `WalletBalanceService`, which now exposes catalog search plus `addressCandidate(context:chainID:address:)`
  for one network.

Verification:

- `swift test`: 356 tests passed. The address coverage now exercises the single-network candidate
  resolution: importable on the selected chain, already tracked, not a contract, transport failure,
  and an unconfigured chain. Catalog, ordering, caching, and formatting coverage is unchanged.
- `swift format --in-place` and `swift format lint --strict` on the changed Swift files passed;
  `stupid-app build` passed; `git diff --check` passed.
- `stupid-app run --simulator --udid <preferred-simulator>` reinstalled and launched. Live simulator
  acceptance: the Base USDC address returned a catalog result with its icon and `$60.9B` market cap
  and no network picker; an address unknown to the catalog revealed the picker, reported that no
  ERC-20 token was found on Ethereum, and reloaded that message for Base after switching the network;
  an unmatched text query reported "No tokens found." with no picker. Removing a tracked token
  through the confirmation alert persisted to `tokens.json` (empty token list, incremented revision)
  and survived relaunch.

Docs: the handover's tracked-token section now describes the confirmation step, the tracked-row
checkmark, the catalog-first address fallback, and the retained-value states.

## 2026-09-20 — Token icons in tracked rows

Tracked token rows now lead with the token icon, and the Settings → Tokens rows no longer show a
balance. The shared row view keeps the balance for Home, where the token list exists to show
balances, and hides it on the management screen. Home's zero-balance filtering is unchanged.

Icons come from the Stupid Tokens catalog and are display-only. A new
`StupidTokensClient.imageURL(chainID:address:)` reads `GET /v1/tokens/{chainId}/{address}`, verifies
the returned address matches the request before trusting the icon, and caches results in memory for
an hour, including negative results. `WalletBalanceService.tokenIcon` exposes it, and
`WalletBalanceModel` resolves icons once per session for tracked tokens and publishes them into the
rows, so the cached list renders immediately and the icon fills in. Nothing about the catalog is
persisted, so `tokens.json` is unchanged. When the catalog has no icon, or while one is loading, the
row shows a letter placeholder derived from the symbol.

Verification:

- `swift test`: 357 tests passed, including a new catalog-icon test covering the request path, the
  one-request cache, a 404, a mismatched returned address, a missing icon field, and an invalid
  address argument.
- `swift format --in-place` and `swift format lint --strict` on the changed Swift files passed;
  `stupid-app build` passed; `git diff --check` passed.
- `stupid-app run --simulator --udid <preferred-simulator>` reinstalled and launched. Live simulator
  acceptance tracked Base USDC and confirmed the Settings row renders the catalog USDC icon with the
  symbol and network and no trailing balance. To exercise the fallback, the catalog base URL was
  temporarily pointed at an unreachable host, rebuilt, and the same row then rendered the letter
  placeholder; the host was restored, rebuilt, and the real icon returned. The token was then removed
  through the confirmation alert and the store confirmed an empty token list at revision 18.

## 2026-09-21 — Home value portfolio with USD prices

Home now reveals a value-ordered portfolio. A downward caret appears once any tracked holding has a
non-zero balance; tapping it scrolls to a section whose first line is the total USD value, followed
by rows ordered by value. The hero area occupies about four fifths of the first screen while holdings
exist so the caret has something to reveal, and the previous vertically centered layout returns when
there are none.

Holdings are tracked tokens with a non-zero balance on any configured network plus the native
currency of every network included in the total balance, which keeps the existing Include in Total
Balance rule for native reads. Rows group holdings by symbol case-insensitively, so the same token or
native currency on several networks collapses into one row; a grouped row's caret expands the
per-chain distribution with each network's own value. Groups and members are ordered by value with
unpriced holdings last, and a token row still navigates to its token detail screen.

Prices come from the catalog's cacheable bulk endpoint, `GET
/v1/prices?tokens=chainId:address,...`, using the literal address `native` for native currencies.
Requests are chunked at 50 identities, sent in canonical order, and cached in memory for 60 seconds;
only `ok` statuses contribute a price. Native metadata (symbol, decimals, icon) comes from
`GET /v1/tokens/{chainId}/native`, cached for an hour. Values are fetched after balances are already
published, so price failures never delay the balance display, and a holding the catalog cannot price
shows an em dash and is excluded from the total.

All value arithmetic is exact decimal-string math in the new `DecimalValue` helper: digit-string
addition and schoolbook multiplication, numeric comparison, and half-up rounding to four significant
figures for display (`$7,914`, `$2.468`, `$1.234`). No floating point is involved. `PortfolioHolding`
and `PortfolioGroup` are pure value types with grouping, ordering, and total helpers, and
`WalletBalanceModel` assembles them from the existing native and token results.

Also fixed a robustness gap found while verifying: `Simple7702AccountDeploymentStore` now treats an
unrecognized deployments-cache shape as empty instead of throwing. That file is only a positive
verification cache that is re-checked on chain, and a legacy cache file previously made RPC override
saves fail with "The RPC URL could not be saved."

Verification:

- `swift test`: 364 tests passed. New coverage includes exact decimal parsing, comparison, sums, and
  products cross-checked against Python's `Decimal` (including a maximum `uint256` balance), four
  significant figure rounding and USD display, and portfolio grouping, ordering, totals, and
  case-insensitive symbol grouping. Catalog coverage now also exercises native metadata and the bulk
  price request, including the `ok`/`not_found` statuses, canonical identity parsing, and caching.
- `swift format --in-place` and `swift format lint --strict` on the changed Swift files passed;
  `stupid-app build` passed; `git diff --check` passed.
- `stupid-app run --simulator --udid <preferred-simulator>` reinstalled and launched. A local JSON-RPC
  stub was run on loopback and configured as the Ethereum and Base RPC override through the app's own
  network editor, with tracked USDC on both networks, so the UI could be checked with real balances
  and real catalog prices. Simulator acceptance confirmed the caret, `Total value $7,916`, native ETH
  grouped across two networks at `$7,914`, USDC grouped across two networks at `$2.468` with an
  expandable distribution of `Ethereum $1.234` and `Base $1.234`, an unpriced Anvil native holding
  last with `—`, and the caret scrolling the portfolio into view.
- Cleanup: the temporary tracked tokens and the two test RPC overrides were removed through the app's
  own flows (deleting and re-adding the networks restored the default endpoints), the stub was
  stopped, and a relaunch confirmed the previous centered balance layout with no caret.

## 2026-09-21 — Watch-only accounts and primary Add Token confirmation

Added public-address import to the existing Import Wallet form so the portfolio can be exercised
without provisioning a signing key. A required label and a `0x`-prefixed 20-byte address create one
non-derived `.watchOnly` registry group. Native validation normalizes to EIP-55 and rejects duplicate
registered/reserved identities. Initial setup supports a watch alone; additive imports retain the
existing Home selection. Watches use normal selection, label editing, balance refresh, portfolio and
recoverable account/group removal.

The registry/adoption paths accept watches without a protected source. The resolver can construct a
watch signer for native service initialization, but `hasKey()` is false and signing/export reject
before protected access, even if an orphaned keychain item matches its address. Browser pickers,
active connections, and connection defaults exclude watches. Initial connection proposal and removal's
replacement default choose key-backed accounts independently of Home selection. Watch removal clears
account-bound caches and live state through the existing deletion barrier while skipping protected
secret and legacy migration-material deletion; the shared tracked-token list remains.

Accounts, the account menu, and Settings show an eye inline beside the shortened address, with
watch-only accessibility context and no separate visible Watch-only label. Settings hides Private
Key and Authorizations for watches. The Add Token confirmation marks its affirmative button with
`.keyboardShortcut(.defaultAction)`, making it the native emphasized primary action with Return support.

The schema-2 registry layout is retained with a new group-kind enum value. Older app, Safari, and
Chrome-helper binaries reject a registry containing watches; a watched Home also removes the legacy
single-address projection. Mac use requires a helper rebuilt from the watch-aware core before watches
are added. The published helper 0.0.5 lacks that support. This compatibility requirement is documented
in the handover, multi-account plan, and Chrome README. Watch-to-key conversion and automatic holdings
discovery remain outside this slice; ERC-20 rendering still uses the manually tracked token list.

Verification:

- `stupid-app --version`: 0.0.18, Swift 6.4 with Xcode 27 / iOS SDK 27.
- `swift test`: 369 tests in 41 suites passed. Added coverage exercises import validation, checksum
  normalization, duplicates, persistence, labels, selection, immutable single-account group shape,
  empty-installation readiness, signing/export refusal despite an orphaned matching key, browser
  connect/rebind/default eligibility, readiness errors when only watches exist, interrupted removal recovery,
  native/token cache cleanup, and retained shared token definitions. Existing balance-isolation and
  suspended-response rejection tests also passed. The first test compilation exposed missing inner
  `try` annotations in three new `#require` expressions; correcting those resolved the failure.
- `swift format --in-place` on edited Swift files and
  `git diff --name-only -- '*.swift' | xargs swift format lint --strict` passed.
- `stupid-app doctor`: zero failures and warnings. `stupid-app build` passed after the final UI edit.
- `stupid-app run --simulator --udid <preferred-simulator>` reinstalled and launched the final build.
  Simulator acceptance imported a public burn-address watch without authentication, selected it from
  Accounts, fetched native balances, added tracked USDC on Ethereum and Base, and rendered grouped
  portfolio values. The watch, selection, and tokens survived the subsequent reinstall/relaunch.
  Accessibility inspection confirmed the watch indicator in the account menu; a Settings screenshot
  confirmed the inline eye and hidden protected-operation rows. A fresh add-token alert confirmed the
  affirmative action is blue and primary, and Cancel dismissed it. Screenshots remain under ignored
  `.build/`. The public watch and two tracked tokens remain available for portfolio testing.
- `git diff --check` passed. The simulator debugging skill now records AXValue-based text-field
  targeting, physical-tap focus verification, and selection-refresh gating of the Accounts Close button.

Follow-up: watch-specific physical-device and live Safari/Chrome acceptance remain separate from the
hermetic connection-policy tests. Removal/recovery is covered deterministically; this simulator pass
retained the watch fixture rather than exercising its final UI removal.

## 2026-09-21 — Smaller Settings account avatar

Reduced the Settings identity-row blockie from 52 to 42 points, with a proportionally smaller outer
corner radius, to align its height with the two-line account label and address. Updated the handover.

Verification: `swift format --in-place Sources/StupidWallet/SettingsView.swift`,
`swift format lint --strict Sources/StupidWallet/SettingsView.swift`, and `stupid-app build` passed.
`stupid-app run --simulator --udid <preferred-simulator>` reinstalled and launched; accessibility-driven
navigation and a screenshot confirmed the smaller avatar beside the two lines in Settings.

## 2026-09-21 — Paged Home screens with the reveal caret

Home is now a two-screen vertical pager instead of one scrolling page. The landing screen centres the
native balance and pins the downward caret to the bottom of the screen; the token screen slides up
over it and leads with the total USD value, followed by the value-ordered holdings and the Add Token
action.

- The pager follows the finger: dragging on the balance area (or anywhere on the token screen's
  grabber header) moves both screens live, and the release decides the target. A flick follows its
  direction; a slow drag settles based on where the finger was released.
- The caret button pages forward, and an upward caret pinned to the bottom of the token screen pages
  back, mirroring the landing caret. The token list keeps its own scrolling, so a downward drag
  inside the list scrolls the list rather than paging; paging back from the list uses the grabber
  header or the upward caret.
- The token list's Add Token action moved onto the token screen, and the account toolbar
  (copy address and account menu) stays visible above both screens.
- Watch-only accounts need no special handling here: balances, prices, and portfolio values are
  read-only, and only signing is unavailable for them.

The return caret needed an explicit hit area: a `.padding`-only button label above a `List` did not
receive taps, and neither a `ZStack` sibling nor a safe-area inset worked. Giving the button a
`frame` and `contentShape(Rectangle())` inside an `.overlay(alignment: .bottom)` did.

Verification: `swift test` (369 tests), `swift format lint --strict`, `stupid-app build`, and
`stupid-app doctor` passed. Simulator acceptance on the selected funded account confirmed the bottom
caret on the landing screen, the caret tap and an upward drag paging to the token screen, the total
USD value and value-ordered groups with per-network distribution rows, a downward drag on the grabber
header and the upward caret paging back, and the token list scrolling independently. A screenshot
captured the revealed screen with the USDC group expanded to its Base and Ethereum distribution.

## 2026-09-21 — Paged Home transition reworked onto a native paging scroll view

The first paged Home implementation moved both screens through a `@State` progress value driven by a
hand-rolled `DragGesture`. It followed the finger, but it re-evaluated the whole Home body — including
the token screen's `List` — on every drag event, which stuttered visibly on slow drags.

Replaced it with a native vertical paging scroll view (`.scrollTargetBehavior(.paging)` with a
`scrollTargetLayout`), so the scroll view moves the pages itself and SwiftUI does no per-frame work.
The pages are sized with `containerRelativeFrame(.vertical)` and the pager ignores the bottom safe
area, so a page fills the viewport exactly and the next page never peeks in at rest.

The caret went through several iterations and ended as a single chevron pinned at the bottom of the
screen, in the same position on both pages, pointing down on the landing screen and up on the token
screen; tapping it pages in that direction. Earlier attempts — a caret inside each page (which showed
two chevrons at once, the outgoing one visible behind the translucent navigation bar), a caret that
animated between the bottom and the top, and a caret drawn in each page's seam — all moved or
duplicated the caret during the transition. The final version keeps it fixed and only flips its
direction, which also removed the grabber and the separate tokens-page caret.

Verification: `swift test` (369 tests), `swift format lint --strict`, `stupid-app build`, and
`stupid-app doctor` passed. Simulator acceptance on the selected funded account confirmed the native
swipe in both directions, the caret at the same y position on both pages with its direction flipped,
the caret paging in each direction, no peeking content at rest, the total value and value-ordered
grouped holdings with per-network distribution, and the token list scrolling independently of paging.

## 2026-09-21 — Home chevron follows the page seam

Corrected the fixed-bottom caret from the preceding iteration. The requested behavior is one
chevron that travels with the balance/Tokens seam and ends pointing upward at the top of Tokens.

- `ContentView` now publishes the token page's bounds anchor and resolves it in a single overlay.
  The chevron follows the seam, clamped inside the visible viewport at either end, and rotates from
  down to up according to actual scroll progress. Native paging continues to own the gesture;
  per-frame geometry is not written into parent state or used to rebuild the holdings list.
- Tokens reserves a 44-point touch area above Total value. The obsolete bottom list margin for
  the fixed caret is removed. There is one identified page-caret button throughout the transition.
- The action and accessibility label use the same geometry as the chevron. During verification,
  `ScrollViewReader.scrollTo` moved the page without immediately updating the `scrollPosition` ID;
  relying only on that ID left the top caret with the forward action. Geometry-based direction
  fixes that mismatch, while tap navigation still updates the page binding.
- Updated the current handover and the repository debugging skill with the geometry and verification
  boundary. Earlier fixed-bottom implementation notes remain historical.

Verification:

- `swift format --in-place Sources/StupidWallet/ContentView.swift` and
  `swift format lint --strict Sources/StupidWallet/ContentView.swift`: passed.
- `swift test`: 369 Swift Testing tests in 41 suites and 14 XCTest cases passed.
- `stupid-app build`: app and Safari extension build passed with the iOS 17 deployment target.
- `stupid-app doctor`: zero failures and warnings.
- `stupid-app run --simulator --udid <preferred-simulator>`: final sources reinstalled and launched.
- Simulator checks using `idb ui describe-all`, caret-frame-targeted `idb ui tap`, and
  `idb ui swipe`: exactly one 44-point caret moved from landing y=788 to Tokens y=116; both taps
  navigated correctly. A three-second upward drag sampled the caret at y=672 between those endpoints,
  then settled at the top. A downward header swipe returned it to the bottom, and a short upward
  drag snapped back with the original position and action. Screenshots confirmed the down/up
  orientations and a single moving chevron during the drag. The final app is left on Tokens.
- The first ad hoc UI check passed a decimal coordinate to IDB, whose tap command requires integers;
  rounding the accessibility-derived center corrected the verification command.
- `git diff --check`: passed. Physical-device UI acceptance was not run for this presentation change.

## 2026-09-21 — Unlabelled portfolio total and transient price-cache recovery

Removed the visible Total value heading from Tokens, retaining the USD total and its Portfolio value
accessibility label. The moving chevron and reserved top touch area remain in place.

Investigated the reported dashes by inspecting only price-service records in the simulator's URLCache
database, read-only. The received bulk response marked the priced native/token entries `stale` with
null prices; its HTTP freshness was three seconds. The service intentionally withholds source prices
older than five minutes. The wallet additionally cached every absent price for a fixed 60 seconds,
including transient status, transport, and response failures, so a subsequent refresh could not
recover promptly even after the service became healthy. Live public requests subsequently returned
`ok` prices for supported holdings and `not_found` for uncatalogued native currencies.

`StupidTokensClient` now caches successful prices and genuine catalog misses only. Transient stale,
unavailable, upstream-error, and rate-limited results, along with transport/HTTP/malformed-response
failures, do not become wallet memory-cache misses. Cached entries expire at the shorter of the
configured lifetime and HTTP freshness, accounting for Cache-Control, Age, and Date; no-cache and
no-store prevent memory reuse. URLSession still honors the service's normal HTTP cache/retry window.
Only requested identities in a USD response can contribute prices. Bulk requests now sort the full
identity lexicographically to match the service's canonical URL instead of causing a numeric-chain
ordering redirect. No stale price is relabelled as current, and unknown or actually unavailable values
still render a dash until a successful refresh.

Verification:

- Public `curl --location --max-time 30` checks against `/v1/prices` and a Foundation URLSession read
  returned HTTP 200 with usable decimal-string prices. A direct canonical-order request returned 200
  without a redirect. Raw public responses were retained in local temporary diagnostic files.
- `swift format --in-place` and `swift format lint --strict` for ContentView, StupidTokensClient, and
  TokenSearchTests passed.
- `swift test`: 372 Swift Testing tests in 41 suites and 14 XCTest cases passed. Regression coverage
  proves immediate next-refresh recovery for all four transient statuses; timeout, HTTP, and malformed
  response recovery; canonical query ordering; retained successful/not-found caching; and expiry for
  max-age=0, elapsed Age/Date, no-cache, and no-store.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>` passed for the
  final sources. Accessibility-driven navigation confirmed there is no Total value heading, the
  portfolio total and both supported holding groups display USD values, and the upward chevron remains
  at the top of Tokens. No wallet/cache records were modified to force the outcome.
- `git diff --check`: passed. The handover and debugging skill now record the status/freshness boundary.

The service can still return genuinely stale or unavailable prices; this change corrects wallet-side
cache recovery rather than changing upstream freshness policy. Physical-device acceptance was not run.

## 2026-09-21 — Home token list flattened to plain asset rows

Removed the grouped section styling and the Add Token action from the Home token screen.

- `ContentView.tokenScreen` no longer wraps the holdings in a `Section`, drops the Add Token section,
  and uses `.listStyle(.plain)` instead of `.insetGrouped`, so the portfolio groups render as plain
  full-width asset rows with no section card background. The tracked-token error row remains,
  inline, when present.
- Removed the now-unused `showAddToken` state, its sheet, and its account-change reset from
  `ContentView`. Token import stays reachable through Settings → Tokens, which keeps its own
  Add Token action and grouped list unchanged.

Verification:

- `swift format --in-place` and `swift format lint --strict Sources/StupidWallet/ContentView.swift`:
  passed.
- `swift test`: 372 Swift Testing tests in 41 suites and 14 XCTest cases passed.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed; final
  sources reinstalled and launched.
- Simulator check on the selected account: the token screen shows the USD total over the same
  value-ordered holdings with no section card background and no Add Token row. Physical-device
  acceptance was not run for this presentation change.

## 2026-09-21 — 24-hour price change on the portfolio total and holding rows

Home's token screen now shows each holding's 24-hour price change under its value, and the
portfolio's combined change under the USD total. Rows show the signed percent; the total shows the
signed USD amount and percent, e.g. `+$1,393,000 (+4.24%)`. A gain renders green; a loss or flat
change renders in the secondary label colour (not red), and a holding with no usable change renders
no line.

- The catalog's `GET /v1/prices` entries already carry `priceChange.h24` as a signed percent string.
  `StupidTokensClient.prices(for:)` now returns a `PriceQuote` per identity (`priceUSD` plus optional
  `change24h`) instead of a bare price string, and caches both together. Entries without a usable
  change still contribute a price. `WalletBalanceService.prices` and `WalletBalanceModel` thread the
  quote through to `PortfolioHolding.change24h`.
- `PortfolioGroup.change24h` is the true value-weighted change, not an average of percentages: it sums
  the current value of priced holdings and divides by the sum of each holding's value discounted by
  its own change (`1 + change/100`), assuming unchanged balances over the window. `PortfolioGroup`
  exposes this per group and, via `PortfolioChange`, the same computation across every group as the
  signed USD amount and percent for the total. Holdings with no price or no change are excluded from
  both sides and never fabricate a change.
- `DecimalValue` gained exact `subtract`, `divide` (long division, truncated to a requested number of
  fraction digits), `signedSubtract`, `percentageChange`, `signed`, `signedPercent`, `signedUSD`, and
  a decimal-point shift helper. No floating point was introduced; percent display uses two fraction
  digits.
- `ContentView.tokenScreen` renders the total's change as a green or secondary subtitle under the
  total and each row's change under its value in the same styling. The accessibility labels include
  the change.

Verification:

- `swift format --in-place` and `swift format lint --strict` for the changed files: passed. The
  recursive lint still reports pre-existing line-length and indentation issues in
  `EIP712.swift`, `ActivityStore.swift`, and `EthereumPrimitivesTests.swift`, which this change did
  not touch.
- `swift test`: 377 Swift Testing tests in 41 suites and 14 XCTest cases passed. New coverage proves
  exact subtraction and division (including zero-divisor rejection), signed percent/USD formatting
  and signed subtraction, percent change and its zero-baseline/null cases, price-quote parsing of
  positive and negative `priceChange.h24`, and value-weighted group/total change including the case
  where only some holdings report a change.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed. On the
  selected all-ETH account the simulator showed `+$1,393,000 (+4.24%)` in green under the total and
  `+4.24%` under the ETH row, matching the catalog's `4.248456574507254` change. Physical-device
  acceptance was not run.

## 2026-09-21 — Grouped holding caret moved inline with the network label

The expand/collapse caret on a multi-network holding row moved from the trailing edge of the row to
sit inline with the network count label, at a smaller text style (`4 networks ⌄`). The row value and
24-hour change stay right-aligned; single-network rows still show no caret. `ContentView.groupLabel`
now draws the caret in the leading `HStack` beside `group.networkLabel`, and the trailing caret is
removed.

Verification:

- `swift format --in-place` and `swift format lint --strict Sources/StupidWallet/ContentView.swift`:
  passed.
- `swift test`: 377 Swift Testing tests in 41 suites and 14 XCTest cases passed.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed. The
  simulator showed the grouped ETH row with `4 networks ⌄` inline and no caret on the single-network
  POL row. Physical-device acceptance was not run.

## 2026-09-21 — Native token icons resolved from catalog native metadata

Investigated reported missing images on native holdings (ETH, POL). The wallet was not dropping the
icon: the Stupid Tokens catalog returned `imageUrl: null` for `GET /v1/tokens/{chainId}/native`, and
native currencies never appear in `/v1/search`, so `PortfolioHolding.iconURL` was legitimately nil and
the row fell back to the letter placeholder. The catalog has since been fixed and now returns an
`imageUrl` per native currency (for example the Ethereum asset-platform logo for `1:native`).

No wallet code change was required: `WalletBalanceService.nativeToken` already resolves the native
currency through the same `tokenMetadata` path and passes `imageURL` into the holding. The fix was
verified by force-quitting and relaunching the simulator app, confirming the ETH holding now renders
the Ethereum logo. Because the client caches metadata in memory for an hour and URLSession also caches
the response (`Cache-Control: public, max-age=60, stale-while-revalidate=3600`), a catalog-side change
can remain hidden in an already-running app until relaunch or cache expiry.

Follow-up: `fetchTokenMetadata` treats any failure as a cacheable absent result, so a transient
outage can hide a token or native icon for up to an hour. That negative caching is a candidate to
soften separately from this fix.

Verification:

- Direct public `curl` to `https://tokens.stupidtech.net/v1/tokens/{1,10,137,8453,42161,56}/native`
  returned a non-null `imageUrl` for each currency.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed (no source
  change; reinstall and force-quit/relaunch). The simulator showed the Ethereum logo on the ETH
  holding in place of the previous letter placeholder.
- Updated `docs/engineering-handover.md` and the `stupid-wallet-debugging` skill to record the native
  icon source and the metadata-cache caveat.

## 2026-09-21 — ETH-only home total and an Advanced network section

Two changes to the home total-balance screen (the breakdown under the big balance), not the token
screen.

- The breakdown now groups the included networks by their native currency symbol and keeps only ETH.
  `WalletBalanceModel.nativeGroups` publishes one `NativeBalanceGroup` whose header shows the summed
  ETH balance and whose rows are the contributing ETH networks; the popover renders the header and
  indenteds its network rows. `nativeRows` is now the ETH-only flat list.
- The home total itself is ETH-only: the aggregate sums the included networks whose catalog native
  symbol is ETH. A network whose symbol is known and is not ETH (for example POL) is excluded; a
  network whose native symbol the catalog does not know still counts, so a catalog gap never hides a
  balance. Native metadata and the aggregate are resolved before the price fetch so the home balance
  never waits on the price service. The aggregate and rows are computed in `refreshPortfolio`;
  `finish` no longer computes or persists the native total.
- The network detail screen's Include in Total Balance control moved into a collapsed-by-default
  "Advanced" section placed last on the page. It is styled like the page's other section titles with
  a chevron (right when collapsed, down when expanded) that toggles the section, so it reads like a
  Mail-style disclosure rather than a boxed row.

Verification:

- `swift format --in-place` and `swift format lint --strict` for the changed files: passed.
- `swift test`: 378 Swift Testing tests in 41 suites and 14 XCTest cases passed. A new
  `TokenBalanceTests` case drives a catalog stub that reports ETH on chain 1 and POL on chain 8453 and
  proves the total, `nativeRows`, and `nativeGroups` keep only the ETH network.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed. The
  simulator showed the breakdown as an `ETH` header over the Ethereum, Base, Arbitrum, and Optimism
  rows with Polygon dropped, and the network detail's last section as an `ADVANCED` title with a
  chevron that expands to the Include in Total Balance toggle. Physical-device acceptance was not run.

## 2026-09-21 — Deterministic tests with an offline token catalog

Removed test flakiness caused by real catalog HTTP. `WalletBalanceService` defaults its
`StupidTokensClient` to `.shared`, and `BalanceEnvironment` (used across the balance and token-search
tests) passed `nil`, so any refresh that resolved native metadata or fetched prices reached
`https://tokens.stupidtech.net` over the network. A slow or failing response could change the
aggregate and make an assertion fail intermittently.

- `TestSupport` gained `OfflineCatalogURLProtocol`, which answers every catalog request with 404 and
  no body, and `offlineTokenSearch()`, which returns a `StupidTokensClient` on that stub session.
  Metadata then resolves to nil and prices to none without any network access.
- `BalanceEnvironment` now defaults `tokenSearch` to `offlineTokenSearch()`, so tests that do not care
  about catalog data are deterministic; tests that do pass a `SearchHTTPStub` client explicitly, as
  the ETH-only aggregate test already does. `WalletGroupManagerTests`' balance-service construction
  also injects the offline client.

Verification: `swift test` passed eight consecutive runs (378 tests in 41 suites) with no issue
reported, where the same suite previously failed intermittently. `swift format lint --strict` for the
changed test files passed. Updated the `stupid-wallet-debugging` skill to require injecting a stub
catalog client in balance/catalog tests.

## 2026-09-21 — Home holdings no longer navigate on tap

A tracked ERC-20 holding with a single network rendered as a `NavigationLink` to its token detail
screen, so adding a custom token made its home row navigate on tap. The Home holdings rows are
presentation only now: `ContentView.groupRow` renders every ungrouped row as a plain label, and only
a grouped row's caret expands its per-chain distribution. Token detail and removal remain in
Settings → Tokens, which keeps its own navigation.

Verification:

- `swift format --in-place` and `swift format lint --strict Sources/StupidWallet/ContentView.swift`:
  passed.
- `swift test`: 378 Swift Testing tests in 41 suites and 14 XCTest cases passed.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed. The
  simulator showed the holdings list with grouped rows expanding and no `NavigationLink` on
  ungrouped rows. Physical-device acceptance was not run.

## 2026-09-21 — Home refresh folds catalog metadata into the bulk prices call

The home refresh made one catalog request per included network for native metadata and one per tracked
token for its icon, although `GET /v1/prices` already returns each identity's `symbol`, `decimals`,
and `imageUrl` alongside its price. The refresh now resolves all of it from that single call.

- `PriceQuote` carries optional `priceUSD` plus `symbol`, `decimals`, and `imageURL`. `prices(for:)`
  returns a quote when an identity has a price or usable metadata, and caches only stable outcomes
  (`ok` or `not_found`). A transient status such as `stale` still contributes its metadata for the
  symbol, decimals, and icon, but is not cached, so the next refresh retries it.
- `WalletBalanceModel.refreshPortfolio` builds all price requests (native currencies plus non-zero
  tracked tokens), makes one `prices` call, and uses the returned metadata for native symbols,
  decimals, and icons, the ETH-only classification, and token row icons. The per-network
  `nativeToken` fetches, the `refreshPortfolio` per-token `tokenIcon` fetches, and the hydrated
  `resolveIcons` burst are removed. `WalletBalanceService.nativeToken`/`tokenIcon` and
  `StupidTokensClient.tokenMetadata`/`imageURL`/`fetchTokenMetadata` and the metadata cache are
  deleted as unused.
- Catalog requests per home refresh drop from `1 + includedNetworks + trackedTokens` to a single
  chunked prices call. RPC reads remain one JSON-RPC batch per network, capped at 50 reads and four
  concurrent batches.

Investigation of the reported missing USDC balances on Ethereum and Base: the persisted balances were
present in `tokens.json`; `/v1/prices` returned `status: "stale"` with `priceUsd: null` for those two
identities while Polygon and Arbitrum were `ok` at that moment (the service withholds a source price
older than five minutes). The wallet correctly showed `—` rather than relabelling a stale price. This
is upstream freshness, not a batching or wallet defect; a later refresh returns a current price.

Verification:

- `swift format --in-place` and `swift format lint --strict` for the changed files: passed.
- `swift test`: 378 Swift Testing tests in 41 suites and 14 XCTest cases passed. The bulk-prices test
  now asserts symbol/decimals/icon come back with the price, and a new test proves a `stale` identity
  returns metadata without a price and is re-requested rather than cached.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed. The home
  token screen and Settings → Tokens rendered the ETH/POL native icons, USDC rows, values, and 24-hour
  changes from the single prices call.

## 2026-09-21 — Home chevrons always visible

The landing screen's two disclosure chevrons no longer disappear. The page caret (down on the landing
screen, up on the token screen) was gated on a non-zero tracked holding; it is now always rendered,
and the token header always reserves its 44-point touch area so it never overlaps the total. The
balance's detail chevron was gated on a non-empty breakdown and the balance button was disabled when
empty; the chevron is always shown and the button is always tappable, so tapping with no rows opens
the popover's short explanation (loading, no networks included, or balances unavailable).

Also answered: the landing screen's balance breakdown is the ETH-only native aggregate (symbols for
POL are known and non-ETH), so POL is deliberately excluded from both the total and that breakdown per
the earlier ETH-only decision. POL still appears as a holding on the token screen, which lists every
included network's native currency.

Verification:

- `swift format --in-place` and `swift format lint --strict Sources/StupidWallet/ContentView.swift`:
  passed.
- `swift test`: 378 Swift Testing tests in 41 suites and 14 XCTest cases passed.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed. The
  landing screen showed both the balance chevron beside the total and the bottom page caret; the token
  screen showed POL as a separate holding.

## 2026-09-21 — Flattened the ETH balance breakdown

The landing screen's balance breakdown is ETH-only, so the `ETH` group header and the indentation of
its network rows were redundant. The popover now renders the included ETH networks as a flat list of
rows, ordered by descending balance, matching the pre-grouping layout.

- `ContentView` iterates `WalletBalanceModel.nativeRows` (the flat ETH rows) directly, and
  `WalletViewModel` exposes `networkRows` instead of `networkGroups`.
- `NativeBalanceGroup` and `WalletBalanceModel.nativeGroups` are removed as unused, along with the
  group construction in `updateNativeAggregate`. `NativeBalanceRow` reverts to `Sendable` only.

Verification:

- `swift format --in-place` and `swift format lint --strict` for the changed files: passed.
- `swift test`: 378 Swift Testing tests in 41 suites and 14 XCTest cases passed; the ETH-only
  aggregate test now asserts the flat `nativeRows`.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed. The
  simulator's breakdown listed Ethereum, Base, Arbitrum One, and Optimism as flat rows with no header
  or indent.

## 2026-09-21 — Show the catalog's last known price and keep it (SWR)

The catalog now returns its last known `priceUsd` for every status and nulls it only when no price is
ever known, but `StupidTokensClient` only accepted `ok`, so a `stale`, `price_unavailable`,
`upstream_error`, or `rate_limited` entry rendered `—` even though a price was present. That is why
USDC on Ethereum and Base intermittently showed no value while Polygon and Arbitrum did.

- `fetchPrices` now takes `priceUsd` whenever it parses, for any status. `status` is treated as
  freshness only; `priceChange.h24` is taken only for `ok` because the service withholds changes for
  every other status. A response with a price (any status) or a definitive `not_found` is cached; a
  response that retains no price is retried rather than cached as a miss.
- The client remembers the most recent quote that carried a price per identity for the session and
  uses it when a later refresh returns no price, so a price already shown is never blanked
  (stale-while-revalidate). Metadata from the fresh response is preferred, with the price and change
  falling back to the remembered quote.
- The total/row 24-hour change is now shown only when every priced holding reports one. A partial
  aggregate misrepresented the portfolio: with the dominant holdings stale (change withheld) and one
  small `ok` holding, the total change had displayed that small holding's change as the whole
  portfolio's.

Verification:

- `swift format --in-place` and `swift format lint --strict` for the changed files: passed.
- `swift test`: 380 Swift Testing tests in 41 suites and 14 XCTest cases passed. New coverage proves a
  stale price is shown and cached with its change withheld, and that a later response with no price
  keeps the last known price; the change-hiding rule is covered by the partial-coverage test.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed. The token
  screen showed ETH, USDC, POL, and HIGHER values (USDC back to its full four-network total), row
  changes for the `ok` holdings, and no total change while a priced holding lacked one.

## 2026-09-21 — Portfolio change computed from the covered holdings

Relaxed the previous full-coverage rule for the 24-hour change per review feedback. `PortfolioGroup`
again computes a group's and the total's change over the priced holdings that report one, leaving a
priced holding with no change out of both sides of the ratio; the change line disappears only when no
holding reports a change. This keeps the total change visible while some holdings are stale, at the
cost that the covered subset may not be the whole portfolio.

Verification: `swift test` passed 380 tests in 41 suites and 14 XCTest cases; the partial-coverage test
asserts the subset value again. `swift format lint --strict` passed for the changed files.

## 2026-09-21 — Compact four-significant-figure USD display

USD values previously used four significant figures with thousands separators (`$1,235,000`). They now
render compactly with a magnitude suffix chosen from the rounded value: `$12.34`, `$1.234k`, `$1.234M`,
`$12.34M`, `$1.234B`, `$1.234T`. `DecimalValue.usd` rounds to four significant figures, divides by the
suffix power, and appends the unit, so a value that rounds up across a boundary moves to the next unit
(`999.95` -> `$1k`). The total, row values, and the total change's USD amount all use this display;
`MarketCapFormatter.compact` for search-result market caps is unchanged.

Verification:

- `swift format --in-place` and `swift format lint --strict` for the changed files: passed.
- `swift test`: 380 Swift Testing tests in 41 suites and 14 XCTest cases passed, including the new
  compact-format cases and the updated portfolio value displays.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed. The token
  screen showed compact values such as `$34.42M`, `$83.94k`, and `$2.728k`.

## 2026-09-21 — USD display shows the full dollar amount to two decimals

Replaced the four-significant-figure USD display with the full dollar amount: `DecimalValue.usd` now
rounds half-up to at most two decimal places (adding half a cent, truncating, and rescaling) and groups
the integer part, so values read `$12.34`, `$1,234.57`, `$34,400,000`, and `$0`. The compact magnitude
suffixes and the now-unused `significant` helper and `displaySignificantDigits` constant are removed;
`MarketCapFormatter.compact` for search-result market caps is unchanged. This supersedes the compact
display recorded earlier today.

Verification:

- `swift format --in-place` and `swift format lint --strict` for the changed files: passed.
- `swift test`: 380 Swift Testing tests in 41 suites and 14 XCTest cases passed, with the two-decimal
  cases and updated portfolio value displays.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed.

## 2026-09-21 — Persisted portfolio prices and launch-time SWR

### Summary

- Home now renders cached token values, native holdings, ordering, total, and 24-hour changes before
  awaiting RPC or catalog requests. Previously token amounts were durable but prices only survived in
  the catalog client's memory, and portfolio construction waited for the price response.
- Added an optional account-bound `portfolios` field to the existing schema-1 `tokens.json`. It stores
  last-known prices and changes, display symbols/decimals, timestamps, and per-network native amounts
  with endpoint provenance. Existing stores without the field remain readable. Canonical ERC-20
  amounts and metadata retain their existing authority, and icons remain unpersisted.
- Cached prices continue valuing progressively refreshed balances. Null prices, unavailable catalog
  responses, and failed native reads retain successful values; successful zero balances remove
  holdings. Token, native-only network, and account removal also remove the applicable portfolio cache.
- The portfolio total, grouped rows, and expanded distribution use 60% opacity throughout balance and
  price refresh, then return to full opacity. Refresh coalescing now includes the price phase, and
  canceled/account-switched results cannot publish or save prices. Persistence reuses the existing
  context, revision, and refresh-ID checks and lock order.
- Updated the handover and debugging skill with durable-price hydration and price-phase loading
  diagnostics, including the current bulk-response native-icon source.

### Verification

- `swift format --in-place` and `swift format lint --strict` on the eight changed Swift files: passed.
- `swift test --filter 'PortfolioSWRTests|TokenBalanceTests|TokenSearchTests|PortfolioTests'` initially
  caught an optional-dictionary assignment compile error and test expectations that incorrectly
  required trailing decimal zeroes. Both were corrected to match Swift typing and the existing formatter.
- `swift test`: 386 Swift Testing tests in 42 suites and 14 XCTest cases passed. Six new regression
  tests cover fresh-service relaunch hydration, price-phase loading/coalescing, null/offline retention,
  zero balances, account switching during prices, cleanup and late writes, old schema-1 input, and
  corrupt-cache preservation. All balance/catalog requests in these tests are stubbed.
- `stupid-app doctor`: zero failures and warnings, using CLI 0.0.18 and Swift 6.4 / iOS SDK 27.
- `stupid-app build`: passed. `stupid-app run --simulator --udid <preferred-simulator>`: installed and
  launched. Accessibility inspection and a screenshot confirmed the populated portfolio and settled
  row presentation on the preferred simulator.
- `git diff --check`: passed.

### Limitations

- A previously uncached identity requires its first successful price fetch. The interrupted-refresh
  dimming state is covered by deterministic model tests and the SwiftUI binding; the simulator smoke
  check inspected the completed refresh. Physical-device acceptance was not run.

## 2026-09-21 — Expire cached portfolio prices after 24 hours

### Summary

- Cached prices and their 24-hour changes now become unavailable exactly 24 hours after the last
  priced catalog response. Expired holdings show `—` and are excluded from the USD total and change;
  their token/native amounts, symbols, decimals, and icons remain available.
- Added a receipt timestamp to the in-memory `PriceQuote` and preserve it through short-lived memory
  hits, stale fallback merges, `PortfolioPriceEntry` persistence, and hydration. Previously the store
  stamped an in-memory fallback as new when saving it, which would have defeated a durable expiry.
  Existing persisted entries use their stored `updatedAt`; the persisted schema is unchanged.
- Both the catalog client and the balance model apply the cutoff. A cancellable next-expiry task also
  updates a portfolio left visible without waiting for another refresh. Account changes and model
  teardown cancel that task. Successful price responses restore values and begin a new window.
- The window measures local time since receipt of a priced catalog response, including a returned
  stale-status price, rather than claiming to measure the upstream market-data timestamp.

### Verification

- `swift format --in-place` and `swift format lint --strict` on the six changed Swift files: passed.
- `swift test --filter 'PortfolioSWRTests|TokenSearchTests'`: passed for the initial expiry changes.
- `swift test`: 389 Swift Testing tests in 42 suites and 14 XCTest cases passed, including three new
  regressions for the exact 24-hour boundary, cold and live model expiry, memory-cache and null-response
  timestamp preservation, failed-refresh persistence, fresh-price recovery, and automatic visible
  expiry without a network request. Injected clocks avoid waiting a real day; all requests are stubbed.
- `stupid-app build`: passed. `stupid-app run --simulator --udid <preferred-simulator>`: reinstalled and
  launched; accessibility inspection confirmed native and token values still render normally.
- `git diff --check`: passed. Physical-device acceptance was not run.

## 2026-09-21 — Token-balances merge and internal TestFlight build 108 preparation

### Summary

- Committed the 24-hour cache expiry as `ba5ca39` and fast-forwarded `main` from `448bc36` to include
  the complete token-balances worktree. The merge includes tracked ERC-20 search/import, watch-only
  accounts, the paged USD portfolio, native ETH aggregation, persistent SWR, and price expiry.
- `stupid-app release new-build` selected unused build 108. `stupid-app release bump --build-number 108`
  synchronized the containing app and Safari extension to 1.0.0 (108) for internal TestFlight.

### Verification

- The merged source is identical to the tested worktree: 389 Swift Testing tests, 14 XCTest cases,
  Swift formatting/linting, and the preferred simulator reinstall/launch passed as recorded above.
- `stupid-app release preflight`: READY, both Apple bundles 1.0.0 (108).
- `stupid-app doctor`: zero failures and warnings with CLI 0.0.18 / Swift 6.4 / Xcode 27 / iOS SDK 27.
- `stupid-app build --configuration release`: passed.
- `stupid-app release archive` produced the IPA (SHA-256
  `afd9e26080fe81bbdcd4539d35044bae829613f4b71a20e3e728c8f0e2510479`); the packaged app and Safari
  extension both report 1.0.0 (108) with build-system keys `DTXcode` 2700, `DTXcodeBuild` 27A266a,
  `DTSDKName` iphoneos27.0, `DTSDKBuild`/`DTPlatformBuild` 24A430.
- `stupid-app release upload --wait`: upload complete, processing `VALID`, internal `IN_BETA_TESTING`.
  Internal testers can install build 108; no external beta was submitted for it.

## 2026-09-21 — Watch-aware Chrome helper 0.0.6 and extension 0.0.8

### Summary

- The published Chrome helper 0.0.5 predated watch-only accounts. A registry containing a `watchOnly`
  group failed its ready-registry decode, so Chrome reported an unavailable wallet once a watch existed.
  Helper 0.0.6 is the first published helper built from the watch-aware shared core; extension 0.0.8 is
  the accompanying artifact. Protocol 3, bundle identity, host name, App Group, keychain group and the
  fixed extension ID are unchanged, and extension 0.0.7 also works with helper 0.0.6.
- No JavaScript behavior changed: watch-only groups are excluded from the browser account picker and
  from connection eligibility by the shared native core, which the helper links directly.
- The extension manifest description is now `a simple ethereum wallet for the web` (previously the
  internal `EIP-1193 Ethereum provider with canonical request review` phrasing). The shared manifest
  also moved from Safari 0.1.56 to 0.1.57 so Safari reloads the changed resource.
- Added a regression test pinning the cross-binary contract: a schema-2 registry written with a
  `watchOnly` group loads through `loadReady()`, keeps the watch out of `connectionEligibleAccounts`,
  and an unrecognized future group kind still fails closed as `corrupt` rather than decoding to a
  wrong kind.
- Recorded the helper 0.0.6 compatibility requirement in `ChromeExtension/README.md` and the handover.

### Verification

- `bun install --frozen-lockfile`, `node ChromeExtension/build.mjs`, and
  `swift build -c release --product StupidWalletChromeHost`: passed. The generated Chrome manifest
  reports version 0.0.8 and the new description.
- `node --test Tests/JavaScript/*.test.mjs`: 39 tests passed. `swift test`: 390 Swift Testing tests in
  42 suites and 14 XCTest cases passed. `swift test -c release --filter WalletRegistryTests` passed,
  exercising the watch-only persistence contract with the release-optimized core.
- `stupid-app doctor`: zero failures and warnings. `stupid-app build`: passed.
- `package-release.py` signed the helper with hardened runtime and the existing Developer ID identity;
  Apple notarization returned `Accepted`, and `finalize-release.py` stapled and validated it.
  `codesign --verify --strict`, `spctl --assess --type execute`, and `xcrun stapler validate` all pass
  on the packaged 0.0.6 bundle.
- Installed the published helper through its own `install-release.command`, then exercised the installed
  binary over framed stdio with Chrome's origin argument: protocol-3 `hello` succeeded with
  `walletAccess` true, `chain`, `siteAccounts` (three registered groups, kinds `privateKey` and `seed`),
  `visibleAccounts` for a test origin, and `pairStatus` all returned successful responses with empty
  stderr. No wallet address was printed.
- `SHA256SUMS` verification passes for the helper ZIP, extension ZIP, and installation guide.
- Published GitHub prerelease `chrome-v0.0.8-beta.1` at
  <https://github.com/stephancill/stupid-wallet-v2/releases/tag/chrome-v0.0.8-beta.1> from pushed
  commit `8b1c3d8`, attaching exactly the helper ZIP, extension ZIP, `RELEASE-INSTALL.md`, and
  `SHA256SUMS`. Re-downloading every uploaded asset and comparing SHA-256 against the local files
  matched for all four, and the downloaded `SHA256SUMS` verifies the other three.

### Follow-Up

- Live Google Chrome UI acceptance with a watch-only account actually present on the Mac wallet is not
  yet done: the Mac registry currently holds no watch, and adding one is an app-UI action the owner
  should perform. Watch tolerance therefore rests on the shared-core contract test plus the installed
  helper's use of that core, not on a live watch-present popup run.
- Clean-machine installation and the reserved Chrome Web Store identity remain open, as before.

## 2026-09-21 — Home layout polish and retained portfolio changes

### Summary

- Add Token is now pushed from the Tokens list instead of presented as a sheet, so the screen uses the
  standard back button rather than a Cancel control. The search, debounce, clipboard prefill,
  confirmation alert, and keep-the-screen-open import behaviour are unchanged.
- The landing screen's native balance now sits slightly above the page midpoint: the centred block is
  offset by 5.3% of the page height, which places its centre at 52% of the screen. A named constant
  documents the bias instead of a bare fraction.
- The watch-only eye icon in the account menu is smaller (10-point symbol) so it reads as an
  annotation beside the shortened address. The Accounts picker and Settings identity row keep their
  existing sizing; the picker and Settings are otherwise untouched.
- Fixed the incoherent portfolio 24-hour change. The total was computed only over holdings whose
  catalog `status` was `ok`, because the service withholds `priceChange.h24` for every other status.
  A single non-`ok` response for Ethereum, which held ~99.8% of the tested portfolio, collapsed the
  total to the remaining ~$110k of small holdings: the app displayed `+$1,527.3 (+1.41%)` under a
  $34.5M total while the ETH row showed `+5.96%`.
- A retained price now carries the last known change with it. `StupidTokensClient.merging` prefers each
  field independently and the session's last-known quote keeps a change the latest response withheld,
  so a freshness flip no longer blanks a change that was already shown. The model already merged
  against its own retained quotes, so both layers now agree.
- A retained change keeps its own receipt time (`changeUpdatedAt`, persisted as an optional field so
  existing `tokens.json` files still decode). It expires 24 hours after it was last reported even while
  fresh prices keep arriving, and the next `ok` response replaces it. This keeps the documented 24-hour
  bound true for the change as well as the price.

### Why

- The reported symptom was two-fold: the ETH row's change vanished between refreshes, and the total
  change did not correspond to the displayed portfolio. Both came from the same cause — treating a
  withheld change as "no change" rather than reusing the change already known — and the second was
  amplified because the affected holding dominated the portfolio.

### Verification

- Diagnosis was reproduced from the app's own persisted state: recomputing the covered holdings from
  the simulator's `tokens.json` produced exactly the displayed `+$1,527.30` / `1.4132%`, with the
  Ethereum-native entry carrying a price but no change.
- `swift format --in-place` and `swift format lint --strict` on the changed Swift files: passed.
- `swift test`: 392 Swift Testing tests in 42 suites and 14 XCTest cases passed. Two new regressions
  cover a stale flip retaining a dominant holding's change (including across relaunch) and a retained
  change expiring on its own clock while its price stays fresh.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed. Measured
  screenshot geometry put the balance centre at 52.02% of the screen; the account menu showed the
  smaller eye; and the token screen then read `+$1,921,691.98 (+5.88%)` under a $34,572,000.46 total
  against the ETH row's `+5.90%`.

### Follow-Up

- The total change still covers only holdings with a known change. Retention makes that coherent in
  practice, but a holding whose change has never been reported is still excluded from both sides of
  the ratio; revisiting that would change the documented aggregation semantics.
- Physical-device acceptance of the layout tweaks was not run.

## 2026-09-21 — Internal TestFlight build 1.0.0 (109)

### Summary

- Released the current `main` to internal TestFlight as 1.0.0 (109): watch-only accounts, custom
  tracked tokens, the USD home portfolio, persistent price stale-while-revalidate, 24-hour price and
  change expiry, the retained-change fix, the Add Token back navigation, and the home layout polish.
- `stupid-app release new-build` selected unused build 109 and `release bump --build-number 109`
  synchronized the containing app and Safari extension. The Safari extension manifest is 0.1.57 and
  carries the updated description.
- Set a high-level What to Test note: "Watch-only addresses and custom tokens".

### Verification

- `stupid-app release preflight`: READY, both Apple bundles 1.0.0 (109).
- `stupid-app doctor`: zero failures and warnings with CLI 0.0.18 / Swift 6.4 / Xcode 27 / iOS SDK 27.
- `stupid-app release archive`: IPA SHA-256
  `f30893f516ec83815c883495bba67c7ac8f78aaf3c35481c21c86fe40a8b8b76`. The packaged app and Safari
  extension both report 1.0.0 (109) with `DTXcode` 2700, `DTXcodeBuild` 27A266a, `DTSDKName`
  iphoneos27.0, and `DTSDKBuild`/`DTPlatformBuild` 24A430; the packaged extension manifest is 0.1.57.
- `stupid-app release upload --wait`: upload COMPLETE, processing `VALID`, internal `IN_BETA_TESTING`.
  `release status --live` confirms the same live state; external beta is `READY_FOR_BETA_SUBMISSION`
  and no external submission was made.

### Follow-Up

- External TestFlight distribution of this build has not been requested.

## 2026-09-21 — USD values always render two decimal places

### Summary

- `DecimalValue.usd` now always renders exactly two fraction digits, so a total or change ending in a
  tenth reads `$1,527.30` rather than `$1,527.3`, and a whole dollar reads `$34,400,000.00` rather
  than `$34,400,000`. Rounding is unchanged (half-up to cents). This applies to every USD display:
  the portfolio total, holding and group values, and signed change amounts.
- The compact market-cap format used by add-token search results is unchanged.

### Verification

- `swift format --in-place` and `swift format lint --strict` on the changed files: passed.
- `swift test`: 392 Swift Testing tests in 42 suites and 14 XCTest cases passed, with the dollar
  expectations updated and new cases pinning `$1.30`, `$1,527.30`, `+$1,527.30`, `-$0.50`, and `$0.00`.

### Follow-Up

- Percentage displays already padded to two decimals and were not changed.

## 2026-09-21 — Internal TestFlight build 1.0.0 (110)

### Summary

- Released `main` to internal TestFlight as 1.0.0 (110), adding the always-two-decimal USD display on
  top of build 109. `stupid-app release new-build` selected unused build 110 and `release bump
  --build-number 110` synchronized the containing app and Safari extension.
- Kept the high-level What to Test note: "Watch-only addresses and custom tokens".

### Verification

- `stupid-app release preflight`: READY, both Apple bundles 1.0.0 (110).
- `stupid-app doctor`: zero failures and warnings with CLI 0.0.18 / Swift 6.4 / Xcode 27 / iOS SDK 27.
- `stupid-app release archive`: IPA SHA-256
  `917727f269af5b27b0272006bcf1fa6731648973c1958e68c67b1e93b01c13bd`. The packaged app and Safari
  extension both report 1.0.0 (110) with `DTXcode` 2700, `DTXcodeBuild` 27A266a, `DTSDKName`
  iphoneos27.0, and `DTSDKBuild`/`DTPlatformBuild` 24A430; the packaged extension manifest is 0.1.57.
- `stupid-app release upload --wait`: upload COMPLETE, processing `VALID`, internal `IN_BETA_TESTING`.
  `release status --live` confirms the same live state; external beta is `READY_FOR_BETA_SUBMISSION`
  and no external submission was made.

### Follow-Up

- External TestFlight distribution of this build has not been requested.

## 2026-09-21 — Home send action and wallet-owned sends

### Summary

- Added a wallet-owned Send action to the Home token screen. It is a floating Liquid Glass pill
  pinned near the bottom edge above the home indicator, centered, rather than a full-width bar. It
  uses a larger text size and generous padding (tuned during review), takes the iOS 26 system glass
  button style (`.buttonStyle(.glass)`), and falls back to a bordered capsule on earlier supported
  systems. Swap is intentionally not rendered yet; it joins the same
  floating group when implemented.
- Send opens a sheet with a flat per-chain asset picker (every included network's native currency
  plus every non-zero tracked ERC-20, each row labelled with its network and available balance), a
  decimal amount field, and a recipient field that renders the deterministic squircle blockie inline
  once a valid 20-byte address is present. Selecting an asset resets the amount. A grouped home
  symbol never hides which chain is being spent because each picker row is one concrete target.
- Watch-only accounts can open the sheet; the submit stays disabled and the sheet states that the
  account is watch-only and cannot sign or send.
- Added `WalletService.sendTransaction` for app-initiated sends. It canonicalizes the intent,
  resolves missing nonce/gas/fee fields through the shared resolver, validates the prepared
  transaction, signs the canonical digest through the account resolver (fresh device-owner
  authentication for the protected key), broadcasts via `eth_sendRawTransaction`, verifies the
  node-returned hash against the signed bytes, and records the submitted transaction in the shared
  activity database. It holds the same per-account/per-chain submission claim as a dapp send.
- Refactored the private broadcast step into a shared `submitRawTransaction` so dapp approvals and
  wallet-owned sends use one submission and hash-verification path.
- Added `TokenTransfer` (`rawUnits(fromDecimal:decimals:)` and ERC-20
  `transfer(address,uint256)` calldata, selector `0xa9059cbb`) and `Hex.quantity(_:)`. Native sends
  carry the amount as `value` with empty data; ERC-20 sends target the token contract with zero
  value. Amounts use exact decimal-string arithmetic and reject more precision than the asset
  supports instead of truncating.
- Wallet-owned sends use the reserved origin `wallet` and create no pending request, so they never
  enter the dapp approval queue; the activity detail renders that origin as `Wallet`.

### Why

- The token screen previously had no bottom action; Send is the first wallet-owned transaction entry
  point in the containing app and must reuse the existing canonical validation/resolution/signing/
  broadcast pipeline rather than reimplementing transaction handling.
- A floating glass pill matches the platform's current action treatment and keeps the token list
  legible; the flat per-chain picker avoids ambiguous grouped targets.

### Verification

- `swift format --in-place` and `swift format lint --strict` on the changed Swift files: passed.
- `swift test`: 401 Swift Testing tests in 44 suites and 14 XCTest cases passed. Nine new tests cover
  ERC-20 calldata/selector/amount conversion, canonical quantities, a native send (fee resolution,
  broadcast, activity recording, and no pending-queue entry), ERC-20 send calldata/destination
  recording, invalid-recipient rejection before RPC, an account without a key failing as notReady,
  and a structured broadcast error surfacing with no activity.
- `stupid-app build` passed and the preferred simulator reinstalled and launched.
- Simulator acceptance inspected the floating glass Send pill, the sheet's asset/amount/recipient
  sections, the flat per-chain asset picker (ETH, USDC, POL, HIGHER across networks with balances and
  a selection checkmark), the inline recipient blockie, and the watch-only notice. No funded
  key-backed account exists on the simulator, so no live send was executed.

### Limitations

- No network- or physical-device-verified broadcast was run from the app UI; the send path is proven
  hermetically with a real signer and a stubbed RPC, matching the existing transaction-submission
  test boundary.
- The recipient accepts only a `0x` address (no ENS), there is no native "Max" affordance, and Swap
  is not implemented.

## 2026-09-21 — Stationary, swipe-driven Send fade

### Summary

- Moved the visible Home Send action into the paging viewport's existing geometry overlay, so it
  stays at its resting bottom position while the portfolio slides. The token page retains a hidden
  layout copy to reserve the same action height, including Dynamic Type sizing.
- Reused the caret's actual scroll progress rather than publishing per-frame state into the holdings
  list. Per review, the fade uses a smoothstep curve over only the portfolio half of the transition:
  fully visible at the portfolio, fully invisible at the midpoint and throughout the balance half.
  Reversing the scroll reverses the same curve, and caret-driven paging uses the same geometry.
- Disabled hit testing and accessibility while the fade is zero. Preserved the original bottom
  spacing by accounting for the paging content's extension through the bottom safe area.

### Verification

- `swift format --in-place Sources/StupidWallet/ContentView.swift` and
  `swift format lint --strict Sources/StupidWallet/ContentView.swift`: passed.
- `stupid-app build`: passed with CLI 0.0.18 and the iOS 27 SDK, retaining iOS 17 deployment support.
- `stupid-app run --simulator --udid <preferred-simulator>`: reinstalled and launched successfully.
- `idb ui swipe 200 165 200 790 --duration 5 --udid <preferred-simulator>` with concurrent
  `idb ui describe-all --udid <preferred-simulator> --json` and `xcrun simctl io <preferred-simulator>
  screenshot <ignored-output>` captures: the Send frame stayed at the original resting position
  during the swipe, successive images showed the eased fade, and the action disappeared from the
  accessibility tree after crossing the midpoint. The balance endpoint has no Send action.
- Simulator accessibility navigation confirmed caret-driven return to the portfolio restores one
  Send action, tapping it opens the existing send sheet, and Cancel returns to the portfolio.
- `git diff --check`: passed. Physical-device visual acceptance was not run.

## 2026-09-21 — Searchable send assets and six-significant-figure balances

### Summary

- Send's asset picker now has a native top search field. Filtering matches token symbol, network,
  or contract address case-insensitively, trims query whitespace, preserves the existing asset order
  and selection, and shows the native no-results state for an unmatched query. Clearing search
  restores the full list.
- Picker rows and the shared selected-asset row display balances rounded half-up to at most six
  significant figures. The formatter works on exact decimal strings, preserving tiny non-zero
  balances and supporting full-width token quantities without floating point or scientific notation.
  Entered transaction amounts and raw balance validation retain their existing precision.
- Updated the handover's Home-only USD-display wording to distinguish Send's token balances, and
  recorded an on-screen-keyboard workaround for the known Xcode 27 IDB text-input failure.

### Verification

- `swift format --in-place` and `swift format lint --strict` on `SendView.swift`, `DecimalValue.swift`,
  and `DecimalValueTests.swift`: passed.
- `swift test --filter 'DecimalValueTests|display'`: seven tests passed, including rounding carries,
  leading zeros, one-wei precision, six-digit rounding, full-width uint256 values, and invalid input.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed; the app
  was reinstalled and launched.
- Simulator inspection confirmed six-significant-figure picker balances and the search field at the
  top. A mixed-case symbol query returned only matching token rows; a network query returned that
  network's assets; an unmatched query showed No Results; clearing restored the list. IDB's bulk
  text command returned success without inserting text, so these checks used actual on-screen
  keyboard taps and verified the field's accessibility value before evaluating the results.
- `git diff --check`: passed. Physical-device visual acceptance was not run.

## 2026-09-21 — Two-line, USD-valued send asset rows

### Summary

- Updated the shared picker/selected-asset row to show the symbol on its first line and
  `network • amount symbol` on its second line, with the holding's USD value aligned right on that
  same second line. Token icons, selection checkmarks, search, and six-significant-figure token
  amounts remain part of the row.
- Reused `PortfolioHolding.valueDisplay` for full grouped USD values rounded to at most two decimal
  places, with `—` for an unpriced holding. Inspection confirmed the source `portfolioHoldings`
  collection already sorts by exact USD value descending with unpriced holdings last; the picker
  preserves that order rather than introducing a second sort or price fetch.

### Verification

- `swift format --in-place Sources/StupidWallet/SendView.swift` and
  `swift format lint --strict Sources/StupidWallet/SendView.swift`: passed.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed; reinstalled
  and launched the app.
- Simulator accessibility navigation inspected the selected-asset row and picker. A screenshot
  confirmed the two-line layout, inline network/amount/symbol, trailing full USD values, and retained
  search field. Parsing the ten exposed row values from `idb ui describe-all --udid
  <preferred-simulator> --json` with Python `Decimal` confirmed descending USD-value order.
- `git diff --check`: passed. Physical-device visual acceptance was not run.

## 2026-09-21 — Vertically centered send asset values

### Summary

- Moved the USD value out of the second-line text stack and into the shared asset row's centered
  horizontal layout. It now sits vertically centered on the right of the symbol and
  `network • amount symbol` block in both the picker and selected-asset row.

### Verification

- `swift format --in-place Sources/StupidWallet/SendView.swift` and
  `swift format lint --strict Sources/StupidWallet/SendView.swift`: passed.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed; reinstalled
  and launched the app. Simulator screenshots confirmed centered values in both asset surfaces.
- `git diff --check`: passed.

## 2026-09-21 — Return from the asset picker on selection

### Summary

- Removed the asset picker's selected-state checkmark. Tapping any asset updates the selection and
  dismisses the pushed picker back to the Send form, including when choosing the same asset again.
  The containing Send sheet stays open for entering the amount and recipient.

### Verification

- `swift format --in-place Sources/StupidWallet/SendView.swift` and
  `swift format lint --strict Sources/StupidWallet/SendView.swift`: passed.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed; reinstalled
  and launched the app.
- Simulator screenshot confirmed the checkmark is absent. Accessibility-driven taps verified that
  choosing a different token returns to the Send form with that token selected and its amount and
  recipient fields available; reopening and choosing the same token also closes the picker.
- `git diff --check`: passed.

## 2026-09-21 — Match Available balance typography

- Changed the Send form's Available balance from footnote to subheadline, matching the selected
  asset's secondary detail text and retaining the secondary foreground color.
- `swift format --in-place Sources/StupidWallet/SendView.swift`,
  `swift format lint --strict Sources/StupidWallet/SendView.swift`, and `stupid-app build`: passed.
- `stupid-app run --simulator --udid <preferred-simulator>`: reinstalled and launched; reopened the
  Send form through accessibility navigation.
- `git diff --check`: passed.

## 2026-09-21 — Consistent send balance precision and watch-only typography

- Unified the Available balance and asset-row balance on the existing six-significant-figure
  formatter. Changed the watch-only note to secondary subheadline typography.
- `swift format --in-place Sources/StupidWallet/SendView.swift`,
  `swift format lint --strict Sources/StupidWallet/SendView.swift`, and `stupid-app build`: passed.
- `stupid-app run --simulator --udid <preferred-simulator>`: reinstalled and launched. Accessibility
  inspection of the Send form confirmed the Available amount exactly matches the selected asset's
  formatted balance and the watch-only note remains present.
- `git diff --check`: passed.

## 2026-09-21 — Grouped send recipients, clear control, and ENS resolution

### Summary

- Send's To row now pushes a recipient picker containing every active registered account grouped
  by wallet, including the sender and watch-only accounts. Choosing an account immediately returns
  to Send without changing Home. Back retains the previous selection. Rows reuse the squircle
  blockie, label, and native long-press full-address Copy control; `CopyableText` gained configurable
  text style and alignment for the secondary address line.
- Replaced the initially tried standalone Paste action with the normal text-field Paste menu. Added
  the requested trailing clear control, which empties input and retains keyboard focus. Direct
  non-zero 20-byte addresses are checksummed and explicitly selected through Use address.
- Added forward ENS resolution to the same field. A 350 ms cancellable debounce binds results to
  input and the selected asset's chain. The normalized name and resolved address appear before
  selection and remain together on Send. Cross-network asset changes clear an ENS recipient, and
  the send guard separately checks its chain/address binding. Account and direct-address selection
  remove ENS metadata. Names/results are transient UI state, not persisted wallet registrations.
- Copied the required normalization sources and Unicode tables into `Sources/ENSNormalize`, as
  requested, rather than relying on an ignored third-party checkout. Source: MIT-licensed
  `adraffy/ENSNormalize.swift` v1.0.1, commit `d848cc56f5ba8a9cb60dc26b61c96ca51509ef52`, Unicode
  17.0.0. Retained the full license and added provenance to `THIRD_PARTY_NOTICES.md`. String
  convenience extensions, the upstream package, and its build/test tooling are not runtime inputs.
- Normalization algorithms retain upstream behavior. The only functional adaptation replaces
  `Bundle.module` reads with embedded, byte-identical tables. The reproducible
  `scripts/embed-ens-normalization-data.py` generator records both SHA-256 digests. This avoids
  external SwiftPM product/resource-bundle limitations found in the current stupid-app planner.
  Standard Swift formatting applies; a folder-local rule preserves upstream identifier spelling.
- The project-owned resolver reuses the shared RPC resolver/client, Keccak and EIP-55. It validates
  the Ethereum-mainnet RPC chain, uses the current ENS Universal Resolver, requests Ethereum coin
  type 60 or the asset chain's ENSIP-11 coin type, and rejects absent, zero or malformed addresses.
  There is no client-side fallback from a chain-specific address to an Ethereum address.
- CCIP Read verifies the requesting sender, supports advertised HTTPS GET/POST gateways with
  HTTPS-only redirects, and returns each reply to the original contract callback before decoding
  an address. Four callback rounds, eight URLs per round, bounded ABI offsets, 10-second gateway
  request timeouts and a 1 MiB streamed-response bound limit malformed or excessive lookups.
  Gateway sessions omit cookies, stored credentials and persistent cache.
- Added the source target to SwiftPM and a static normalization framework to the existing Mac
  compatibility project. Regenerated its source membership. Recorded existing product names and
  Face ID descriptions in the XcodeGen spec so regeneration preserves those values.

### Verification

- `swift format --in-place` and `swift format lint --strict` passed for changed project Swift files;
  `swift format lint --strict --recursive Sources/ENSNormalize` passed with the upstream naming rule.
  Regenerating embedded tables produces identical source; both binary tables match pinned upstream.
- `swift test`: 415 Swift Testing tests reported passing (one opt-in live test skipped), plus 14
  XCTest cases. Twelve focused resolver tests cover normalization/confusables, independent viem
  calldata/namehash/DNS vectors, mainnet override routing, chain-specific records, wrong-network
  refusal, zero/malformed records, CCIP sender/callback authority, GET/POST and gateway progression,
  response/offset/recursion bounds, and cancellation before RPC.
- `swift test --package-path .build/ens-normalize-upstream`: all six upstream conformance tests
  passed. The first local calldata assertion contained an incorrectly transcribed zero-padding
  word; re-extracting the exact viem 2.55.19 vector corrected the test, with implementation output
  already matching viem.
- `ENS_LIVE_TESTS=1 swift test --filter 'ENSResolverTests|ENSLiveTests'`: all 13 tests passed, including
  four public live fixtures for ordinary records, CCIP offchain records, Base-specific records and
  DNS-backed names. Expected results were independently cross-checked with viem 2.55.19. Ordinary
  package tests do not make those network calls.
- `stupid-app doctor`: zero failures/warnings. `stupid-app build` and
  `stupid-app run --simulator --udid <preferred-simulator>` passed with CLI 0.0.18 / Swift 6.4 / iOS
  SDK 27, retaining iOS 17 deployment support; the app and extension were reinstalled and launched.
- `xcodegen generate --spec Mac/project.yml` and `xcodebuild -project
  Mac/StupidWalletMac.xcodeproj -scheme StupidWallet -destination 'platform=macOS,arch=arm64'
  -derivedDataPath .build/ens-mac-check CODE_SIGNING_ALLOWED=NO build 2>&1 | xcpretty`: passed as an
  unsigned compatibility-build check. Existing orientation/launch-configuration warnings remain;
  this does not establish a signed Mac install or release.
- Simulator acceptance verified grouped account selection, watch-only recipient selection, full
  address Copy, standard Paste, invalid direct input rejection and Back preserving the recipient.
  The final build visibly resolved the public offchain fixture on Ethereum and the chain-specific
  fixture on Base; selecting the Ethereum result returned to Send with its name/address, and
  switching to a Base asset cleared that selection. Clearing the Base result removed the result
  and clear control while keeping the keyboard focused. A screenshot confirmed the compact native
  field/result layout and middle-truncated checksummed address.
- `git diff --check`: passed.

### Limitations

- Physical-device ENS UI acceptance and an app-initiated live send were not run. Verification used
  read-only public resolution fixtures and the simulator's watch-only sender state.
- Reverse-name/account avatar display, native Max and Swap remain deferred. ENS entry requires a
  dotted name, at most 1,024 input/DNS bytes, and labels of at most 255 UTF-8 bytes.

## 2026-09-21 — Quiet recipient validation

- Removed inline invalid-address and ENS lookup-error text from the recipient picker, as requested.
  Input now communicates its state through the pending lookup indicator or a selectable address.
  An unsuccessful lookup records completion without an address so its loading indicator stops.
- Removed the unused UI error-message state; canonical validation and current-query matching still
  gate recipient selection.
- `swift format --in-place Sources/StupidWallet/SendView.swift`,
  `swift format lint --strict Sources/StupidWallet/SendView.swift`, and `stupid-app build`: passed.
- `stupid-app run --simulator --udid <preferred-simulator>`: reinstalled and launched. Accessibility
  inspection verified that both invalid plain input and a malformed dotted ENS name show no error
  text or selectable address, and the failed ENS lookup stops its loading indicator.
- `git diff --check`: passed.

## 2026-09-21 — Send percentages, fee-reserved native maximum, and portfolio swipe actions

### Summary

- Corrected the Amount form row's separator alignment. SwiftUI was deriving its leading separator
  position from the trailing currency label beside the expanding field. Explicit leading separator
  guides on the input and adjacent information row restore the full inset-width line.
- Added equal-width 25%, 50%, 75% and 100% buttons beneath Available. Percentages use exact raw
  holdings, floor to whole base units, and fill the editable field at full asset precision rather
  than using the six-significant-figure balance preview. ERC-20 100% uses the complete token balance.
- The owner selected fee reservation for native-currency 100%. Added the read-only shared-core
  `NativeSendMaximum` preview, using the normal RPC resolver and user overrides. It validates the
  network, caps the balance at the smaller displayed or pending balance, probes gas, and refines the
  candidate value at most four times while reserving twice the estimated total fee. A recipient is
  required because the destination can affect gas consumption. No key, signature or broadcast is
  involved in calculating the shortcut.
- Fee research confirmed OP Stack execution gas excludes its L1 data and operator fees. The preview
  detects code at the standard GasPriceOracle predeploy and includes `getL1FeeUpperBound(512)` plus
  `getOperatorFee(gas)`. The 512-byte upper bound covers the empty-data legacy native transfer and
  full-width quantity/signature encoding. Oracle failures do not silently become zero fees. Current
  behavior was checked against Optimism's transaction-fee documentation and viem 2.55.19's OP Stack
  fee actions; the two oracle calldata vectors match viem independently.
- Native 100% shows a loading indicator and blocks submission while calculating. Request identity,
  account, chain/asset, recipient and prior input bind its result. Other percentages, manual edits,
  selection/balance changes and view lifetime cancel or invalidate old work. A completed native
  maximum clears when its recipient, asset or balance changes. The actual send pipeline retains the
  displayed amount and resolves fees again normally; it does not silently change the send value.
- Added native trailing swipe-to-Send actions to portfolio groups and their expanded network rows.
  Single-network assets and expanded rows open Send with the exact asset ID prefilled. Per the
  owner's choice, a multi-network group opens directly to the asset search with its token symbol
  entered; selecting a concrete holding returns to the Send form. The floating Send action still
  opens the ordinary form. Home-account changes dismiss the presentation.
- Updated the maintained handover and debugging skill, and regenerated the tracked Mac project's
  source membership for the new shared-core file.

### Verification

- `swift format --in-place` and `swift format lint --strict` passed for `SendView.swift`,
  `ContentView.swift`, `TokenTransfer.swift`, `NativeSendMaximum.swift`, `TokenTransferTests.swift`,
  `SendTransactionTests.swift`, and `NativeSendMaximumLiveTests.swift`.
- `swift test --filter 'TokenTransferTests|SendTransactionTests'`: the initial 15 tests passed.
  Expanded verification with `SEND_MAXIMUM_LIVE_TESTS=1 swift test --filter
  'NativeSendMaximumLiveTests|TokenTransferTests|SendTransactionTests'` passed all 17 tests, including
  four live network cases. Coverage includes full-width uint256 percentages, one-base-unit rounding,
  exact 100%, pending/displayed balance caps, fee reserves, OP oracle ABI and failures, gas-dependent
  refinement, wrong-chain/insufficient-balance rejection, cancellation and bounded convergence.
- Live tests used only read-only public fixtures on Ethereum, Base, Optimism and Arbitrum. Each
  network returned a positive fee-reserved maximum and accepted that value in a separate gas
  simulation. These tests are opt-in; ordinary package tests do not call live RPCs.
- Simulator screenshots confirmed the repaired full-width inset separator, percentage controls,
  full-precision amount, and native asset search prefilled with the group symbol. Accessibility
  interactions verified all four ERC-20 percentages against the full balance with exact decimal
  arithmetic, direct single-network and expanded-network prefilling, grouped-symbol routing,
  successful native 100% on Base, and a smaller amount than the full holding after fee reservation.
  Choosing 25% during an in-flight 100% estimate retained 25% after the old request would have finished.
- `xcodegen generate --spec Mac/project.yml` and `git diff --check`: passed.

- `stupid-app doctor`: zero failures/warnings. `stupid-app build` and
  `stupid-app run --simulator --udid <preferred-simulator>` passed, including the final
  balance-change invalidation guard; the current app and extension were reinstalled and launched.

### Limitations

- The conservative reserve is an estimate, not a guaranteed exact sweep. Fee changes after preview,
  contracts that reject the probe value, and custom fee schemes can require a manual amount or a
  refreshed estimate. Failed estimates leave the existing amount available to edit.
- No transaction was signed or sent, and no physical-device visual acceptance was run. Simulator
  verification retained a watch-only sender, with submission disabled.

## 2026-09-21 — Max label, inline ENS progress, and watch-only footer

- Renamed the 100% amount shortcut to Max in its visible/accessibility labels and related recipient
  guidance. It retains full-token selection and fee-reserved native maximum behavior.
- Moved ENS lookup progress into the address field row, immediately before the clear control, using
  a small native spinner. The target network remains in its accessibility label. The picker no
  longer adds a separate progress row while resolving.
- Moved the watch-only note into the Send button section's footer, directly below the disabled
  button, retaining secondary subheadline typography.
- Updated the handover's current Send UI description.
- `swift format --in-place Sources/StupidWallet/SendView.swift
  Sources/StupidWalletCore/NativeSendMaximum.swift`, `swift format lint --strict` on those files,
  and `git diff --check`: passed.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>` passed after
  the final footer change. Simulator accessibility assertions and a screenshot confirmed Max and
  the watch-only footer below the disabled Send button. A fresh live ENS spinner observation was
  blocked by simulator text/clipboard injection returning success without populating the field;
  the inline layout compiled successfully, and resolver behavior was not changed.

## 2026-09-21 — Simulator recipient Paste investigation

- Reproduced the missing Paste menu in the iOS simulator. The address input remains a standard
  SwiftUI TextField with no paste interception. Xcode 27's `simctl pbcopy` returned success but
  `simctl pbpaste` was empty; `xcrun devicectl device pasteboard info --device <preferred-simulator>`
  independently confirmed zero clipboard items. The native edit menu therefore offered only AutoFill.
- Writing a public ENS fixture with `printf %s '<public-test-name>' | xcrun devicectl device
  pasteboard copy --device <preferred-simulator>` created one text item. Long-press then offered
  Paste, and selecting it filled the existing address field correctly without an app change.
- Accessibility frames confirmed the pending spinner is inline with the field; the live fixture
  subsequently resolved to a selectable ENS result and the spinner disappeared. This closes the
  inline-spinner observation gap recorded in the preceding entry.
- Added the supported clipboard commands and failure signature to the repository debugging skill.
- `stupid-app doctor`: zero failures and warnings. `git diff --check`: passed.
- Restarting Device Hub shut down the simulator; `stupid-app run --simulator --udid
  <preferred-simulator>` booted it, reinstalled, and launched successfully with wallet state retained.
  The legacy clipboard roundtrip still failed after reboot, while `devicectl device pasteboard
  transfer to --device <preferred-simulator>` successfully transferred the host clipboard.
- Started a temporary one-hour local clipboard sync with `xcrun devicectl device pasteboard
  sync-with-host --device <preferred-simulator> --session-timeout 3600 --timeout 3660 --quiet`.
  A new public host fixture automatically reached the simulator; the original host clipboard was
  restored and its synchronized equality verified in memory without logging contents. No app-code
  change was required. The temporary sync expires; it is not a persistent system configuration.

## 2026-09-21 — Recipient-first Send form

- Moved the To section to the top of Send. The form now reads To → Asset → Amount → Send, with
  the existing watch-only footer beneath the submit button.
- Updated the handover's form-order description.
- `swift format --in-place Sources/StupidWallet/SendView.swift`,
  `swift format lint --strict Sources/StupidWallet/SendView.swift`, and `git diff --check`: passed.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>`: passed.
  Accessibility frame assertions confirmed To → Asset → Amount → Send in the reinstalled app.

## 2026-09-21 — Synced USD and token amount inputs

### Changes

- Replaced 25%, 50%, and 75% with an editable USD row beneath the token amount. Kept Max, as requested,
  inline immediately to the left of the token symbol. Available remains below both amount inputs.
- Added the shared-core `SendAmountInput` value type for exact bidirectional editing. USD input divides
  by the selected holding's portfolio price and floors to token base units; token input updates the
  USD display rounded to cents without grouping. Edits preserve the active field's trailing decimal
  separator and zeros. Display rounding does not feed back into the token amount.
- Missing, zero or invalid prices disable USD input with a Price unavailable placeholder. Passive
  price refreshes update only the USD display, preserving the exact token amount. Both inputs accept
  the locale decimal separator and pasted dot decimals. Empty/invalid edits clear the counterpart;
  unsupported token precision, oversized input and uint256 overflow cannot retain a stale sendable
  amount. Asset changes reset both fields.
- Max retains full ERC-20 balance selection and the existing native gas reserve. Editing either
  field immediately invalidates an in-flight Max request, including edits that produce the same
  rounded token quantity. Completed native Max and manual token entry both refresh the USD display.
- Text-field bindings ignore unchanged values so focus/selection updates do not trigger a reverse
  conversion, rewrite the other field's entered formatting, or cancel Max unnecessarily.
- Removed the now-unused percentage calculation API and its shortcut-specific tests. Regenerated
  the existing Mac project's source membership and updated the handover and debugging guidance.

### Verification

- `swift format --in-place` and `swift format lint --strict` passed for `SendView.swift`,
  `SendAmountInput.swift`, `TokenTransfer.swift`, `SendAmountInputTests.swift`, and
  `TokenTransferTests.swift`.
- `swift test --filter 'SendAmountInputTests|TokenTransferTests|SendTransactionTests'`: all 22 tests
  passed. New coverage includes both conversion directions, base-unit flooring, typed-text
  preservation, price changes, clearing and malformed edits, missing prices, locale separators,
  sub-cent token precision, full-width Max amounts and overflow rejection.
- `stupid-app build` and `xcodegen generate --spec Mac/project.yml`: passed.
- The final `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>` passed
  after the unchanged-binding guard. Simulator native Paste and accessibility assertions verified
  USD-to-token conversion, token-to-USD conversion, preserving input values while changing focus,
  asset changes clearing both fields, ERC-20 Max populating both fields, and Max's inline position
  immediately left of the symbol. Screenshots confirmed the two input rows, inset-width separators,
  Available row and retained watch-only footer. The simulator's comma decimal separator was handled
  correctly; an initial Python verification expected dot-only decimals and was corrected.
- `git diff --check`: passed. No transaction was signed or broadcast during verification.

### Limitations

- USD conversion uses the portfolio's indicative price, not an exchange quote or a fee-inclusive
  total. Tiny token amounts can display zero cents while retaining non-zero exact base units.

## 2026-09-21 — Amount clear controls and focus-aware Available balance

- Added native inline clear controls to both nonempty amount inputs. Clearing either field uses the
  existing synchronized edit path to empty both values and cancel an in-flight Max estimate, then
  retains focus in the cleared field. The token clear control sits before Max, preserving Max's
  position immediately left of the token symbol.
- Bound both inputs to one typed focus state. Available defaults to the six-significant-figure token
  balance, switches to the portfolio's USD value when USD is selected, and switches back when the
  token input is selected. It retains the last selected unit after focus leaves the amount inputs and
  resets to tokens on an asset change. Missing dollar values display unavailable rather than zero.
- Updated the handover's current input and balance behavior. `SendAmountInput.Unit` now conforms to
  Hashable for SwiftUI focus binding.
- `swift format --in-place Sources/StupidWallet/SendView.swift
  Sources/StupidWalletCore/SendAmountInput.swift` and `swift format lint --strict` on those files:
  passed.
- `swift test --filter SendAmountInputTests`: all seven tests passed, including clearing either
  input and invalid-value handling. `stupid-app build` and
  `stupid-app run --simulator --udid <preferred-simulator>` passed; the current app was reinstalled
  and launched.
- Simulator accessibility assertions verified the initial token Available value, immediate
  token/USD switching on focus, hidden clear controls for empty fields, both controls appearing for
  synced amounts, and each clear button emptying both fields while retaining the corresponding
  Available unit. A screenshot confirmed the inline controls and dollar Available layout, with Max
  still immediately left of the symbol. No transaction was signed or broadcast.
- `git diff --check`: passed.

## 2026-09-21 — Empty portfolio state

### Summary

- Added a native empty state to the home portfolio for a wallet with no holdings: a `No tokens`
  title with guidance to track an ERC-20 in Settings → Tokens and to include networks for native
  balances. It renders inside the holdings list so pull-to-refresh, the total header, the page caret
  and the floating Send action keep working.
- The header total now reads `$0.00` for a settled empty portfolio rather than `—`/`Unavailable`,
  which read like a failed refresh beside `No tokens`. An unpriceable or genuinely unavailable total
  is unchanged, and the portfolio's failure semantics were not modified.
- The empty state is shown only when the portfolio has no groups, no refresh is in flight and the
  last refresh reported no error, so a cold launch or a failed refresh cannot claim an empty wallet.
- Updated the handover and the repository debugging guidance.

### Verification

- `swift format --in-place` and `swift format lint --strict` on the changed files: passed.
- Before this feature, the merged Send/ENS work was rebased onto `main` (which had already changed
  USD rendering to exactly two decimals). Two `SendAmountInput` expectations were aligned with the
  merged two-decimal display. `swift test`: 429 Swift Testing tests in 48 suites and 14 XCTest cases
  passed.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>` passed; the app
  was reinstalled and launched.
- Simulator acceptance used a zero-balance watch-only account as the home account: the portfolio
  showed `$0.00`, the `No tokens` empty state and its guidance, with no `Unavailable` text and the
  Send action still present. Switching to a funded watch-only account showed its real total and
  holding rows with no empty state. Screenshots confirmed both layouts.
- The in-flight-refresh and failed-refresh variants of the gate were not directly observed; local
  refreshes complete too quickly to catch reliably through the accessibility tree. Those semantics
  are enforced by the predicate and by the existing model tests that keep cold failures unavailable
  rather than zero.

### Limitations

- The empty state distinguishes "settled and empty" from "not loaded or failed" using the model's
  refresh and error state rather than an explicit loaded flag, which the balance model does not
  expose.
- No physical-device acceptance was run for this change.

## 2026-09-21 — Internal TestFlight build 1.0.0 (111)

### Summary

- Merged the Send-flow work into `main` and released it to internal TestFlight as 1.0.0 (111): ENS
  recipient resolution with vendored ENSIP-15 normalization, the recipient-first Send form with
  synced USD and token amounts, the fee-reserved native Max, the empty portfolio state, and
  portfolio swipe-to-Send.
- `stupid-app release new-build` selected unused build 111 and `release bump --build-number 111`
  synchronized the containing app and Safari extension.
- Set the What to Test note to: "ENS recipient names, synced USD/token amounts, and swipe-to-Send".
- The feature commits were rebased onto the preceding `main` and fast-forwarded, keeping a linear
  history. The Send amount tests were aligned with the already-merged exactly-two-decimal USD
  display.

### Verification

- `stupid-app release preflight`: READY, both Apple bundles 1.0.0 (111).
- `stupid-app doctor`: zero failures and warnings with CLI 0.0.18 / Swift 6.4 / Xcode 27 / iOS SDK 27.
- `swift test`: 429 Swift Testing tests in 48 suites and 14 XCTest cases passed on the released tree.
- `stupid-app release archive`: IPA SHA-256
  `b0f8a99b0467b7109fe08e7799d7cb297851016269b626118759517290123520`. The packaged app and Safari
  extension both report 1.0.0 (111) with `DTXcode` 2700, `DTXcodeBuild` 27A266a, `DTSDKName`
  iphoneos27.0, and `DTSDKBuild`/`DTPlatformBuild` 24A430; the packaged extension manifest is 0.1.57.
- `stupid-app release upload --wait`: upload COMPLETE, processing `VALID`, internal `IN_BETA_TESTING`.
  `release status --live` reports the same live state; external beta is `READY_FOR_BETA_SUBMISSION`
  and no external submission was made.

### Follow-Up

- External TestFlight distribution of this build has not been requested.
- Physical-device acceptance of the Send form and the portfolio empty state was not run; simulator
  verification covered both.

## 2026-09-21 — Zero balances stay visible for tracked tokens

### Summary

- A tracked ERC-20 no longer disappears from the home portfolio when its balance reaches zero. A
  zero holding reports an exact `0` value, so it shows `$0.00` even without a catalog price, and it
  carries no 24-hour change because a zero position has nothing to change. Zero native balances are
  still omitted, and a tracked token whose balance has never been read successfully still has no row.
- The Send asset picker keeps one rule with the portfolio: it offers the same per-chain holdings, so a
  zero-balance tracked token can be selected (with `Available 0`) instead of leaving portfolio
  swipe-to-Send actions pointing at an asset the picker omits.
- Because tracked tokens now stay visible, the `No tokens` empty state is reached only when nothing is
  tracked and no included native currency is non-zero. Its copy is unchanged and still correct.
- Updated the handover to describe the new holding rule in the tracked-token, portfolio and Send
  sections.

### Verification

- `swift format --in-place` and `swift format lint --strict` on the changed files: passed.
- `swift test --filter 'PortfolioSWRTests|PortfolioTests|TokenBalanceTests'`: 38 tests passed. The
  previous "zero balances remove holdings" regression now pins the new behavior: after a successful
  zero read the holding, group, `$0.00` value and total survive a relaunch while the zero native
  balance is still removed.
- `swift test`: 429 Swift Testing tests in 48 suites and 14 XCTest cases passed.
- `stupid-app build` and `stupid-app run --simulator --udid <preferred-simulator>` passed; the app was
  reinstalled and launched. On the zero-balance watch-only account the portfolio now shows its tracked
  `USDC` (4 networks) and `HIGHER` holdings at `$0.00` with no change line and a `$0.00` total,
  replacing the previous `No tokens` state. A funded watch-only account still shows its four priced
  holdings, icons, signed changes and real total. Screenshots confirmed both.
- The Send asset picker derives from the same holding set, so it now lists zero-balance tracked tokens
  with `Available 0`; any positive amount stays unsendable. Portfolio swipe-to-Send therefore still
  opens an asset the picker contains.

### Limitations

- Physical-device acceptance was not run; simulator verification covered the zero-balance portfolio
  and the Send picker. The internal TestFlight build 111 predates this change.

## 2026-09-21 — Internal TestFlight build 1.0.0 (112)

### Summary

- Released the zero-balance visibility change for tracked tokens to internal TestFlight as 1.0.0
  (112). A tracked ERC-20 now keeps its portfolio row at `$0.00` instead of disappearing, and a zero
  native balance is still omitted.
- `stupid-app release new-build` selected unused build 112 and `release bump --build-number 112`
  synchronized the containing app and Safari extension. Build 111 remains the preceding internal
  build.
- Set the What to Test note to: "Tracked tokens stay visible at zero balance; empty portfolio state".

### Verification

- `swift test`: 429 Swift Testing tests in 48 suites and 14 XCTest cases passed on the released tree.
- `stupid-app release preflight`: READY, both Apple bundles 1.0.0 (112); `stupid-app doctor`: zero
  failures and warnings with CLI 0.0.18 / Swift 6.4 / Xcode 27 / iOS SDK 27.
- `stupid-app release archive`: IPA SHA-256
  `6dec4022da784717c3e2a186e6340d1ce7ad20666601c3e363078ccfe3935d29`. The packaged app and Safari
  extension both report 1.0.0 (112) with `DTXcode` 2700, `DTXcodeBuild` 27A266a, `DTSDKName`
  iphoneos27.0, and `DTSDKBuild`/`DTPlatformBuild` 24A430; the packaged extension manifest is 0.1.57.
- `stupid-app release upload --wait`: upload COMPLETE, processing `VALID`, internal `IN_BETA_TESTING`.
  `release status --live` reports the same live state; external beta is `READY_FOR_BETA_SUBMISSION`
  and no external submission was made.

### Follow-Up

- External TestFlight distribution of this build has not been requested.
- Physical-device acceptance of the zero-balance portfolio was not run; the simulator covered the
  zero-balance and funded accounts.

## 2026-11-01 — App Store listing preparation and review-surface fixes

### Summary

- Prepared the first App Store version (1.0) listing: `docs/app-store-copy.md` holds the subtitle,
  promotional text, description, keywords and URLs. The listing text, subtitle, privacy policy and
  support URLs, Finance/Utilities categories and the content-rights declaration were set through the
  App Store Connect API. Seven captioned 6.9-inch screenshots (1320×2868) were uploaded to the
  `APP_IPHONE_67` set.
- Screenshots use fake data without app changes. `scripts/app-store/mock-rpc.mjs` is a loopback
  JSON-RPC proxy that returns fixture native and ERC-20 balances, a fixed gas estimate, and
  synthetic `eth_simulateV1` results for ERC-20 transfers and Aave V3 supplies; every other call is
  forwarded to the default RPC, so catalog prices stay live. A temporary simulator's
  `rpc-overrides.json` points each default chain at it (loopback HTTP is the existing
  development-only override path). `scripts/app-store/demo-dapp.html` is a local page that issues
  connect, SIWE-style `personal_sign`, ERC-20 transfer and Aave supply requests.
  `scripts/app-store/caption.py` composes captions inside the native canvas.
- Fixed two review-surface issues found while capturing:
  - ERC-7730 fields with `"visible": "never"` were rendered (for example Aave's referral code).
    The descriptor parser now omits them; raw calldata is still shown as the fallback.
  - Cheap L2 fees displayed as `~0.000000 ETH`. Network fees now use six decimals, extended to two
    significant digits when a nonzero fee would truncate to zero (for example `~0.00000039 ETH`).

### Verification

- `swift test --filter ClearSigningTests`: the new `testParseOmitsFieldsNeverVisible` failed before
  the fix and passes after it. The new `networkFeeFormatting` test covers Base-sized, mainnet-sized,
  one-wei and zero fees; the existing `~0.000021 ETH` submission test is unchanged.
- `swift test`: 441 tests; all pass except three `ApprovalTests` expired-request cases that also fail
  on the unmodified tree. They construct `WalletService` without a test connection-state directory,
  so the default App Group container is unavailable under `swift test` and
  `ConnectionStateError.unavailable` replaces the expected `WalletError.expired`.
- `stupid-app build` and `stupid-app run --simulator` on a temporary simulator: an Aave V3 supply
  review on Base shows Intent, Amount to supply and Collateral recipient without the referral-code
  row, `~0.00000039 ETH` as the fee, and simulated `+1000 aBasUSDC` / `−1000 USDC` changes.

### Limitations And Follow-Up

- With the `en_ZA` region the Send form's USD field rendered `250,00` beside token amounts using a
  period; screenshots were captured with `en_US`. The mixed separators are not yet fixed.
- The Safari screenshots show `localhost` as the requesting site.
- Pricing, the App Privacy questionnaire (planned answer: data not collected), age rating and
  review information still need completion before Add for Review.

## 2026-11-01 — Build 1.0.0 (117) attached to App Store version 1.0

### Summary

- `stupid-app release new-build` selected unused build 117 and `release bump --build-number 117`
  synchronized the containing app and Safari extension. The build includes the clear-signing
  visibility and network-fee fixes, plus the shared `background.js`/manifest changes made for the
  Chrome 0.0.9 beta since build 116.
- Attached build 117 to App Store version 1.0. Set the age-rating questionnaire to no applicable
  content (App Store rating 4+).

### Verification

- `stupid-app release preflight`: READY, both Apple bundles 1.0.0 (117); `stupid-app doctor`: zero
  failures and warnings.
- `stupid-app release archive`: IPA SHA-256
  `89fb73b14d4c2fc8df0f34107c8fe1990f9d6415a249fdffe58c00c1cd6e70e3`; the post-sign verifier passed.
- `stupid-app release upload --wait`: processing `VALID`, internal `IN_BETA_TESTING`.
- App Store Connect read-back: build 117 attached; description, keywords, promotional text, support
  and marketing URLs, subtitle, privacy policy URL, Finance/Utilities categories and the
  content-rights declaration persisted; all seven screenshots are `COMPLETE`.

### Follow-Up

- Before Add for Review: set pricing (Free), publish the App Privacy responses, and complete App
  Review contact information and notes in the App Store Connect web UI.
- Physical-device acceptance of build 117 was not run.

## 2026-11-01 — EIP-1559 fee-cap headroom and retryable broadcast rejections

### Summary

- A `wallet_sendCalls` approval on Arbitrum Sepolia failed with `max fee per gas less than block base
  fee` (`maxFeePerGas` 20000000, base fee 20148000). The wallet set `maxFeePerGas` to
  `max(eth_gasPrice, eth_maxPriorityFeePerGas)`, and Arbitrum's `eth_gasPrice` equals the current base
  fee with a zero priority fee, so any base-fee rise before inclusion rejected the transaction.
- Added `FeeCap.maxFeePerGas`: twice the larger of gas price and priority fee. It is used for
  wallet-resolved fees in `eth_sendTransaction` (when the dapp omits `maxFeePerGas`),
  `wallet_sendCalls`, and the implementation-deployment and authorization transactions. Only the
  actual base fee plus priority fee is charged. Dapp-supplied fees and legacy `gasPrice` are
  unchanged; the popup's fee estimate still shows the expected cost rather than the cap. Batch gas
  limits already carried a 50% margin.
- Approvals no longer terminalize a request when the node answers `eth_sendRawTransaction` with a
  JSON-RPC error. The record stays `pending` at its reviewed revision, the popup shows the error and
  re-enables its buttons, and approving again re-resolves nonce, gas and fees under fresh
  authentication. Transport failures, invalid results and mismatched hashes remain terminal because
  the transaction may have been accepted and a retry with a re-resolved nonce could execute twice.
  Batch implementation-deployment failures remain terminal.
- User rejection is unchanged: after a node-rejected attempt the record is still `pending` at the
  same revision, so Reject persists `rejected` and the worker answers the page with `4001 User
  rejected`. A dismissed Face ID prompt still returns `4001` to the popup without signing or
  changing the record, so the user can retry or reject.

### Verification

- `swift test`: 449 tests; new/updated tests cover the doubled fee cap (including Arbitrum-style
  values), a node-rejected `eth_sendTransaction` that stays pending and succeeds on retry, a
  terminal broadcast transport failure, and a node-rejected `wallet_sendCalls` that succeeds on retry
  with re-fetched fees, and Face ID cancellation then Reject after a node-rejected attempt ending
  `rejected`. `node --test Tests/JavaScript/background.test.mjs`: 19 pass, including a pending
  status poll followed by `4001 User rejected` once rejected. Two expired-request tests in
  `ApprovalTests` fail identically on the
  unmodified previous commit (`ConnectionStateError.unavailable`) and are unrelated.

### Follow-Up

- Physical-device retry of the Arbitrum Sepolia flow on app.isometric.fi has not been run.

## 2026-11-01 — Anonymous usage metrics and error reporting

### Summary

- Instrumented the app, Safari extension and Chrome helper with stupid metrics
  (`metrics.stupidtech.net`). `WalletMetrics` in `StupidWalletCore` names every event: `transaction`
  (dapp and in-app sends, by kind, source, chain and outcome), `signature`, `request` (connect, chain),
  and `transaction_result` (confirmed, reverted, dropped, replaced) from activity refresh. Failures also
  record `<event>_failed` / `transaction_not_confirmed` issues with the error's type and case and, for
  JSON-RPC errors, its code. Dismissed authentication is the `cancelled` outcome, not an issue.
- Instrumentation wraps `WalletService.approve`, `reject` and `sendTransaction` rather than each call
  site, so Safari, Chrome and the app share one definition of an outcome. The record's kind and chain
  are read before approval because the approval path may rewrite the record.
- Added Settings → Share Usage Data. The opt-out lives in App Group `UserDefaults` because the
  package's own flag is per process (`UserDefaults.standard`); every process re-applies it on configure.
- Vendored the StupidMetrics Swift package v0.2.1 (`scripts/vendor-stupid-metrics.sh`, matching the
  stupid-app constraint on remote packages) and added it to `Package.swift`, `Mac/project.yml` and
  `THIRD_PARTY_NOTICES.md`. Registered the app with the metrics service.

### Decisions

- Props are limited to kinds, decimal chain IDs, outcomes, surfaces and JSON-RPC codes. Origins,
  addresses, hashes, amounts, payloads and node error messages are never sent.
- `rejected` includes extension-issued rejections for closed or navigated tabs, since
  `WalletService.reject` cannot tell them apart.
- The extension sends after each approve/reject response (after the popup has its answer) and the
  Chrome helper on disconnect, because neither receives UIKit lifecycle notifications.

### Verification

- `swift format --in-place` and `swift format lint --strict` on changed files: passed.
- `swift test`: 448 tests; new `WalletMetricsTests` cover event naming, props, outcomes and JSON-RPC
  code extraction. The two expired-request `ApprovalTests` failures (`ConnectionStateError.unavailable`)
  also fail on the unmodified previous commit.
- `stupid-app build`, and `stupid-app run --simulator` on the preferred simulator: installed and
  launched; Settings shows Share Usage Data enabled. After backgrounding, the metrics admin API reported
  one `session_start` from a `simulator` install on 1.0.0 (117).
- `xcodegen generate` and an unsigned simulator build of the `Mac/` project: succeeded.

### Limitations And Follow-Up

- Transaction and signature events were not exercised end to end; signing needs a key-backed account
  and, for the extension, a physical device. Extension and helper delivery is unverified.
- App Store privacy answers must add Diagnostics and Usage Data before submitting a build with metrics.
- The Chrome helper change ships only with the next notarized helper release.

## 2026-11-09 — StupidMetrics as a package dependency

### Changes

- `StupidMetrics` moved out of the private `stephancill/stupid-metrics` repository into its own public
  package, <https://github.com/stephancill/stupid-metrics-swift>, at `v0.2.1` with unchanged sources.
  The wallet now depends on it as a SwiftPM package (`from: "0.2.1"`, pinned in `Package.resolved`)
  instead of the vendored copy; `Vendor/StupidMetrics` and `scripts/vendor-stupid-metrics.sh` are gone.
- `Mac/project.yml` declares the same package (`packages:`) in place of the static-framework target
  built from the vendored sources; the project was regenerated with XcodeGen and its resolved file is
  tracked.

### Decisions

- Vendoring existed only because `stupid-app` couldn't build remote package products; 0.0.27 can, using
  the project's `Package.resolved` pins, so builds stay reproducible.
- The package is public so this public repository builds without access to the private service repo.

### Verification

- `stupid-app build`, `swift build --product StupidWalletChromeHost` (macOS) and the Mac project's
  `StupidWallet` scheme (generic iOS Simulator, signing off) succeed.
- `swift test --filter Metrics`: `WalletMetricsTests` pass.
- Regenerating the unchanged Mac project with the installed XcodeGen also rewrites `project.pbxproj`
  object ordering, so most of its diff is regeneration rather than the package change.

## 2026-11-11 — Chrome helper registration in other Chromium browsers

### Investigation

- An owner report of the pairing page doing nothing in the 0.0.9 beta traced to the extension being
  loaded in Helium, a Chromium-based browser. `install-release.command` writes the native messaging
  registration only to Google Chrome's `NativeMessagingHosts` directory. Helium reads its own
  directory, which still held an early transport-proof registration pointing at a build output that
  no longer exists, so the helper could not start.
- The installed helper (0.0.7) verified as signed and notarized. The helper performs no
  browser-identity check, so the same registration works for any Chromium browser that loads the
  fixed extension ID.

### Changes

- The local Helium registration was repointed at the installed helper as a workaround; no source or
  release change.
- `skills/stupid-wallet-debugging/SKILL.md` records the failure signature and check.

### Follow-up

- Proposed, not implemented: have the installer, `install-local.py` and the uninstall steps cover
  every installed Chromium-family browser from a known directory list, report which browsers were
  registered, and surface a specific error when the helper cannot be reached. Browsers other than
  Google Chrome would be documented as registered but untested.

## 2026-12-19 — Plain-text personal_sign messages

### Investigation

- Signing in to a public donation dapp failed after tapping Sign with "Invalid persisted request
  parameters". The dapp sends its Sign-In with Ethereum message to `personal_sign` as plain text, not
  hex. The approval summary fell back to showing the raw string, but the executor required hex, so
  `signableDigest` threw `badParams` and the approval catch mapped it to -32602 and failed the record.

### Changes

- `PersonalSignMessage` in `ApprovalExecutor.swift` defines how a `personal_sign` message param
  becomes bytes, matching MetaMask: a `0x`-prefixed string is hex and must be valid; any other string
  is its UTF-8 bytes. Signing, the approval summary and the Activity detail all use it, so the
  reviewed text is exactly what is signed.
- Unprefixed hex-looking text (for example `cafe`) is now text; previously the display decoded it as
  hex. No signing behaviour changed for `0x`-prefixed messages.

### Verification

- New `ApprovalTests`: EIP-191 digests for UTF-8 and hex messages match `cast hash-message`; a
  plain-text SIWE-style message prepares, displays unchanged and signs with the recovered signer equal
  to the account; malformed `0x` hex still fails with -32602.
- `swift test`: 452 tests; the only failures are the two expired-request tests and
  `ClearSigningTests.testOfflineRegistryServiceDecodesTransfer`, which fail identically on the previous
  commit. `node --test Tests/JavaScript/*.test.mjs`: 44 pass (after `bun install --frozen-lockfile`
  in `ChromeExtension/`).
- `stupid-app build` succeeded; reinstalled and launched on a simulator.

### Release

- Build 118 already existed in App Store Connect, so `release new-build` selected 119 and
  `release bump --build-number 119` synchronized both Apple bundles at 1.0.0 (119).
- `release preflight`: READY; `stupid-app doctor`: 0 failures, 0 warnings.
- `release archive`: IPA SHA-256 `cd72ff05bcf207b7b38621062bd10b7619c1e2752815431c4f528022dce73a06`.
- `release upload --wait`: processing `VALID`. `release external-beta` against the existing External
  group with a public What to Test note: beta review `APPROVED`; `release status --live` reports
  external `IN_BETA_TESTING`.

### Follow-up

- The approval catch still replaces every executor error with one generic message; logging the
  underlying error would have shortened this investigation.
- Physical-device acceptance of build 119 against the dapp was not run.

