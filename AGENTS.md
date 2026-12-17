# Paladin

A desktop web browser for macOS and Windows. Servo renders pages; the
model, the egui chrome, and the winit application come from
[osmena](https://github.com/thomasmost/osmena), the shell Paladin shares
with Nautilus (Chromium). This repository holds only what is Servo's: the
engine crate, the forks, and the binary that brands it.

_Last updated: 2026-12-17 (the osmena pins at `a412e6f`:
`INFO.pinch_zoom` is false, `input::to_servo` answers nothing for
`EngineInput::Pinch`; see the status section of that date; before
that 2026-12-09, `ci/sign-mac.sh` signs the macOS bundle ad
hoc and rebuilds the `.dmg`; before that 2026-12-08, the osmena pins at `2106e9b`:
`INFO.unhandled_keys` is false, `input::to_servo` answers nothing for
files dragged in, `main` makes neither of osmena's diagnostics calls;
see the status section of that date; before that 2026-11-19, osmena's
start closure takes the profile;
Paladin stays one process per profile, `INFO.profiles_in_process` is
false; before that 2026-11-08, blocked sites over Servo's navigation hook
(osmena's list and block page; frames too, S15); before that osmena's
restored tabs warmed one by one for their titles and favicons; before
that osmena's session restore; `EngineInfo::downloads` is false, S14;
page zoom over Servo's page zoom; `EngineInfo::find` is false: no find
in page until Servo has an API, S13; osmena's bookmarks: the star, the
bar, the menu with import and export; before that updates over the
air)._

## Architecture

Cargo workspace (Rust 1.97.1 pinned in `rust-toolchain.toml`, edition 2024).

| Crate                   | What it is |
| ----------------------- | ---------- |
| `crates/paladin-engine` | `paladin-engine` — the only crate that imports `servo`. Implements `osmena_engine::Engine` (`engine.rs`: `Engine`, one per process, the waker bridge, `INFO`, `run_content_process`), `osmena_engine::Surface` (`host.rs`: `GlSurface`, Servo's GL context on a native window, which the chrome shares) and `osmena_engine::TabHost` (`host.rs`: the tabs of one window painted offscreen and handed to the shell as a `PagePaint::Blit`). `delegate.rs` turns Servo's callbacks into `EngineEvent`s; `input.rs` turns `EngineInput` into Servo's events. |
| `crates/paladin`        | `paladin` — the binary: `brand.rs` (the `Brand`), `main.rs` (the `RUST_LOG` default, the content-process dispatch, clap, and `osmena_shell::run`), `build.rs` (the Windows icon resource), and the cargo-packager metadata in its `Cargo.toml`. |
| `xtask`                 | `cargo xtask icons` (through `osmena-xtask`: renders `assets/logo.svg`, which frames the `logo.png` artwork) and `cargo xtask angle-dlls` (Windows ANGLE DLLs next to the binaries). |

The osmena crates (`osmena-core`, `osmena-engine`, `osmena-shell`,
`osmena-xtask`) are git dependencies pinned by revision in the workspace
`Cargo.toml`; they version together, so move every `rev` at once. Their
docs describe the model, the chrome, the commands and events, and the
conventions that apply to all of it; this file covers Servo's side.

Data flow: osmena's chrome and keymap emit `Command`s; `dispatch` updates
the model and returns `EngineAction`s, which the shell forwards to this
crate's `TabHost`. Servo callbacks become `EngineEvent`s that `apply` folds
into the model. Core ids never meet Servo ids outside `paladin-engine`.

Local setup is in `README.md`.

## Commands

Run from the repo root:

- `cargo run -- [--profile <name>] [--single-process] [<url>...]` — run
  the browser (`--single-process`: every tab in the browser process). The
  workspace sets `default-members = ["crates/paladin"]`, so plain `cargo
  build`/`cargo test` touch only the binary; pass `--workspace` for the rest.
- `cargo test --workspace` — unit tests plus the two engine test binaries,
  `headless` and `web_animations` (slow the first time: it builds Servo).
- `cargo clippy --workspace --all-targets -- -D warnings` — lint.
- `cargo fmt --all` — format; CI runs `cargo fmt --all --check`.
- `cargo xtask icons` — regenerate `assets/icons/` from `assets/logo.svg`
  and the `assets/logo.png` it frames.
- `cargo xtask angle-dlls [debug|release]` — Windows: copy `libEGL.dll` and
  `libGLESv2.dll` next to the executables after a build.
- Packaging (see `README.md`): `cargo build --release -p paladin`, then on
  Windows `cargo xtask angle-dlls release` (the installer's DLL resources come
  from this step), then `cargo packager --release -p paladin`, which re-runs
  the release build (its `before-packaging-command`) and produces the
  `.app`/`.dmg` (macOS) or NSIS installer (Windows) in `target/release/`.
  On macOS `bash ci/sign-mac.sh` then signs the bundle and makes the
  `.dmg` again (see Conventions).
  The release profile keeps line tables (`debug = "line-tables-only"`), so
  the build also leaves `paladin.pdb` (Windows) or `paladin.dSYM` (macOS)
  there; CI uploads it with the installer and it stays out of the bundle.

## Conventions

- **Servo stays in `paladin-engine`.** The binary never names a Servo
  type; the shell sees only osmena's types.
- **The page context menu is Servo's embedder control, answered by the
  shell's menu.** `WebViewDelegate::show_embedder_control` hands the
  delegate a `ContextMenu` on a right-click, with the element's link
  and image URLs and its flags; the delegate keeps it in
  `context_menus`, reports a `PageContext` as
  `EngineEvent::ContextMenuRequested` (no position: the shell uses the
  pointer), and `TabHost::page_command` answers it with Servo's own
  `ContextMenuAction` for Cut, Copy, Paste, and Select all, or, once
  the menu is gone, sends an `InputEvent::EditingAction`. Dropping the
  `ContextMenu` dismisses it (`context_menu_closed`,
  `hide_embedder_control`). Everything else in the menu is the model's;
  `INFO.page_tools` is `NONE`, so no entry Servo cannot serve appears.
  The other embedder controls (`<select>` pickers, dialogs) are still
  dropped unanswered.
- **Blocked sites are denied in `request_navigation` and blanked through
  `location.replace`.** `request_navigation` denies a navigation to a
  site the profile blocks (`blocked_navigation`, over the list that
  `configure_blocked_sites` sets in `DelegateState`) before any request,
  and pushes `EngineEvent::NavigationBlocked`. Servo does not name the
  frame, so an `<iframe>` is denied too (S15). `replace_with_blank`
  swaps a blocked tab's entry for `about:blank` with
  `location.replace`, so the block page does not stay behind Back; a
  failed evaluation is logged. The loads this hook does not see (a
  redirect, `WebView::load`, Back, Forward) rely on osmena's model guard
  and its `UrlChanged` rule.
- **Shared behaviour changes in osmena.** A change to the model, the
  chrome, routing, menus, or the settings window is an osmena change:
  patch the osmena checkout in `~/.cargo/config.toml` (osmena's README),
  make it there with its tests, push, and bump the `rev`s here. Only what
  Servo needs lives in this repository.
- **Engine facts live in `INFO`.** `paladin_engine::INFO` names the
  engine and its version (bump it with the `servo` pin), its data
  directory (`servo/`), that it cannot stop a load, and its wheel
  distance; product strings live in `brand.rs`. Nothing else in this
  repository embeds a name.
- **Servo and stylo come from Paladin's forks.** `thomasmost/servo` and
  `thomasmost/stylo` each have a dev branch (`paladin/0.7.0`,
  `paladin/0.22.0`) based on the upstream release tag that holds Paladin's
  patch commits, and an append-only dist branch (`dist/paladin-0.7.0`,
  `dist/paladin-0.22.0`) that `etc/paladin/publish-dist.sh` in each fork
  builds from the dev branch with only the files a build needs. The root
  `Cargo.toml` patches every crate of both repositories to the dist
  branches; `Cargo.lock` pins the dist commit. Patches are one commit per
  logical change in Servo's style (MPL header, `cargo fmt`, no
  Paladin-specific names) so rebases stay mechanical. To publish a change:
  commit on the dev branch, push it, run
  `etc/paladin/publish-dist.sh dist/paladin-<version>` (prints the dist
  sha), then in Paladin `cargo update -p servo --precise <sha>` (moves all
  60 Servo crates) or `cargo update -p stylo --precise <sha>` (all 11 stylo
  crates). Never rewrite a published dist branch: cargo fetches only that
  branch, and a locked sha that disappears from it breaks every older
  checkout.
- **Local loop for fork changes.** Clone the forks to `~/vibes/servo` and
  `~/vibes/stylo` (dev branches checked out) and put a `[patch.crates-io]`
  table in `~/.cargo/config.toml` pointing at the checkout; config patches
  override the manifest's for the same package. For Servo one entry is
  enough (`servo = { path = "/Users/<you>/vibes/servo/components/servo" }`;
  the other 59 are path dependencies of it and cargo warns that their
  manifest patches are unused). For stylo list all eleven
  (`stylo = { path = ".../stylo/style" }`, `stylo_atoms`
  (`stylo_atoms`), `stylo_derive` (`style_derive`), `stylo_dom`
  (`stylo_dom`), `stylo_malloc_size_of` (`malloc_size_of`),
  `stylo_static_prefs` (`stylo_static_prefs`), `stylo_traits`
  (`style_traits`), `selectors`, `servo_arc`, `to_shmem`,
  `to_shmem_derive`), or the graph holds two copies of the siblings. The
  first build from a path recompiles the whole repository; later edits
  rebuild only the changed crates. The lock then records path sources: run
  `git checkout Cargo.lock` before committing, and remove the config table
  (or comment it out) to go back to the dist branches.
- **Fork pitfalls.** Servo's own workspace resolves stylo from crates.io,
  so `cargo check` inside `~/vibes/servo` never sees the stylo fork's
  patches; compile-check Servo patches from Paladin with the local loop
  (`cargo check -p paladin-engine`). Plain `cargo fmt` rewrites hundreds of
  untouched places in both forks (Servo relies on the unstable options
  `./mach fmt` passes, listed in `python/servo/testing_commands.py`; stylo
  was formatted by an older rustfmt): in Servo pass those options after
  `cargo fmt -p <crate> --`, and in either fork commit only the hunks you
  wrote. `cargo update -p <servo|stylo> --precise` can also move unrelated
  lock edges (it once rewrote windows-sys edges); keep the `Cargo.lock` diff
  to the fork crates, by hand if needed, and validate with
  `cargo metadata --locked`.
- **Version pins move together, and osmena holds some of them.** osmena
  pins `winit`, `egui`, `egui-winit`, `egui_glow`, and `glow` to the
  versions Servo 0.7.0's own shell uses; this workspace pins `glow` and
  `surfman`. They share a GL context and raw window handles with Servo.
  To bump Servo: in `~/vibes/servo`, `git fetch upstream --tags`,
  `git checkout -b paladin/<new> paladin/<old>`, then `git rebase --onto
  v<new> v<old>` to replay the patch commits onto the new tag (drop any
  patch upstream has merged; `paladin/<old>` itself is not rewritten). Do
  the same steps in `~/vibes/stylo` for the stylo version that release's
  root `Cargo.toml` pins. Publish both dist branches with
  `etc/paladin/publish-dist.sh` and make each the fork's default branch
  (`gh repo edit thomasmost/<repo> --default-branch dist/paladin-<new>`);
  in Paladin set `servo = "=<new>"` in `crates/paladin-engine/Cargo.toml`
  and `INFO.version`, change the `branch = ...` values in the root
  `[patch.crates-io]` table (and the stylo crate list if the release's
  stylo workspace changed), set `glow` and `surfman` to the versions in
  that release's root `Cargo.toml`, set `rust-toolchain.toml` to its
  channel, run `cargo update`, then pin any pre-release crates to the
  versions in Servo's own `Cargo.lock` (0.7.0 needs
  `cargo update -p pkcs1 --precise 0.8.0-rc.4`). If the release moved
  winit, egui, or glow, bump them in osmena first (its pins are exact)
  and move the `rev`s here. Rebuild, run the manual checklist in
  `README.md`, and re-check the "Carried in the fork" entries in
  `docs/upstream-issues.md`. The first bump also squashes the review
  fix-up commits of the Web Animations series into one commit per logical
  change before republishing (the list is in that entry).
- **One `Engine` per process.** Servo's options are process-global, so each
  engine test binary (`headless`, `web_animations`) holds a single test
  function that builds one engine. For the same reason
  `INFO.profiles_in_process` is false: osmena then opens one profile per
  process and calls the start closure once (with the profile, whose
  `engine_dir` is Servo's `config_dir`), and "open in another profile"
  starts the executable again. Running every profile in one process, as
  Nautilus does, needs a Servo whose `Opts` (`config_dir`) and
  preferences are per instance.
- **Web Animations pages report through the title.** Each page in
  `crates/paladin-engine/tests/pages/` sets `document.title` to `PASS` or
  `FAIL: <reason>` exactly once, with an error listener and, if it waits for
  frames or events, a timeout that fails it (the harness gives up after
  120 s). Pages are not discovered: add a new one to `PAGES` in
  `tests/web_animations.rs`, or it never runs.
- **The style-thread stack size is a build-time setting.** `.cargo/config.toml`
  exports `SERVO_STYLE_THREAD_STACK_SIZE_KB=8192` to every cargo invocation
  run from inside the repo; stylo reads it with `option_env!`, and its 512 KB
  default overflowed on wikipedia.org. Servo's own builds use the same value.
  Keep it when bumping Servo, and set it by hand if cargo runs from outside
  the repo. The same file sets `UV_NO_SYNC=1` so Servo's WebIDL codegen never
  syncs a Python environment into a path-patched checkout.
- **The debug `script` crate builds with 16 codegen units.** The root
  `Cargo.toml` sets `[profile.dev.package.servo-script] codegen-units = 16`
  because the default 256 push its debug rlib past 4 GB on Windows and the
  link fails (`docs/upstream-issues.md` T3). Keep it on every Servo bump
  until the rustc issue is fixed.
- **Tabs run in content processes.** `Engine::new(.., multiprocess: true)`
  sets Servo's `multiprocess` option; Servo then starts the current
  executable with `--content-process <token>` for each script thread, and
  `main` routes that argument to `paladin_engine::run_content_process`
  before touching profiles, logging, or windows. The processes are
  unsandboxed (`sandbox: false`; Servo's sandbox is Linux and macOS only).
  A content process that dies makes the constellation's next message to
  it fail, which Servo treats like a panic: crash page plus
  `notify_crashed`. The engine test binaries pass `false`: they do not
  handle the argument. `--single-process` is the debugging escape hatch.
- **The engine owns the logger and the panic hook.** `Engine::new` installs
  Servo's logger (`Servo::setup_logging`: `env_logger` plus a forwarder to
  the constellation) and a panic hook that logs the panic message at error
  level; an error logged on a panicking thread is how the constellation
  learns a script thread died, closes that tab's pipelines, reports
  `notify_crashed` (an `EngineEvent::TabCrashed`), and loads a crash page.
  `Opts::hard_fail` stays `false` (Servo's default `true` exits the process
  instead). Nothing else may initialise a logger: `log::set_boxed_logger`
  is once per process and the engine's call would panic. `main` only
  defaults `RUST_LOG` to `info`; osmena's shell installs no logger.
- **Packaging metadata** is `[package.metadata.packager]` in
  `crates/paladin/Cargo.toml`. cargo-packager resolves its paths against that
  crate's directory (hence `../../`). It deliberately lists no `formats`
  (0.11.8 fails on formats the host can't build); the per-host default is
  app+dmg on macOS, NSIS on Windows. The `target/release/*.dll` resources glob
  assumes the default target dir and no `--target`.
- **The macOS bundle is signed after the packager, by
  `ci/sign-mac.sh`.** cargo-packager's bundle carries only the linker's
  signature on the executable, which macOS reports as "damaged" on a
  downloaded copy. The script signs the bundle ad hoc and makes the
  `.dmg` again with `hdiutil` (the packager builds its image before
  anything can sign the bundle, and its own `signing-identity` always
  turns on the hardened runtime, which Servo's JIT would need
  entitlements for). CI runs it before zipping the bundle. A Developer
  ID signature and notarization would replace it.
- **Every green push to `main` is a release, and the browser updates
  from it.** The `release` job tags `build-<run number>`, attaches the
  package job's artifacts (on macOS also `Paladin-macos-<arch>.zip`, a
  `ditto` zip of the bundle, which is what the update installs) and
  `latest.toml` (`ci/update-manifest.sh`, osmena's `update::Manifest`),
  and the package job builds with `OSMENA_BUILD_NUMBER` set to the same
  run number, which `brand.rs` reads with `option_env!` into
  `Brand::build`. The check, download and restart are osmena's
  (`osmena_shell::update`); this repository owns only the brand's
  manifest URL (`releases/latest/download/latest.toml`) and the release
  job. The installer's silent mode (`/S`) kills every `paladin.exe`,
  so the restart closes other profiles' windows too. Keep the asset
  names the release job lists in step with the package job's uploads.
- **Generated icons are committed.** Replace `assets/logo.png` (the
  artwork) or edit `assets/logo.svg` (the tile that frames it; no `<text>`,
  osmena's xtask builds resvg without font support), run `cargo xtask
  icons`, commit the result. Never hand-edit `assets/icons/`.
- **Format before every commit:** `cargo fmt --all`. CI fails on formatting
  or clippy warnings.
- **`AGENTS.md` mirrors this file.** Keep them identical.

## Definition of Done

A task is complete only when:

1. **All tests pass** — `cargo test --workspace` is green, and the manual
   checklist in `README.md` passes on macOS for any change to the engine
   glue or to the osmena revision.
2. **All checks pass** — `cargo fmt --all --check`,
   `cargo clippy --workspace --all-targets -- -D warnings`, and
   `cargo build --workspace` are clean, and `cargo xtask icons` leaves
   `assets/icons/` unchanged.
3. **Docs are current** — `CHANGELOG.md` has an entry under `Unreleased` for
   any user-visible change, and this file's freshness stamp is updated when
   the architecture or commands change.

## Workflow

- Don't create a new branch unless specifically asked. Commit to the current branch.
- Commit messages follow Conventional Commits (`feat:`, `fix:`, `chore:`, `docs:`, `ci:`).
- Design plans live in `docs/design-plans/`; implementation plans in
  `docs/implementation-plans/`; the phase roadmap is `ROADMAP.md`.
- `docs/upstream-issues.md` tracks the Servo, egui, winit, and toolchain
  issues Paladin depends on and the features each one blocks. Add an entry
  when a bug or feature turns out to be upstream; re-check every `S` entry on
  a Servo bump.

## Status and handoff (2026-12-17, the osmena pins at `a412e6f`)

The pins moved from `2106e9b` to `a412e6f`, 12 osmena commits
(`Cargo.toml`'s four `rev`s and `Cargo.lock`'s five `source` lines, by
hand; osmena's dependency lists did not change, only a `windows-sys`
feature of the shell's). They bring a folder's icon and "New tab in
folder", the address bar's leading icon, the performance round (no
frame for a pointer move over a page, the saver's thread, kept
suggestions, frames paced by the shell), an engine's wake served once a
pass, the pinch, and links for another application (osmena's
CHANGELOG). What the newer shell needed here:

- `INFO.pinch_zoom: false` (`engine.rs`): Servo 0.7.0 cannot magnify a
  page about a point, so a pinch steps the page zoom, as before.
- `input::to_servo` answers `None` for `EngineInput::Pinch`, which is
  sent only to an engine that says it can.
- Nothing else. Paladin reports no `ExternalLinkRequested`, so a link
  for another application does what it did. Its own `Surface` keeps
  its swap interval, and osmena's frame pace runs on top of it.

Verified on the Mac (Apple silicon), against the osmena worktree at
`a412e6f` through a scoped patch table: `cargo fmt --all --check`,
`cargo clippy --workspace --all-targets -- -D warnings`, and `cargo
test --workspace` (paladin-engine 19 passed, `headless` 1,
`web_animations` 1); `cargo metadata --locked` on a copy outside the
patch table. A debug build run once on a scratch `--data-dir` with
`--exit-after 10` on example.com: exit 0, no panic, the quit line
naming the tab with a title of 14 characters.

Not verified: anything by hand; a release build; frame pacing over
Servo's own swap interval by eye; Windows.

## Status and handoff (2026-12-08, the osmena pins at `2106e9b`)

The pins moved from `13b073b` to `2106e9b`, 189 osmena commits: the
`rev`s of `Cargo.toml` and the five osmena `source` lines of
`Cargo.lock`, edited by hand (osmena's dependencies did not change
between the two; with the local patch table every cargo command drops
those lines, so restore the lock before a commit). What the newer
shell needed here:

- `INFO.unhandled_keys: false` (`engine.rs`): Servo 0.7.0 does not say
  which keys a page left alone, so a shortcut's key runs the browser's
  command at once, as before.
- `input::to_servo` returns an `Option`, `None` for
  `EngineInput::FilesHovered`, `FilesLeft` and `FilesDropped`, which
  `TabHost::input` drops: there is no drop target to feed.
- Nothing else. `main` makes neither of osmena's diagnostics calls
  (`watch_if_asked`, `install_logger`): Servo's logger must be the
  process's only one (`Engine::new`), and osmena's README says what a
  browser without them gets. `TabHost::ask_sleep`, `set_covered`,
  `diagnose`, `reset_input` and `end_unresponsive` are the trait's
  defaults, so no tab sleeps and the snapshot has no engine facts.

Verified on the Mac (Apple silicon), against the local osmena checkout
at `2106e9b` through the patch table: `cargo fmt --all --check`,
`cargo clippy --workspace --all-targets -- -D warnings`, and
`cargo test --workspace` (paladin-engine 19 passed, `headless` 1,
`web_animations` 1). A debug build run once on a scratch `--data-dir`
with `--exit-after 10` on example.com: exit 0, the quit line naming
the tab with a title of 14 characters, and a `diagnostics/` folder
with its README and a run log ending `# clean exit`.

Not verified: anything by hand (the Diagnostics panel, the Tab sleep
row, a covered window coming back with its page through Servo's GL
blit, the macOS Edit menu, tab drags); a release build; Windows; the
lock file outside the patch table, which CI will be the first to
build.

## Status and handoff (2026-11-19, osmena's profiles in one process)

osmena can run every open profile in one process (its handoff of the
same date). Paladin does not: see the "One `Engine` per process"
convention. What changed here is the start closure's signature (it
takes the `Profile`) and the new `EngineInfo` field, set to false.

Merged to `main` on 2026-11-20 with osmena at `64da3e9`. Verified on
the Mac (Apple silicon), against that osmena through a patch table: `cargo check --workspace --all-targets`,
`cargo clippy --workspace --all-targets -- -D warnings`, `cargo fmt
--all --check`, and a debug build run twice at once on a scratch
`--data-dir`, the default profile and `--profile work`: two processes,
each loaded its page ("Example Domain" in the `--exit-after` line) and
exited 0, and the data directory got no `instance.lock` and no
`open-profiles.toml` (those are for an engine that runs profiles
together). Not verified: `cargo test --workspace` (the engine test
binaries were not run), "open in another profile" from the menus (it
starts the executable again, as before; nothing clicked it), Windows.

## Status and handoff (2026-10-19)

Added 2026-11-08: blocked sites over Servo's navigation hook (see
Conventions and osmena's handoff). `request_navigation` denies a
navigation to a blocked site before any request and pushes
`EngineEvent::NavigationBlocked`, through the pure `blocked_navigation`;
the list lives in `DelegateState`, set by `configure_blocked_sites`; a
blocked tab's entry is swapped for `about:blank` by `replace_with_blank`,
which evaluates `location.replace('about:blank')`. Servo's hook fires
only for script-initiated loads and `WebView::reload`: embedder loads
(`WebView::load`), a new WebView's first URL, Back, Forward and HTTP
redirects bypass it, so those paths rely on osmena's model guard and
`UrlChanged` rule (S15). Verified: `cargo fmt --all --check`, clippy with
`-D warnings`, `cargo build --workspace --all-targets`, and
`cargo test --workspace` on Windows after the ANGLE DLLs (paladin-engine
18 passed, the two new `blocked_navigation` tests among them; `headless`
and `web_animations` passed). By hand, a debug build on Windows with
scripted input: on example.com, "Block on this profile" and Block gave
the block page with the address bar still `https://example.com/`, and no
`blocked navigation` line for that; Remove in the settings window
brought the page back and emptied `blocked.toml`; on a local `file://`
page with a link to example.com, blocking example.com and clicking the
link gave the block page and `blocked navigation to https://example.com/`
in the log, with no Servo request for example.com after it (the only
example.com requests in the log came from the launch, before the block);
Back returned to the file page; Ctrl+Q exited within 5 s. On quit the log
has seven `WARN profile_traits::mem` "pipe is being closed" lines and one
`WARN servo_canvas_traits::webgl Could not exit WebGLThread.`, and no
ERROR or panic; not traced. Not verified: a redirect by hand, DevTools on
a blocked tab, macOS, and an `<iframe>` onto a blocked site by hand (it is
denied and reported by design, S15).

Added 2026-10-29: updates over the air (see Conventions and osmena's
handoff; the flow was exercised in Nautilus on Windows with a local
manifest server, not in Paladin). Not verified: Paladin's release job
before its first run, the real installer in silent mode over the
installed copy, and macOS (the bundle zip and the swap).

Added 2026-10-22: osmena 0c4d71d. Its pointer events now carry the
keyboard modifiers; Servo's mouse events have no field for them and
Servo keeps its own modifier state from key events, so `input.rs`
ignores them (the shell's release of held keys on focus loss keeps that
state right). `FrameRef::dirty` does not concern the blit path.
Verified: `cargo test --workspace -p paladin-engine` (the headless Servo
tests included), formatting. Not verified: anything by hand.

Added 2026-10-20: the page context menu through Servo's `ContextMenu`
embedder control (see Conventions) and osmena's address-bar search.
Verified: `cargo build --workspace`, `cargo test --workspace` (the
headless Servo tests included), clippy, formatting. Not verified: the
menu by hand (whether Servo raises the control on a right-click in a
Paladin window, and whether Cut, Copy, Paste, and Select all act), the
search by hand.

What changed today: `paladin-core` and the binary's app, window, chrome,
menus, routing, settings window and process glue moved to osmena; the engine
crate implements osmena's traits; the binary is `brand.rs` plus `main.rs`.
About 7,800 lines left this repository. The Servo and stylo forks, the
patch table, the content-process model, the engine tests and the Web
Animations pages are untouched.

Verified on Windows: `cargo test --workspace` (engine unit tests, `headless`,
`web_animations`), clippy, formatting, icons unchanged, and a launch that
renders example.com with the Paladin title and icon. Not verified: the manual
checklist beyond launch (run it; the behaviour moved with its tests but was
not exercised by hand), macOS, and the CI run for the migration commit, which
was still building when this was written (Servo takes most of an hour cold).

Open items: the README's Todo list still applies; the osmena pin
(`rev` in the workspace `Cargo.toml`) should move whenever osmena changes
something a browser notices; a Servo bump that moves winit, egui or glow is
an osmena change first.

All three checkouts live side by side under `vibes/browser-project/`
(`osmena`, `paladin`, `nautilus`); Paladin's Servo and stylo fork checkouts
stay at `~/vibes/servo` and `~/vibes/stylo`. `~/.cargo/config.toml` on the
development Windows box carries a `[patch."https://github.com/thomasmost/osmena"]`
table pointing at the osmena checkout, so both browsers build against
uncommitted osmena changes; while it is active `cargo` rewrites the
browsers' `Cargo.lock` with path sources for the osmena crates. Before
committing a browser's lock, disable the table (rename its key), run
`cargo metadata` to put the git sources back, commit, and re-enable it.
Cargo fetches the pinned revision from GitHub even when the table is
active, so GitHub must be reachable.
