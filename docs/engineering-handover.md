# Engineering Handover

## Document Purpose

This document is the maintained engineering source of truth for the Stupid Wallet
rebuild. Read it completely before planning or changing code. Update it whenever
implementation changes the scope, architecture, security model, supported RPC behavior,
compatibility, acceptance gates, known risks, or recommended next work.

Historical work belongs in `docs/implementation-notes.md`. This document describes the
project as it exists now and the decisions that constrain its next implementation steps;
it should not preserve obsolete plans.

## Current Status

The repository now contains the application plus a full prototype of the signing
confirmation stack (a prototype, not yet gate-proven):

- Product: `StupidWallet` (SwiftUI), deployment target iOS 17.0.

Multiple wallet groups and accounts are approved next-scope, and Gates A through H are complete. Gate
I is implemented hermetically and on the simulator: wallet-group/account labels are editable (with
focused fields resigned before Done publishes registry changes),
individual account-registration removal is recoverable, and the Accounts sheet remains open across
selection and returns from named additive group flows. Full account-deletion fault injection and
physical-device acceptance remain before Gate I is closed. The shared
plan now supports migration only from the old Dawn v1 application. Migration from the current
single-account rebuild (v2) is explicitly out of scope: its address registration, normalized grants,
singleton cache, and pending-request records receive no upgrade-preservation guarantee. Fail-closed
projection for downgrading a multi-account installation remains required and is not an upgrade input.
The Gate A implementation matches that scope: pre-registry identity resolution inspects only Dawn,
and authenticated Dawn key proof writes no rebuild registration artifact before registry adoption.
The outer adoption claim uses `NSFileCoordinator` on a stable App Group URL rather than retaining an
App Group advisory lock while either process may be suspended.

Chrome on macOS is implemented for owner-authorized local use with the existing iOS-on-Mac wallet.
The unpacked Chrome extension uses the shared provider, popup and `NativeWalletDispatcher`; the
provisioned `StupidWalletChromeHost.app` opens the existing App Group and explicit data-protection
keychain group. It requires a ready registry and never runs migration or creates wallet material.
Production app, Safari, App Group and keychain identities are unchanged. Google Chrome is the selected
acceptance browser; Arc's native-host launch remains unproven.

The local development installer uses an existing compatible macOS development profile and Apple
Development identity under the owner's direct-codesign exception. The release installer verifies
the Developer ID signature and Gatekeeper before installing the helper bundle and exact Chrome
user-level registration. Neither installer modifies wallet data, stupid-app source, or Apple account
resources.
`stupid-app` remains the iOS build authority (0.0.19 verified with Swift 6.4 / Xcode 27 / iOS SDK 27,
retaining the iOS 17 deployment target; 0.0.19 is required for the `deviceFamily: iphone` key the
project now declares). The owner authorized repository-local Chrome
beta packaging and GitHub prerelease distribution without modifying stupid-app. The helper has an
approved Developer ID Application certificate and MAC_APP_DIRECT profile for the existing helper
bundle identity and shared stores. Optimized arm64 helper 0.0.7 is signed with hardened runtime and
secure timestamp; Apple accepted notarization and the stapled app passes Gatekeeper. Chrome 0.0.9 is
packaged as a fixed-ID unpacked ZIP. Its helper was installed from the finalized release archive;
installed version, exact native-host registration, codesign and Gatekeeper checks passed. An earlier
release installation and independently recovered authenticated message signature passed in Chrome
with existing pairing retained; the new badge and automatic-popup behavior has not had live Chrome
acceptance. Clean-machine acceptance and a reserved Web Store identity remain general-distribution
requirements.

Chrome 0.0.9 uses a black arrow on a white square at 16/19/32/38 pixels for its
toolbar icon. Its arrow is cropped closer than the app artwork so it fills roughly half
the icon width. General app/discovery and Safari icons retain their existing appearance.

Chrome artifact 0.0.3 automatically opens the real toolbar popup once after a new canonical request's
route is persisted, only for the current document in the active tab of a focused window. Chrome 127+
supports this API for ordinary extensions. Older supported Chrome builds and browser refusal retain
the existing toolbar badge/manual review flow; presentation failure never drops a pending request.
Chrome artifact 0.0.6 omits the Safari in-page pending banner while preserving durable polling and
completion. Safari retains its existing notice. Background tabs and successfully presented duplicate
route registration do not reopen the popup; a refused open can be retried on duplicate preparation.
Popup opening no longer delays returning the pending ID to the page. The worker reconciles its badge
with native pending state on startup and popup listing, and a temporary native status failure does not
mark a request missing. Physical Chrome acceptance confirmed the earlier automatic message review
opening without a toolbar click, followed by rejection; the revised flow awaits live acceptance.

The shared idle popup now has a fixed account bar for the active HTTP(S) page. It shows the
connected account's label/blockie, offers the grouped picker to connect or switch, and provides
Disconnect for the displayed account. Disconnected pages show Not connected with the same picker.
The worker validates the extension-owned popup sender, captures the active tab and a per-document
isolated-bridge token, and refuses stale/reloaded/navigated contexts. Chrome additionally binds its
trusted documentId. Unsupported pages show an actionable unavailable state rather than another
page's account. Account selection creates/rebinds a native canonical connect request, verifies its
 
kind/account/origin against the displayed choice, then approves through the existing paired proof
path. Failed/queued switches reject their own prepared request; existing requests retain queue order.
No signature or authentication is involved in an ordinary connect. Disconnect atomically checks the
reviewed account and revokes its grant without selecting another retained grant. Both actions emit
origin-scoped account-refresh notifications; the page resolves its native profile-bound snapshot.
The app's home account is unchanged; successful connect selection retains the existing connection-
default policy. Current source versions are Safari manifest 0.1.59, Chrome 0.0.9 and helper 0.0.7
(protocol 3). Helper 0.0.7 includes the shared single-send transaction simulation preview;
helper 0.0.6 remains protocol-compatible but cannot supply that summary. It was the first
published helper built from the watch-aware shared core, so it reads a registry containing
watch-only groups instead of failing closed as helper 0.0.5 did. Chrome 0.0.7 live acceptance
confirms the idle connected-account bar and
grouped picker, with existing pairing retained. Live switch/disconnect mutation acceptance remains pending.
GitHub prerelease `chrome-v0.0.9-beta.1` publishes extension 0.0.9 and notarized helper 0.0.7
from source commit `91687e8a87a834188314e2cedd7684904562c0c2`; all four uploaded asset
sizes and SHA-256 digests match local deliverables.
Build 101 was uploaded and live App Store Connect status
confirmed external IN_BETA_TESTING in the existing External group. The current Apple bundles are
version 1.0.0 (117), live for internal TestFlight and attached to the App Store version 1.0 in
`PREPARE_FOR_SUBMISSION`. Build 117 hides never-visible clear-signing fields and shows small L2 fees
with significant digits; its listing copy is in `docs/app-store-copy.md`. Build 116 added the
single-send simulated asset-change preview and was not submitted externally. Build 115 remains assigned to the existing External group,
with external `IN_BETA_TESTING`. Build 115 added token-balance
previews and exact cross-network quantity summaries on the portfolio, and outside-tap keyboard
dismissal in Send. Build 114 made the app
iPhone-only so iPadOS and Apple Silicon Mac present the same fixed phone layout, on top of the app
send-target fix so an ERC-20 transfer
calls the token contract rather than the recipient, zero-balance visibility for tracked
tokens, ENS recipient resolution with a recipient-first Send form, synced USD and token amounts with
a fee-reserved native Max, an empty
portfolio state, and portfolio swipe-to-Send, which sit on the token-balances merge (watch-only accounts,
custom tokens, the USD portfolio, persistent price SWR, 24-hour price and change expiry), the layout
and portfolio-change fixes, and always-two-decimal USD values. Builds 108 through 113 were the
preceding internal builds. No external beta has been submitted for any of them. The Safari extension
manifest is 0.1.59.

Protocol version 3 requires one-time Chrome-profile pairing before native approval. The extension
stores a non-exportable P-256 signing CryptoKey in its origin-owned IndexedDB; the helper stores only
the paired public key in an entitled data-protection keychain item. These credentials are distinct
from Ethereum wallet keys. Setup uses proof of possession and a two-minute nonce-bound transcript;
the extension and native helper display the same 48-bit comparison code before native confirmation
persists trust. Pairing changes and revocation require a native confirmation, not wallet authentication.
The owner explicitly accepted the browser-profile-compromise tradeoff: Web Crypto non-exportability
is an API restriction, not a hardware-backed guarantee against local profile theft or browser control.

Normal approvals now follow toolbar review → fresh macOS authentication, with no second native review.
The popup submits its displayed request ID, revision and canonical binding digest. Native code compares
these with the persisted summary, creates a ten-second one-use challenge, and verifies the paired
P-256/SHA-256 proof over domain, profile, nonce, request, revision and digest before protected access.
The worker signs only a challenge matching that outstanding popup approval and verifies the original
top-level document before and after creating the proof. Native checks the key remains paired when
consuming the challenge. Replays, wrong keys, expiry and changed bindings fail closed. Existing core
origin/account/chain/digest/expiry/one-time request checks and fresh LAContext protection remain.

The service worker owns the native port and does not replay mutations after disconnect. Navigation,
closed tabs and port EOF invalidate active protected operations. Chrome profiles cannot inherit old
Safari hostname grants. Manage Chrome pairing opens an extension-owned setup tab; unpaired profiles
show setup guidance instead of approval controls. Unpairing leaves wallet keys and site grants intact.
Extension storage survives normal restarts; clearing it requires setup again. Extension 0.0.6 and
helper 0.0.4 use protocol 3 and must be updated together; older protocol versions are rejected.

Protocol-3 physical Chrome acceptance passed matching-code pairing, independently recovered message
signing with owner-confirmed authentication-only UX, explicit unpairing with approval controls removed,
restored pairing, full browser restart persistence and independently recovered EIP-712 signing after
restart. The profile is left paired. Tests pass: 317 Swift / 34 JavaScript.

The Chrome transport bundles pinned Zod 4.5.4 for strict privileged message validation and esbuild
0.28.2, satisfying the owner's Zod requirement. These are an explicit Chrome-only exception to the
no-dependency/no-build preference; Safari resources remain framework-free. Chrome adds webNavigation
permission solely to verify the original document and revoke stale requests. Minimum Chrome is 111;
minimum macOS helper target is 14.

Physical-Mac acceptance on 2026-09-05 passed connection to an existing selected account, chain/block
RPC reads, authenticated personal_sign and EIP-712 signatures independently recovered by viem to the
connected account, toolbar rejection and native-review cancellation (4001). Same-origin navigation revoked a visible
pending request; a fresh independently recovered signature passed after full Chrome restart. Synthetic checkpoint
proofs additionally passed 40 concurrent commits and recovery across helper SIGKILL and Chrome restart.
These results establish local signing usability, not all release gates: actual transaction/batch
broadcast, multiple physical Chrome profiles, lock/sleep/authentication failure, in-flight signing
interruption and mixed app/Safari/Chrome persistence acceptance remain unproven. No transaction or
token approval was requested during local acceptance.

The shared core contains the wallet-registry foundation: versioned group/account/home value types, strict
snapshot and monotonic-transition validation, a dedicated cross-process advisory lock, durable atomic
file replacement/removal, a `.migrating` readiness barrier, and projection-first commit-forward
recovery through `wallet-registry-transition.json`. Registry creation and updates maintain the
fail-closed `wallet-address.conf` compatibility projection, including removing it for a seed-backed
home account. It also contains the migration-authoritative atomic connection-state foundation (`connection-state.json`
with a dedicated advisory lock): account-specific exact and legacy hostname grants, one active account
per origin/profile, a separately persisted connection default, durable connect-commit markers, strict
cross-field validation, revision-checked updates, Dawn hostname-grant migration that preserves each
stored account and precision, and a best-effort `connectedSites` legacy mirror.
`connectedOriginsV2` is not read during migration. The account-bound `BalanceCache` persists a
versioned per-account dictionary and rejects the unsupported singleton payload instead of converting
it. Gate A also contains `WalletRegistryAdoption`, the idempotent `ensureAdopted()` orchestrator that
adopts only authenticated Dawn installations into one private-key group behind the durable
`.migrating` barrier, initializes Dawn hostname grants and an empty account cache, removes and verifies
`sw2.walletAddress` as downgrade residue, and commits `.complete`. It also resumes interrupted
`.migrating` registries. Every adopted entry revalidates the complete registry, private-key source,
exact compatibility projection, connection state against active registry membership, account-bound
cache, and removed fallback. Current-rebuild pending records are neither terminalized nor used for
activity backfill. New pending requests carry the approved account-inclusive binding version 2 plus a
required monotonic revision; unsupported bindings are omitted from review/status and cannot be
approved or rejected. The barrier is wired into the request entries: the Safari handler and the containing-app
view model run `ensureAdopted()` before handling, and the
`WalletService` used by the extension is registry-gated and fails closed while `.migrating`. The containing app gates
its root content and account toolbar behind an explicit initial-load state, then publishes wallet or
setup state only after adoption succeeds and reads the validated registry home; the Safari extension
also constructs its singleton signer from that registry rather than the removed UserDefaults
fallback. Gate C is hermetically complete. `ConnectedSitesStore` now uses `connection-state.json` as
its runtime authority and resolves account visibility under registry-then-connection locking. It
retains multiple account grants for one origin/profile, keeps active and default connection accounts
separate, and provides distinct provider and exact-row disconnect semantics. Provider disconnect also
removes an effective same-account Dawn hostname fallback, while exact-row deletion retains separately
persisted hostname grants. Account-scoped activity queries and connected-app details cannot mix rows, repeated
deterministic signatures persist as separate request events, and group deletion removes only the
deleted accounts' connection state through the recoverable lifecycle. SQLite migration is serialized,
supports Dawn versions 1/2 and shipped rebuild versions 3/4/6/7/8/9/10, and validates known table,
column, foreign-key, uniqueness, and current-index shapes before mutation. A child-process test proves
an external grant update is retained by the next mutation. `wallet_disconnect` now rejects with the
native structured error when durable revocation fails instead of resolving a false success. The locked
behavior, migration,
account-resolution boundaries, popup connection picker, ordered implementation gates, and acceptance
criteria are specified in
`docs/multi-account-implementation-plan.md`. The containing app now exposes the Gate D multi-account
model. Gate E is hermetically complete: the Safari worker requests one native visible-account snapshot
for `eth_accounts` and existing-connect short-circuiting; production `WalletService` resolves
non-connect wallet-owned operations from the origin/profile active account, validates standard account
parameters before persistence, revalidates that account before approval, and resolves the protected
signer from the persisted account. Requests for different accounts retain one deterministic global
queue, while active-account replacement fails immutable signing and SIWE records rather than rebinding
them. Gate F is hermetically and simulator complete: a plain connect proposes the persisted connection
default; the active popup card lists grouped available accounts and performs a claimed,
revision-checked rebind; stale approve/reject decisions fail closed; and approval recoverably commits
the exact grant, active account, future default, and result before consuming the pending record.
Gate G is complete: the MAIN-world provider retains a deduplicated account snapshot and emits
`accountsChanged` only when its one-account-or-empty view changes. The worker resolves bootstrap and
refresh snapshots through native `visibleAccounts`, sends payload-free refresh notices only to tabs
matching the authoritative sender origin, and has each receiver resolve its own Safari-profile-bound
native snapshot. The isolated bridge refreshes on initial injection,
`pageshow`, focus, and visible `visibilitychange`; simulator return-to-page evidence proved this is
sufficient for containing-app revocation, so no polling was added. Physical iPhone Wi-Fi acceptance
then proved LAN provider injection, automatic same-origin two-tab convergence after Connect, app-side
disconnect on Safari return, retained account bootstrap after force-quitting Safari, and no provider
change after selecting a different containing-app home account.

Gate B is complete, including physical-device acceptance.
`EthereumSeedPhrase` generates canonical entropy, round-trips every supported English BIP-39 size, and
derives arbitrary accounts under `m/44'/60'/0'/0/{index}` while returning the actual valid index if
BIP-32 child derivation must skip. `KeychainSeedStore` stores one protected entropy item per lowercase
group UUID under the dedicated seed service, with the same user-presence, ThisDeviceOnly,
fresh-context, and noninteractive existence-probe policy as private keys. Empty installations now
bootstrap an empty complete registry plus revision-zero connection state under the adoption claim;
unsupported rebuild registration still remains untouched and is not adopted. A suspension-safe
`WalletGroupLifecycleCoordinator` serializes secret-bearing operations through `NSFileCoordinator`.
`WalletGroupManager` adds verified seed or private-key groups, rejects duplicate identities, derives
and atomically appends monotonic seed accounts, rolls back newly inserted secrets before registration,
and deletes a complete group through a persisted `.deleting` barrier. Deletion terminalizes matching
pending requests, removes the protected source, grants/active mappings, account caches, exact migration
material, and the registry group, and adoption resumes interrupted deletion before exposing state.
`WalletAccountResolver` resolves active registry accounts under the same group claim, derives seed
children transiently for signing or export, verifies the derived address, and never persists a child
key. The Safari home-account signer and Settings private-key export now use this resolver. Group
deletion reconciles a valid Gate F connect-commit marker to the already-committed consumed result before
connection cleanup and fails loudly on a marker/record conflict. Physical iPhone acceptance proved
generated-backup cancellation without partial registration, protected seed import, monotonic sibling
derivation, seed-derived private-key export, Safari popup account selection and signing behind on-device
Face ID, and complete group deletion while retaining an independent private-key group. Gate D is complete: the address menu opens a grouped account picker;
generated seed creation requires explicit backup confirmation; seed/private-key imports and sibling
derivation add groups/accounts without replacement; home selection persists through the journaled
registry transition; and balance, Activity, Connected Apps, Settings, authorizations, and private-key
export use stable home-account identity. Home selection never mutates connection default, grants, or
provider-visible active accounts.

The macOS direction is the same iOS build running through Apple Silicon's iPhone
compatibility environment, not a native macOS or Mac Catalyst target. The app is
iPhone-only (`deviceFamily: iphone` in `stupid-app.yml` for the shipped build and
`TARGETED_DEVICE_FAMILY = 1` in `Mac/project.yml`), so iPad and Mac both present the fixed
phone-sized layout instead of a distinct resizable iPad layout. Distribution uses
the iOS TestFlight build. The current `stupid-app run --mac` rejects extension-bearing projects
because its LaunchServices-only installer cannot create the plugin registration needed for native
messaging. By owner decision, local Mac native-messaging testing routes through **Xcode's "My Mac
(Designed for iPhone)"** install via the tracked XcodeGen project at `Mac/` (`Mac/project.yml` →
`Mac/StupidWalletMac.xcodeproj`) that compiles the existing `Sources/`; it is the build/install
authority for the Mac-testing path only, and `stupid-app` remains the authority elsewhere.
That entitled install now works end to end on the Mac: the extension plugin spawns, native
messaging delivers, connect is consumed, and generated signatures recover to the registered
account. Popup propagation and immediate badge clearing after rejection are also proven. Full
transaction broadcast on the Mac is the remaining network-verified item. The resolved stale-image,
duplicate Safari-row, and request-propagation investigation is in
`docs/macos-safari-request-propagation-handover.md`; the installation boundary and remaining
acceptance workflow are in
`docs/macos-safari-extension-install-handover.md`.

Gate 0 (project and documentation baseline) exit conditions are met: production app,
extension, App Group, and keychain identities are restored in configuration and
entitlements; `stupid-app doctor` reports zero failures; and the app builds and launches
on the preferred simulator.

Gate 1 (Safari extension packaging spike) exit conditions are met on a physical device:
the extension enables in Safari, MAIN-world EIP-6963 discovery works on the prototype
dapp, the toolbar popup opens under user control and renders the native request card,
native messaging returns structured responses, and a native Face ID prompt is invoked
while Safari stays foregrounded.

Gate 2 (JSON and RPC core) exit conditions are met: `JSONValue` round-trips every JSON
type including nested `null`; `MethodPolicy` is the one authoritative native method
classifier (with a regression suite for handled, denied, and passthrough methods and a
casing fix); `RPCClient` preserves arbitrary results, `null`, and structured errors;
`RPCResolver` defaults every chain to `https://evm.stupidtech.net/v1/{chainId}`; and
`RPCOverrideValidator` rejects malformed, insecure, unreachable, and wrong-chain
endpoints. `WalletService.passthrough` tunnels unhandled methods through the one resolver.

Gate 3 (key and Ethereum primitives) exit conditions are met: vendored `libsecp256k1`
(v0.5.1) builds as the `CSecp256k1` SwiftPM C target; project-owned Keccak-256, RLP,
EIP-191, EIP-712 struct hashing, and legacy/EIP-1559 transaction serialization; key
generation, address derivation, EIP-55, sign, and recovery through the vendored target —
all verified against independent vectors. Legacy and EIP-1559 signing preimages, hashes,
and complete signed raw transactions now match viem byte-for-byte; this corrected the
earlier type-2 preimage, which incorrectly included empty signature fields. New-format key
storage in the shared keychain (`KeychainKeyStore`,
`.userPresence` + `ThisDeviceOnly`) was proven on a physical device: Face ID/passcode
released a self-test key on an on-device generate → save → reload-with-authentication →
re-derive → sign+recover run.

EIP-712 unsigned integer encoding accepts the full 256-bit value range and enforces each
declared `uintN` width without converting through host `Int`. A Permit2 vector containing
maximum `uint160` allowance and `uint48` fields matches viem's digest. Popup approval errors
extract structured native/RPC `message` text rather than rendering `[object Object]`.

Gate 4 (upgrade migration) exit conditions are met on a physical device: an old-format
wallet installed on the iPhone was upgraded in place by the new app, the recovered
address matched the old wallet, and a new-format authenticated signature verified against
it. The migration state machine plus `SecurityWalletBackend` read the old persisted
format (address in defaults, ECIES ciphertext in a generic-password item, Secure Enclave
P-256 decrypt with `.eciesEncryptionCofactorVariableIVX963SHA256AESGCM`), required an
authenticated sign-and-recover proof before completion, and retained old material until
explicit cleanup. Legacy keychain reads now bind the exact production access group and Dawn's empty
generic-password service rather than issuing a wildcard query across entitled groups. A duplicate
decrypt was removed so a successful run shows exactly two Face ID/passcode
prompts. If an attempt is interrupted after saving the new protected key, the pending marker resumes at
authenticated new-format verification; a crash before that marker may encounter `errSecDuplicateItem`,
which is accepted only so the same authenticated sign-and-recover proof can decide whether to continue.
Cancelling that prompt or attempting recovery without an enabled device passcode leaves migration
incomplete and old material untouched. The containing app identifies authentication as cancelled or
unavailable and instructs the user to enable a passcode and retry; it does not offer replacement-wallet
creation around the blocked registry.

Gate 5 (canonical approval protocol) exit conditions are met, including the grant +
standard-params work:
- Pending requests move into the shared App Group
  (`PendingRequestStore.defaultAppGroup = group.co.za.stephancill.stupid-wallet`), so the
  app and extension read/write the same durable records and pending requests survive
  service-worker suspension.
- The canonical review surface (`RequestKind`, `WalletPendingRequest.kind` and
  `payloadDigest`) renders per-kind native summaries via `ApprovalSummary.title/rows` for
  connect, message, typed-data, send, and add-chain requests. The Safari popup follows the
  old app's request-information hierarchy with site context, request-specific sections,
  account context, and action-specific buttons, while remaining an extension-owned renderer
  of native display-safe values. The active request's Reject/primary-action footer stays fixed
  at the bottom while details scroll and includes the blockie-prefixed signing account to the left
  of the actions; there is no duplicate wallet-brand header inside the
  Safari-owned popup. Typed-data summaries include primary type, domain fields, and ordered
  root message fields. Transaction details show canonical destination, value, display-only
  estimated network fee (six decimals, extended to two significant digits when a nonzero fee
  would otherwise truncate to zero), and full calldata. Where an ERC-7730 clear-signing descriptor is
  cached for the destination contract, the calldata is decoded and rendered as labelled
  fields with the descriptor's intent (for example ERC-20 `Send`/`Approve` with a scaled
  `Amount`); the raw calldata row remains as the expandable fallback and is always shown when
  no descriptor matches. Calldata is initially clamped to three
  lines and expands in place when selected. Exact 20-byte address values throughout the review use
  a `blo` 2.0-compatible deterministic squircle blockie plus `0x1234...abcd` text, while retaining
  the full address as hover metadata. Native-value quantities are formatted in the network currency
  rather than shown as
  hexadecimal, and explicit add-network Chain IDs are decimal; nonce, gas limit, and raw
  fee fields are not exposed in the popup. Single `eth_sendTransaction` reviews now run a
  display-only `eth_simulateV1` against the selected RPC at `latest` with `traceTransfers`.
  The popup renders account-relative net native and ERC-20 changes derived from successful
  fungible Transfer logs in a separate Simulated asset changes section. Token amounts use
  onchain `symbol()`/`decimals()` where available; otherwise the review shows raw base units
  and the token address. A reverted call, unsupported RPC, malformed result, or missing
  net fungible change is stated explicitly. ERC-721/1155 and non-event balance changes are not
  covered, and simulation is not a guarantee of the final transaction outcome. The canonical
  pending request and approval/signing inputs are never changed by this preview; batch-call
  simulation remains pending.
  Clear-signing descriptors are fetched+cached from the public `ethereum/clear-signing-erc7730-registry`
  and applied by selector only when the descriptor's binding matches the chain/destination.
  Descriptor fields marked `"visible": "never"` are omitted from the decoded rows; the raw
  calldata remains available. Generic chain rows resolve through the shared `NetworkStore` and display the
  persisted network name, falling back to `Chain N` for unknown metadata; explicit add-network
  Chain ID fields remain numeric. Atomic batches use the same bordered per-call detail table as
  single transactions, rendering each call's ERC-7730-decoded fields when a matching descriptor
  is cached, while retaining canonical target, formatted value,
  and raw calldata. The batch summary omits redundant Execution and Authorization rows. Each table
  stacks a compact To field plus Value and Data only when they are non-zero/non-empty, with labels
  above their values
  and clear spacing between fields. Target, value, and data use the same regular foreground
  typography. Popup values use regular system typography rather than
  switching hexadecimal fields to monospace. `WalletService.Summary` carries `kind`, `title`,
  ordered `rows`, a `queued` flag, and the active-head queue. Queued request cards start collapsed
  and their headings expand or collapse display details; expanding one never makes it approvable.
- Approval is bound to request ID, kind, method, origin, chain, `payloadDigest` (keccak
  of the request ID + canonical sorted-key params), expiry, and unconsumed state. On
  approve, native code reloads the canonical record, rejects if expired/queued/non-pending,
  recomputes the digest and rejects `bindingMismatch` on any mutation, recomputes the
  signable digest (`RequestExecutor`), authenticates, signs, and atomically consumes.
- One active approval at a time in creation order: only the oldest pending record can be
  approved; earlier ones throw `queued`. Reject marks `rejected`, maps to EIP-1193 `4001`
  in the handler, and never invokes signing.
- Signing is now real: `Signing` is an injected protocol; production uses
  `KeychainSigner` (loads the shared-key new-format key and signs through the vendored
  secp256k1). `UnavailableSigner` reports not-ready loudly when no key exists.
- Durable connection grants replicate the legacy model: `ConnectedSitesStore` reads/writes
  the shared App Group `UserDefaults` key `connectedSites`
  (`[hostname: {address, connectedAt}]`, same shape as the old app) so shipped users' prior
  connections carry over with no migration. Approving a `.connect` request establishes the
  grant; `eth_accounts` returns `[]` without a grant, `eth_requestAccounts`/`wallet_connect`
  short-circuit to the account when a grant exists, and `wallet_disconnect` revokes it.
  Native actions: `isConnected`, `listSites`, `disconnectSite`.
- Native handling accepts standard EIP-1193 params throughout: `personal_sign` as
  `[message, address]`, where a `0x`-prefixed message is hex bytes (and must be valid hex)
  and any other string is signed as its UTF-8 bytes, matching MetaMask
  (`PersonalSignMessage` is the single rule for signing, the approval summary and
  Activity), `eth_signTypedData_v4` as `[address, jsonString]` (unwrapped to
  the EIP-712 object), and add/switch chain methods as `[chainObject]` reading the standard
  `chainId` key.
- Error mapping in `SafariWebExtensionHandler` covers not-found (4100), already-consumed/
  expired/auth-cancelled (4001), queued/binding-mismatch (‑32000/‑32602), and
  not-ready (4900). Denied methods never prepare.

- The physical-device wagmi flow was completed through the Safari popup for connect,
  message, typed-data, and send approvals. Reconnect after a grant did not enqueue a
  duplicate approval, rejection returned `4001`, and concurrent requests followed the
  documented queue order.

Gate 6 is underway. `eth_sendTransaction` persists and binds the normalized dapp intent
without snapshotting missing nonce, gas limit, or legacy/EIP-1559 fee fields. The popup
shows one display-only Network Fee estimate from `eth_estimateGas` and the effective fee cap,
formatted in the known chain's native currency; estimation failure is shown explicitly and
does not mutate the canonical request. Approval revalidates the bound intent, resolves each
missing field through the shared resolver immediately before authentication/signing, and
stores those values separately from the immutable approved params/digest. This prevents quick
successive approvals from signing the same stale pending nonce while preserving explicit
dapp-provided limits. Approval signs a canonical legacy or type-2 raw transaction, submits it
with `eth_sendRawTransaction`, and resolves to the 32-byte transaction hash. A wallet-resolved
EIP-1559 `maxFeePerGas` (dapp sends without one, `wallet_sendCalls`, and implementation
deployment/authorization transactions) is twice the larger of `eth_gasPrice` and the priority fee:
Arbitrum reports `eth_gasPrice` equal to the current base fee, so an unbuffered cap was rejected
("max fee per gas less than block base fee") whenever the base fee rose before broadcast. Dapp-supplied
fee fields and legacy `gasPrice` are not buffered. When the node answers `eth_sendRawTransaction`
for an approval with a JSON-RPC error, the signed bytes were not accepted, so the request stays
`pending` with its reviewed revision; the popup shows the error and the user can approve again
(re-resolving nonce, gas and fees with fresh authentication) or reject, which still reaches the
dapp as `4001 User rejected`; dismissing Face ID leaves the request pending as before. Transport failures, invalid
results, mismatched hashes and pre-broadcast batch deployment errors remain durable terminal request
errors because acceptance is unknown and a retry could execute twice. Approval/rejection
uses an OS advisory lock across handler/store instances, binds the current signer back to
the persisted account, revalidates transaction semantics at approval, rejects unsupported
or ambiguous fields, and verifies the node-returned hash against the signed raw bytes.
Hermetic submission tests pass and the build is installed on the physical iPhone. A funded
simulator wallet completed a zero-value self-transfer on Base through the full dapp → popup
→ authenticated signer → `eth_sendRawTransaction` path: the returned hash matched the raw
transaction, the node recovered the expected simulator signer, and the receipt succeeded
with 21,000 gas used. Physical-device broadcast remains separate from this simulator proof.

Active chain state is no longer a JavaScript/build constant. `ChainStore` persists the
normalized decimal chain ID in the shared App Group (mainnet on first run), and native code
is authoritative for `eth_chainId`, `net_version`, approval binding, transaction
preparation, and passthrough routing. `wallet_switchEthereumChain` requests from a currently
connected origin are validated and applied immediately without a popup or biometric prompt;
`wallet_addEthereumChain` remains a canonical approval and does not switch. Automatic
switches serialize the one atomic chain-state write under the global advisory lock. The
write-ahead journal remains for recovery of already-persisted approval-era switch records.
Stale queued approvals fail terminally with `4901`, and the worker broadcasts the canonical
native chain to every tab after a switch or recovery. Every successful switch also records
the target in the shared `NetworkStore`; known chain 137 is displayed as Polygon and an
otherwise unknown switched chain receives a `Chain N` name. Confirmed
`wallet_addEthereumChain` metadata records its supplied name. When a request supplies no
chain name (`wallet_switchEthereumChain` never does; `wallet_addEthereumChain` may omit it)
and the chain is not already known to the store, native code fetches the canonical name from
the Stupidtech registry (`https://evm.stupidtech.net/v1/chains/{chainId}`, `name` field) as a
best-effort lookup that never fails the switch or add; only if that fetch is unavailable does a
chain receive the generic `Chain N` name. The add-network popup shows this resolved name (request,
store-known, or fetched) rather than a bare chain id. If the Stupidtech default does
not return the requested `eth_chainId`, approval validates and saves the first supplied RPC URL
as the fallback unless the user already selected an override.

Gate 6 activity persistence is implemented. `ActivityStore` extends the existing shared
App Group `Activity.sqlite` schema in place so installed transaction and signature history
is retained. New transaction rows bind the canonical request ID, hash, chain, account,
origin, and nonce, then move through submitted/pending/confirmed/reverted/dropped/replaced
states. Receipt polling uses the same `RPCResolver`; a missing receipt remains non-terminal
while the node knows the transaction or during a propagation grace period, then the latest
account nonce distinguishes dropped from replaced. New signature rows retain a digest, the exact
signed message or typed-data JSON, the complete resulting signature, and request metadata. New
transaction rows retain the canonical calldata alongside their existing metadata. Transaction and
signature rows also retain the native Safari profile identifier so connected-app activity can be queried by exact
normalized origin and profile; legacy hostname-only app details query by domain. The app
exposes a minimal activity list, polls while its activity task is foreground-active, and
supports manual refresh. Global activity and connected-app details render their persisted activity
before receipt polling, then update the visible rows with refreshed transaction statuses so slow
RPCs do not block either initial screen. A funded
Base simulator self-transfer was recorded as submitted, mined,
refreshed to confirmed with its block number, and rendered in the app; configured and
independent RPCs agreed on receipt success and 21,000 gas used.

The Gate 6 containing-app shell now follows the shipped app's SwiftUI screen hierarchy and
presentation: the lowercase welcome and import screens; centered large native balance with
an anchored details popover; top-trailing Copy Address icon beside the account blockie menu popover,
which uses a continuous-corner squircle and begins with a regular account-switch row that leads with a
squircle blockie beside the account name (or shortened address), followed by a small muted
`arrow.left.arrow.right` trailing symbol, then Activity,
Connected Apps, and Settings actions; Settings sheet; Connected Apps list/detail/disconnect
with origin/profile-filtered activity; reciprocal navigation from an activity detail to its
currently connected app detail;
Networks list and RPC detail/editor; authenticated
Private Key reveal; and Activity list/detail. The implementation keeps the old native
labels, spacing, forms, inset-grouped lists, typography, and SF Symbols while using the new
core boundaries. Networks now has one unified configured-network list, a manually populated
Add Network sheet, per-network deletion, and a per-network Include in Total Balance setting inside a
collapsed-by-default Advanced section. That section is styled like the screen's other section titles
(same caption style) with a Mail-style disclosure chevron and is placed last on the network detail
screen.
Deletion clears the network's custom RPC state, tracked tokens, and every account's token cache
on that network; deleting the selected network selects the first
remaining configured network when one exists. The home balance is
the sum of native wei balances from every included network whose native currency is ETH; an included
network whose catalog native symbol is known and is not ETH (for example POL) is excluded, while a
network whose native symbol the catalog does not know still counts so a catalog gap never hides a
balance. Individual RPC
failures do not discard successful balances, while a complete included-network outage retains
the cached total or shows unavailable when there is no cache. Expanding the aggregate balance lists the
included ETH networks as flat rows, each with its own balance, using the same fetch results as the
total. Rows are
ordered by descending full-width wei balance and render as compact left-aligned network and balance
rows without a separator bullet; because the aggregate is already ETH-only there is no grouping header
or indentation.
Zero and unavailable balances are omitted. The balance's disclosure chevron is always shown: when no
group rows exist, tapping it opens a short explanation (loading, no networks included, or balances
unavailable) instead of a list. Activity details show persisted transaction calldata and signed
message content as multiline text; when a matching ERC-7730 clear-signing descriptor is cached,
the transaction's decoded fields render in a dedicated "Clear signing" section above the raw data.
Existing stored content remains readable; migration does not use
unsupported current-rebuild pending records to fill missing activity fields. EIP-712 activity follows
the old app's readable hierarchy: known Domain fields in fixed
order and alphabetized root Message fields, with nested objects and arrays pretty-printed. Invalid
typed-data JSON falls back to exact raw content. Long-pressing anywhere on a structured EIP-712
message opens the compact Copy edit menu and copies the complete original JSON rather than one
display field. Signature details also display the complete signature in a middle-truncated row;
long-pressing it opens the same compact Copy edit menu. Method, status, signature, account, network,
and timestamp share one Signature section rather than splitting verification metadata into a
second section. Activity list and detail content uses regular system typography throughout;
hashes, addresses, signatures, and typed-data hex values are not monospaced.

Settings begins with an Apple Settings-style identity row for the currently selected account: a
42-point blockie matching the two-line account-label/address stack, an editable account label, and a
muted shortened address. Account removal is available only from
the Accounts screen's edit-mode removal flow. The separate
destructive Forget Account/Wallet section and confirmation are no longer shown in Settings. The
Accounts removal confirmation warns when the protected source will be removed and requires an
explicit destructive choice. Confirming group removal runs the recoverable group-deletion lifecycle,
which terminalizes matching pending requests, removes the exact protected source, account caches,
migration material, and only that group's grants/active mappings, then repairs home and connection
defaults. Secret-deletion and registry failures do not silently clear visible authority. Activity and
network preferences are retained.

Import Wallet follows the containing app's native inset-grouped form design: title-case navigation,
separate wallet-group-label and recovery-phrase/private-key/address sections, concise accepted-format guidance, a
standard full-row import action with progress state, and section-scoped errors. The secret field uses
regular system typography, remains visible for review, disables capitalization and correction, and is
marked privacy-sensitive. A successful recovery-phrase import navigates directly to the imported seed
group's Add Accounts discovery screen so the user can choose additional accounts before returning to
Accounts; backing out keeps the already imported account zero and closes the import flow. A private-key
import retains the immediate completion path because it has no derived-account discovery step.
Seed import defers publishing the updated view-model home state until discovery exits so initial setup
cannot replace its navigation stack before the selector appears; the registry and protected seed are
already durable during that interval.

For seed-backed wallet groups, tapping Add Account navigates to an authenticated account-discovery
screen. It initially shows ten available accounts with their default account labels, blockies,
shortened addresses, and multi-selection controls; Load More authenticated-loads ten additional previews
while retaining the selection. Preview generation keeps only public addresses in memory after
zeroizing temporary child keys and entropy; it persists neither previews, an extended public key, nor
secret material. Confirming a selection performs one fresh authenticated seed read, verifies every
selected child, and appends the ascending selection in one atomic registry update. The high-water mark
advances beyond the highest selected child, so unselected lower previews are intentionally skipped and
never reused. Long-pressing Add Account is the shortcut for deriving only the current monotonic next
index. Stale or lower selections fail closed.

The home account-menu switcher row uses the same squircle blockie as native account rows and places
the muted shortened address beneath the account label. Accounts omits disclosure chevrons from its
Add Account, Create New Wallet, and Import Wallet rows; additive navigation labels retain the same
blue tint as other account actions. Its sheet toolbar uses the native close-role control on iOS 26
and the text Close control on older supported systems. The discovery screen presents Load More as a
standalone tinted action without an inset-grouped pill background.

The aggregate native balance uses an account-bound, atomically written App Group cache.
The containing app hydrates the last successful formatted total during initialization, keeps
that stale value visible while revalidating all included networks, and replaces it only after
at least one network succeeds. A transient complete outage retains the stale total; without a
cached or previously successful value, the UI reports the balance as unavailable. Forgetting
the matching account removes its cached total.

### Watch-Only Accounts

Import Wallet accepts a public `0x`-prefixed 20-byte address as a watch-only account, in addition to
private keys and recovery phrases. Address input is normalized to EIP-55 and the required wallet label
also supplies the initial account label. Each watch is a single-account `.watchOnly` registry group
with no derivation metadata or protected source. Duplicate addresses, including reserved seed
identities, are rejected; importing a secret for an already watched address requires removing its
watch registration first. Watch-to-key group conversion is not implemented.

Watches use the normal home selector, label editing, native/token balance caches and USD portfolio.
An initial watch can complete empty-installation setup without authentication; additive imports retain
the prior home selection. Accounts, the account menu and Settings identify watches with a muted eye
icon inline beside the shortened address (with watch-only accessibility context). The account menu's
icon is deliberately smaller than the surrounding label text, and
Settings hides Private Key and Authorizations. Tokens still use the shared manually tracked list;
watch import does not discover all holdings automatically. Activity remains local recorded activity.

Watch-only groups are excluded from the browser account picker, active connections and connection
defaults. Initial connection selection and deletion's replacement default choose only active
key-backed accounts, even while Home displays a watch. With only watches, account requests report
the existing no-wallet-key error. The account resolver can construct a non-capable signer for a watch
so service initialization remains valid, but `hasKey()` is false and signing/export throw before
protected access, even if an address-matching orphaned keychain item exists.

Removal uses the existing recoverable group-deletion barrier and clears the watch's caches and live
account-bound state, while retaining the shared tracked-token list and activity. It never deletes
keychain or Dawn migration material for the watched address. A watched home produces no
`wallet-address.conf` downgrade projection. Registry schema 2 and its existing migration are retained;
older binaries reject the new enum value once a watch is stored. App/Safari and the macOS Chrome helper
must use a watch-aware shared core when sharing that registry; helper 0.0.6 is the first published
watch-aware helper and supersedes the non-watch-aware 0.0.5. There is no compatibility projection that
makes older registry readers work.

### Tracked ERC-20 Balances

Home's token screen (see Home Value Portfolio) displays the value-ordered portfolio holdings, and
Settings → Tokens sits alongside Networks and manages the same installation-wide watchlist. The list
starts empty; importing discovers a token by name, symbol, or contract address. Token identity is
normalized decimal chain ID plus lowercase contract address.
Balances are separately keyed by normalized account and token identity. A tracked token stays in the
portfolio at a zero balance, shown as an exact `$0.00` with no day change; a zero native balance is
still omitted, and a tracked token whose balance has never been read successfully has no row.
Settings → Tokens retains the full tracked list, including zero balances, for management and is where
tokens are imported. Settings rows sort
by symbol, network name, then stable token ID. Compact amounts truncate to six decimal
places, with tiny positive values shown as `<0.000001`. Token details are titled Token; a Details
section shows the stored symbol, network, decimals, and the middle-truncated contract address, and a
separate section offers Remove Token behind a modal confirmation alert; there is no descriptive
footer text.
The contract address is copied through the standard long-press edit menu, which copies the full
stored address. Balance rows, timestamps, and refresh stay in the Home and Settings lists, where
pull-to-refresh revalidates; the list does not label a retained value as cached.

Add Token is a search screen pushed from the Tokens list, so it uses the standard back button rather
than a Cancel control and a sheet. It prefills a valid contract address from the clipboard once and
searches automatically after a 350 ms debounce; editing the query or changing the account cancels the
previous search and clears its results. The search field shows an inline progress indicator while a
search is in flight and a clear control, and an empty query shows no results and no guidance row.
Clipboard access uses the standard system pasteboard behavior.

- Every query searches the Stupid Tokens catalog (`https://tokens.stupidtech.net/v1/search`) once per
  configured network, bounded to four concurrent requests and 20 results per network. Catalog
  responses are cached in memory for 60 seconds because the free service asks callers to cache and
  avoid tight polling.
- Results are ordered by USD market cap descending, with unknown caps last and the catalog's own
  ranking interleaved across networks so each configured network's best match appears early. Rows
  show the catalog icon when present, the symbol, the name when it differs from the symbol, the
  network name, and the compact market cap when the catalog has one (`$74B`, truncated to one decimal
  place of the scaled unit). A token that is already tracked shows a checkmark and its row is
  disabled. Rows with no catalog market cap show none.
- Selecting a result asks for confirmation in a modal alert naming the token and its network, with
  Add Token as the emphasized default action (including the Return keyboard shortcut). The
  import validates the token on chain, keeps the screen open, and flips that row to its tracked state
  so further tokens can be added in the same session.
- When an exact contract address has no catalog match on any configured network, the screen shows a
  network picker and validates the address on chain on the selected network, which keeps importing
  tokens the catalog does not list. Changing the network reloads that single-chain validation, and a
  non-contract address reports that no ERC-20 token was found on that network.
- Tracked rows and native holdings show the catalog icon when one exists. The home screen takes icons
  (and native symbols and decimals) from the same bulk prices response, and a token the catalog does
  not know, or an icon that is still loading, shows a letter placeholder instead. Icons are
  display-only and are never persisted.
- The catalog is discovery metadata only. Canonical symbol, decimals, and balance always come from
  the onchain read at import, so catalog metadata never replaces tracked-token definitions and a missing
  or stale catalog entry never blocks importing a token by address. Portfolio caches retain catalog
  prices and native display metadata separately for immediate launch-time rendering.

Import reads contract code, `symbol()`, `decimals()`, and `balanceOf(selectedAccount)` in one RPC
batch. It requires nonempty code, a valid UTF-8 ABI string symbol of at most 64 bytes, uint8 decimals,
and exactly one uint256 balance word. Missing or malformed metadata blocks import; there are no
manual metadata fields or legacy bytes32-symbol adaptation. Duplicate chain/address identities fail.
The validated import seeds only the selected account's cache.

`WalletBalanceModel` is one main-actor observable model shared by Home and Settings. It hydrates raw
cached token balances before awaiting network reads and coalesces overlapping refreshes for the same
context. Launch, foreground return, account selection, Settings dismissal, token management, and
pull-to-refresh trigger revalidation. Successful rows publish and persist as their network batch
finishes. During refresh or failure, existing values remain visible; without a successful
cache, a failed row is Unavailable. Failures never save a zero or erase a previous success. Each row
tracks its last-success timestamp and error, and a retained value is not labelled in the UI.
The current containing-app account-selection task keeps the Accounts sheet's `isSaving` state active
until the entire balance and price refresh completes, disabling its account rows and Close control
even though the new account and cached values have already been published. Selection also runs
registry/adoption validation and noninteractive protected-source existence checks synchronously on
the main actor, which can briefly stall rendering. These are observed source-level UX bottlenecks;
their individual costs have not been measured on the current installed build.
Native aggregate SWR semantics remain
account-bound and independent of whether token reads succeed.

`WalletBalanceService` combines included native reads and tracked ERC-20 reads in JSON-RPC arrays
grouped by network, with at most 50 reads per batch and four concurrent batches. Native reads appear
once per network even when its tokens require multiple chunks. `RPCClient.readBatch` matches numeric
response IDs rather than array order, preserves structured per-call errors and null, and rejects
duplicate/unknown/ambiguous IDs. Missing responses fail only the missing reads. A server that refuses
batching produces an error; there is no silent sequential retry. All calls use the existing default
RPC resolver and deliberate user overrides. Include in Total Balance gates only native reads and
native aggregation, and that aggregate is ETH-only; tracked tokens still display and refresh on
excluded networks.

`TokenStore` persists versioned definitions, raw 32-byte balances, timestamps, endpoint provenance,
watchlist revision, refresh IDs, and account-bound portfolio caches in one durably replaced App Group
`tokens.json`, protected by `tokens.lock`. The optional schema-1 `portfolios` field retains per-network
native amounts plus last-known USD prices, 24-hour changes, native display symbols/decimals, and
timestamps. Existing stores without this field start with an empty portfolio cache. ERC-20 amounts
and canonical metadata still come from the tracked balance/definition entries; icons are not persisted.
Token removal atomically removes its balances and prices for all accounts. Network removal first
writes `network-removal.json`; every subsequent network read/mutation resumes cleanup before exposing
or restoring the network, including clearing native-only portfolio entries. Account/group deletion
removes only the deleted accounts' token and portfolio caches through the existing recoverable
lifecycle, retaining the shared watchlist.

Balance commits recheck active registry membership/revision, network settings, exact override map,
watchlist revision, and per-account refresh ID. Lock order is registry → networks → RPC overrides →
tokens → native cache; no lock spans RPC or an await. RPC override mutation now uses an advisory lock
so a configuration change cannot race a cache commit. A removed token/account or superseded refresh
cannot be recreated by a late response. Token data is sensitive account activity despite containing
no key material; corrupt persistence fails without overwriting it.

Verification: deterministic batching, metadata, exact amounts, SWR, account isolation, progressive
results, coalescing, late-response rejection, network-removal recovery and account/group cleanup are
covered by package tests (357 tests pass), along with catalog parsing, request scoping and caching,
malformed/oversized/rejected catalog responses, per-network partial failure, market-cap ordering and
formatting, and the on-chain address probe. The iOS app/Safari build and preferred simulator
reinstall/launch pass. Initial simulator UI acceptance fetched/imported USDC on Ethereum and Base,
displayed their balances, showed token details, and removed the
Base token while retaining Ethereum across reinstall/relaunch. Both temporary tracked tokens were
then removed through the UI.
Token-specific physical-device acceptance remains separate from the existing signing/migration gates.

### Home Value Portfolio

Home pages vertically between two full screens, like a short-video feed, using a paging scroll view
so the transition follows the finger with native scrolling physics. The landing screen centres the
native balance slightly above the page's midpoint; the token screen leads with the total USD value,
then the value-ordered holdings, and
keeps the account's tracked-token errors. The holdings render as plain asset rows without grouped
section backgrounds; importing tokens lives in Settings → Tokens, so the token screen has no Add
Token action. Each page fills the viewport exactly, including the bottom safe area, so no part of the
next page peeks in at rest. A settled portfolio with nothing to show — no tracked token has a known
balance and no included native currency is non-zero — shows a native empty state (`No
tokens`) in place of the list and a `$0.00` total; an unpriceable or unavailable total still shows
`—`. A refresh that is still in flight or has failed keeps its existing presentation instead of
claiming the wallet is empty.

One caret follows the seam between the pages, starting at the bottom of the landing screen and
ending at the top of the token screen, above the USD total. The total has no visible heading; its
accessibility label is Portfolio value. The caret's position and downward-to-upward rotation
follow the actual scroll geometry, including partial and reversed drags; there is no second caret.
It is always present, and tapping it pages in the
indicated direction. The token header always reserves the caret's 44-point touch area. Swiping works
natively
in both directions: the landing screen has no inner scroll view, so a drag anywhere pages it, and on
the token screen the list scrolls normally while the rest of the page still pages back. Both screens render the same
account toolbar (copy address and the account menu).

- Holdings are every tracked token with a known balance, including a zero one, plus the native
  currency of every network included in the total balance when it is non-zero. Native holdings
  therefore follow the
  existing Include in Total Balance rule; tracked tokens on excluded networks still appear. A zero
  tracked holding reports an exact `0` value, so it shows `$0.00` even when the catalog has no price
  for it, and it carries no 24-hour change.
- Rows group holdings by symbol, case-insensitively, so the same token or native currency on several
  networks is one row. A grouped row shows the summed token quantity before the network count and
  a small caret (for example `1.23457 USDC • 4 networks ⌄`); quantities are summed at full per-network
  precision before applying the six-significant-figure display rounding, even when token decimals
  differ. The caret expands the per-chain distribution, and each
  distribution row shows the network, its token balance beneath the network name, and its own USD
  value. A single-network row shows `<amount> <symbol> • <network>` beneath the symbol. Balances use
  the same six-significant-figure preview as Send, including for unpriced and zero tracked tokens.
  Groups and their members are ordered by value, with unpriced holdings last.
- Watch-only accounts are read-only addresses, so every balance, price, and portfolio value works for
  them unchanged; only signing is unavailable.
- USD values are the exact product of the balance and the catalog price, displayed as the full
  amount with grouping separators, rounded to exactly two decimal places (`$12.34`, `$1,234.57`,
  `$34,400,000.00`, `$1.30`). Amounts, prices, and values are
  decimal-string arithmetic in `DecimalValue`; no floating point is used. A holding the catalog
  cannot price shows `—` and is excluded from the total.
- Rows show the 24-hour price change as a signed percent (`+4.25%`, `-0.01%`) directly under the
  value. The total's change is the signed USD amount and percent (`+$1,393,000 (+4.24%)`). A gain
  renders green; a loss or flat change renders in the secondary label colour, never red. A row's
  change is the value-weighted change of its holdings: the current priced value over the sum of each
  holding's value discounted by its own change, so it is a true portfolio change rather than an
  average of percentages. The same computation across every holding produces the total's change.
  A priced holding with no known change is left out of both sides of the ratio; when no holding
  reports a change, no change line is shown. A change is retained alongside a retained price (see
  below), so a single non-`ok` response for a dominant holding cannot collapse the total to whatever
  small holdings still report a change.
- Prices, symbols, decimals, and icons come from one cacheable
  `GET /v1/prices?tokens=chainId:address,...` call per refresh, up to 50
  identities per request with the native currency expressed as the literal address `native`.
  Each entry carries `symbol`, `decimals`, and `imageUrl`, so the home screen makes no separate
  per-network native-metadata or per-token icon requests.
  Requests are sorted lexicographically by the full `chainId:address` identity, matching the service's
  canonical URL without a redirect. The catalog returns its last known `priceUsd` for every status and
  nulls it only when no price is known, so the wallet treats `priceUsd` as availability and `status`
  as freshness: a `stale`, `price_unavailable`, `upstream_error`, or `rate_limited` entry still shows
  its retained price. The wallet remembers the last priced quote per identity for the session and
  persists account-bound prices in `tokens.json`, retaining them for up to 24 hours after receipt of a
  priced catalog response, including after relaunch. Cache hits, null responses, and failed refreshes
  preserve the original receipt timestamp rather than extending that window. A retained quote also
  carries forward the last known `h24` change when a later response withholds it, because the service
  returns a price but no change for every non-`ok` status. The change keeps its own receipt time and
  expires 24 hours after it was last reported, so retention never outlives the price window even while
  fresh prices keep arriving; a new `ok` response replaces it. At 24 hours the price becomes
  unavailable: the holding shows `—` and contributes to neither the USD total nor the portfolio change.
  Balances and display metadata remain available. Expiry is checked
  on hydration and every portfolio rebuild; a cancellable task at the next expiry also updates an
  already-visible portfolio without another network request. A new priced response starts a new
  24-hour window; this is local cache age, not a limit on the catalog's underlying source timestamp.
  Responses that carry a price (any
  status) or a definitive `not_found` are cached in memory for at most 60 seconds, bounded by HTTP
  freshness (`Cache-Control`, `Age`, and `Date`); a response that retains no price is retried rather
  than cached as a miss. The normal HTTP cache still respects the service's retry window. A value is
  shown as `—` when no price is known or its cached price has expired. Each entry's `priceChange.h24`, a signed percent
  string, is accepted only for an `ok` status, since the service withholds changes for every other
  status; such an entry still refreshes the price and contributes its change only when one is known.
  Account selection synchronously
  hydrates the holdings, ordering, total, and change from cached balances and quotes before any network
  wait. Balance batches progressively recompute values using the retained prices; the subsequent price
  request replaces those quotes. The total and all holding/distribution rows use 60% opacity throughout
  balance and price revalidation, returning to full opacity when it completes. Overlapping refreshes
  coalesce through the price phase. Failed native reads retain their last successful portfolio amounts;
  successful zero balances remove the holding. Price commits use the same context/revision/refresh-ID
  guards as balance commits, and account switching cancels publication from the previous refresh.
  A first-ever price still requires a successful fetch; a slow or failed refresh never blocks cached
  portfolio display.
- Tapping a holding retains its existing presentation behavior; grouped rows expand their per-chain
  distribution. Each portfolio row has a trailing swipe-to-Send action. Single-network holdings and
  expanded network rows open Send with that exact chain/token selected. A multi-network group opens
  directly to Send's asset search with its symbol prefilled, so the user selects the concrete network
  holding. Token detail and removal stay in Settings → Tokens. Home's holdings list shows USD values
  alongside token-balance previews; Send's asset picker also shows token balances.
- `Simple7702AccountDeploymentStore` treats an unrecognized deployments cache shape as empty instead
  of failing, because that file is only a positive verification cache that is re-checked on chain.
  Previously a legacy cache file made RPC override saves fail with "could not be saved".

### App-Initiated Send

The token screen carries a floating Liquid Glass action group (`Send`) pinned near the
bottom edge above the home indicator. The action lives in the viewport overlay, staying in place
during partial and reversed drags as well as caret-driven paging. Its opacity follows a smoothstep
curve over the portfolio half of the actual page-swipe progress: fully visible on the portfolio,
invisible at the midpoint and throughout the balance half. The token page reserves its height so
holdings remain clear of the action; interaction and accessibility are disabled while the fade is
zero. On iOS 26 the action uses the system glass button style with a larger text size and generous
padding; on earlier supported systems it falls back to a bordered
capsule. Swap joins the same group when it is
implemented, and only `Send` exists today.

Send presents a wallet-owned sheet ordered To → Asset → Amount → Send. The To row opens a recipient
picker; the flat per-chain asset picker offers the same per-chain holdings as the portfolio, so it
includes every tracked token (showing a zero balance when it holds none) and every included network's
non-zero native currency, each row labelled with its network. The decimal amount field shows the
available balance. Tapping anywhere in the Send sheet outside a text input resigns the keyboard,
including in the recipient and asset pickers; text inputs retain focus when tapped, and other controls
retain their actions. The recipient picker lists
every active registered account under its wallet-group label, including watch-only accounts and the
sending account. Choosing an account returns to the Send form without changing the Home account.
A separate Address or ENS name field accepts pasted or typed non-zero 20-byte Ethereum addresses
through the standard text-editing Paste menu, with a Use address row to confirm and return. An inline
clear control empties the field and keeps keyboard focus. Back navigation leaves the prior recipient
unchanged. Recipient rows show a squircle blockie, account label (or Address), and middle-truncated
checksummed address; long-press copies the complete address through the shared native edit-menu control.
Choosing an asset is a concrete
chain + contract/native target, so a grouped home symbol never hides which chain is being spent.
The picker has a native search field at the top, filtering by symbol, network, or contract address
case-insensitively. Picker rows and the selected-asset row show the symbol on the first line, then
`network • amount symbol`, with the holding's full USD value vertically centered on the right. Token
amounts round half-up to at most six significant figures using exact decimal-string arithmetic; tiny
non-zero amounts remain visible. USD values use the portfolio's grouping and two-decimal-place
formatting. Assets retain the balance model's descending exact USD-value order, with unpriced assets
last and displayed as `—`; filtering preserves that order.
Selecting an asset immediately returns to the Send form with that asset chosen. The picker has no
selected-state checkmark, and choosing the already-selected asset also returns to the form.
The Available balance follows the selected amount field: token entry shows the holding at six
significant figures with its symbol; USD entry shows its portfolio dollar value rounded to cents.
It defaults to tokens, retains the last selected unit when focus leaves the amount fields, and resets
to tokens when the asset changes. Available uses secondary subheadline typography. The watch-only
note also uses secondary subheadline text.
It appears as footer text directly beneath the disabled Send button.
The amount row explicitly aligns its separator with the leading content inset instead of the trailing
symbol. Max sits inline immediately before the token symbol; a separate USD input follows the token
input, with Available beneath both. There are no percentage shortcuts. ERC-20 Max fills the whole
raw token balance at full asset precision.
Each nonempty amount input has an inline clear control. Clearing either input clears both synced
amounts, invalidates an in-flight Max estimate, and keeps focus in the cleared field; Available keeps
that field's unit. The token clear control precedes Max so Max remains immediately left of the symbol.

`SendAmountInput` synchronizes the fields using the selected holding's available portfolio price and
exact decimal-string arithmetic. Editing USD divides by the price and floors to whole token base
units; editing tokens updates the USD display rounded to cents without grouping separators. The
actively edited text retains trailing decimal separators/zeros. Updating the other field does not
trigger a reverse conversion, so USD display rounding never changes an exact token amount or Max.
Both inputs accept the locale decimal separator and pasted dot decimals. Invalid, oversized or
unsupported-precision input clears the counterpart and cannot submit a stale amount. Clearing either
field clears the other, and changing assets resets both.
Passive price updates change only the USD display, keeping the token quantity fixed even when it was
originally entered in dollars. A missing, zero or invalid price disables USD entry with a Price
unavailable placeholder; token entry and Max remain usable. USD is an indicative portfolio-price
conversion, not an exchange quote or a fee-inclusive total; tiny token amounts can display zero cents
while retaining their exact base units.

Native-currency Max requires a recipient and performs a cancellable read-only fee preview through
`NativeSendMaximum`. It validates the RPC chain, takes the smaller of the displayed holding and the
pending onchain balance, and reserves twice the estimated total network fee. Gas is estimated for a
one-base-unit probe and then for the candidate amount, with up to four monotonic refinements. When the
standard OP Stack GasPriceOracle predeploy has code, the reserve also includes its 512-byte
`getL1FeeUpperBound` and `getOperatorFee` quotes. Arbitrum's gas estimate already incorporates its data
fee. Oracle failures, insufficient balance and non-converging estimates fail visibly rather than
substituting zero fees. No key, nonce, signature or broadcast is needed for this preview.
The Max button shows progress during estimation; an edit to either amount input, asset,
recipient, balance or account change cancels or invalidates the result. A completed native maximum
clears when its recipient, asset or balance changes. Submission is disabled during estimation and
uses the displayed amount unchanged, with fresh fees from the existing send pipeline. The reserve is
an estimate, not a guaranteed exact sweep: volatile fees, value-sensitive contracts and custom chains
with additional fee schemes can require a manual amount or a refreshed estimate.
Watch-only accounts can open the sheet but the submit stays disabled with an explicit watch-only
notice; they never reach the signer.

ENS recipient lookup is debounced by 350 ms and cancelled when input or chain changes or the picker
closes. Only a result bound to the current input and asset chain is selectable. The picker shows a
small inline spinner beside the address field's clear control while a lookup is pending, with the
target network in its accessibility label. It shows no validation or lookup-error text; invalid input or
an unsuccessful lookup leaves no address result and no loading indicator. The picker shows the
normalized name and checksummed receiving address before selection; Send retains the name as
in-memory display metadata beside the canonical address. Changing to an asset on a different chain
clears an ENS-derived recipient, and submission independently checks the resolution's chain/address
binding. A direct address or registered-account recipient can be reused across networks.

`ENSResolver` uses ENSIP-15 normalization, DNS encoding and namehash, then calls the current ENSIP-23
Universal Resolver (`0xeEeEEEeE14D718C2B47D9923Deab1335E144EeEe`) through the shared Ethereum-mainnet
RPC resolver and user override, validating `eth_chainId` first. Ethereum uses coin type 60; other EVM
chains below 2^31 request their ENSIP-11 chain-specific coin type. The client never substitutes an
Ethereum record for a missing chain record; any default-address behavior is the resolver contract's.
Missing/zero/malformed records and wrong-chain RPC replies fail explicitly. Names must contain a dot,
fit the 1,024-byte input/DNS bound, and have UTF-8 labels of at most 255 bytes.

EIP-3668 CCIP Read supports HTTPS GET templates and POST gateways, including HTTPS-only redirects.
Gateway data is passed back to the original Universal Resolver callback for contract verification;
it never becomes a receiving address directly. Sender matching, four callback rounds, eight advertised
gateways per round, 10-second request timeouts, and 1 MiB response bounds limit untrusted lookups.
Gateway sessions are ephemeral with no cookies, credential storage or persistent cache. Resolution
creates no pending approval, accesses no key and does not persist the entered name.

Submitting runs one native transaction pipeline rather than a dapp approval:
`WalletService.sendTransaction` canonicalizes the intent, resolves missing nonce/gas/fee fields,
validates the prepared transaction, signs the canonical digest through the account resolver (a fresh
`LAContext` device-owner prompt for the protected key), broadcasts with
`eth_sendRawTransaction`, verifies the node-returned hash, and records the submitted transaction in
the shared activity database. It holds the same per-account/per-chain submission claim as a dapp
send, so app and dapp sends cannot race the same pending nonce. Native sends carry the amount as
`value` and target the recipient directly; ERC-20 sends target the token contract and encode the
recipient in `transfer(address,uint256)` calldata. `SendTransfer` owns that intent mapping in the
core, so a caller cannot place the recipient in the transaction's `to` field while also sending
transfer calldata (which would call the recipient as a no-op and spend gas without moving tokens).
Wallet-owned sends are recorded with the reserved origin `wallet` and no pending request, so they
never enter the dapp approval queue; activity renders that origin as `Wallet`. Amounts convert
through decimal-string arithmetic (`TokenTransfer.rawUnits`) and reject more precision than the
asset supports rather than truncating.

Deferred for the send surface: swapping and physical-device/network-verified broadcast acceptance. The
sheet and core send path are covered hermetically; a live broadcast has not been run from the app UI.

`RPCOverrideStore` atomically persists one validated endpoint per decimal chain ID in the
App Group. Both the app and Safari handler construct their resolver from this store, and
the editor displays exactly one effective endpoint per chain. The user may replace it or
enter the Stupidtech endpoint explicitly; the editor requires HTTPS (except explicit loopback
development), reachability, and an exact `eth_chainId` match before saving. Network details do
not expose a separate restore-default action.
An approved add-chain request may also save its displayed first `rpcUrls` entry only when
the Stupidtech endpoint fails exact-chain validation and no existing override is present;
the suggestion must pass the same endpoint validation. If neither the default, an existing
override, nor a valid supplied fallback can serve the requested chain, approval fails before
the network metadata is recorded.
`NativeBalanceService` uses that same resolver and
formats and adds full-width 256-bit quantities without a BigInt dependency. `NetworkStore`
atomically persists custom metadata, imports legacy `customChains` names for visibility, and
continues to read and mirror the old `excludedFromBalance` preference so installed users
retain their Include choices. Manual network addition validates the entered RPC's exact
chain identity before saving it as a deliberate override. Raw private-key import
strictly validates a 32-byte secp256k1 scalar. Private-key reveal uses a fresh
operation-specific authentication prompt, is privacy-sensitive, clears after 60 seconds,
on actual backgrounding, and on navigation away, and copies only to a local expiring pasteboard.
The LocalAuthentication prompt's temporary `.inactive` scene phase does not clear a successful reveal.
Automatic old-format migration is attempted only when old material exists and no active
new-format wallet is registered. New wallet creation, raw private-key import, and BIP-39
English seed-phrase import all use one provisioning path: derive the EIP-55 account, save
the `.userPresence` key, authenticate a reload, sign and recover a fixed self-test digest,
and register the shared address only after proof succeeds. Cancellation, verification
failure, or App Group registration failure deletes the newly saved key. Seed import
validates the BIP-39 vocabulary and checksum, derives the 64-byte seed with
PBKDF2-HMAC-SHA512, and derives `m/44'/60'/0'/0/0` with project-owned BIP-32 logic backed by
CryptoKit and the existing vendored libsecp256k1 target. The standard Hardhat mnemonic
matches its independently known first private key and address.

If the active-wallet registration is absent but `SecItemAdd` finds a new-format item for
the imported account, provisioning treats it as keychain state retained across uninstall.
It never replaces or deletes that item: it authenticates the existing key, requires an
exact match with the imported secret, repeats the sign-and-recover proof, and only then
restores the shared address registration. A mismatch or cancelled authentication leaves
the existing item untouched and fails the import.

This retained-item recovery path is proven on a physical iPhone: the previously failing
private-key import authenticated and completed after an in-place install of the fix.

All production device key and seed stores explicitly select the preserved shared keychain access group.
Simulator and macOS package-test builds omit that explicit group because their ad-hoc/test processes do
not carry the production entitlement; iOS device and iOS-on-Mac builds use the production group.
The containing app and Safari extension both declare `NSFaceIDUsageDescription` because either process
can request access to `.userPresence`-protected wallet material. The authorization policy remains device
owner authentication, so the system may use Face ID or the device passcode rather than requiring
biometrics exclusively.

New connected-site approvals now persist a V2 grant keyed by normalized scheme, hostname,
effective port, and Safari profile identifier when `SFExtensionProfileKey` is present.
Canonical pending requests also persist that native profile identifier; list, summary,
status, approve, and reject operations are profile-filtered, and approval rejects a profile
change as a binding mismatch. The profile identifier comes only from Safari's native
extension context and is never accepted from page JavaScript. The old hostname dictionary
continues to be mirrored for old-app readability. By explicit product-owner decision,
pre-existing hostname-only entries remain authorization grants until that site reconnects
or is disconnected; once a domain has any V2 grant, requests must match its exact V2
origin/profile rather than falling back to the hostname entry.
- `StupidWalletCore`: shared value types, method classification, origin normalization,
  a canonical pending-request store, real `Signing` (KeychainSigner) plus fresh-`LAContext`
  keychain access as the single device-owner authentication boundary.
- `StupidWalletSafari`: a native Safari Web Extension handler (`NSExtensionRequestHandling`)
  that bridges flat JSON envelopes to `StupidWalletCore`.
- A Safari Web Extension resource set (`manifest.json`, MAIN-world `provider.js`,
  isolated-world `bridge.js`, MV3 `background.js`, and `popup.html`/`css`/`js`) packaged at
  the appex root through `stupid-app.yml` `extensions:`/`resources:`.
- EIP-6963 discovery follows the full request/announce handshake: the MAIN-world provider
  announces during initialization and re-announces whenever a dapp dispatches
  `eip6963:requestProvider`. Each page session uses a UUIDv4 provider identifier and frozen
  provider metadata. The current manifest is `0.1.54`; the EIP-6963 reannounce behavior introduced
  in `0.1.20` invalidated the earlier one-shot discovery script, which could be missed when an MIPD
  consumer initialized after the wallet. Provider session UUID generation uses
  `crypto.getRandomValues` when secure-context-only `crypto.randomUUID` is unavailable, preserving
  injection on LAN-hosted HTTP development fixtures.
- One hand-drawn upward-arrow identity is used for the containing-app icon, Safari extension
  icons, EIP-6963 provider discovery, and the in-page request hint. The canonical 1024-point
  app asset is `Resources/AppIcon.png`; generated browser sizes remain in the extension
  resource set. Safari's action uses dedicated transparent 16-, 19-, 32-, and 38-pixel
  black toolbar icons. Safari may apply its system-blue active-state tint because the artwork is
  intentionally monochrome; preserving the black-and-white identity takes precedence over
  avoiding that platform tint.
- A compact in-page, non-authoritative Safari notice plus a toolbar badge as the request
  prompt. The notice tells the user to open `stupid wallet` from Safari and remains
  non-interactive; review and approval stay exclusively in the toolbar popup.
- `PrototypeDapp/` — a wagmi v3 + viem + React + Vite test dapp (`bun create wagmi
  --template vite-react`) exercising connect, `personal_sign`, `eth_signTypedData_v4`,
  `eth_sendTransaction`, generic `eth_blockNumber` passthrough, `wallet_switchEthereumChain`, and disconnect against the injected
  provider. Dev server runs `--host` on port 5173 for the physical iPhone.

As of Gate 5 fixing: the signing path reads the `.userPresence` keychain exactly once, only
at the moment of signing; `Signer.hasKey()` resolves the active wallet from the non-secret
shared App Group file (`WalletStore.wallet-address.conf`) and never presents Face ID.
Registry readiness uses `KeychainKeyStore.contains` with a fresh non-interactive `LAContext`;
`errSecInteractionNotAllowed` proves the exact protected item exists without releasing it or
presenting authentication UI.
`WalletService`/signer are built lazily per native message so a wallet created after the
extension started is resolved. The background ↔ bridge boundary uses a stable envelope so
structured EIP-1193 errors surface on the dapp; the method casing is normalized in
`background.js` so approval methods do not fall through to RPC passthrough. `WalletFactory`
creates a new wallet at runtime.

The prototype is gate-complete through Gate 5. The wagmi flow is proven on both
the iOS simulator and physical iPhone: connect; personal-sign and typed-data signatures;
complete legacy transaction signing and broadcast plumbing (including live Base network
acceptance); queue ordering; and disconnect followed by a fresh connect approval. The
simulator run fixed a JavaScript casing bug that
sent `eth_chainId` to passthrough and a transaction quantity parser that rejected canonical
odd-nibble JSON-RPC quantities such as `0x0`.
It preserves the identity, security, and documentation rules and its
Safari messaging/popup/Face ID, JSON/RPC proxy, key/transaction/crypto primitives,
old-format migration, canonical approval protocol, and real keychain signing all work.
The physical device remains the authoritative surface for provisioning and keychain-group
continuity.

The wagmi fixture now includes mainnet and Base. WebExtension manifest `0.1.10` invalidates
the previous approval-routed switch worker. Simulator verification proved immediate Base →
Ethereum → Base switches, `chainChanged`/wagmi updates, no popup/authentication or pending
switch record, App Group persistence, and Safari reload still reporting Base. Live Uniswap
verification found that the worker normalized
method names for classification and accidentally forwarded the normalized spelling to the
case-sensitive RPC. For example, `eth_blockNumber` became invalid `eth_blocknumber`, so
Uniswap failed before requesting the swap transaction. Passthrough now forwards the
original method string unchanged while retaining normalized classification. A funded
simulator ETH-to-USDC swap on Base then completed through canonical review, authenticated
signing, broadcast, and a successful receipt with the expected USDC transfer.

The reverse Uniswap path is also proven on the simulator. Its initial USDC allowance
transaction succeeded, but the following Permit2 typed-data request exposed two bugs:
popup code rendered a structured error as `[object Object]`, and EIP-712 converted integer
values through host `Int`, rejecting Permit2's maximum `uint160` allowance and `uint48`
fields. Popup errors now read the structured message, and unsigned EIP-712 integers parse
up to 256 bits with declared-width validation. A Permit2 digest matches viem, service-level
approval signs and consumes it, and a live USDC-to-ETH swap completed with a successful
Base receipt. One preceding broadcast returned a hash but did not propagate to either the
configured RPC or an independent node; both pending/latest nonces remained unchanged, so a
fresh canonical replacement at the same nonce was safe and mined.

The existing implementation in `../ios-wallet` is a behavior and migration reference,
not a codebase to copy wholesale. It contains useful feature work, protocol handling,
and persisted formats, but its confirmation, RPC-routing, dependency, and concurrency
boundaries are intentionally being redesigned.

### Usage Metrics

The app, Safari extension and Chrome helper report anonymous usage and errors to stupid metrics
(`metrics.stupidtech.net`, a separate Stupid Tech service; dashboard app id
`co.za.stephancill.stupid-wallet`). `StupidWalletCore/WalletMetrics.swift` is the only file that names
events; each process calls `WalletMetrics.configure(surface:)` (`app`, `safari`, `chrome`) and every
event carries that `surface` prop. Processes that never configure (tests, proof hosts) record nothing.

- `transaction` {kind `send`/`batch`, source `app`/`dapp`, chain (decimal), outcome} from
  `WalletService.approve` (dapp `eth_sendTransaction`/`wallet_sendCalls`) and
  `WalletService.sendTransaction` (in-app Send).
- `signature` {kind `message`/`typed_data`/`siwe`, outcome} and `request` {kind `connect`/`chain`,
  outcome} from the same approval path. A record that cannot be read before approval is `request`
  {kind `unknown`}.
- Outcomes: `ok`; `cancelled` when device-owner authentication was dismissed; `rejected` from
  `WalletService.reject`, which also covers rejections the extension issues for closed or navigated
  tabs; `error` otherwise. Every `error` also records an issue named `<event>_failed` whose message is
  the error's type and case (`StupidMetrics.describe`) and whose props add the JSON-RPC `code` for
  `WalletError.rpc`. A retried approval after a node rejection counts each attempt.
- `transaction_result` {chain, status `confirmed`/`reverted`/`dropped`/`replaced`} when activity
  refresh resolves a broadcast transaction; non-confirmed statuses also record a
  `transaction_not_confirmed` issue.
- `session_start` and MetricKit crash, hang and exit reports come from the package itself.

Privacy: props are kinds, decimal chain IDs, outcomes and JSON-RPC codes only. Never send addresses,
origins, hashes, amounts, payloads, node error messages, or `localizedDescription`. Settings → Share
Usage Data stores the opt-out in App Group `UserDefaults` (`metrics.disabled`), so it also governs the
extension and helper; each process re-applies it on configure (the extension on every native message).
Turning it off drops each process's queue and install id. The app, extension and helper each have their
own install id, so dashboard install counts are per surface. The extension and helper never receive
UIKit lifecycle notifications: the Safari handler sends after each `approve`/`reject` response, and the
Chrome helper sends when Chrome disconnects; both also send every five minutes while running.

`StupidMetrics` is a SwiftPM package dependency from its public repository
(`https://github.com/stephancill/stupid-metrics-swift`), pinned in `Package.resolved`; `stupid-app` builds
package dependencies from 0.0.27. The tracked `Mac/` XcodeGen project declares the same package
(`packages:` in `Mac/project.yml`, pinned in the project's `xcshareddata/swiftpm/Package.resolved`).
To update it, tag a release there, run `swift package update stupid-metrics-swift`, regenerate the
Mac project, and commit both resolved files.
The App Store privacy answers must declare Diagnostics and Usage Data (not linked to the user, not used
for tracking) before a build with metrics is submitted.

## Prototype Notes

The prototype is deliberately mock in several places and must not be confused with
gate-proven behavior:

- Pending requests are stored in the shared App Group container.
- `personal_sign`, `eth_signTypedData_v4`, and `eth_sendTransaction` sign through the real
  `KeychainSigner` (shared-keychain key + vendored secp256k1). On a fresh install with no
  key present, signing reports `notReady` rather than mocking.
- The Face ID/passcode step is a real `LAContext` device-owner prompt on both device and
  simulator. Popup-to-approval binding for the full Gate 5 flow is proven on-device.
- The service worker keeps its pending map in memory for completion routing; durable
  delivery across suspension is verified by the native store + polling.

## Product Goal

Build a small, auditable iOS wallet distributed with a Safari Web Extension that:

1. Creates or imports local wallet groups, including seed-backed groups with multiple derived
   Ethereum accounts and single-account private-key groups.
2. Injects a standards-oriented EIP-1193 provider with EIP-6963 discovery.
3. Keeps Safari in the foreground while the user reviews and authenticates signing.
4. Uses a Safari-owned toolbar popup for review and a native Face ID or device-passcode
   prompt as the final authorization boundary.
5. Explicitly handles wallet-owned RPC methods and forwards all other JSON-RPC methods
   unchanged to the selected chain's RPC endpoint.
6. Uses `https://evm.stupidtech.net/v1/{decimalChainId}` by default for every EVM chain.
7. Allows deliberate, validated per-chain user RPC overrides.
8. Preserves the existing production app identity and migrates an installed wallet
   without requiring the user to re-import it.
9. Minimizes third-party code and keeps the remaining cryptographic dependency pinned,
   vendored, auditable, and replaceable.
10. Allows the iOS TestFlight app to run on Apple Silicon Mac and expose the same bundled
    Safari Web Extension to macOS Safari.

There is one iPhone-only iOS target (`deviceFamily: iphone` in `stupid-app.yml`). On Apple
Silicon Mac it runs in Apple's iPhone compatibility environment with its bundled iOS Safari
extension. iPadOS runs the same iPhone layout in compatibility mode rather than a separate
iPad layout. `ThisDeviceOnly`
keychain material and App Group containers do not synchronize between an iPhone and a
Mac; using the same account on both requires an explicit user-authorized import on the Mac.

## Locked Product Decisions

- The containing app keeps the production bundle identifier
  `co.za.stephancill.stupid-wallet`.
- The user-facing product name is rendered as `stupid wallet`; Swift products, targets,
  modules, and existing bundle identifiers retain their established casing.
- The Safari extension keeps the production release identifier
  `co.za.stephancill.stupid-wallet.extension`.
- Every release keeps the containing app and Safari extension
  `CFBundleShortVersionString` values identical. `stupid-app release bump` keeps
  `CFBundleVersion` build numbers in lockstep but does not synchronize marketing versions.
- Shared preferences and migration data keep the App Group
  `group.co.za.stephancill.stupid-wallet`.
- The existing team-prefixed keychain access group remains authoritative. Do not invent
  a second access group or silently move key material outside the shared group.
- The minimum deployment target remains iOS 17 unless a concrete API requirement changes
  it and this document records that decision.
- Do not add a native macOS or Mac Catalyst target unless the iOS compatibility path
  fails a concrete requirement that cannot be fixed in the existing iOS target.
- The iOS app and extension retain their existing package products, bundle identifiers,
  App Group, keychain groups, `NSExtensionRequestHandling` entry point, and web resources
  when installed on Mac through TestFlight compatibility.
- Signing confirmation uses the Safari toolbar popup followed by Face ID or device
  passcode authentication.
- The webpage must never be the security boundary for signing approval.
- A fully native SwiftUI transaction-details screen is not required for the primary
  Safari flow because iOS does not allow a Safari Web Extension handler to present an
  arbitrary app view over Safari.
- Widgets and Live Activities are not part of the signing authorization boundary. They
  may be reconsidered for status display only after the core flow is proven.
- The first usable milestone is the Secure Wallet Core defined below. Full parity with
  `../ios-wallet` is deliberately phased.
- The app uses Face ID or device passcode (`userPresence`) for signing rather than a
  biometrics-only policy.
- Authentication uses a fresh context for every signing operation. Authentication
  reuse and unlocked-key caching are prohibited.
- The default RPC resolver supports every chain through `evm.stupidtech.net`; the app
  does not maintain a hardcoded allowlist of RPC-capable chains.
- Dapp-supplied RPC URLs never silently replace the user's selected endpoint.
- Prefer failing loudly over fallback behavior that weakens signing, origin validation,
  chain validation, or key protection.
- Planning documents use ordered dependencies and acceptance gates, not timeline
  estimates.
- Wallet groups are seed-backed with accounts derived at `m/44'/60'/0'/0/{index}`,
  private-key-backed with exactly one account, or watch-only with one public address and no secret.
- Wallet-group and account labels are editable, non-authoritative display metadata. Addresses and group
  IDs remain the identity for signing, grants, activity, migration, and canonical requests.
- Removing a seed-derived account deletes only its registration and live account-bound state, preserves
  the seed and activity, and never reuses its derivation index. A retained account-zero seed identity
  prevents duplicate group import after account-zero removal. The final seed account requires complete
  group deletion; removing a private-key account deletes its one-account group and key. Removing a
  watch-only account deletes its group and account caches without accessing a secret.
- Existing installations adopt their proven account as a one-account private-key group. Shipped
  formats did not retain seed phrases and must not be treated as expandable seed groups.
- Home account selection is independent from the default account proposed for new dapp connections.
- Connection grants bind account + normalized origin + Safari profile. Multiple accounts may retain
  grants for the same origin/profile, while exactly one granted account is active there.
- The active plain-connect request may select an existing account from the popup sticky bar. The
  popup never creates accounts and never rebinds SIWE, signing, sending, batch, or chain requests.
- Future popup approve/reject messages include the native summary revision in addition to request ID
  and decision, so a stale popup cannot decide a connect request after another popup rebinds it.
- A popup selection becomes the default for future new connections only after Connect succeeds;
  rejection and failure leave the prior default unchanged, and existing grants remain intact.
- The containing-app Accounts sheet remains open after selecting or deriving an account. New/imported
  wallet groups require a name and return to the Accounts list without dismissing it or implicitly
  changing home selection.

## Existing App Findings

The old app has three Xcode targets: the containing SwiftUI app, a Safari Web Extension,
and unit tests. Shared Swift code is compiled into both app and extension. The Web
Extension currently uses four request layers:

1. `safari/Resources/inject.js` installs EIP-1193/EIP-6963 in the page's MAIN world.
2. A React content script bridges requests and mounts confirmation UI into a Shadow DOM.
3. `safari/Resources/background.js` classifies methods and holds pending requests.
4. `safari/SafariWebExtensionHandler.swift` reads shared state, signs, and calls RPCs.

Features worth retaining or deliberately re-evaluating include:

- Wallet creation and private-key or seed-phrase import.
- Authenticated private-key backup.
- Connected-site authorization and disconnect.
- EIP-1193 and EIP-6963 provider behavior.
- `personal_sign`, `eth_signTypedData_v4`, and `eth_sendTransaction`.
- SIWE through `wallet_connect`.
- EIP-5792 calls and EIP-7702 authorizations.
- Network selection and custom RPC URLs.
- Aggregate native-token balances.
- ENS name and avatar display.
- SQLite-backed transaction and signature activity.
- Transaction receipt polling.
- Simulation, ABI decoding, and clear-signing previews.

Known weaknesses that the rebuild must not reproduce:

- The current approval UI is controlled by an in-page React tree. Shadow DOM reduces
  accidental CSS leakage but cannot stop the page from obscuring, removing, or imitating
  the wallet.
- JavaScript approval is not cryptographically bound to the exact native signing input.
- Supported methods are duplicated across provider, content UI, background worker, and
  native switches, causing ordinary node methods to fail as unsupported wallet methods.
- Native, modal, and ENS code use different RPC sources.
- Chain additions and switches mutate global state without one authoritative native policy.
- The generic JSON-RPC helper casts results to expected Swift types and loses arbitrary
  JSON values, `null`, and structured node errors.
- Pending requests live only in an in-memory service-worker `Map`, which is not durable
  across Manifest V3 worker suspension.
- The dependency graph is substantially larger than the product requires.

## Feature Scope

### Secure Wallet Core

The first usable milestone includes:

- Create one wallet.
- Import a raw private key or BIP-39 seed phrase and derive the standard first Ethereum
  account.
- Preserve or migrate an existing installed wallet.
- Display the account address and aggregate native-token balance across included networks.
- Manually import and display tracked ERC-20 balances on Home, with shared Settings → Tokens
  management and account-specific stale-while-revalidate caches.
- Send the native currency or a tracked ERC-20 from the Home token screen through a wallet-owned
  sheet and the shared native transaction pipeline.
- Import public addresses as watch-only accounts for the containing-app balance and portfolio views.
- Authenticated private-key backup with explicit warnings and no persistent plaintext.
- Connect, list, and disconnect authorized sites.
- EIP-1193 request transport and EIP-6963 discovery.
- `eth_requestAccounts`, `eth_accounts`, `eth_chainId`, and `net_version`.
- `personal_sign`.
- `eth_signTypedData_v4`.
- `eth_sendTransaction` with legacy and EIP-1559 serialization.
- Confirmed `wallet_addEthereumChain`; authorized immediate `wallet_switchEthereumChain`.
- Durable site connect/disconnect grants (legacy `connectedSites` key) with
  eth_accounts/eth_requestAccounts gating and app-side list/detail/disconnect UI.
- Generic passthrough for all methods not explicitly handled or denied.
- Stupidtech default RPC resolution and validated per-chain user overrides.
- SQLite-backed transaction and signature activity.
- Receipt polling for submitted transactions.

### Chrome On macOS

Approved, proof-gated implementation scope:

- Reuse the EIP-1193/EIP-6963 provider, isolated bridge, canonical toolbar popup, wallet-owned method
  policy, and `StupidWalletCore` rather than creating a separate wallet implementation.
- Keep the current iOS-on-Mac wallet app. Ship a minimal Developer-ID-signed and notarized macOS
  native-messaging helper package and Chrome extension with no second wallet UI.
- Keep all key access, canonical pending authority, LocalAuthentication, signing, RPC policy, and
  activity persistence native. No private-key operation enters JavaScript or WebAssembly.
- Derive dapp origin from trusted Chrome sender context, generate an extension-owned profile identity,
  reject incognito initially, and bind canonical requests to origin, profile, account, chain, method,
  payload digest, revision, expiry, and unconsumed state.
- Route popup decisions through the service worker's `connectNative()` port while retaining native
  persistence as authority across popup, worker, browser, and host lifecycles.
- Extend `stupid-app` as the build, signing, packaging, and release authority. Do not add an Xcode
  project or independent release path.
- Complete the ordered transport, shared-store, authority/profile, physical-Mac authentication,
  end-to-end wallet, and release gates in `docs/chrome-extension-feasibility.md` before claiming
  production readiness.

### Multiple Wallet Groups And Accounts

Implemented next-scope. Gates A through H are complete. Gate H's physical-iPhone multi-account
lifecycle, foreground authentication, cross-profile/device-lock acceptance, and Mac compatibility
Safari account model are complete:

- Only Dawn v1 is a supported migration source. The current rebuild v2 is unsupported, and its
  `wallet-address.conf`, `sw2.walletAddress`, `connectedOriginsV2`, singleton balance cache, and
  `PendingRequests` records must not be adopted into a new registry. Keep `wallet-address.conf` only as
  the fail-closed downgrade projection after registry creation.

- Gate A foundation currently implements `WalletRegistry`, wallet-group/account/lifecycle types, strict
  schema and EIP-55 validation, monotonic revisions and seed derivation high-water checks, the
  `.migrating` readiness barrier, cross-process registry locking, and projection-first journaled
  persistence/recovery. It also implements the atomic `ConnectionState` authority: account-specific
  exact/legacy grants, active mappings, a separate connection default, durable connect-commit markers,
  cross-field validation, revision-checked locked updates, Dawn hostname migration, and the legacy
  `connectedSites` mirror. The account-bound `BalanceCache` persists a versioned per-account dictionary
  and rejects singleton payloads. Wallet registry adoption orchestrates the `.migrating` barrier: it
  authenticates only the Dawn account, adopts registry/connection/fallback state with an empty account
  cache, and commits `.complete`. Every app and extension entry now requires that complete validated
  state. Unsupported pending bindings are not migrated, listed, terminalized, or used for activity
  enrichment. New pending records carry the approved account-inclusive binding version 2 and a
  required monotonic revision. The adoption claim uses synchronous `NSFileCoordinator` write
  coordination on a stable App Group URL; canceled access fails closed. Deterministic interruption
  tests now cover registry journal/projection/authority, connection authority, account-bound cache,
  fallback removal, and adoption-state commits. A separate child process also proves the registry
  file-coordination claim excludes another process. A physical containing-app/Safari-extension test
  also proved exclusion without either process being terminated: iOS granted the app a File
  Coordination suspension assertion for a 45-second diagnostic claim, the extension did not enter the
  accessor during that claim, and a fresh popup request entered and completed immediately after
  release. Runtime Safari multi-account signer selection, popup connection selection, and
  origin-scoped provider account lifecycle are implemented by Gates E, F, and G. Rebuild source resolution, V2 grant ingestion, singleton
  cache migration, and retained rebuild-request migration have been removed.

- A historical simulator upgrade investigation started from a UI-created pre-multi rebuild wallet with a
  singleton balance cache and retained signed-message activity. Installing the current build in place
  preserved the compatibility projection, produced one complete private-key group, migrated the cache
  to one account entry, retained activity, and restored the wallet UI after fixing missing-revision
  decoding. This does not close upgrade acceptance: ad-hoc simulator app and extension processes did
  not share the App Group `UserDefaults` grant domain even before upgrade, so the old containing app
  itself showed no connected apps after Safari connected successfully. Grant migration, real
  app/extension lock exclusion, and old Dawn keychain migration still require a properly signed
  physical-device upgrade. This historical investigation does not contribute migration acceptance
  because v2 upgrades are out of scope; the separate Dawn v1 physical upgrade and production
  app/extension coordination proof completed Gate A.

- Add a versioned App Group wallet registry with seed and private-key group invariants, a separately
  persisted home-selected account, authenticated migration, recoverable group deletion, and a
  commit-forward journal that updates the fail-closed rebuild projection before registry authority.
- Keep the registry `.migrating` until Dawn key, connection, activity/network, projection, and
  downgrade-fallback adoption all validate; app and extension request handling fails closed until it
  becomes `.complete`.
- Treat `sw2.walletAddress` only as downgrade residue to remove and verify absent, never as a migration
  input. Do not enable seed groups or additional accounts until Dawn adoption completes.
- Generate and import BIP-39 seed groups, retain only protected entropy, and derive arbitrary
  unhardened address indexes under `m/44'/60'/0'/0` without persisting child private keys.
- Migrate every supported Dawn v1 installed account to one private-key group without changing its
  address, keychain identity, activity, grants, or installation-wide network preferences. Dawn has no
  supported singleton balance cache, so its new account-bound cache starts empty.
- Open an account picker from the home account-menu address and support selecting existing accounts,
  deriving the next seed account, creating a seed group, importing a seed, and importing a private
  key.
- Add a top-right Edit/Done mode to that picker for wallet-group/account labels and destructive account
  removal. Persist account deletion through an account-level `.deleting` barrier before cleaning its
  pending requests, grants, active/default mappings, and cache; preserve seed entropy and derivation
  high-water state.
- Registry schema 2 strictly requires labels, account lifecycle, and seed identity. Schema 1 migrates
  through the projection-first journal in one revision, assigning deterministic `Wallet N` and
  `Account N` labels while preserving group/account identity and seed derivation high-water state.
  Missing schema-2 lifecycle metadata fails closed rather than reactivating an account.
- The Accounts sheet keeps separate Close and Edit/Done controls, hiding Close while editing. Native
  list edit mode supplies the standard red removal control and trailing Delete action. Wallet section
  headers and account labels edit in place with dotted underlines identifying editable fields, plus
  confirmed destructive removal.
  Selection and derivation leave the sheet open; named additive create/import flows pop back to the
  list and preserve the prior home account. The Safari review popup's sticky action bar renders the
  account blockie followed by the current label when available, falling back to the shortened address;
  the full address remains the canonical request identity and hover metadata.
- Individual seed-account deletion marks the registration `.deleting`, immediately removes it from
  signer/provider/home/default resolution, terminalizes pending authority, removes connection and
  balance state, and then removes only the registration. The seed identity and next derivation index
  remain reserved. Private-key accounts and final seed accounts route through complete group deletion.
- Scope containing-app balance, Activity, Connected Apps, Settings, authorizations, and private-key
  export to the home-selected account.
- Replace the runtime origin/profile-only grant store with atomic account + origin + profile connection
  state that retains multiple account grants, one active account per origin/profile, and a separately
  persisted default for future connection prompts. Do not migrate `connectedOriginsV2` records.
- Read registration and connection state under registry-then-connection locks whenever both determine
  account visibility. Group deletion removes grants, active mappings, and repairs the default in one
  connection-state revision after the group becomes inactive.
- Resolve every Safari signing/sending account from the requesting origin/profile's active grant,
  not the containing app's home selection or the future-connection default.
- Make only the active plain-connect sticky account selectable in the popup. Native code performs a
  claimed, revision-checked, account-inclusive canonical rebind; successful approval of the reviewed
  revision atomically commits the grant, active origin account, future default, and request result.
- Preserve provider `requestKey` plus immutable page-intent digest across a connect rebind while
  replacing only the account-inclusive approval binding. New runtime records require binding version 2;
  unsupported rebuild records fail closed and are not migrated into the queue.
- Persist a connect commit marker in the same atomic connection-state revision as grant, active
  account, and default changes, then reconcile pending consumption from that marker after interruption.
- Use the plan's fixed cross-process order: registry-adoption claim, sorted group lifecycle claims,
  request claim, registry lock, connection lock, prepare lock, then account/chain submission claim;
  state locks never span authentication or network RPC.
- Keep origin/profile-scoped provider account state and `accountsChanged` bound to native
  `visibleAccounts`; never broadcast another site's account.

The complete design, migration rules, lock domains, file-level work, gates, and verification matrix
are maintained in `docs/multi-account-implementation-plan.md`.

### Gate 7 Parity

Implemented after the Secure Wallet Core gates passed:

- SIWE capability handling in `wallet_connect`, with exact EIP-4361 message persistence,
  strict origin/domain/URI/date validation, HTTPS except loopback HTTP, and rejection of
  unsupported `wallet_connect` capabilities.
- EIP-5792 `wallet_sendCalls`, `wallet_getCallsStatus`, and capability reporting for
  atomic batches on every configured network. Shipped v1 request
  compatibility and canonical v2 requests share one native validation and approval path.
- Wallet-owned EIP-7702 authorization management. Dapps cannot request arbitrary
  authorization signatures or replace foreign/malformed account code through
  `wallet_sendCalls`.
- Delegation is restricted to the reviewed eth-infinitism `Simple7702Account` at
  `0xe6Cae83BdE06E4c305530e199D7217f42808555B`. The runtime hash is pinned to
  `0xcc7b633aef4b2543cb8f37522adf1a401f910f0f6b2430c1eecc11f401ccfcf3` and must match
  before estimation or authorization on every configured chain. Capability reporting accepts
  either that verified runtime or a missing implementation with the hash-verified canonical
  deployment factory available; foreign implementation code is never reported as supported.
- If the implementation is absent, an approved atomic batch first deploys the exact reviewed
  creation code through the hash-pinned canonical CREATE2 factory, waits for a successful
  receipt, verifies the resulting runtime, and only then fetches a fresh nonce for the type-4
  authorization batch. Settings exposes the same deployment as an explicit Authorizations action.
- Positive runtime verification is persisted by chain and exact RPC endpoint to avoid repeated
  `eth_getCode` checks without carrying verification across endpoint changes. Changing or restoring
  that chain's RPC endpoint also invalidates the entry. Loopback RPCs are never persisted because a
  local chain can reset while retaining the same URL, including in the Settings status path.
- Safari sends and batches plus Settings deployment, enable, and revoke operations acquire one
  cross-process submission claim per account and chain before RPC preparation and retain it through
  broadcast. The batch's nested just-in-time deployment reuses the already-held boundary rather
  than reacquiring it. A competing operation fails as busy instead of signing the same pending nonce.
- First-delegation estimation uses the hash-verified runtime through an RPC state override. The
  display-only popup estimate can use runtime extracted and hash-checked from the pinned deployment
  artifact before that implementation is deployed, and overrides account balance so the requested
  call value cannot prevent gas estimation. Approval uses real code and balance. A signed
  authorization is never disclosed for estimation; the two protected signatures are created only
  after RPC preparation succeeds.

### Later Parity

Still deferred:

- Reverse ENS account-name display and avatars (forward recipient resolution is implemented).
- Batch-call simulation and balance-diff previews beyond the single-send fungible
  Transfer-log summary.
- ABI and contract metadata resolution.
- Rich activity detail and status surfaces.

Deferred functionality must not distort the core request, approval, key-storage, or RPC
boundaries in anticipation of future use.

## Recommended Project Layout

The intended SwiftPM products and targets are:

```text
StupidWallet              containing iOS SwiftUI app
WalletCore                shared value types, storage, RPC, signing, and policy
StupidWalletSafari        native Safari Web Extension handler
CSecp256k1                vendored C cryptographic target
ENSNormalize             copied ENSIP-15 normalization and embedded Unicode tables
StupidWalletTests         package unit tests where supported
```

On Apple Silicon Mac, TestFlight distributes this same iPhone-only iOS app and bundled
`StupidWalletSafari` extension through Apple's iPhone compatibility path. There
is no separate Mac SwiftPM product or web-resource fork. Extension-capable local installation
requires Xcode or TestFlight because `stupid-app run --mac` rejects extension-bearing apps.

The intended resources are:

```text
SafariExtension/
  Info.plist
  SafariExtension.entitlements
  Resources/
    manifest.json
    provider.js
    bridge.js
    background.js
    popup.html
    popup.css
    popup.js
```

`stupid-app.yml` declares `StupidWalletSafari` in `extensions:` and lists the extension
resource directory as a raw resource. `stupid-app` builds the extension product with
`_NSExtensionMain`, assembles `PlugIns/StupidWalletSafari.appex`, and signs nested bundles
leaf-first with the extension's profile and entitlements.

Keep boundaries explicit:

- `StupidWallet` owns user-driven setup, settings, network preferences, connected sites,
  backup, and activity views.
- `WalletCore` owns all canonical request types, validation, key access, hashing,
  transaction encoding, RPC transport, and persistent stores.
- `StupidWalletSafari` translates native messages into `WalletCore` operations. It must
  not contain a second implementation of wallet policy or Ethereum encoding.
- JavaScript owns EIP-1193 compatibility, Safari messaging, popup rendering, and routing
  completion back to the requesting tab. It never receives private keys or performs
  signing.

## Safari Request Flow

### Non-approval request

1. The MAIN-world provider receives `ethereum.request({ method, params })`.
2. It posts an envelope with a cryptographically random request ID to the isolated-world
   bridge. Messages are accepted only from the same window and origin.
3. The bridge forwards to the background worker.
4. The background worker derives the authoritative top-level origin and tab identity
   from Safari's `sender`; it ignores origin metadata supplied by the page.
5. The method classifier either handles the request locally/natively or proxies it to
   the selected RPC.
6. The bridge posts the structured result or error to the original page request.

`wallet_switchEthereumChain` follows this non-approval path: native code requires an active
wallet and an exact connected-origin/profile grant, validates `[chainObject].chainId`,
serializes and persists the switch, and returns `null`; the worker then broadcasts
`chainChanged`. It never accesses the private key.

### Approval request

1. The background worker sends the authoritative origin, tab identity, method, params,
   and request ID to native code as a prepare operation.
2. Native code validates and canonicalizes the request, computes a payload digest, and
   persists a one-time pending record in the App Group with an expiry. For sends, missing
   nonce/gas fields remain unresolved so queued requests do not snapshot the same values.
3. Native returns the canonical pending ID. The isolated bridge retains it only for the lifetime
   of the page request and polls native status through the worker. The App Group pending store is
   authoritative; browser storage does not hold approval authority or sensitive payloads.
4. Safari updates the extension badge. An optional minimal in-page notice may tell the
   user to open the wallet extension, but it cannot approve or alter the request.
5. The user opens the toolbar popup. On macOS it requests the canonical, display-safe list directly
   from native code, with the worker route retained as an iOS-compatible transport fallback.
6. On approval, the popup sends only the request ID, displayed revision, and decision. Native code
   reloads the canonical record and verifies its origin, chain, account-inclusive payload digest,
   revision, expiry, and unconsumed state. It never accepts canonical params from the popup.
7. For sends, native code resolves missing nonce, gas limit, and fee values through the
   active RPC immediately before signing while retaining the immutable approved intent.
   It then creates a fresh `LAContext`, requests device-owner authentication, and performs
   signing only after authentication succeeds.
8. Native code durably consumes the pending request and returns the result. Under multi-account Gate F,
   plain connect first writes its result marker atomically with grant/active/default connection state,
   so interruption before pending consumption recovers the same result rather than creating a grant
   that can later be rejected.
9. The originating isolated bridge observes the consumed or rejected record through native status
   polling and resolves the matching page request. Navigation or tab closure destroys that page
   session, so a result is never delivered to a different page.

Pending requests must expire, survive service-worker suspension, reject replay, and have
a deterministic policy for concurrency. The initial policy is one active approval
surface at a time with additional requests queued in creation order.

## RPC Method Policy

There is one method classifier shared conceptually by JavaScript and native code. Native
code remains authoritative.

### Explicitly handled methods

- Account and connection: `eth_requestAccounts`, `eth_accounts`, `wallet_connect`,
  `wallet_disconnect`.
- Chain state: `eth_chainId`, `net_version`, `wallet_addEthereumChain`,
  `wallet_switchEthereumChain`.
- Signing and sending: `personal_sign`, `eth_signTypedData_v4`,
  `eth_sendTransaction`.
- Deferred methods become explicit only when implemented and tested.

### Explicitly denied methods

Methods that would expose unsafe or ambiguous signing behavior return EIP-1193 error
code `4200` until a concrete reviewed design exists:

- `eth_sign`.
- `eth_signTransaction`.
- `eth_signTypedData`, `eth_signTypedData_v1`, and `eth_signTypedData_v3`.

### Passthrough methods

Every method not explicitly handled or denied is forwarded unchanged to the active RPC
endpoint. This includes ordinary `eth_*`, `net_*`, `web3_*`, and provider-specific node
methods. Do not add read methods to an allowlist merely to make a dapp work.

Routed passthrough is native: the extension's background worker dispatches unhandled
methods to the `passthrough` native action, which `WalletService` forwards through the one
`RPCResolver`/`RPCClient` (so reads, sends, polling, and passthrough share the same
endpoint hierarchy). Structured node errors and `null` results return untouched to the
page.

The proxy must preserve:

- Arbitrary nested JSON objects and arrays.
- String, number, Boolean, and `null` results.
- Node error `code`, `message`, and `data`.
- Transport failures as distinct wallet/provider errors.
- Request cancellation and a bounded timeout.

Use an internal `JSONValue: Codable, Sendable, Equatable` representation or equivalent;
do not use generic result casts such as `result as? T`.

Standard provider errors use the relevant EIP-1193 codes, including `4001` for user
rejection, `4100` for unauthorized account access, `4200` for intentionally unsupported
wallet methods, and `4900`/`4901` for connectivity failures where applicable.

## Network And RPC Model

For chain ID `N`, the default RPC URL is:

```text
https://evm.stupidtech.net/v1/N
```

`N` is decimal. A chain does not need to be present in a bundled registry for RPC access.
Metadata such as display name, native currency, and explorer URL is optional and may come
from confirmed dapp suggestions or user settings.

`NetworkStore` initially seeds four bundled networks and merges metadata from confirmed
add-chain requests, successful switches, manual additions, and legacy `customChains` names.
Switching to a chain is sufficient to make it visible in Settings. The Include in Total
Balance preference defaults on, preserves the legacy `excludedFromBalance` values, and gates
native fetching and native home-screen aggregation. Tracked ERC-20 balances are independent of
that preference. Manual additions require a name, chain ID, and an
RPC URL that passes the same HTTPS, reachability, and exact-chain validation as an edited
override. Any configured network can be deleted. Removal persists by chain ID so an initial seed or
legacy entry does not reappear; a later explicit add-chain approval, successful switch, or manual
addition restores it. Selection does not make a network undeletable.
Deletion recoverably clears tracked tokens and their cached balances across all accounts before
any explicit restoration; readding a network does not restore its removed tokens.

Each chain may have one validated override. Saving an override requires:

- A syntactically valid URL.
- HTTPS, except for an explicit development-only loopback HTTP path.
- A successful `eth_chainId` response.
- Exact equality between the endpoint's chain ID and the chain being configured.

All app and extension operations use the same resolver. Balance reads, signing-time
transaction resolution, fee data, simulation, ENS work, receipt polling, and generic
passthrough must not create independent RPC hierarchies.

`wallet_addEthereumChain` displays the first dapp-provided `rpcUrls` entry as its fallback
candidate. During approval it validates the Stupidtech default with `eth_chainId`; if that
endpoint does not serve the requested chain and no user override already exists, it validates
and saves the first candidate. Invalid, insecure, unreachable, and wrong-chain candidates fail
loudly. `wallet_switchEthereumChain` requires an authorized origin/profile grant but changes
the active chain immediately without popup confirmation or biometric authentication. It never
saves dapp-supplied RPC URLs.

## Signing Security Model

### Approval boundary

- The Safari toolbar popup is extension-owned HTML and CSS. A webpage cannot style it.
- Safari requires a user gesture to open the popup; the extension cannot open it
  programmatically. The UX must make this requirement clear without treating an injected
  notice as approval.
- The popup displays data loaded from the native canonical pending record, not a separate
  JavaScript interpretation of page params.
- Native signing accepts a one-time pending request ID, never arbitrary signing params
  from the popup's approval message.
- The native authentication reason identifies the action and requesting origin within
  the limits of `LocalAuthentication` system UI.

### Key protection

- Generate secp256k1 private keys with `SecRandomCopyBytes` and reject zero or values at
  or above the curve order.
- Store new-format key material in the shared keychain with
  `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` and a `SecAccessControl` policy using
  `.userPresence`.
- Use a fresh `LAContext` for every signing or export operation.
- Set authentication reuse to zero and invalidate the context after use.
- Never preflight authentication, cache decrypted keys, or retain an unlocked account
  object between requests.
- Keep plaintext key bytes in the narrowest scope possible and overwrite mutable buffers
  before release.
- Never log private keys, seed phrases, decrypted payloads, raw authentication output, or
  full sensitive signing payloads.

Apple's Secure Enclave does not natively sign secp256k1. It supports P-256, so Ethereum
signing requires software secp256k1 after authenticated keychain release. Use a pinned,
vendored upstream `libsecp256k1` C target rather than implementing elliptic-curve signing
from scratch. Record its exact revision, build options, license, and provenance in the
implementation notes and repository notices.

Small protocol primitives should remain project-owned Swift where practical:

- Keccak-256.
- Hex and quantity parsing.
- EIP-55 address formatting.
- RLP.
- Legacy and EIP-1559 transaction serialization.
- EIP-191 message hashing.
- EIP-712 v4 encoding and hashing.
- JSON-RPC envelopes.
- BIP-39/BIP-32 support for the first-milestone seed-import flow.

Every cryptographic or serialization primitive requires independent known-vector tests.

## Existing Wallet Migration

Identity continuity makes migration a release blocker, not optional compatibility code.
The old app stores:

- The checksummed address in App Group defaults.
- ECIES ciphertext in a generic-password keychain item keyed by that address.
- A Secure Enclave P-256 private key tagged by the address in the shared access group.
- ECIES algorithm `eciesEncryptionCofactorVariableIVX963SHA256AESGCM`.

The migration sequence is:

1. Detect an old address and ciphertext only when no new-format wallet exists.
2. Retrieve the existing tagged Secure Enclave key from the preserved access group.
3. Decrypt the old ciphertext through Security using the existing algorithm. This invokes
   its `userPresence` policy.
4. Validate private-key length and secp256k1 range.
5. Derive the Ethereum address with the new implementation and require exact equality
   with the persisted address after checksum-insensitive normalization.
6. Store the key in the new format and mark migration pending verification.
7. Perform a new-format authenticated sign-and-recover self-test.
8. Mark migration complete only after the self-test succeeds.
9. Retain old ciphertext and Secure Enclave material until migration is proven. Deletion,
   if desired, is a separate idempotent cleanup step after successful use.

An interrupted attempt resumes from the pending new-format item and repeats step 7 rather than writing
the key again. If the key write committed before the pending marker, `errSecDuplicateItem` also advances
only to step 7. Neither path registers the wallet or removes old material without authenticated proof.

Do not retain Dawn Key Management as a runtime package solely for migration. Reimplement
the small Security-framework read/decrypt path against the documented persisted format.
Before release, test an actual old app installation upgraded in place on a physical
device. Unit fixtures alone are insufficient proof of Secure Enclave and access-group
continuity. Prepare that state by installing the old release under the production identities and
using its UI to create or import a disposable wallet and exercise the grants/activity being migrated.
Then install the new build over it without uninstalling, clearing Safari, or resetting App Group,
UserDefaults, keychain, or Secure Enclave state. Never use a personal or funded wallet for the test.

## Persistence

Use the production App Group for shared non-secret state:

- Current chain and network metadata.
- Validated user RPC overrides.
- Shared ERC-20 token definitions and account-specific raw balance caches (`tokens.json`).
- Account-specific portfolio prices and per-network native amounts (also in `tokens.json`).
- Connected-site grants keyed by normalized origin, not hostname alone.
- Pending signing records and replay state.
- SQLite activity database.
- Migration status that contains no key material.

Connection grants bind at least scheme, host, and effective port. Do not collapse HTTPS
and HTTP or distinct ports into one hostname authorization. Safari profile identifiers
should be incorporated when available so grants do not silently cross Safari profiles.

SQLite remains appropriate for activity and pending-request state when transactional
consumption is required. UserDefaults is acceptable only for small preference values
that do not require atomic multi-field updates. Connected-site grants intentionally
reuse the legacy App Group `UserDefaults` key `connectedSites`
(`[hostname: {address, connectedAt}]`) so pre-existing connections survive an upgrade;
this is a locked compatibility exception, and grants are treated as sensitive user data
even though they are not key material.

## Dependency Policy

The target runtime dependencies are Apple system frameworks plus the vendored
`libsecp256k1` source and the owner-approved copied ENS normalization subset:

- SwiftUI.
- Foundation and URLSession.
- Security.
- LocalAuthentication.
- SafariServices.
- CryptoKit where it provides an exact required primitive.
- OSLog.
- SQLite3.

`Sources/ENSNormalize` contains the required Swift sources and Unicode 17 tables from MIT-licensed
`adraffy/ENSNormalize.swift` v1.0.1, commit `d848cc56f5ba8a9cb60dc26b61c96ca51509ef52`, with no
transitive dependencies. Algorithms retain upstream behavior. Table loading uses generated embedded
Swift data instead of `Bundle.module`, avoiding external-package/resource-bundle requirements in
`stupid-app`. `scripts/embed-ens-normalization-data.py` reproduces the tables and their SHA-256
comments. The normalizer is a SwiftPM source target and a static framework in the existing Mac test
project; only `ENSResolver` imports it. License, provenance and adaptations are in
`THIRD_PARTY_NOTICES.md`. Standard `swift format` applies, with a folder-scoped naming-rule exception
for upstream identifiers.

`StupidMetrics` is the project-owned, dependency-free Stupid Tech metrics client (see Usage Metrics), a
package dependency pinned in `Package.resolved`. Only `WalletMetrics` imports it.

Do not add React, React Query, Vite, Tailwind, viem, Web3.swift, PromiseKit, BigInt,
CryptoSwift, Dawn Key Management, or a general wallet SDK without a concrete reviewed
need that cannot be met safely by the project-owned core.

Dependency count is not the only criterion. For security-critical cryptography, prefer a
small, mature, pinned implementation over novel project-owned arithmetic. Every added
dependency requires a documented purpose, revision/version policy, license review,
attack-surface assessment, and removal boundary.

## Implementation Gates

### Gate 0: Project And Documentation Baseline

Exit conditions:

- `AGENTS.md`, this handover, and implementation notes exist and agree.
- Production app, extension, App Group, and keychain identities are represented in
  configuration and entitlements.
- Package targets have clear ownership boundaries.
- `stupid-app doctor` has no project-configuration failure.
- The containing app still builds and launches in the preferred simulator.

### Gate 1: Safari Extension Packaging Spike

Exit conditions:

- `stupid-app build` assembles the Safari `.appex` and all raw extension resources.
- The extension loads and can be enabled in iOS Safari.
- MAIN-world EIP-6963 discovery works on a minimal local dapp.
- A toolbar popup opens under user control and communicates with the background worker.
- Native messaging reaches `NSExtensionRequestHandling` and returns a structured response.
- A native Face ID/passcode prompt can be invoked from the extension flow while Safari
  remains foregrounded on a physical device.

This gate must be proven before implementing rich wallet UI or transaction signing. If
the native-auth interaction fails under real Safari lifecycle constraints, stop and
update the architecture rather than falling back silently to page approval.

### Gate 2: JSON And RPC Core

Exit conditions:

- `JSONValue` round-trips every JSON type, including nested `null`.
- The method classifier has one authoritative native policy.
- Explicit wallet methods, denied methods, and generic passthrough behave as documented.
- Node error objects are preserved.
- Stupidtech default routing works for multiple chain IDs.
- User overrides reject malformed, insecure, unreachable, and wrong-chain endpoints.

### Gate 3: Key And Ethereum Primitives

Exit conditions:

- Vendored `libsecp256k1` revision and license are recorded.
- Key generation, public-key derivation, address derivation, signing, and recovery pass
  independent vectors.
- Keccak, RLP, EIP-191, EIP-712, legacy transactions, and EIP-1559 transactions pass
  cross-implementation vectors.
- New keychain storage requires Face ID or device passcode on a physical device.
- No authentication reuse or plaintext key persistence is observed.

### Gate 4: Upgrade Migration

Exit conditions:

- Unit tests cover old-item detection, malformed ciphertext, wrong address, cancellation,
  idempotency, and cleanup safety.
- A wallet created by the old release survives an in-place upgrade on a physical device.
- Its address remains unchanged.
- A new-format authenticated signature verifies against that address.
- Failed or cancelled migration leaves old data usable and does not mark completion.

### Gate 5: Canonical Approval Protocol

Exit conditions:

- The popup renders the native canonical summary for connect, message, typed-data,
  add-chain, and transaction requests.
- Approval is bound to origin, chain, method, canonical payload digest, request ID, and
  expiry.
- Replay, mutation, origin mismatch, navigation, closed tabs, expired requests, and
  duplicate completion are rejected.
- Pending requests survive service-worker suspension.
- Concurrent requests follow the documented queue policy.
- Reject maps to EIP-1193 `4001` and never invokes signing.

### Gate 6: Secure Wallet Core

Exit conditions:

- Create/import/backup flows are authenticated and do not retain plaintext.
- New site connect/disconnect grants use normalized origins and Safari profiles when
  available; legacy hostname grants retain the documented compatibility fallback.
- Required signing and transaction methods work against representative dapps.
- Generic node methods no longer require wallet code changes.
- Chain addition requires approval; authorized switching is immediate and neither path can
  silently replace RPC preferences.
- Transactions are logged and receipt status updates correctly.
- App and extension use one RPC resolver and one canonical transaction implementation.
- The app builds, installs, launches, and signs through `stupid-app` on the preferred
  simulator and a physical device as applicable.

### Gate 7: Deferred Feature Parity

SIWE, EIP-5792 atomic calls, and wallet-owned EIP-7702 authorization management are
implemented behind the earlier canonical-request, native-approval, origin/profile,
keychain-authentication, and RPC-resolution boundaries. Single-send Transfer-log simulation
and ERC-7730 calldata clear signing are implemented; batch simulation, reverse ENS/avatar
display, and richer metadata remain separate later work.

Current acceptance status (2026-08-25): deterministic vectors, native policy, Safari
routing, popup summaries, SIWE signing, all-configured-network capability reporting, runtime
hash checks and caching, safe foreign-code refusal, deterministic implementation deployment,
state-override estimation, and rejection without broadcast are proven. The prototype fixture
includes Ethereum, Base, Arbitrum, and an explicit local Anvil add/switch flow and wraps JSON
results for complete simulator OCR. A funded Base end-to-end run also proved first-time type-4
delegation and atomic execution, the canonical delegation designator, a subsequent type-2
atomic execution, successful receipts, and `wallet_getCallsStatus` status `200` with receipt
data. A funded simulator Anvil run added chain 31337 through `wallet_addEthereumChain`, applied
its deliberate loopback RPC override, deployed the missing implementation, completed the
  type-4 authorization batch, then completed a type-2 delegated batch; all three receipts
succeeded and the resulting runtime/designator matched. Raw RPC responses were retained
outside the repository for local audit.

Remaining exit conditions:

- Make successful call-bundle status lookup survive an activity-database write failure.
- Extend the proven Base and local-custom-chain flows to other production networks when
  cross-network release evidence is required.
- Prove physical-device authentication and Safari-foreground behavior for both protected
  signatures used by first-time delegation.

### Gate 8: iOS TestFlight On Mac

Exit conditions:

- App Store Connect continues to make the iOS TestFlight build available on compatible
  Apple Silicon Macs.
- The iOS TestFlight build installs and launches on Mac without a separate Mac binary.
- macOS Safari registers and enables the bundled `StupidWalletSafari` extension.
- Provider injection, EIP-6963 discovery, native messaging, toolbar popup review, pending
  completion, and RPC passthrough work in macOS Safari without platform-specific web code.
- Signature approval releases the compatibility-environment key through Touch ID or the
  available system authentication policy while Safari remains foregrounded.
- The containing app and extension share their App Group and keychain state on that Mac.
  Cross-device synchronization with an iPhone is not implied.
- Local `stupid-app run --mac` intentionally rejects this extension-bearing project because
  its LaunchServices-only installer cannot create the required MobileInstallation/PlugInKit
  records. The tracked `Mac/` XcodeGen project is the local development exception; TestFlight is
  still required to prove the distribution path.

Current Mac propagation status (2026-08-26): the multi-account Safari compatibility model is
accepted with Safari Technology Preview. A real TestFlight Dawn installation was upgraded in place
by the current Xcode compatibility build; the wallet opened without setup fallback, adopted the
legacy private-key wallet as one active group, removed the downgrade fallback, and then added a
separate disposable seed group with a derived account. Safari listed all grouped accounts in its
fixed-height popup, rebound a connection to the derived seed account, completed the grant, and a
second same-origin tab bootstrapped the same provider account. Rejection cleared the request and
badge. A protected `personal_sign` request produced a consumed 65-byte signature whose recovered
signer matched the persisted request account. Generic `eth_blockNumber` passthrough returned through
the active native resolver.

TestFlight installation had reintroduced multiple production-identity Safari rows and pointed
PlugInKit at the TestFlight extension. Quit Safari, unregister the exact stale TestFlight and local
appex paths, rerun the current Xcode scheme, then keep only the current manifest row enabled. The
account picker now bounds itself to the popup viewport and owns vertical scrolling so derived rows
do not clip or scroll the underlying dapp. The status reader also treats temporary request-claim
contention during popup approval as pending after rechecking profile and binding, rather than falsely
reporting the request missing; a clean current-build connection completed back to the originating
page after this fix.

The connect-account picker receives the editable wallet-group and account labels from the native
registry summary. It renders each group label as its heading and each account as blockie followed by
account label with a smaller muted shortened address below. Group headings preserve their editable
capitalization rather than forcing uppercase. The popup uses the native selector's 28-point blockie
proportion and regular account-label sizing, while the full address remains native rebind identity and
hover metadata.

The popup now sends `list`, `approve`, and `reject` directly to native on macOS so status polling in
the background worker cannot delay the review surface, while retaining the background route as a
transport fallback for Safari environments where direct native messaging is unavailable. Manifest
`0.1.54` contains the dedicated monochrome toolbar action icons, current request-review layout,
the viewport-bounded account picker, and the direct-popup synchronization introduced in `0.1.23`:
after a successful decision it notifies the worker before the popup closes,
and an empty worker request set clears the badge with an empty string rather than displaying `0`.
Live rejection proved the one-item badge disappears immediately. Mac transaction broadcast plus a
network-verified receipt remains unproven and is not part of the multi-account Gate H exit condition.

Current physical profile/lock status (2026-08-26): the latest development-signed app and nested
extension were installed over the saved network pairing without replacing persisted wallet state.
The same exact test origin retained a private-key account in Personal and a seed-derived account in a
disposable second Safari profile. Switching profiles preserved each account, and a protected signing
request's badge and popup entry were absent from Personal while remaining available in the requesting
profile. A fresh protected request then remained pending across a device auto-lock interval, produced
no result while locked, recovered unchanged when Mirroring resumed, and rejected normally afterward.
Both test grants and the disposable Safari profile were removed after acceptance. Safari had to be
force-quit once after replacing the installed extension so its content script and background worker
were loaded from the new build; a page reload alone retained the pre-install extension context.

External-TestFlight status (2026-09-05): version 1.0.0 build 100 is live in the existing External
group (`IN_BETA_TESTING` verified from Apple). It contains the Chrome-integration shared-core
changes on top of external build 98; separate internal build 99 notification work is not included.
The app and Safari extension both carry version 1.0.0/build 100, and the distribution archive and
simulator launch passed. Build 97 was previously approved with its test note preserved from build 96. It carries the
restored `NSFaceIDUsageDescription` in both the containing app and the Safari extension. Build 95 had
earlier been the first external candidate after the SDK-build-metadata fix.
Builds 92–94 were rejected or flagged by Apple's external gate because their archives omitted the
SDK build-number keys `DTPlatformBuild`/`DTSDKBuild` (and, before 94, had a wrong `DTXcode`).
External review now accepts build 95, whose packaged Info.plist carries the complete build-system
provenance (`DTXcode` `2660`, `DTXcodeBuild` `17F113`, `DTPlatformBuild`/`DTSDKBuild` `23F81a`),
and it is live in external beta testing. The `stupid-app` release pipeline was fixed to emit the
`DTPlatformBuild`/`DTSDKBuild` keys from the SDK's `SystemVersion.plist` build number and to encode
`DTXcode` canonically (`major*100 + minor*10 + patch`); build via
`DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer stupid-app release …` for the Xcode 26.6 /
iOS 26.5 SDK toolchain at `/Applications/Xcode.app`.

## Test Strategy

### Hermetic tests

- JSON parsing and property-list bridge conversion.
- Method classification and EIP-1193 errors.
- Origin normalization and authorization grants.
- RPC result/error preservation with a local stub server.
- Network override validation.
- Keccak, EIP-55, RLP, EIP-191, EIP-712, and transaction vectors.
- secp256k1 key validation, signing, low-s normalization, and recovery.
- Pending request state transitions and replay resistance.
- Activity schema and receipt transitions.
- Migration state-machine behavior using sanitized keychain abstractions.

### Integration tests

- MAIN-world provider to isolated bridge messaging.
- Service-worker suspension and pending completion.
- Toolbar popup request listing, approval, rejection, and expiry.
- Native message property-list conversion for all JSON values.
- RPC behavior against `evm.stupidtech.net` on representative chains.
- Compatibility against small viem-based dapp fixtures used only as test references.

### Physical-device gates

- Safari extension enablement and toolbar-popup UX.
- Face ID/passcode prompt while Safari stays foregrounded.
- New wallet creation and authenticated signing.
- In-place Dawn-format migration.
- Keychain access-group sharing between app and extension.
- Cancellation, biometric failure, passcode fallback, and device-lock behavior.

Record exact verification commands and public-safe outcomes in implementation notes.
Never record wallet secrets, seed phrases, private keys, addresses tied to a person,
device identifiers, or sensitive signing payloads.

## Chrome On macOS (Approved, Proof-Gated)

The 2026-09-05 architecture investigation in `docs/chrome-extension-feasibility.md` concludes that a
secure Google Chrome extension on macOS is feasible only with an installed, signed, and notarized
native messaging host. The host can be bundled as a narrow helper inside a desktop Stupid Wallet app,
so it need not be a separate user-facing product. The current iOS-on-Mac/TestFlight app and Safari
extension cannot provide Chrome's registered stdio endpoint unchanged, and Apple does not permit an
arbitrary standalone macOS helper inside the existing iOS/iPadOS package. A Catalyst or native Mac
version can share source and App Store identity but is a separate macOS binary/archive; alternatively,
a helper-only macOS package can coexist with the current app. An extension-only wallet is rejected
because private-key operations must remain native and every protected operation must retain fresh
device-owner authentication.

The product owner selected the helper-only packaging direction for the approved implementation:
keep the current iOS-on-Mac wallet app, install a narrow Developer-ID-signed macOS host and Chrome
manifest alongside it, share the existing protected stores only after the physical proof gate, and do
not add a second wallet UI or desktop wallet app solely for Chrome integration.

Most provider, bridge, popup, canonical request, RPC, Ethereum, persistence, and signing behavior is
reusable. New work includes a valid Chrome native host and framed-JSON adapter, a transport-neutral
native dispatcher, service-worker-owned native-port routing, extension-owned Chrome profile binding,
explicit macOS keychain access-group configuration, companion installation, independent protocol
versioning, and release-tooling support. Chrome supplies only the extension origin to its native
host, so trusted dapp origin remains derived in the service worker from `MessageSender.origin`; page
origin or profile metadata is never authoritative.

Chrome is approved product scope with the helper-only packaging direction. Repository-local Chrome
beta packaging is the owner-authorized exception recorded above; stupid-app remains the iOS build
and release authority. The owner subsequently prioritized this implementation and
selected Arc for acceptance. The ordered physical-Mac proof gates remain required before production claims. Incognito, Windows,
and Linux are excluded from the scope.

## Risks And Open Decisions

- **Usage metrics disclosure:** App Store privacy answers must add Diagnostics and Usage Data before
  submitting a build containing `WalletMetrics`. Physical-device delivery from the Safari extension
  process (send after a review response) is unverified.

- **Toolbar discoverability:** Safari cannot open the extension popup programmatically.
  Gate 1 must validate a clear badge/notice flow on iPhone and iPad.
- **Native authentication lifecycle:** LocalAuthentication is expected to present system
  UI over Safari, but the exact extension-process behavior requires physical proof.
- **Popup lifecycle:** Safari may destroy popup JavaScript immediately after dismissal.
  Native and background persistence must not depend on popup process lifetime.
- **Service-worker lifecycle:** In-memory state is insufficient. Completion routing must
  survive suspension without delivering to a navigated tab.
- **Property-list native bridge:** Safari native messaging does not carry arbitrary Swift
  `Codable` values directly. The JSON/property-list conversion layer needs exhaustive
  tests, especially for `null`.
- **Private-key backup:** Authenticated reveal, local expiring pasteboard copy, inactivity
  clearing, and background clearing are implemented. Physical-device cancellation/timeout
  behavior and screen-capture exposure still require focused verification before release.
- **Safari profiles:** Current physical-iPhone acceptance proves `SFExtensionProfileKey` isolation on
  the tested OS. Verify availability and stability on every other supported iOS version before making
  profile binding mandatory there.
- **Legacy grant identity precision:** new grants are scheme + effective-port + Safari-
  profile bound and mirror the old `connectedSites` key. Pre-existing hostname-only grants
  intentionally retain authorization until reconnect/disconnect, so those specific entries
  remain scheme/port/profile agnostic by compatibility policy.
- **Chain metadata:** Universal RPC support does not provide names, symbols, explorers,
  or icons. Keep metadata optional until a small trustworthy source is chosen.
- **Transaction preview:** A secure confirmation must display enough canonical detail
  before rich ABI decoding exists. The initial fallback is raw destination, value,
  chain, fees, and calldata hash/size rather than pretending unknown calldata is safe.
- **Multiple-account state transitions:** wallet registry, connection grants/default/active state,
  pending requests, protected secrets, and deletion span multiple processes and persistence systems.
  The implementation must use the lock order and recoverable commit boundaries in
  `docs/multi-account-implementation-plan.md`; independent actor isolation is insufficient.
- **Provider account-change delivery:** iOS SafariServices exposes no containing-app equivalent of
  macOS `SFSafariApplication.dispatchMessage`. Simulator evidence proved initial injection plus
  `pageshow`, focus, and visible `visibilitychange` refresh after returning to Safari; no polling is
  currently justified. Physical same-origin and cross-profile acceptance now confirms that model on
  the tested iPhone.

Resolve open decisions through focused proof work. Record the result here and the
investigation history in implementation notes.

## Recommended Next Work

1. Complete Gate I hardening with fault injection at each individual account-deletion boundary and
   physical-device acceptance for label persistence, picker navigation, protected derivation, pending
   authority cleanup, and seed-account removal/relaunch recovery.
2. Continue Gate 6 with the remaining focused backup timeout/screen-capture and broader
   cancellation/passcode-fallback checks. Multi-account Gate H, including its pending-request
   device-lock acceptance, is complete.
   Raw private-key import, protected seed import, generated-backup cancellation, seed-derived export,
   group deletion, and Safari signing are proven on the physical iPhone.
3. Physically verify `SFExtensionProfileKey` stability and cross-profile isolation on every other
   supported iOS version. The product owner chose seamless authorization for pre-existing
   hostname grants; consider a later user-visible reconnect campaign before removing that
   compatibility fallback.
4. Finish parity details that do not weaken the new model: richer activity detail and broader
   optional chain metadata. Reverse ENS/avatar display remains deferred rather than being hidden
   inside Gate 6.
5. Gate 7 and later per the implementation gates.
6. Complete the remaining Chrome release gates in `docs/chrome-extension-feasibility.md`: real
   transaction/batch acceptance with explicit authorization, physical profile isolation, interruption
   and mixed-process checks, then Developer ID/notarized packaging. Local connection and authenticated
   message/typed-data signing are installed and proven. Do not modify `stupid-app` without a new request.

## Reference Sources

- Existing app and migration source: `../ios-wallet`.
- Approved multiple-account design: `docs/multi-account-implementation-plan.md`.
- Approved Chrome-on-macOS design and proof gates: `docs/chrome-extension-feasibility.md`.
- Repository debugging workflow: `skills/stupid-wallet-debugging/SKILL.md`.
- `stupid-app` source and extension packaging behavior: `../stupid-ios-dev`.
- Maintained CLI extension scope:
  `../stupid-ios-dev/docs/app-extensions-app-groups-scope.md`.
- Safari Web Extension messaging:
  <https://developer.apple.com/documentation/safariservices/messaging-between-the-app-and-javascript-in-a-safari-web-extension>.
- LocalAuthentication:
  <https://developer.apple.com/documentation/localauthentication/lacontext>.
- EIP-1193: <https://eips.ethereum.org/EIPS/eip-1193>.
- EIP-6963: <https://eips.ethereum.org/EIPS/eip-6963>.
- EIP-712: <https://eips.ethereum.org/EIPS/eip-712>.
- EIP-1559: <https://eips.ethereum.org/EIPS/eip-1559>.

External source is reference material, not automatically current truth. Verify API
availability, behavior, licenses, and tests before adapting code.
