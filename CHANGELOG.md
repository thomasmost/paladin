# Changelog

All notable changes to Paladin are documented in this file. The format is based
on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Paladin has no
releases yet; `Unreleased` holds everything on `main`.

## [Unreleased]

### Added

- A tab folder has "New tab in folder", first in the menu of its chip:
  the Launch Panel opens, and what it opens lands at the folder's end
  (osmena `a412e6f`).
- A tab folder has an icon. The dialog that names a folder ("Move to
  folder…", and a folder's "Rename…") shows a palette of 24 outline
  icons, the folder first and chosen to begin with; the chip leads with
  the pick, and it is kept across restarts (osmena).
- The address bar of a tab leads with an icon: the page's own at rest,
  and while typing the icon of what Enter opens, a globe for a site
  with no icon kept, a magnifier for a search (osmena).
- The Diagnostics panel, from the View and window menus and by its
  shortcut, with a `diagnostics/` folder in the data directory: a run
  log, and a report of a panic, a hang, a stuck pointer or a crashed
  tab (osmena `2106e9b`; its README says what each file is). Paladin
  does not hand its logger to the recorder, since Servo's must be the
  process's only one, so the run log has the shell's journal and not
  the engine's log lines, and a run that dies is written up at the
  next start.
- A "Tab sleep" row in the settings window. Paladin answers no sleep
  question yet, so no tab sleeps whatever the row says.

### Changed

- An expanded tab folder is one shape in the strip: its chip and its
  tabs share one body (osmena `a412e6f`).
- The Launch Panel's field shows the icon of the site it completes to
  for any site that ever kept one; it showed a globe unless the site
  was a bookmark or among the most visited (osmena).
- Moving the pointer over a page no longer redraws the window; the
  session and the history are written on a thread of their own, and
  only when they changed; the address bar's and the Launch Panel's
  matches are worked out when the typing changes, not on every frame;
  frames are paced to the display's refresh by the shell (osmena).
- A touchpad's pinch on macOS steps the page zoom half as fast as it
  did (osmena). It still zooms about no point: Servo 0.7.0 cannot
  magnify a page about one, so `INFO.pinch_zoom` is false.
- A window that is covered or minimised draws nothing until it is seen
  again, and the tab strip's spinner turns for the active tab only
  (osmena).
- An editing command picked from the macOS menu bar goes where the key
  would: to a field of the chrome that has the keyboard, else to the
  page (osmena).
- Tabs dragged off the strip and let go over their own window (over
  the page, say) open in a new window there; it used to do nothing.
  Dropping every tab of a window on that window still does nothing.
  Of several windows under dropped tabs, the one in front takes them,
  the dragged tabs' own window included, and a minimized window takes
  none (osmena 880642d).
- The profile avatars are redrawn as plain silhouettes that read on
  the toolbar's small disc, where the outlined emoji they had been
  since the palettes turned to grey there. The whale is the one
  profiles had before the palettes. The emoji faces are their features
  on the disc itself. Every avatar keeps its name and its place in the
  dialog (osmena 7e4ebfa).
- The toolbar's and the strip's glyphs are drawn on one grid in one
  weight and are sharp at 100% scale; the Launch Settings' gear is a
  cog.
- Paladin still runs one process per profile: osmena can now run every
  profile in one process for an engine that allows it, and Servo's
  options and preferences (the profile's directory among them) are the
  process's, so `INFO.profiles_in_process` is false and opening another
  profile starts another Paladin, as before. Two things do change with
  osmena: a start with no `--profile` is the default profile by rule,
  not by the option's default value, and the hidden `--data-dir <dir>`
  keeps every profile under `<dir>` (for scripted runs). The minimum
  Rust version is 1.89, osmena's.

- A strip with more tabs than fit says which way the rest are: the
  row fades into the strip at an end with tabs scrolled out of sight
  beyond it, instead of being cut off (osmena).
- Tabs narrow to 40 points, an icon between its paddings, before the
  strip scrolls, where every tab stopped at 64 (osmena). The active
  tab keeps 64, so its close control always shows, and a tab that is
  recording keeps room for its mark. A tab grows to its width when it
  is selected, its close control fading in, and shrinks back when
  another is. A narrow inactive tab is closed with the middle button
  or once selected.
- osmena's strip can mark a tab whose page is using the microphone or
  the camera (a fading red dot left of the icon). Paladin shows none
  yet: Servo does not report that use.
- The strip's "+" no longer scrolls out of sight when there are more
  tabs than fit, and the window can always be moved: a stretch right
  of the "+" is kept free of tabs as the drag area, marked by a grip
  of dots that lights under the pointer (osmena).
- The Launch Panel's field completes to a page, without the `?query`
  and `#fragment` an address in the history may carry (osmena): `sho`
  completes to `shop.example/list`, not to
  `shop.example/list?page=2&sid=…`. The matches under the field still
  list the full addresses.
- The Launch Panel opens a typed address as typed (osmena). Typing
  `docs.rs`, or a whole URL, and pressing Enter went to the most
  visited page starting with it, often one deep inside the site; the
  field now completes only the host still being typed, or the very
  page typed, and never adds a path to an address.
- The chrome's look, after Thorium with Zen's softness (osmena): the
  toolbar's Back, Forward, Reload and Stop are painted glyphs in round
  buttons that fill only under the pointer and fade when they cannot
  act; the address bar is a filled pill that turns white with a ring
  in the profile's colour while it has the keyboard. Each profile's
  colour now gives an accent, the deep shade of its swatch's family
  (its pastel in a dark system theme), to every focused field, the
  text selection, the picked suggestion and the lit chips; popups sit
  on a surface tinted by the colour with a soft shadow. The Launch
  Panel fades and rises in on a surface of its own, its field carries
  a magnifier, its tiles are cards on rows as tall as their tallest
  tile, and Most visited is a shelf of shortcut discs across the
  panel, so the mosaic has no hole.

### Fixed

- The macOS download opens. The bundle in the `.dmg` and in the update's
  zip had no signature over its contents, and macOS refused a downloaded
  copy as "damaged". CI now signs the bundle ad hoc and rebuilds the
  image around it (`ci/sign-mac.sh`). It is still not notarized: on the
  first launch macOS says it cannot check the app, and System Settings >
  Privacy & Security offers "Open Anyway".
- Opening the bookmark popover and pressing beside it no longer hangs
  the browser (osmena).

- A folder's chip no longer sits on top of one of its window's tabs.
  A folder and a tab that happened to carry the same number inside
  the browser (the first folder made in a window, and its first tab)
  were slid along the strip as one thing, so both were drawn halfway
  between their two places, the chip over the tab and the row pushed
  right (osmena 13b073b).
- macOS: a tab can be dragged from anywhere on it. The hidden title
  bar lies over the upper part of the strip, and a press there moved
  the window instead of starting a drag of the tab. The window is
  moved by the grip and the empty stretch right of the "+" (a
  double-click there still zooms it); a window with the system title
  bar is as before (osmena 880642d).
- A drag of tabs no longer ends when the pointer leaves the window,
  and it is called off, the tabs staying where they were, when the
  window loses the keyboard or goes full screen; before, the next
  click could tear the tabs off. A dragged tab keeps the point it was
  taken by under the pointer, where a narrow tab that grew as its drag
  began rode off-centre and could land a place too far right
  (osmena 880642d).
- Two folders of one name in a window stay two folders when the
  session is restored (osmena 880642d).
- The toolbar's Reload is an arrow again, an arc turning clockwise
  into an arrowhead; it had been drawn as a ring with a tick on it.
- Two fingers spread or pinched on a touchpad zoom the page, a step
  at a time, as Ctrl (Cmd) and the wheel do (osmena). Before, the
  gesture scrolled the page on Windows and did nothing on macOS.
- Alt codes typed nothing on Windows: Alt+0151 on the numeric keypad
  now types an em dash in the address bar and the chrome's other
  fields (osmena). A page is handed the character as committed text,
  Servo's composition end; that path has not been tried by hand.
- Tab titles sat a pixel or two above the centre line of their
  favicon since they were made smaller: they were centred by a band
  that counted descenders in, which few letters have. They are centred
  by their capitals now, descenders hanging below as on a page
  (osmena).

### Changed

- Tab titles and folder names are a notch smaller, and sit on the
  centre line of their favicon instead of about two pixels below it.
- The active tab is shaped like Chromium's: rounded on top, flaring
  out at the bottom into a one-pixel line along the strip's edge, in
  the toolbar's colour so it reads as part of the toolbar. The other
  tabs are solid fills lifted halfway to white from the theme colour,
  and tab titles are slightly smaller and dark on them (osmena).
- The ☰ menu button sits at the toolbar's right end, right of the
  profile avatar, instead of on the tab strip (osmena).

### Added

- Tabs tear off. A drag pulled more than a tab's height above or below
  the strip is detached and rides with the pointer; let go, the tabs
  get a window of their own, the size of the one they left, placed so
  they are under the pointer where they were held. Dropped on another
  window's strip they land in the gap they were dropped on (anywhere
  else on that window, at the end). A folder is dragged by its chip,
  along the strip or to another window or one of its own, and arrives
  as the folder it was; a click on the chip still drops its list down.
  A drag held at an end of a crowded strip scrolls it, and Escape
  calls a drag off (osmena 880642d).
- The icon at the left end of the Launch Panel's field says what Enter
  will open (osmena): the site's own favicon for a page, a magnifier
  for a search, sparkles for a question.
- The Launch Panel's field asks as well as searches (osmena): tap
  Shift twice and the field's text becomes a question, opened by
  Enter in Claude or ChatGPT, whichever the Launch Settings' new
  "Ask with" row names; the chip at the field's right end says which.
  Shift twice again goes back to searching.
- The Launch Panel's field completes an address ahead of the typist
  (osmena). Before the first space, the most visited page whose
  address starts with the typing stands in the field, the rest of its
  address selected after the caret (`github.com` after `gi`), so
  typing on replaces it and Enter opens the page. Backspace drops the
  completion and leaves the typing, and a space makes the text a
  phrase; either way Enter then searches. The dropdown's first row is
  always what Enter opens: the completed page with its title, the
  typed address with "Open", or the words with "Search Google" (the
  engine's name), lit while no match is picked, with the matches under
  a hairline; while the text is a search the engine's name sits in a
  small chip at the field's right end.

- Blocked sites. A profile keeps websites it refuses to show, by
  registrable domain, so blocking `youtube.com` covers every subdomain:
  "Block on this profile" in a tab's menu (behind a confirmation) or
  the "Blocked sites" section of the settings window, which is also
  the only place a site is unblocked. Typed addresses are stopped by
  the shell; links, scripts and forms are denied in Servo's navigation
  hook before any request goes out, and the tab shows a block page
  over `about:blank` with the attempted address in the address bar.
  Back returns to the page before; Reload re-rolls the page's line;
  unblocking brings the tabs back. Two limits of Servo's hook (S15):
  it does not tell the main frame from an `<iframe>`, so a frame
  pointing at a blocked site blocks its whole tab too; and it sees
  neither redirects, nor a popup's first page, nor Back and Forward,
  so a blocked site reached those ways is requested once before the
  block page replaces it (osmena, with `request_navigation` and
  `location.replace` here).
- Restored tabs show their favicons and fresh titles without being
  opened: after "Continue where you left off" brings a session back,
  the tabs that wait for a click are loaded out of sight one after
  another, half a second apart from left to right, each let go again
  once its title and favicon are in. A tab clicked before its turn
  loads as before; one clicked during its turn is simply shown. The
  loads count for nothing in the history. Until its turn, a restored
  tab shows the icon last seen for its site (osmena).
- With nobody having chosen units, the weather tile measures the way
  the country it is showing does: a device that turns out to be in the
  United States reads Fahrenheit without anyone saying so, and a place
  named in France reads Celsius. A choice, once made, stands wherever
  the device goes (osmena).

- Fahrenheit and Celsius are a row of their own in the Launch
  Settings, labelled "Temperature" and named in words, where they were
  two bare degree signs under the weather place (osmena).

- The Launch Panel's weather tile follows this device: opening the
  panel asks the system where it is, which is what asks you for
  permission, and shows today's conditions there. Naming a place on
  the tile still overrides it and asks the system nothing, and the
  Launch Settings move between the two. If the system will not say,
  the tile says so and offers to look a place up instead. Windows
  answers through its own location service; macOS cannot yet, so the
  tile asks for a place name there (osmena).
- Guest profiles and the Manage Profiles dialog, from osmena: the
  Profiles menu behind the avatar now reads like Chromium's (the
  current profile and Edit…, "Other Paladin Profiles" over the rest,
  then Add Paladin Profile…, Open Guest Profile and Manage Profiles…).
  A guest is a throwaway profile deleted when its window closes;
  Manage Profiles… opens, edits or deletes any profile from one
  dialog, which is where Delete moved from the menu.
- The Launch Panel, from osmena: Ctrl+T opens a wide panel with the
  search-or-address field on top and tiles under it: recent Google
  Drive files (after "Connect Google Drive", in builds made with a
  Google client id), today's weather at a place you name, Ask Claude
  and Ask ChatGPT fields, and the five most visited sites. The gear
  opens the Launch Settings: the search engine, the question
  templates, the weather place and units, the Google account, and the
  tiles dragged to reorder or closed to remove.
- Session restore, from osmena: "Continue where you left off" in
  Settings brings the windows and tabs back where they were, loading
  each tab when first shown; a crash leaves an offer to restore the
  last session; "Restart to update" restores it too.
- The downloads button and entries, from osmena, left out and disabled:
  Servo 0.7.0 has no download hook (`docs/upstream-issues.md`, S14).
- Page zoom, from osmena, over Servo's page zoom: Ctrl and + or − (or the
  wheel), Ctrl+0, the ☰ menu's Zoom submenu; every tab on the site
  follows, the site remembers its level, a chip beside the address bar
  shows it, and Settings sets the default.
- The find bar's menu entries, from osmena, disabled: Servo 0.7.0 has
  no API to search a page (`docs/upstream-issues.md`, S13).
- Bookmarks, from osmena: the star beside the address bar (Ctrl+D) with
  its popover to name a bookmark, move it between groups or remove it;
  the bookmarks bar (Ctrl+Shift+B, or Settings) with favicon chips that
  drag to reorder, an overflow chip and the other groups as drop-downs;
  "Bookmark this tab…", "Bookmark all tabs…", import and export of an
  HTML bookmarks file and per-group rename and delete in the Bookmarks
  menu; bookmarks among the address bar's and the launcher's
  suggestions, marked with a star and ranked above history.
- Updates over the air. Every green push to `main` is now a GitHub
  release with the installer, the macOS `.dmg` and bundle zip, the
  symbols and an update manifest; a CI build of Paladin checks it 15
  seconds after it starts and every six hours, downloads a newer build
  in the background, and shows a green "Restart to update" pill in the
  toolbar (also in the ☰ menu, the macOS application menu, and the new
  Updates section of Settings, which has the switch for the automatic
  checks, "Check now" and the release notes). The restart installs it
  and reopens the same profile; on Windows the silent installer closes
  any other Paladin window first. A build made outside CI never updates
  itself (osmena).
- Profiles can be named, coloured and given an avatar, and made and
  deleted from the browser: the avatar at the toolbar's end opens the
  Profiles menu (the macOS menu bar has the same), with Edit…, the other
  profiles, Add Profile… and Delete Profile. A profile may share the
  Default profile's bookmarks; history is never shared. The window
  title names a non-default profile (osmena).
- The profile dialog offers its avatars in three tabs: "Sea
  creatures" (22, among them shark, seal, otter, squid, jellyfish,
  crab, lobster, shrimp, oyster and coral), "Emoji" (the 24 most used
  emoji, flat and monochrome) and "Assorted" (osmena).
- The theme colour is a grid of seven hues, each in a pastel, the
  earlier shade and a deeper, more natural one (Mint, Forest, Pine;
  Lagoon, Ocean, Abyss; …), in the profile dialog and the settings
  window; saved colours are unchanged (osmena).
- The Shell chrome colour, a warm sand, in the settings window
  (osmena). Paladin's fresh profiles stay Slate.
- On macOS, the menu bar: Paladin (About, Settings…, Services, Hide,
  Hide Others, Show All, Quit), File, Edit, View, History, Bookmarks,
  Profiles, Tab and Window, with the keymap's shortcuts. The Edit
  entries (Cmd+C and the rest) act on the page or on a focused text
  field of the chrome (osmena).
- A new tab (Ctrl+T, the "+" button) opens the launcher, a large field
  over the window, instead of a blank page: type an address or a
  search and press Enter, or pick a page from the history's matches;
  Escape opens nothing. Browsing history (`history.toml` in the
  profile) and its matches under the address bar as you type (osmena).
- Tabs are reordered by dragging them along the strip; the others
  slide out of the way and tabs slide to their places after a close or
  reorder (osmena).
- The back and forward buttons of a mouse go back and forward in the
  active tab (osmena).

### Fixed

- A fresh profile on Windows always showed the weather in Celsius,
  wherever it was: the units follow the system's locale, and osmena
  looked for it only where POSIX keeps it. The locale comes from the
  system now (osmena).

- The Launch Settings gear read as a steering wheel; it is a cog now.
  The weather tile's cloud had a dark bow tie across its middle, and
  its high and low read "H 20° L 14° °C" with the unit left dangling
  (osmena).
- The new-tab launcher opened dimmed, its field under the grey
  backdrop, once a launcher had been cancelled by a click outside it
  (osmena).
- A key or mouse button held in a page when the window lost focus
  (Alt+Tab) or when a keyboard tab switch happened mid-drag stayed down
  in that page; the shell now releases it there (osmena).
- The window redrew continuously while the address bar had focus
  (osmena).
- A folder's drop-down list stayed open after a click on the page
  (osmena).

### Changed

- Tabs in the strip are all one standard width instead of each taking
  its title's width; when they no longer fit they all shrink alike,
  down to a minimum, and only then does the strip scroll. Titles that
  do not fit are elided, and a narrow inactive tab shows its close
  control only while hovered (osmena).
- The tab strip fades from the chrome colour at its top into the
  toolbar at its bottom edge instead of meeting it along a hard line
  (osmena).
- The model, the egui chrome, the settings window, and the winit
  application now come from the [osmena](https://github.com/thomasmost/osmena)
  crates, shared with Nautilus (Paladin's Chromium sibling). `paladin-core`
  is gone; `paladin-engine` implements osmena's `Engine` and `TabHost`
  traits; the binary is the brand, Servo's content-process preamble, and
  the command line. No user-visible change.

### Added

- The page's context menu, from the shared chrome: a link opens in a
  new tab (behind the current one, beside it) or a new window, or has
  its address copied; an image opens in a new tab or has its address
  copied; a text field or selection gets Cut, Copy, Paste, and Select
  all (Servo's own); a plain page gets Back, Forward, and Reload. Servo
  0.7.0 offers no saving, printing, source view, or developer tools, so
  those entries are left out.
- Address-bar text that is not a URL is searched, with Google by
  default; the Search engine and Search URL fields in Settings (or
  `[search]` in `settings.toml`, where `{query}` stands for the text)
  change the provider. A command-line argument that is not a URL is
  searched too.
- Tab folders: "Move tab to folder…" in a tab's context menu (acting on
  the selection) names a folder ("Folder A", "Folder B", … by default,
  or an existing one) whose tabs sit behind one chip in the strip; the
  chip lists its tabs on a click and its menu expands, collapses,
  renames, ungroups, or closes the folder. "Close all selected" closes
  the selection.
- Bookmark groups: "Bookmark all selected…" names a group (or picks an
  existing one); groups live in `bookmarks.toml` in the profile and open
  from the window menu's "Bookmarks" submenu, a page at a time or all at
  once.
- Browser windows open without the system title bar: the tab strip is
  the title bar (drag its empty space, double-click to maximize) and ends
  in the minimize, maximize, and close controls on Windows. "Use the
  system title bar and borders" in Settings restores the frame.
- Chromium's keyboard shortcuts (Cmd for Ctrl on macOS): reopen the last
  closed tab (Ctrl+Shift+T), jump to tab 1 to 8 and to the last tab
  (Ctrl+1 to Ctrl+9), Ctrl+PgDn/PgUp between tabs, Ctrl+F4 closes a tab,
  Alt+D focuses the address bar, Alt+Home (Cmd+Shift+H) goes to the
  homepage, F11 (Ctrl+Cmd+F) shows the page full screen.
- Keyboard shortcuts are remappable in Settings: a primary and a secondary
  slot per action, click one and press the new keys; a shortcut already
  in use moves over, and "Reset to defaults" undoes everything. The
  result is `keymap.toml` in the profile directory.

- A chrome colour per profile: Settings has a row of swatches (Slate, Ocean,
  Forest, Plum, Rose, Amber, Graphite; `chrome_color` in `settings.toml`).
  The tab strip takes the colour, the toolbar a pale wash of it, so windows
  of different profiles tell apart at a glance.
- Tabs are redrawn: taller, with more padding, rounded tops, the close
  control inside the tab, a translucent fill that strengthens on hover and
  selection, and the active tab in the toolbar's colour so it reads as
  attached to the page.
- Tab selection and tab moves. Ctrl-click (Cmd-click on macOS) adds a tab
  to the selection or removes it, Shift-click selects the range from the
  active tab; selected tabs are tinted. Right-click a tab for a menu that
  acts on the selection (or on that tab): Close tab(s), Close other tabs,
  Move to new window, Move to window (the other open windows), Open in
  profile (the other profiles on this machine, each started as its own
  `paladin` process). Drag selected tabs onto another Paladin window to
  move them there, or onto the desktop to open a new window with them. A
  moved tab is recreated at its URL in the destination (a Servo webview
  cannot leave its window, `docs/upstream-issues.md` S8), so the page
  reloads and loses its history and form state. Design:
  `docs/design-plans/2026-10-17-tab-selection-and-moves.md`.
- Each tab's script thread (DOM, JavaScript, layout) runs in its own
  content process, Servo's multiprocess mode: the browser starts a second
  `paladin` process per script thread (with a hidden `--content-process`
  argument) and talks to it over IPC. A panic or a native crash in a page
  now shows that tab's error panel and leaves the rest of the browser
  running. The processes are not sandboxed (Servo's sandbox exists for
  Linux and macOS only). `--single-process` restores the old layout for
  debugging the engine. On Windows the browser puts itself and its content
  processes in a job object, so a browser that is killed or crashes
  natively takes them with it; on Unix a content process exits when its
  parent is gone. Servo itself only noticed a vanished content process
  when it next sent to it, so its tab stayed frozen; Paladin's Servo fork
  carries "constellation: report an exited content process as a crash of
  its event loop", which reports it at once.

- Web Animations API: `element.animate()`, `Animation` playback (`play`,
  `pause`, `cancel`, `finish`, `reverse`, `playbackRate`,
  `updatePlaybackRate`, `currentTime`, `startTime`, `playState`,
  `pending`, `ready`, `finished`, `onfinish`, `oncancel`),
  `KeyframeEffect` options, property-indexed keyframes and
  `getComputedTiming()`, and `getAnimations()` on elements and the
  document. Script animations are sampled by the style system each frame
  like CSS animations.
  Implemented as patches carried in Paladin's Servo and stylo forks.
- Cargo workspace with a Servo-free core crate, an engine crate, the `paladin`
  binary, and an `xtask` helper, with project conventions (README, CHANGELOG,
  CLAUDE.md, ROADMAP), the knight-on-pegasus logo with generated icons, and CI
  on macOS and Windows.
- Servo-free core model: windows and tabs, named commands with a pure
  `dispatch`, engine events with a pure `apply`, a keymap with macOS and
  Windows defaults, TOML settings, and per-OS profile directories. Profile
  names reject trailing dots and Windows device names (`CON`, `COM1`, and so
  on) on every platform, settings are saved atomically, and Back and Forward
  clear a crashed tab's error panel.
- Engine crate embedding Servo 0.7.0: one engine per process, a GL surface
  per window, a tab host that paints tabs offscreen, a headless test that
  loads a page without a window, and popups opened by `window.open` that keep
  their back and forward state and favicon when adopted.
- A browser window: tab strip with favicons, toolbar with back, forward,
  reload, and an address bar, Servo content rendered under the toolbar, a
  status overlay for link targets and engine errors, the logo as window and
  Dock icon, `--profile` and URL arguments, and a manual checklist in the
  README.
- Multiple windows, a settings window that persists the homepage, new-tab
  URL, and a restore option to the profile (the option is stored for a later
  phase and does not restore windows yet), keyboard shortcuts for every
  command with macOS and Windows defaults, and a window menu.
- Packaging with cargo-packager: `Paladin.app` and a `.dmg` on macOS, an NSIS
  installer on Windows, built and uploaded by CI.

### Changed

- The "☰" window menu and the tab context menu are native popup menus
  (`muda`) rather than egui menus, so they look and behave like the
  system's, show shortcuts the platform way, and work with screen readers.
  Their entries are built as data in `menus.rs` and still only issue
  `Command`s; everything else in the chrome stays egui.
- A new tab opened with "+" or the New tab shortcut puts the keyboard focus
  in the address bar with its text selected; tabs opened on a URL (popups)
  leave the focus on the page.
- Logging is set up by the engine when Servo starts (`RUST_LOG`, default
  `info`) instead of by the binary at launch, because Servo's crash
  reporting rides on its logger.

- Servo and stylo are built from Paladin's forks (`thomasmost/servo`
  `dist/paladin-0.7.0`, `thomasmost/stylo` `dist/paladin-0.22.0`) so the
  browser can carry its own engine patches.
- New logo artwork: the knight-on-pegasus illustration in `assets/logo.png`
  replaces the hand-drawn vector mark, framed by the same white rounded
  tile. All icon sizes are regenerated from it; the small ones are
  area-averaged from the 1024 px render rather than sampled, so they are
  smoother.

### Fixed

- A panic on one tab's script thread no longer ends the whole browser. Servo
  was started in its test-runner "hard fail" mode, which exits the process on
  any script panic without a crash report, and Paladin installed no panic
  hook, so the engine never heard of the panic. Now the crashed tab shows
  its error panel with the panic message (and `tab crashed: <reason>` on
  stderr) while the other tabs keep running. A native crash (an access
  violation) still takes the process down: Servo runs every tab in the
  one process on Windows and macOS.
- Windows: wikipedia.org (and any page that assigns `select.value`) no
  longer crashes the browser. Servo's `HTMLSelectElement.value` setter was
  compiled to read each option's next sibling in Windows release builds
  (servo/servo#48109); the option iterator is rewritten in Paladin's Servo
  fork. Release builds now carry line tables, and CI uploads the PDB or
  dSYM next to the installer so a crash in an installed build can be
  symbolized.
- Windows: the debug build of the workspace links again. The `script`
  crate's debug rlib had grown past 4 GB (rust-lang/rust#151184); it is
  now built with 16 codegen units, as in Servo's own workspace.
- Address bar: `localhost/path` and bare IPv4 addresses such as
  `192.168.1.1:8080` now parse, `localhostfoo.com` gets `https://`, and
  `javascript:` URLs are refused. Releasing one mouse button no longer ends
  a drag that another button still holds, and a popup tab the engine lost
  is closed instead of left blank.
- Settings window: the form is drawn on the panel fill and the framebuffer is
  cleared before each frame, so the background no longer shows undefined
  pixels (dark text on black in light mode, or stale pixels from a reused
  buffer). A crashed tab's error panel fills the page area the same way.
- Releasing a modifier such as Meta after a shortcut changed the active tab
  now goes to the tab that received its press, so no tab keeps a key down
  and the new tab never gets a lone release. A held key whose tab closed is
  dropped.
- Settings: the homepage and new-tab URL fields are stored normalised on
  commit, so `example.com` becomes `https://example.com/` as it does in the
  address bar. Text that is not a URL is kept as typed and marked "Not a
  URL".
- Windows release builds no longer open a console window next to the app;
  debug builds keep it for logs.
- Fatal startup errors (an invalid profile name, a profile directory or
  settings file that cannot be read, a bad URL argument, a failed engine or
  window start) are shown in a message box in Windows release builds, where
  stderr is invisible, and still go to stderr everywhere.
- `cargo packager --release -p paladin` builds the release binary before
  packaging, so it no longer bundles a stale `target/release/` binary.
- Servo's style threads get an 8 MiB stack, the size Servo's own builds
  use, so loading a page such as `wikipedia.org` no longer aborts the whole
  process with a stack overflow in a style thread.
