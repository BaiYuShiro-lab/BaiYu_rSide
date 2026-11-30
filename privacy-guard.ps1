# privacy-guard.ps1  v0.99
# Stream / meeting device guard:
#  - Shows which apps are using the camera and microphone (Windows usage records)
#  - Device control from the same place (mute mic / restore-safe device control).
#    Ending an app from here is on hold: usage records cannot prove current use.
#  - Companion mode: watches OBS / Teams / Zoom process start and exit
# v0.66 changes (2026-11-30):
#  - The donate label is hiragana (kifu) now,
#    and the button hugs its content: less left
#    padding and almost no gap before the icon
#    (his pick). Script otherwise as v0.65.
# v0.65 changes (2026-11-30):
#  - shiro-donate.png is now a small asset
#    (120px wide, sized once here) instead of a
#    520px file the app had to shrink every time
#    (his call: the icon itself was too big).
#    The script itself is unchanged from v0.64.
# v0.64 changes (2026-11-30):
#  - The left column is restructured: only the
#    three cards live in the scroll area; the
#    buttons row, the opacity row and the donate
#    row are fixed under it, so expanding a card
#    no longer pushes the controls out of view
#    (his request). The donate button grows a
#    little so the sticker reads better.
# v0.99 changes (2026-12-01): link wiring only - the footer blog link now points to the distribution page (blog/baiyu-rside/), and the donate button opens the OFUSE page. No behavior changes.
# v0.99 link fix (2026-12-01, version number unchanged by the author's decision): footer blog link corrected back to the blog top page (the initial v0.99 wiring pointed it at the distribution page; the distribution page remains the reference in README/LICENSE). No behavior changes.
# v0.98 changes (2026-12-01): the limited fixes
#  from the combined inspection, then this build
#  is the freeze candidate. When the camera
#  device list itself cannot be obtained, the
#  record-based fallback rows (big window) and
#  the record-based state (small window) are
#  display only: no GUI camera operation starts
#  from an unknown state. While an operation is
#  pending, every GUI camera operation is
#  refused at the entry, with or without a
#  camera id. A pending operation whose end
#  cannot be confirmed now shows an end-
#  unconfirmed suffix instead of working
#  forever, while the lock itself stays. A
#  completion re-read that returns an unknown
#  problem code now also schedules a full
#  enumeration. The single-device fetch verifies
#  that the returned id matches the request.
# v0.97 changes (2026-12-01): cleanup only. The
#  diagnostic timing lines added in v0.93 for
#  the speed work are removed now that the
#  measurements are done; no behavior changes.
# v0.96 changes (2026-12-01): the limited fixes
#  from the v0.95 native-read inspection. An
#  empty device id is refused before the API
#  call (an empty id would otherwise resolve to
#  the device-tree root and could read as a
#  healthy 0 for a device that was never
#  checked). A native call that throws now pins
#  the process to the property read, with one
#  log line, instead of retrying the native call
#  every time. The P/Invoke signatures state
#  their types and exact spelling. A camera
#  whose problem code is neither 0 nor 22 now
#  shows as unknown or check-needed with its
#  toggle locked, in the big rows and the small
#  window alike, instead of reading as simply
#  enabled. And when the fast pending timer
#  sees an operation complete, it runs one full
#  refresh at once, so the display no longer
#  waits for the next 2-second cycle.
# v0.95 changes (2026-12-01): stage 4 of the
#  performance review. The problem-code read now
#  goes through the Configuration Manager API
#  instead of the PnP property provider: the
#  stage-3 probe showed the two agreeing on every
#  case (enabled 0, disabled 22, missing -1),
#  with the property read costing about a second
#  per call and the native read taking no
#  measurable time after a one-time compile of
#  about 0.2 seconds per process. If the native
#  path cannot be set up, the property read
#  remains as the fallback with the same values.
# v0.94 changes (2026-12-01): stages 1 and 2 of
#  the performance review. On the direct camera
#  path the duplicated device verifications are
#  merged (disable keeps its final pair, restore
#  reuses its first pair when nothing waited), so
#  the same checks run once instead of twice;
#  the console paths are unchanged. Completion
#  of a camera operation is now watched by a
#  dedicated 200ms timer that runs only while an
#  operation is pending, and the watch keeps
#  three states apart: exited, still running, and
#  exit not confirmable. A timeout alone no
#  longer releases the lock; it only logs once.
#  A failed completion re-read now schedules a
#  full enumeration instead of leaving a stale
#  row, a second camera operation is refused
#  while one is pending, and the by-id device
#  fetch asks for present devices only. The
#  timing lines stay for the re-measurement.
# v0.93 changes (2026-12-01): diagnostic timing
#  only, no behaviour change. The camera toggle
#  still feels slow between the UAC prompt and
#  the state applying, so the path now logs its
#  segments (spawn / dispatch / prep+fetch /
#  command / verify / completion detection) to
#  the log file under the tag timing, to decide
#  the next optimisation from numbers instead
#  of guesses. The lines stay until that work
#  lands.
# v0.92 changes (2026-12-01): one variable
#  renamed, nothing else. The pending-release
#  block used $pId, which PowerShell reads as
#  the automatic variable $PID (names are
#  case-insensitive, and $PID is read-only):
#  the assignment threw on every refresh, the
#  outer catch swallowed it, and the pending
#  state was never released, so a camera stayed
#  "working" forever after one operation. Found
#  by independent inspection of v0.91. The
#  remaining inspection points (exit-detection
#  semantics, re-fetch failure handling, the
#  double-click guard) wait until this fix is
#  confirmed on the real machine.
# v0.91 changes (2026-12-01): the camera toggle
#  path, rebuilt on the performance review
#  (A+B+C). A: a direct toggle now starts the
#  elevated copy straight from the GUI; the
#  non-elevated middleman is gone on this path,
#  so the 6,900-line script loads once, not
#  twice. B: a named camera is fetched on its
#  own in Invoke-PnpDisable instead of the full
#  enumeration. C: the GUI follows the elevated
#  process and, when it exits, re-reads only
#  that one camera; the click itself no longer
#  forces an enumeration that races the
#  operation and then leaves the display stale
#  for a whole cycle. While an operation runs,
#  the camera toggles lock and the row says it
#  is working. The small window now follows the
#  device state like the big rows. Console
#  flows are unchanged.
# v0.90 changes (2026-12-01): the camera rows
#  now follow the device itself. Found in his
#  laptop test: he changed the camera state on
#  the Windows side and the app kept showing
#  its own record instead. The enumeration now
#  also reads the problem code (22 = disabled),
#  and a row is off exactly when the device is
#  really disabled; the recovery record only
#  says WHO disabled it (this tool / elsewhere),
#  which also revives the elsewhere suffix:
#  the raw Get-PnpDevice Status string is never
#  the word Disabled, so that check never fired.
# v0.89 changes (2026-12-01): a direct camera
#  toggle now shows nothing but the UAC prompt.
#  The child console and the elevated console
#  both start hidden on the -NoConfirm path
#  (his words: stop every window except the
#  system admin window from appearing). Console
#  flows keep their visible windows, because
#  their questions live there. A hidden child
#  that fails leaves its result in the log and
#  the rows simply keep the old state.
# v0.88 changes (2026-12-01): the elevation
#  hand-off no longer breaks the direct GUI
#  flow. v0.87 forwarded -NoConfirm to the
#  first child only, so after the UAC prompt
#  the elevated copy asked (y/N) all over
#  again, and the hand-off itself asked too.
#  -NoConfirm is now forwarded across the
#  hand-off and also skips the hand-off
#  question: a GUI toggle click plus the UAC
#  prompt are the whole confirmation. Found
#  in his laptop test of v0.87.
# v0.87 changes (2026-12-01): the camera card
#  is device-first, in his design. The two big
#  disable/restore buttons are gone; the card
#  lists the cameras themselves, each with its
#  own toggle, dimmed when not in use like the
#  microphone rows. A toggle runs the child
#  with -CameraId and -NoConfirm, so no console
#  pick list and no (y/N) typing: the UAC prompt
#  is the only gate. Console flows keep their
#  questions. Found in the laptop check: the
#  old per-app-row toggle silently duplicated
#  the buttons, and the button flow demanded a
#  number and a y on every single use.
# v0.86 changes (2026-12-01): the settings
#  dialog fits small displays. It was a fixed
#  950px window, so on a laptop screen the
#  save button sat below the visible area and
#  settings could not be saved at all (found
#  in the clean-machine check). The content
#  now scrolls, the save/cancel row is pinned
#  under it, and the height is capped at the
#  work area.
# v0.85 changes (2026-12-01): Write-Log no
#  longer returns its result into the pipeline
#  (v0.84 regression, mock B2): a returned bool
#  leaked into the return value of every
#  function that logs, and broke the settings
#  save guard. The success now travels in
#  $script:LastLogOk, which only the fatal
#  path reads. Write-Log is pipeline-silent
#  again, exactly as before v0.84.
# v0.84 changes (2026-12-01): the ChatGPT
#  verification fix set. F01: a confirmed-
#  muted mic no longer turns the lamp red.
#  F03: the OBS combined mode is computed
#  from the blanked values, so the mode and
#  the per-output display cannot disagree.
#  F06: a credential whose backup could not
#  be read is never overwritten, and the
#  rollback result is checked before it is
#  reported. R01/R02: a mutex failure exits
#  with code 3 so the launcher can report
#  it, and the launcher message names the
#  real log places. R03: Write-Log reports
#  its own success, and an unreadable
#  settings file joins the log. R05 lives in
#  the launcher (icon path normalization).
# v0.83 changes (2026-12-01): the second
#  review fix set, frozen as the beta
#  candidate. F01: the overall lamp now also
#  follows the mic card state, so a session-
#  confirmed use can no longer show a green
#  tray when the device list cannot be read.
#  F03: OBS outputs blank immediately when
#  the connection phase is not ok. F04: the
#  OBS worker stops the moment the password
#  is deleted, whatever the settings save
#  does. F06: a new password is rolled back
#  when the settings save fails. R02: the
#  single-instance check fails closed. R03:
#  the settings load is covered by the
#  startup log, and the fatal log is written
#  once. R07: the leftover in-app console
#  hide is removed (the launcher owns the
#  windowless start now). F02: the camera
#  row signature carries the check minute.
# v0.82 changes (2026-11-30): the single-
#  instance check moves to the main body,
#  before the splash (owner: a second launch
#  should show nothing at all - in v0.81 the
#  splash still appeared because it is shown
#  before Start-Gui runs). The in-Start-Gui
#  check from v0.81 is removed; the guard
#  lives in exactly one place now.
# v0.81 changes (2026-11-30): single
#  instance for the GUI (owner found several
#  resident copies after repeated test
#  launches). Start-Gui takes a named mutex
#  first thing; a second GUI copy steps aside
#  quietly. Only the GUI path is guarded -
#  the console one-shot children must always
#  be able to run while the GUI is resident.
# v0.80 changes (2026-11-30): the launch
#  bat is renamed to BaiYu_rSide.bat - the
#  only file that carries the product name
#  (owner: so the file to run is obvious at
#  a glance). The launcher now also seeds
#  the feather icon into the app data folder
#  and (re)creates the BaiYu_rSide shortcut
#  in this folder on every start, so the
#  shortcut survives folder moves. The body
#  itself only gets the version bump.
# v0.79 changes (2026-11-30): one space of
#  separation between the donate label and
#  the sticker (owner): DonateImage left
#  margin 4 -> 10.
# v0.78 changes (2026-11-30): the donate
#  sticker at 18 read smaller than the text
#  (owner, live check) - the PNG has clear
#  margins, so the figure itself is smaller
#  than the box. Height 18 -> 28: a little
#  bigger than the 15pt label, as asked.
# v0.77 changes (2026-11-30): the donate
#  sticker icon shrinks to about the size of
#  the button text (owner): DonateImage
#  Height 48 -> 18, next to the 15pt label.
#  The button itself is unchanged.
# v0.76 changes (2026-11-30): the console
#  problem is solved on the launcher side
#  (ChatGPT review): a new short launcher
#  script starts this file with CreateNoWindow
#  and -STA, so no console stays on screen.
#  The body does not touch its console at all
#  (the v0.75 FreeConsole idea is rejected).
#  One body change only: the outermost catch
#  now also writes the failure to the log
#  file, so a windowless start can still be
#  diagnosed afterwards (review point C01).
# v0.74 changes (2026-11-30): a one-time
#  OBS caution notice inside the big window
#  (owner): shown once per launch, the first
#  time the big window is up after the splash,
#  dismissible with its x button. It says the
#  link is optional, that OBS use without the
#  link never reaches this app (the OBS part
#  simply does not react), and that an enabled
#  but unregistered/unreachable link stays at
#  "cannot confirm" with the caution showing.
#  Purpose (owner): no later complaints that
#  "the OBS part does not react".
# v0.73 changes (2026-11-30): the small
#  window rule in the owner's own words:
#  while the big window is out, the small
#  window never shows. While the app sits in
#  the tray, the small window shows only when
#  something is on (mic, camera, a streaming
#  app, an OBS output) or it was chosen on
#  purpose; when nothing is in use it stays
#  away and the tray orb alone carries it.
# v0.72 changes (2026-11-30): the small
#  window rule is settled in its simplest
#  form (owner): the small window is out
#  whenever the big window is not - at launch
#  the big window shows, and putting it away
#  (the "-" or "x" button) brings the small
#  window out; opening the big window (tray
#  double-click) is the only thing that hides
#  it. The TrayHidden experiment is removed.
# v0.71 changes (2026-11-30): correction of
#  the v0.70 reading. The small window STAYS.
#  What the owner asked for was the minimize
#  behaviour: the "-" button hides the big
#  window to the tray (a TrayHidden flag holds
#  the small window down until the big window
#  is opened again or small mode is chosen on
#  purpose). The console hide from v0.70 stays.
# v0.70 changes (2026-11-30): two owner
#  decisions. (1) The GUI hides its own console
#  window at startup: a hidden launch flag does
#  not survive Windows Terminal as the default
#  console, so the console stayed on screen.
#  (2) The small window is retired. Putting the
#  app away now means hiding to the tray; the
#  big window shows at launch (the character is
#  the point of it), the "-" button hides to the
#  tray, the tray orb carries the state and a
#  double-click brings the big window back.
# v0.69 changes (2026-11-30): the big window
#  no longer takes a taskbar slot. A resident
#  monitor lives in the tray (the orb icon has
#  a menu and double-click to open); the taskbar
#  button only advertised the PowerShell host.
# v0.68 changes (2026-11-30): revert the
#  F03 small-window half. The settled design
#  stands: the small screen frame appears only
#  when the OBS output state is known; with OBS
#  closed it stays hidden (owner decision over
#  the reviewer suggestion). The big window
#  still shows "cannot confirm".
# v0.67 changes (2026-11-30): the five
#  high-severity fixes from the pre-release
#  review (ChatGPT, conditional pass):
#  F01 muted is claimed only when every in-use
#  mic device was actually checked muted.
#  F02 the camera zero row shows the last
#  report time, so a stale result is visible.
#  F03 stale OBS values are blanked to unknown
#  and the small screen frame stays visible
#  with an unknown state while OBS is linked.
#  F04 credential delete reports failure to
#  the dialog instead of faking "not registered".
#  F05 the safe wording becomes "none detected"
#  in both languages (a checker, not a guarantee).
# v0.63 changes (2026-11-30):
#  - The donate button becomes an image button:
#    the pleading Shiro sticker (shiro-donate.png,
#    flipped, transparent) sits right of the label,
#    and the label uses the bundled rounded font
#    (MPLUSRounded1c-Bold.ttf, OFL) when present.
#    The language setter now writes DonateText.
#    Spacing trimmed a little for the taller
#    button (card gaps 7 -> 5, donate row 8 -> 6).
# v0.62 changes (2026-11-30):
#  - The status chips keep no neon outline (his
#    pick): Set-BigNeonTheme no longer borders
#    the chips in Shiro. Titles and cards keep
#    their neon. Nothing else changes.
# v0.61 changes (2026-11-30):
#  - Spacing recovery for the v0.60 bottom bar:
#    the left column overflowed by the bar height
#    (scrollbar appeared, donate button crushed).
#    Trimmed card gaps, content margins, the
#    opacity / donate row margins and the bar
#    itself; the donate button gets a fixed width.
# v0.60 changes (2026-11-30):
#  - Neon theme now follows the appearance on
#    every switch (Set-BigNeonTheme, called from
#    Apply-GuiAppearance): v0.57 applied it only
#    at window build time, so it leaked into
#    Plain and could vanish from Shiro.
#  - Footer links move to a bottom bar of the
#    frame (blog line above X line, small labels
#    so the two URLs are tellable apart); the
#    donate button stays in the left column.
# v0.59 changes (2026-11-30):
#  - Footer links (his layout): the visible text
#    is the URL itself (blog and X), stacked at
#    the bottom of the frame, blog above X,
#    bottom-aligned next to the donate button.
#    The old prefix labels are retired (kept as
#    collapsed elements with empty strings).
# v0.58 changes (2026-11-30):
#  - OBS password field hides once a password is
#    registered (his design): no box, no accidental
#    overwrite. The delete button brings the box
#    back; with no credential the delete button
#    hides instead. The test button then uses the
#    saved credential, as before.
# v0.57 changes (2026-11-30):
#  - Shiro Ver big window goes neon by design
#    (his call over the photo background): neon
#    gradient frame with a violet glow, gradient
#    title bar with a glowing title, per-device
#    neon title / chip / card accents (mic cyan,
#    camera violet, screen pink). The bg-neon.png
#    application is removed; Plain and the small
#    window keep the current design. All styling
#    is best-effort inside a try/catch.
# v0.56 changes (2026-11-30):
#  - Fix the v0.55 startup crash: the neon
#    background loader called a helper name that
#    does not exist (New-WpfImageSource); the real
#    helper is New-WpfImage. Nothing else changes.
# v0.55 changes (2026-11-30):
#  - Shiro Ver big window gets the neon background
#    image (bg-neon.png next to the script, loaded
#    as the frame background, stretched to fill).
#    Plain keeps the flat gradient; the small
#    window is untouched. Missing file = gradient.
# v0.54 changes (2026-11-30):
#  - The big window bitmap scaling switches from
#    HighQuality (smooth but soft) to Linear
#    (sharper edges when shrunk; his pick after
#    trying v0.53). Everything else = v0.53.
# v0.53 changes (2026-11-30):
#  - The big window Viewbox now scales bitmaps
#    with HighQuality mode, so the character image
#    and icons stay smooth when the window is
#    shrunk below 100 percent. Everything else is
#    identical to v0.52.
# v0.52 changes (2026-11-30):
#  - The resize grips move onto the window frame
#    itself: the grip overlay is inset 3px with
#    14px bands, so each band straddles the visible
#    frame edge (was: entirely in the transparent
#    shadow band outside the frame, hard to aim).
#    Everything else is identical to v0.51.
# v0.51 changes (2026-11-30):
#  - Plan A from the flicker review, now that the
#    v0.50 probe proved WM_SIZING arrives: the
#    aspect ratio is corrected inside WM_SIZING
#    (the rect is fixed before the size is set),
#    and SizeChanged no longer re-sizes the window.
#    SizeChanged also skips its save while a grip
#    drag is running (the grip saves on release).
#    The probe count still logs on drag end.
# v0.50 changes (2026-11-30):
#  - PROBE BUILD (no behavior change): a read-only
#    window-message hook counts WM_SIZING messages
#    during grip drags and shows the count in the
#    big window hint line (also logged on drag end).
#    This decides whether the WM_SIZING approach
#    (review plan A) is viable at all. The shadow
#    test (v0.49) was negative, so the resize
#    conflict is the remaining main suspect.
#    Everything else is identical to v0.46.
# v0.46 changes (2026-11-30):
#  - Grip wiring fix: the v0.45 handler ran in a
#    GetNewClosure scope where $script:Gui is null,
#    so setting BigDragAxis threw and killed the app
#    on the first grip press. The hit code and axis
#    now travel in the element Tag and the handler is
#    a plain handler like the other big-window ones.
#  - OBS reconnect: the first ten retries stay 2
#    seconds apart (about 20s of fast retries) before
#    widening to 5, 10, 30, so a simultaneous start
#    or a quick OBS restart connects within seconds.
# v0.45 changes (2026-11-30):
#  - Big window resize reworked: the v0.44 window-
#    message hook never engaged on the real machine,
#    so resizing now uses transparent grip borders on
#    the window edges that hand the drag to the OS
#    (WM_NCLBUTTONDOWN), with the aspect ratio kept
#    by the SizeChanged handler while a grip drags.
# v0.44 changes (2026-11-30):
#  - Big window is now resizable by dragging its
#    edges: the whole layout scales proportionally
#    (Viewbox canvas per appearance, WM_SIZING keeps
#    the aspect ratio), the size is remembered in
#    the new BigWinWidth / BigWinHeight settings.
#  - Small window: the screen frame now appears only
#    while the OBS state is confirmed (safe / in use);
#    unconfirmed states (unknown, auth failure,
#    partial) hide it too, not just off / not set up.
# v0.43 changes (2026-11-30):
#  - Small window: the screen frame now appears only
#    when the OBS link is enabled AND a password is
#    registered (was: enabled alone). Frames narrowed
#    from 142 to 124 px with tighter inner spacing.
# v0.42 changes (2026-11-30):
#  - Settings dialog: the OBS password state is now shown
#    with a colored dot (green = registered, yellow = not
#    registered), and the note that the password is stored
#    encrypted on this PC is split out in yellow text.
# v0.41 changes (design review first, 2026-11-30):
#  - OBS output state via obs-websocket, as an optional
#    feature that is off by default: stream / record /
#    virtual-cam read every 2 seconds by a background
#    worker (constant connection, eventSubscriptions=0).
#    Only four read requests are ever sent; nothing here
#    can start or stop OBS.
#  - The OBS password is stored DPAPI-encrypted
#    (CurrentUser) in its own file under
#    %LOCALAPPDATA%\BaiYu_rSide, never in settings.json
#    and never in the log (fixed codes only).
#  - The screen card now shows the OBS state; the small
#    window's screen frame returns, visible only while
#    the OBS link is enabled. A state that cannot be
#    read stays unknown / partial, never "not in use",
#    and an auth failure is never shown as safe.
# v0.40 changes (owner's layout, 2026-11-30):
#  - Footer layout per the owner's sketch: labelled
#    links on the left (blog URL: author / SNS URL: X)
#    and the Donate entry as a real button on the right.
# v0.39 changes (owner's idea, 2026-11-30):
#  - Footer links at the bottom-left of the big window
#    (visible in both appearances): author page (blog),
#    X, and a provisional Donate link. Donate points at
#    the blog until a real donation channel is decided.
# v0.38 changes (owner's request, 2026-11-30):
#  - Plain appearance gets a plain splash: when the
#    saved appearance is Plain, startup uses the compact
#    character-less splash instead of the Shiro image.
#    The plain splash itself is tightened (400x216).
# v0.37 changes (owner's idea, 2026-11-30):
#  - Name credit for the character: "白羽（バイ・ユー）"
#    in readable yellow - drawn into the splash image's
#    lower-right corner, and shown as a caption under
#    the character in the big window (Shiro appearance
#    only). Repeated exposure should teach the name as
#    well as the face, so people can search for her.
# v0.36 changes (owner's decisions, 2026-11-30):
#  - The small window loses its screen-share frame:
#    screen detection is not implemented yet, so the
#    frame returns only when the detection lands.
#  - The small window alone is marked "exclude from
#    capture" (SetWindowDisplayAffinity), so a whole-
#    screen share does not show it where the capture
#    path honors the flag (WGC-based sharing does;
#    OBS display capture via DXGI does not). The big
#    window stays capturable on purpose, so the owner
#    can still screenshot it. Side effect accepted by
#    the owner: screenshots and screen shares no longer
#    show the small window at all; he reports its look
#    verbally instead.
# v0.35 changes (owner's requests, 2026-11-30):
#  - The three icons are now full color tiles (gradient
#    background inside the image, white glyph), shown a
#    little larger; the big window's icon holders lose
#    their own background color so the tiles stand alone.
#  - The hint line now reads (ja) "配信・会議アプリを
#    使用後は必ずチェックしましょう！" as the owner set.
# v0.34 changes (owner's requests, 2026-11-30):
#  - The mic / camera / screen marks in both windows are
#    now vivid color icon images (icon-mic.png / icon-
#    cam.png / icon-scr.png) instead of emoji text.
#  - The small window's frames are a little narrower and
#    closer together.
#  - The flat buttons (settings, small window, camera
#    disable/restore) and the primary button (rescan) now
#    light up under the cursor and while pressed; before,
#    the template had no hover state at all, so they did
#    not read as pressable.
# v0.33 changes (owner's requests, 2026-11-30):
#  - The small window's toggles now act on devices
#    registered in the settings (SmallMicId / SmallCamId):
#    the mic toggle routes to the registered endpoint, the
#    camera toggle passes -CameraId so the disable/restore
#    children act on the registered camera only (the pick
#    list is skipped; every re-verification and the (y/N)
#    confirm stay). A registered toggle is bright while
#    its device is in use (or disabled by this tool) and
#    dimmed at 45% otherwise; unregistered means disabled.
#    This replaces the exactly-one-capturing-device rule.
#  - The RECORDING banner text is centered.
#  - The image splash gains a moving bar segment over the
#    painted bar (the painted one is part of the picture
#    and could never move).
# v0.32 changes (owner's live-check fix, 2026-11-30):
#  - The mic list order now follows use: devices with
#    apps first, then devices with only system sessions
#    (plus the recorded device while a record is open),
#    then the idle devices the v0.31 dimming darkens.
# v0.31 changes (owner's live-check fix, 2026-11-30):
#  - A microphone row that nothing is using (no apps, no
#    system sessions, no open mute record) is dimmed to
#    45% opacity. In the full device list the bright green
#    toggles of idle microphones read as "in use"; the
#    darkness now carries the difference, and the list
#    itself keeps every device (pre-muting stays possible).
# v0.30 changes (device-first mic card; design settled with
# the owner 2026-11-30, review J1-J6 folded in):
#  - The mic card lists every enabled microphone with its
#    own mute toggle; the apps using a microphone are listed
#    under it. The target pull-down is gone: a toggle now
#    acts on the device in its own row.
#  - A toggle click hands the row's endpoint ID to the
#    child (-MicDeviceId). The child resolves through that
#    ID only and aborts on any mismatch, so the GUI and the
#    operation can no longer drift apart (review J1).
#  - When every capturing device is muted, the banner drops
#    one level: amber "connected (muted)" instead of the
#    red RECORDING. Any unmuted (or unreadable) capturing
#    device keeps the red banner.
#  - The mute record's note and restore button live on the
#    recorded device's row. An unreadable record now blocks
#    every mic toggle (fail closed, review J2). The small
#    window's mic toggle acts only when a single device is
#    being captured from. Small-window screen status follows
#    the language (J4); the refresh error signature clears
#    on success (J6); a corrupt camera recovery record shows
#    no camera toggle instead of a wrong state (J2).
# v0.29 changes (external mutes: tell them apart, and a
# toggle can undo them with a caution):
#  - The mic sub-line now distinguishes a mute this tool
#    set (record open) from a mute set outside it (other
#    apps / Windows): different suffix text for each.
#  - New one-shot -UnmuteMicDirect behind the toggle:
#    when no record exists, the toggle unmute goes here.
#    It refuses while a record is open (the restore path
#    owns that), prints the external-mute caution in its
#    console window and asks (y/N) before acting. The
#    tool still never unmutes on its own.
# v0.29 changes (mute record surfaced in the GUI):
#  - A stranded mute record no longer fails silently.
#    The mic card shows what is recorded (another mic
#    still muted / record left over / record unreadable)
#    with a button that runs the existing -UnmuteMic
#    reconciliation in its console window. While a
#    different mic's record blocks new mutes, the mic
#    toggles are disabled so the click cannot flash and
#    die without explanation.
# v0.29 changes (display clarity, his call 2026-11-30):
#  - System rows in the mic card now show the device they
#    capture (e.g. the listen relay in svchost shows the
#    headset mic name), so a real connection reads as one.
#  - The mic card sub-line appends a muted marker while
#    the selected microphone is muted. The banner still
#    judges live sessions only; the marker keeps the two
#    facts from reading as a contradiction.
# v0.29 changes (startup crash fix):
#  - Apply-GuiLanguage set .Header on the tray menu items,
#    but they are WinForms ToolStripMenuItems, whose text
#    property is .Text (.Header is the WPF MenuItem). The
#    error killed the launch. Fixed to .Text and guarded
#    so a cosmetic failure can never stop startup again.
# v0.29 changes (ChatGPT review fixes + language):
#  - G1: GUI child processes now pass -DryRun / -NoElevate
#    on, so a DryRun parent can never cause a real camera
#    operation from the GUI.
#  - G2: card rows are back. Unsuppressed collection Add
#    outputs had polluted New-WpfRow's return value; rows
#    are now built, type-checked and only then committed,
#    and the cache signature updates after success only.
#  - G3: the mic toggle follows the engine's safety
#    rules. Mute needs an explicitly chosen microphone
#    (the automatic default is refused by the engine) and
#    runs through the -MuteMic / -UnmuteMic console
#    one-shots, so confirmations stay visible.
#  - G4: the overall lamp is honest. Red (banner, tray,
#    warning character) only for confirmed use; anything
#    unconfirmed is yellow. Unknown-owner use no longer
#    counts as an app count.
#  - G5: row signatures cover state, estimates, system
#    rows, the selected endpoint and the language.
#    Camera-off is read from camera recovery records
#    only.
#  - G6: the splash image is pre-validated (loaded once
#    in the main process) and the choice is logged.
#  - G7: the small window sizes to its content and is
#    smaller (frames 150x44), positioned by its measured
#    size.
#  - Language setting added (ja / en) for GUI texts;
#    the engine CLI stays Japanese.
# v0.22 changes (product name, provisional):
#  - The splash title now shows the provisional product
#    name "BaiYu_rSide" (decided 2026-11-29), with the
#    adopted tagline "Always by you." under the version.
#    Display strings only; no behavior change from v0.21.
# v0.21 changes (startup splash, plain design first):
#  - The interactive (menu) launch now opens with a splash
#    screen: a borderless dark form with the product name,
#    the Japanese subtitle, the version and an indeterminate
#    progress bar. It is shown from a separate STA runspace
#    while the mic and camera in-use monitors start, and it
#    closes when they are ready (minimum display 1.2 s,
#    self-close failsafe 60 s). The splash is a courtesy
#    display only: every step is guarded, and any failure
#    leaves the startup exactly as it was in v0.20. The
#    one-shot CLI paths do not show it. The illustrated
#    (Shiro) splash is a later appearance layer; this build
#    is the plain, illustration-free design.
# v0.20 changes (v0.19 review K1-K9, limited fix):
#  - K1: MFStartup runs inside the monitor thread's try, and
#    MFShutdown is called only after a successful startup.
#  - K2: per-device and per-process read failures are now
#    counted (once per device) instead of vanishing into a
#    clean zero; an unreadable streaming state is reported
#    as "?" and a confirmed stream with an unresolved pid
#    stays visible as unknown use.
#  - K3: a report-level failure marks the store failed
#    until the next clean report; stale rows are not served.
#  - K4 (partial): the summary carries the last report time
#    and the status shows it; stall detection stays a known
#    limitation, stated in the changes memo.
#  - K7: the first-report grace wait applies once, not on
#    every call. K8: Process objects are disposed and COM
#    objects are released on failure paths too. K9: the
#    unused GetStreamingMode / GetReportTime calls are gone.
# v0.19 changes (camera current use, from the verified probe):
#  - New section [今カメラを使っているアプリ]: the camera
#    in-use state now comes from IMFSensorActivityMonitor
#    (the method the research probe verified on the real
#    machine), shown next to the usage records. The monitor
#    runs for the process lifetime and only the latest report
#    is read; no report yet means "確認中", never "not in
#    use". DirectShow virtual cameras stay outside this
#    method's range and the zero text says so.
# v0.18 changes (thirteenth review of v0.17: N1-N4, N7):
#  - Estimates are marked everywhere: an owner taken from
#    the identifier fallback shows as an estimate in the
#    Windows-component group too, and the watch key includes
#    the estimate flag, so an estimated-to-confirmed change
#    is reported. Parsing rejects a session line tagged
#    "summary" and whitespace-only endpoint IDs, and a
#    session whose state could not be read counts as
#    unknown use even when it is a system session.
# v0.16 changes (eleventh review of v0.15: R1-R4 only):
#  - R3: AUDCLNT_S_NO_SINGLE_PROCESS is returned by
#    GetProcessId, not by IsSystemSoundsSession (which
#    returns only S_OK or S_FALSE). v0.15 compared it
#    against the wrong return value, so the multi-process
#    classification never fired and such sessions fell
#    through to the identifier fallback. Classification is
#    now a pure function, ClassifySession(sysHr, pidHr,
#    pid), called by the scan and covered by mock tests;
#    only "single" sessions resolve a process name.
#  - R1: the detection path no longer trusts the plain
#    enumeration: EnumCaptureEndpointsDetailed reports a
#    missing root key as an enumeration failure and counts
#    subkeys that cannot be opened and DeviceState values
#    that are missing or not numbers as failed devices.
#    Known non-active states stay legitimate exclusions.
#    The proven enumeration used by mute/list is untouched.
#  - R2: a device counts as read only when its whole
#    session scan completes. Per-session failures are
#    counted and the scan continues; a negative session
#    count is a device failure. On the PowerShell side the
#    summary line is validated (first line, flag, non-
#    negative counts), malformed session lines downgrade
#    an ok to partial, and the state is decided only after
#    the result is fully built (any exception means error).
#  - R4: the zero-apps display no longer says a bare
#    "none". A partial read says the apps were not found
#    in the range that could be read; a clean read says
#    none were detected in the enumerated range and that
#    this does not prove no recording path is in use.
# v0.15 changes (tenth review of v0.14: P0-1, P0-2, P1-1,
# and the V1 display remainder; limited fix):
#  - P0-1: the IAudioSessionControl / IAudioSessionControl2
#    declarations had GetIconPath and SetDisplayName swapped
#    and SetIconPath missing, shifting every later slot. The
#    call for the session instance identifier was really
#    invoking GetSessionIdentifier, and the call for
#    GetProcessId was really invoking the instance-identifier
#    getter, which writes a string pointer. Both interfaces
#    now follow the SDK order (see the cross-check table in
#    the review package). A corrected read-only probe verified
#    live that GetProcessId returns the real process ids and
#    that they match the identifier-parsed owners.
#  - The owner of record is now the process name resolved
#    from GetProcessId; the identifier parse is a fallback
#    for processes that already exited. System sessions are
#    recognized through IsSystemSoundsSession; multi-process
#    sessions (AUDCLNT_S_NO_SINGLE_PROCESS) count as unknown
#    use instead of being attributed to one app.
#  - P0-2: the session read now reports its own health. The
#    first returned line is a summary (enumeration failure,
#    readable devices, failed devices, failed sessions), and
#    the display distinguishes ok / partial / error: a failed
#    read shows "could not be confirmed", never "none".
#  - P1-1: the watch key now includes the microphone-now
#    state, so watch mode reacts to recording start and stop.
#  - V1 remainder: the unconfirmed wording now separates
#    "boot time unknown" from "no records since boot".
# v0.14 changes (tenth review findings V1-V5, plus the
# microphone current-use display):
#  - The status display now lists the apps that hold a capture
#    session on a microphone right now, read from the WASAPI
#    audio-session list (the owner is taken from the session
#    instance identifier, which carries the executable path).
#    Verified live on the owner machine: a recording app
#    appears while recording and drops off when it stops.
#    Windows components (svchost / rundll32 / audiodg) are
#    shown separately, and a failed read is reported as
#    unconfirmed, never as "none". GetProcessId is not used:
#    on the test machine it returned pointer-shaped values
#    instead of process ids.
#  - V1: Get-UsageInfo now carries the Resolve-UsageState
#    reason and the read-failure count for each capability.
#  - V2: a usage record whose stop time is in the future now
#    counts as a read failure, like a future start time.
#  - V3: read failures stay visible when the boot time is
#    unknown; the unconfirmed wording notes them.
#  - V4: a boot time is cached only when it is plausible
#    (greater than zero and not in the future).
#  - V5: the "no records" line carries the same
#    (current use unconfirmed) suffix as the other lines.
#  - The IMMDeviceCollection IID constant is corrected to
#    0BD7A1BE-7A1A-44DB-8397-CC5392387B5E. The collection
#    interface is not used by the registry enumeration; the
#    wrong constant was a leftover landmine.
#  - Menu 7 and -KillApp stay ON HOLD in this version too.
#    Current use can now be confirmed for the microphone,
#    but ending apps from that list is a separate decision.
# v0.12 changes (eighth review findings B and C; display and
# availability only, no change to any device operation):
#  - C: watched-app displays and companion notifications now show
#    the process name next to the display name, so two entries
#    sharing a display name can be told apart by the reader.
#  - B: usage records are only treated as "current use" when they
#    were written during this boot session. On newer Windows 11
#    builds the registry records can stop updating entirely, and
#    a pre-boot record with Stop = 0 is a leftover of a session
#    that ended with the previous shutdown. When no record from
#    this boot exists, the usage section reports the current use
#    as unconfirmed instead of presenting stale data, and menu 7
#    offers no candidates from unconfirmed records. The decision
#    step (Resolve-UsageState) is a pure function of the records
#    and the boot time, so it is covered by the mock tests.
# v0.13 changes (ninth review findings U1-U4; usage records,
# their display, and the kill entry points only):
#  - The usage records are reference history only. No state
#    certifies that an app is using a device right now, and the
#    display wording says so (U2).
#  - Menu 7 and the -KillApp CLI are ON HOLD: no candidates are
#    built from the records, and the name-specified kill is not
#    accepted either, until a way to confirm current use exists.
#    Invoke-KillApp itself is unchanged for when the hold lifts.
#  - An unknown boot time is fail-safe: nothing counts as a
#    current indication (U1). Only a successful boot-time read
#    is cached; failures are retried after a pause.
#  - State and reason are reported separately; post-boot record
#    times and stale open records are tracked as separate flags
#    (U3). Impossible times (negative, stop before start, start
#    in the future) count as read failures (U4). A record whose
#    Start equals the boot time is excluded, conservatively.
# v0.11 fixes (eighth independent review, items N1/N2; limited fixes
# only, no new features):
#  - N1: an explicitly empty WatchApps list in the settings file is
#    honored as "watch nothing". Only a missing WatchApps property
#    keeps the defaults, so removing every watched app now stops
#    companion mode instead of silently restoring the default three.
#  - N2: watched-app state is tracked per Name + Process pair, in
#    the snapshot, the watch key and companion mode alike. Two
#    entries that share a display name but run different processes
#    are no longer confused with each other.
# v0.10 fix (found by the first live test on the owner machine):
#  - Capture-endpoint enumeration no longer uses
#    EnumAudioEndpoints: on the test machine the returned
#    IMMDeviceCollection object refuses QueryInterface
#    (E_NOINTERFACE) from .NET, for the automatic cast and for
#    a manual QI alike, while single-device COM calls work.
#    Correction (v0.15): the E_NOINTERFACE was caused by a
#    wrong IID constant for IMMDeviceCollection in this file
#    (…B5D8 instead of …387B5E), not by the machine. With the
#    IID corrected (v0.14), the COM collection enumerates
#    successfully, but on the owner machine it returns only
#    3 of the 6 endpoints the registry route sees, so the
#    registry route stays.
#    GetCaptureEndpointIds now reads the MMDevices registry
#    key and returns the endpoints whose DeviceState low bits
#    are ACTIVE, in the same "{0.0.1.00000000}.{guid}" form as
#    before, so no caller changes. Mute, unmute and the
#    default-device calls still use the COM single-device
#    operations that were verified working on that machine.
# v0.9 fixes (seventh independent review; limited fixes only, no new
# features and no rewrite):
#  - App-ending re-verifies the executable path before BOTH the normal
#    close and the forced stop, through one shared check: when a path
#    is on record (an expected path, or the path captured at listing),
#    a fresh path that is unreadable or different refuses the action
#    (exit 2). Name-only CLI use has no path on record and does not
#    guarantee path matching.
#  - App-ending candidates are de-duplicated by process name AND path,
#    so two same-named apps in different folders both appear; a usage
#    record without a path is never offered as a candidate.
#  - Companion mode treats its settings as a continuing permission:
#    if CompanionEnabled is turned off in another window, or the
#    watched-app set (name + process) changes, it says so and stops
#    safely instead of silently watching a stale set.
# v0.8 kept: CLI exclusivity, restore-only unmute, mute target-change
# confirmation, always-confirm restore, companion last-known tracking,
# path-carrying kill candidates, partial completion = exit 2.
# Kept from before: the mute is a record-first transaction, real muting
# needs an explicitly selected target, audio PnP disable stays SEALED,
# camera disable works only for allow-listed cameras, disable success
# means problem code 22 only, DryRun writes no file.
# Exit-code contract: 0 = done, or nothing to do (always printed);
# 2 = failed, aborted, refused, or cancelled.
# Settings live in privacy-guard-settings.json next to this script.
param(
    [switch]$Watch,
    [ValidateRange(1, 3600)][int]$IntervalSec = 2,
    [switch]$Companion,
    [switch]$ListDevices,
    [switch]$DisableCamera,
    [switch]$EnableCamera,
    [switch]$DisableMic,
    [switch]$EnableMic,
    [switch]$MuteMic,
    [switch]$UnmuteMic,
    [switch]$UnmuteMicDirect,
    [string]$MicDeviceId = '',
    [string]$CameraId = '',
    [string]$KillApp = '',
    [string]$SettingsPath = '',
    [switch]$NoElevate,
    [switch]$DryRun,
    [switch]$Console,
    [switch]$StaChild,
    [switch]$NoConfirm
)

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$script:SelfPath = $PSCommandPath
if ([string]::IsNullOrEmpty($SettingsPath)) {
    $SettingsPath = Join-Path $ScriptDir 'privacy-guard-settings.json'
}
if (-not [IO.Path]::IsPathRooted($SettingsPath)) {
    $SettingsPath = [IO.Path]::GetFullPath((Join-Path $ScriptDir $SettingsPath))
}
$RecoveryPath = Join-Path $ScriptDir 'privacy-guard-recovery.json'
$MuteStatePath = Join-Path $ScriptDir 'privacy-guard-mute-state.json'
$LogPath = Join-Path $ScriptDir 'privacy-guard-log.txt'
$script:OpFailed = $false
$script:MicIdOverride = $MicDeviceId
$script:CamIdOverride = $CameraId
$script:RecoveryMutex = $null
$script:RecoveryMutexOwned = $false
$script:SettingsFileHash = $null

# ---------- safe state-file reading ----------
# One reader for every state file. It separates 'missing' (only an
# ItemNotFound exception means the file is not there), 'ok' and 'error'
# (present but unreadable) by the processing stage and exception type,
# never by comparing message text. Callers must refuse to act on
# anything that is not the state they expect.
function Read-TextFileSafe([string]$path) {
    try {
        $null = Get-Item -LiteralPath $path -ErrorAction Stop
    } catch [System.Management.Automation.ItemNotFoundException] {
        return [pscustomobject]@{ State = 'missing'; Text = $null }
    } catch {
        return [pscustomobject]@{ State = 'error'; Text = $null }
    }
    try {
        $text = Get-Content -LiteralPath $path -Raw -Encoding UTF8 -ErrorAction Stop
        if ($null -eq $text) { $text = '' }
        return [pscustomobject]@{ State = 'ok'; Text = $text }
    } catch [System.Management.Automation.ItemNotFoundException] {
        return [pscustomobject]@{ State = 'missing'; Text = $null }
    } catch {
        return [pscustomobject]@{ State = 'error'; Text = $null }
    }
}

# ---------- diagnostic log (best effort; failures stay silent by design) ----------
# Never written during DryRun. The log is a local file; exception messages
# may contain device names or paths, so it is not claimed to be free of
# personal information.
function Write-Log([string]$action, [string]$detail, [string]$result) {
    # Reports its success in $script:LastLogOk only
    # (review R03, v0.84; shape fixed in v0.85): this
    # function must stay pipeline-silent, because a
    # returned value would leak into the return of
    # every function that logs (mock B2 caught it).
    $script:LastLogOk = $false
    if ($DryRun) { return }
    try {
        $line = '{0} [{1}] {2} -> {3}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $action, $detail, $result
        Add-Content $LogPath $line -Encoding UTF8 -ErrorAction Stop
        $info = Get-Item $LogPath -ErrorAction SilentlyContinue
        if ($info -and $info.Length -gt 1048576) {
            $lines = @(Get-Content $LogPath -Encoding UTF8 -ErrorAction SilentlyContinue)
            $keep = $lines | Select-Object -Last 500
            if ($keep) { $keep | Set-Content $LogPath -Encoding UTF8 -ErrorAction SilentlyContinue }
        }
        $script:LastLogOk = $true
    } catch { }
}

# ---------- settings ----------
function Get-DefaultSettings {
    return [pscustomobject]@{
        CompanionEnabled = $false
        AutoStartWithApps = $false
        Appearance = 'Shiro'
        Language = 'ja'
        WindowOpacity = 1.0
        MicEndpointId = ''
        SmallMicId = ''
        SmallCamId = ''
        SmallCamName = ''
        EnablePnpDeviceControl = $false
        ObsEnabled = $false
        ObsPort = 4455
        ObsCredId = ''
        BigWinWidth = 0
        BigWinHeight = 0
        CameraAllowList = @()
        WatchApps = @(
            [pscustomobject]@{ Name = 'OBS Studio';      Process = 'obs64';    Path = '' },
            [pscustomobject]@{ Name = 'Microsoft Teams'; Process = 'ms-teams'; Path = '' },
            [pscustomobject]@{ Name = 'Zoom';            Process = 'Zoom';     Path = '' }
        )
    }
}

function Copy-Settings($s) {
    return ($s | ConvertTo-Json -Depth 6 | ConvertFrom-Json)
}

function Get-TextHash([string]$text) {
    $sha = New-Object System.Security.Cryptography.SHA256Managed
    try {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($text)
        return ([System.BitConverter]::ToString($sha.ComputeHash($bytes)) -replace '-', '')
    } finally {
        $sha.Dispose()
    }
}

function Load-Settings {
    $s = Get-DefaultSettings
    $raw = Read-TextFileSafe $SettingsPath
    if ($raw.State -eq 'missing') { $script:SettingsFileHash = $null; return $s }
    if ($raw.State -eq 'error') {
        $script:SettingsFileHash = 'error'
        Write-Log 'settings' 'load failed: file unreadable' 'defaults used'
        Write-Host '設定ファイルを読めなかったため、安全な既定値で動きます。'
        return $s
    }
    $script:SettingsFileHash = Get-TextHash $raw.Text
    try {
        $j = $raw.Text | ConvertFrom-Json -ErrorAction Stop
    } catch {
        Write-Host '設定ファイルが壊れているため、安全な既定値で動きます。'
        Write-Log 'settings' ('load failed: ' + $_.Exception.Message) 'defaults used'
        return $s
    }
    # Strict type checks: a JSON string "false" must never become $true.
    # Safety-related fields fall back to the safe default when their type
    # is wrong, so a damaged file can never switch device control ON.
    # CompanionEnabled is the current name; AutoStartWithApps is the old
    # name and is still read for compatibility.
    if ($j.CompanionEnabled -is [bool]) { $s.CompanionEnabled = $j.CompanionEnabled }
    elseif ($j.AutoStartWithApps -is [bool]) { $s.CompanionEnabled = $j.AutoStartWithApps }
    $s.AutoStartWithApps = $s.CompanionEnabled
    if ($j.MicEndpointId -is [string]) { $s.MicEndpointId = $j.MicEndpointId }
    if ($j.SmallMicId -is [string]) { $s.SmallMicId = $j.SmallMicId }
    if ($j.SmallCamId -is [string]) { $s.SmallCamId = $j.SmallCamId }
    if ($j.SmallCamName -is [string]) { $s.SmallCamName = $j.SmallCamName }
    if ($j.Appearance -is [string] -and ($j.Appearance -eq 'Shiro' -or $j.Appearance -eq 'Plain')) { $s.Appearance = $j.Appearance }
    if ($j.Language -is [string] -and ($j.Language -eq 'ja' -or $j.Language -eq 'en')) { $s.Language = $j.Language }
    if ($j.WindowOpacity -is [double] -or $j.WindowOpacity -is [int] -or $j.WindowOpacity -is [long]) {
        $wv = [double]$j.WindowOpacity
        if ($wv -ge 0.4 -and $wv -le 1.0) { $s.WindowOpacity = $wv }
    }
    if ($j.BigWinWidth -is [double] -or $j.BigWinWidth -is [int] -or $j.BigWinWidth -is [long]) {
        $bw = [int]$j.BigWinWidth
        if ($bw -ge 280 -and $bw -le 2400) { $s.BigWinWidth = $bw }
    }
    if ($j.BigWinHeight -is [double] -or $j.BigWinHeight -is [int] -or $j.BigWinHeight -is [long]) {
        $bh = [int]$j.BigWinHeight
        if ($bh -ge 240 -and $bh -le 1600) { $s.BigWinHeight = $bh }
    }
    if ($j.EnablePnpDeviceControl -is [bool]) { $s.EnablePnpDeviceControl = $j.EnablePnpDeviceControl }
    if ($j.ObsEnabled -is [bool]) { $s.ObsEnabled = $j.ObsEnabled }
    if ($j.ObsPort -is [int] -or $j.ObsPort -is [long]) {
        $op = [int]$j.ObsPort
        if ($op -ge 1 -and $op -le 65535) { $s.ObsPort = $op }
    }
    if ($j.ObsCredId -is [string]) { $s.ObsCredId = $j.ObsCredId }
    if ($j.CameraAllowList) {
        $list = @()
        foreach ($id in @($j.CameraAllowList)) {
            if ($id -is [string] -and $id) { $list += $id }
        }
        $s.CameraAllowList = $list
    }
    # WatchApps (v0.11, N1): the property being present is what
    # counts. An explicitly empty list means "watch nothing" and is
    # honored as-is; only a missing property keeps the defaults.
    if ($j.PSObject.Properties.Name -contains 'WatchApps') {
        $apps = @()
        foreach ($a in @($j.WatchApps)) {
            if ($a.Name -is [string] -and $a.Process -is [string] -and $a.Name -and $a.Process) {
                $p = ''
                if ($a.Path -is [string]) { $p = $a.Path }
                $apps += [pscustomobject]@{ Name = $a.Name; Process = $a.Process; Path = $p }
            }
        }
        $s.WatchApps = $apps
    }
    return $s
}

function Save-Settings($s) {
    if ($DryRun) {
        Write-Host '[DryRun] 設定の保存は行いません。'
        return $false
    }
    # Lost-update guard. An unreadable file (at load time or now) is
    # never overwritten. A readable file whose content no longer matches
    # what was loaded is a conflict. A readable but corrupt file CAN be
    # overwritten: saving repaired settings is how it gets fixed.
    if ($script:SettingsFileHash -eq 'error') {
        Write-Host '設定ファイルが読めない状態のため、上書きを避けて保存を中止しました。'
        Write-Log 'settings' 'save aborted: file unreadable at load' 'error'
        return $false
    }
    $raw = Read-TextFileSafe $SettingsPath
    if ($raw.State -eq 'error') {
        Write-Host '設定ファイルが読めない状態のため、上書きを避けて保存を中止しました。'
        Write-Log 'settings' 'save aborted: file unreadable now' 'error'
        return $false
    }
    if ($raw.State -eq 'missing') {
        if ($null -ne $script:SettingsFileHash) {
            Write-Host '設定ファイルが見当たらなくなっています。上書きを避けるため保存を中止しました。'
            Write-Log 'settings' 'save aborted: file vanished' 'conflict'
            return $false
        }
    } else {
        $nowHash = Get-TextHash $raw.Text
        if ($nowHash -ne $script:SettingsFileHash) {
            Write-Host '設定ファイルが他の操作で変更されています。上書きを避けるため保存を中止しました。'
            Write-Host 'privacy-guard を開き直してから、もう一度操作してください。'
            Write-Log 'settings' 'save aborted: file changed since load' 'conflict'
            return $false
        }
    }
    $tmp = $SettingsPath + '.' + [guid]::NewGuid().ToString('N') + '.tmp'
    try {
        $json = $s | ConvertTo-Json -Depth 6
        # Byte-exact write: the stored hash describes exactly these
        # bytes, so the next load and the next save agree.
        $json | Set-Content -LiteralPath $tmp -Encoding UTF8 -NoNewline -ErrorAction Stop
        Move-Item -LiteralPath $tmp -Destination $SettingsPath -Force -ErrorAction Stop
        $script:SettingsFileHash = Get-TextHash $json
        Write-Host "設定を保存しました: $SettingsPath"
        return $true
    } catch {
        try { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue } catch { }
        Write-Host '設定の保存に失敗しました。変更は反映されていません。'
        Write-Log 'settings' ('save failed: ' + $_.Exception.Message) 'error'
        return $false
    }
}

# Applies a mutated copy only when the save succeeded; the live settings
# object is never changed before the file is safely written. The check
# and the write run under the shared operation lock when it is not
# already held, so two windows cannot interleave a settings update.
function Update-Settings($candidate) {
    # Keep the legacy key mirrored so older versions can still read it.
    $candidate.AutoStartWithApps = $candidate.CompanionEnabled
    if ($script:RecoveryMutexOwned) {
        if (Save-Settings $candidate) { $script:Settings = $candidate; return $true }
        return $false
    }
    if (-not (Enter-RecoveryMutex)) { return $false }
    try {
        if (Save-Settings $candidate) { $script:Settings = $candidate; return $true }
        return $false
    } finally {
        Exit-RecoveryMutex
    }
}

# CLI exclusivity: exactly one action may be requested. Combining
# actions (e.g. -MuteMic -UnmuteMic, -Watch -DisableCamera) is
# refused before anything runs. -DryRun, -SettingsPath and
# -IntervalSec are modifiers, not actions.
$script:ActionCount = 0
foreach ($flag in @($ListDevices, $DisableCamera, $EnableCamera, $DisableMic, $EnableMic, $MuteMic, $UnmuteMic, $Companion, $Watch)) {
    if ($flag) { $script:ActionCount++ }
}
if ($KillApp -ne '') { $script:ActionCount++ }
if ($script:ActionCount -gt 1) {
    Write-Host '操作は1つだけ指定してください。組み合わせは安全のため拒否します。'
    exit 2
}

# The settings load sits before the main try, so it
# gets its own guard into the startup log (review
# R03, v0.83): a broken settings file must not fail
# silently now that the start is windowless.
try { $script:Settings = Load-Settings } catch {
    try { Write-Log 'startup' ('settings load: ' + $_.Exception.Message) 'fatal' } catch { }
    exit 2
}

# ---------- recovery store (devices disabled by this tool) ----------
# Load-Recovery always returns ONE object: State 'ok' with Entries,
# State 'corrupt' (the file is there but its content is not valid), or
# State 'error' (the file could not be read). An empty Entries list is
# a normal, valid state and is never confused with damage.
function Test-RecoveryEntry($e) {
    if ($null -eq $e) { return $false }
    if (-not ($e.InstanceId -is [string] -and $e.InstanceId)) { return $false }
    if (-not ($e.FriendlyName -is [string])) { return $false }
    if ($e.Kind -ne 'camera' -and $e.Kind -ne 'audio') { return $false }
    if (-not ($e.DisabledByPrivacyGuard -is [bool] -and $e.DisabledByPrivacyGuard)) { return $false }
    if (@('Pending','ConfirmedDisabled','Failed','Unknown') -notcontains [string]$e.State) { return $false }
    $names = @($e.PSObject.Properties.Name)
    if ($names -notcontains 'WasProblemCode') { return $false }
    if (-not ($e.WasProblemCode -is [int] -or $e.WasProblemCode -is [long])) { return $false }
    return $true
}

function Load-Recovery {
    $raw = Read-TextFileSafe $RecoveryPath
    if ($raw.State -eq 'missing') {
        return [pscustomobject]@{ State = 'ok'; Entries = @() }
    }
    if ($raw.State -eq 'error') {
        return [pscustomobject]@{ State = 'error'; Entries = @() }
    }
    try {
        if ([string]::IsNullOrWhiteSpace($raw.Text)) { throw 'empty file' }
        $j = $raw.Text | ConvertFrom-Json -ErrorAction Stop
        if ($null -eq $j) { throw 'null root' }
        if ($j -isnot [System.Array]) { throw 'root is not an array' }
        $entries = @()
        $seen = @{}
        foreach ($e in $j) {
            if (-not (Test-RecoveryEntry $e)) { throw 'schema mismatch' }
            if ($seen.ContainsKey($e.InstanceId)) { throw 'duplicate InstanceId' }
            $seen[$e.InstanceId] = $true
            $entries += $e
        }
        return [pscustomobject]@{ State = 'ok'; Entries = $entries }
    } catch {
        Write-Log 'recovery' ('load failed: ' + $_.Exception.Message) 'corrupt'
        return [pscustomobject]@{ State = 'corrupt'; Entries = @() }
    }
}

function Save-Recovery($entries) {
    if ($DryRun) {
        Write-Host '[DryRun] 復旧用の記録の保存は行いません。'
        return $false
    }
    $list = @($entries)
    $json = '[]'
    if ($list.Count -gt 0) { $json = ConvertTo-Json -InputObject $list -Depth 5 }
    $tmp = $RecoveryPath + '.' + [guid]::NewGuid().ToString('N') + '.tmp'
    try {
        $json | Set-Content -LiteralPath $tmp -Encoding UTF8 -NoNewline -ErrorAction Stop
        if (Test-Path -LiteralPath $RecoveryPath) {
            # The backup is part of the safety story: if it cannot be made,
            # do not overwrite the only copy.
            Copy-Item -LiteralPath $RecoveryPath -Destination ($RecoveryPath + '.bak') -Force -ErrorAction Stop
        }
        Move-Item -LiteralPath $tmp -Destination $RecoveryPath -Force -ErrorAction Stop
        return $true
    } catch {
        try { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue } catch { }
        Write-Log 'recovery' ('save failed: ' + $_.Exception.Message) 'error'
        return $false
    }
}

# Ownership is tracked explicitly. An abandoned mutex means the previous
# holder died while operating: ownership passes to us, but the recovery
# store is verified before anything continues.
# Known limitation: the mutex is per Windows session by default, and the
# state files live next to the script. This build assumes one user, one
# session (personal use). Multi-session protection is a release-time
# design item, not handled here.
function Enter-RecoveryMutex {
    $script:RecoveryMutexOwned = $false
    try {
        $script:RecoveryMutex = New-Object System.Threading.Mutex($false, 'PrivacyGuardRecoveryV1')
    } catch {
        Write-Host '操作の排他制御を開始できませんでした。安全のため中止します。'
        $script:RecoveryMutex = $null
        return $false
    }
    try {
        if ($script:RecoveryMutex.WaitOne(0)) {
            $script:RecoveryMutexOwned = $true
            return $true
        }
    } catch [System.Threading.AbandonedMutexException] {
        $script:RecoveryMutexOwned = $true
        Write-Host '注意: 前回のデバイス操作が異常終了していた可能性があります。'
        Write-Host '復旧用の記録が壊れていないか確認してから続けます。'
        $rec = Load-Recovery
        if ($rec.State -ne 'ok') {
            Write-Host '復旧用の記録を確認できないため、安全のため中止します。'
            Exit-RecoveryMutex
            return $false
        }
        return $true
    } catch { }
    Write-Host '別の privacy-guard がデバイス操作中です。終わってから試してください。'
    Exit-RecoveryMutex
    return $false
}

function Exit-RecoveryMutex {
    if ($script:RecoveryMutex) {
        if ($script:RecoveryMutexOwned) {
            try { $script:RecoveryMutex.ReleaseMutex() } catch { }
        }
        try { $script:RecoveryMutex.Dispose() } catch { }
        $script:RecoveryMutex = $null
        $script:RecoveryMutexOwned = $false
    }
}

# ---------- friendly names ----------
$NameMap = @{
    'chrome'    = 'Google Chrome'
    'msedge'    = 'Microsoft Edge'
    'Zoom'      = 'Zoom'
    'Discord'   = 'Discord'
    'ms-teams'  = 'Microsoft Teams'
    'Teams'     = 'Microsoft Teams'
    'obs64'     = 'OBS Studio'
    'obs32'     = 'OBS Studio'
    'VOICEVOX'  = 'VOICEVOX'
    'LINE'      = 'LINE'
    'Skype'     = 'Skype'
}

function ConvertTo-FriendlyName([string]$raw) {
    if ($NameMap.ContainsKey($raw)) { return $NameMap[$raw] }
    return $raw
}

# ---------- microphone control (Core Audio COM) ----------
$script:MicReady = $false
$script:MicWarned = $false
function Ensure-MicControl {
    if ($script:MicReady) { return $true }
    try {
        if (-not ('PrivacyGuard.MicControl' -as [type])) {
            $code = @"
using System;
using System.Runtime.InteropServices;

namespace PrivacyGuard {

[ComImport]
[Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")]
public class MMDeviceEnumeratorCom { }

[ComImport]
[Guid("A95664D2-9614-4F35-A746-DE8DB63617E6")]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IMMDeviceEnumerator {
    [PreserveSig] int EnumAudioEndpoints(int dataFlow, int stateMask, out IMMDeviceCollection devices);
    [PreserveSig] int GetDefaultAudioEndpoint(int dataFlow, int role, out IMMDevice device);
    [PreserveSig] int GetDevice([MarshalAs(UnmanagedType.LPWStr)] string id, out IMMDevice device);
    [PreserveSig] int RegisterEndpointNotificationCallback(IntPtr client);
    [PreserveSig] int UnregisterEndpointNotificationCallback(IntPtr client);
}

[ComImport]
[Guid("0BD7A1BE-7A1A-44DB-8397-CC5392387B5E")]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IMMDeviceCollection {
    [PreserveSig] int GetCount(out uint count);
    [PreserveSig] int Item(uint index, out IMMDevice device);
}

[ComImport]
[Guid("D666063F-1587-4E43-81F1-B948E807363F")]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IMMDevice {
    [PreserveSig] int Activate(ref Guid iid, int clsCtx, IntPtr activationParams,
        [MarshalAs(UnmanagedType.IUnknown)] out object iface);
    [PreserveSig] int OpenPropertyStore(int access, out IPropertyStore properties);
    [PreserveSig] int GetId([MarshalAs(UnmanagedType.LPWStr)] out string id);
    [PreserveSig] int GetState(out int state);
}

[ComImport]
[Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99")]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IPropertyStore {
    [PreserveSig] int GetCount(out uint count);
    [PreserveSig] int GetAt(uint index, out PROPERTYKEY key);
    [PreserveSig] int GetValue(ref PROPERTYKEY key, out PROPVARIANT value);
    [PreserveSig] int SetValue(ref PROPERTYKEY key, ref PROPVARIANT value);
    [PreserveSig] int Commit();
}

[StructLayout(LayoutKind.Sequential)]
public struct PROPERTYKEY {
    public Guid fmtid;
    public uint pid;
}

[StructLayout(LayoutKind.Sequential)]
public struct PROPVARIANT {
    public ushort vt;
    public ushort wReserved1;
    public ushort wReserved2;
    public ushort wReserved3;
    public IntPtr pwszVal;
    public IntPtr reserved;
}

[ComImport]
[Guid("5CDF2C82-841E-4546-9722-0CF74078229A")]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IAudioEndpointVolume {
    [PreserveSig] int RegisterControlChangeNotify(IntPtr notify);
    [PreserveSig] int UnregisterControlChangeNotify(IntPtr notify);
    [PreserveSig] int GetChannelCount(out uint count);
    [PreserveSig] int SetMasterVolumeLevel(float levelDb, ref Guid eventContext);
    [PreserveSig] int SetMasterVolumeLevelScalar(float level, ref Guid eventContext);
    [PreserveSig] int GetMasterVolumeLevel(out float levelDb);
    [PreserveSig] int GetMasterVolumeLevelScalar(out float level);
    [PreserveSig] int SetChannelVolumeLevel(uint channel, float levelDb, ref Guid eventContext);
    [PreserveSig] int SetChannelVolumeLevelScalar(uint channel, float level, ref Guid eventContext);
    [PreserveSig] int GetChannelVolumeLevel(uint channel, out float levelDb);
    [PreserveSig] int GetChannelVolumeLevelScalar(uint channel, out float level);
    [PreserveSig] int SetMute([MarshalAs(UnmanagedType.Bool)] bool mute, ref Guid eventContext);
    [PreserveSig] int GetMute([MarshalAs(UnmanagedType.Bool)] out bool mute);
}


[ComImport]
[Guid("77AA99A0-1BD6-484F-8BC7-2C654C9A9B6F")]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IAudioSessionManager2 {
    [PreserveSig] int GetAudioSessionControl(ref Guid sessionGuid, int streamFlags, out IntPtr sessionControl);
    [PreserveSig] int GetSimpleAudioVolume(ref Guid sessionGuid, int streamFlags, out IntPtr audioVolume);
    [PreserveSig] int GetSessionEnumerator(out IAudioSessionEnumerator sessionEnum);
    [PreserveSig] int RegisterSessionNotification(IntPtr notification);
    [PreserveSig] int UnregisterSessionNotification(IntPtr notification);
    [PreserveSig] int RegisterDuckNotification([MarshalAs(UnmanagedType.LPWStr)] string sessionID, IntPtr notification);
    [PreserveSig] int UnregisterDuckNotification(IntPtr notification);
}

[ComImport]
[Guid("E2F5BB11-0570-40CA-ACDD-3AA01277DEE8")]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IAudioSessionEnumerator {
    [PreserveSig] int GetCount(out int count);
    [PreserveSig] int GetSession(int index, out IAudioSessionControl session);
}

[ComImport]
[Guid("F4B1A599-7266-4319-A8CA-E70ACB11E8CD")]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IAudioSessionControl {
    [PreserveSig] int GetState(out int state);
    [PreserveSig] int GetDisplayName([MarshalAs(UnmanagedType.LPWStr)] out string name);
    [PreserveSig] int SetDisplayName([MarshalAs(UnmanagedType.LPWStr)] string value, ref Guid eventContext);
    [PreserveSig] int GetIconPath([MarshalAs(UnmanagedType.LPWStr)] out string path);
    [PreserveSig] int SetIconPath([MarshalAs(UnmanagedType.LPWStr)] string value, ref Guid eventContext);
    [PreserveSig] int GetGroupingParam(out Guid groupingParam);
    [PreserveSig] int SetGroupingParam(ref Guid groupingParam, ref Guid eventContext);
    [PreserveSig] int RegisterAudioSessionNotification(IntPtr notification);
    [PreserveSig] int UnregisterAudioSessionNotification(IntPtr notification);
}

[ComImport]
[Guid("BFB7FF88-7239-4FC9-8FA2-07C950BE9C6D")]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IAudioSessionControl2 {
    [PreserveSig] int GetState(out int state);
    [PreserveSig] int GetDisplayName([MarshalAs(UnmanagedType.LPWStr)] out string name);
    [PreserveSig] int SetDisplayName([MarshalAs(UnmanagedType.LPWStr)] string value, ref Guid eventContext);
    [PreserveSig] int GetIconPath([MarshalAs(UnmanagedType.LPWStr)] out string path);
    [PreserveSig] int SetIconPath([MarshalAs(UnmanagedType.LPWStr)] string value, ref Guid eventContext);
    [PreserveSig] int GetGroupingParam(out Guid groupingParam);
    [PreserveSig] int SetGroupingParam(ref Guid groupingParam, ref Guid eventContext);
    [PreserveSig] int RegisterAudioSessionNotification(IntPtr notification);
    [PreserveSig] int UnregisterAudioSessionNotification(IntPtr notification);
    [PreserveSig] int GetSessionIdentifier([MarshalAs(UnmanagedType.LPWStr)] out string id);
    [PreserveSig] int GetSessionInstanceIdentifier([MarshalAs(UnmanagedType.LPWStr)] out string id);
    [PreserveSig] int GetProcessId(out uint pid);
    [PreserveSig] int IsSystemSoundsSession();
    [PreserveSig] int SetDuckingPreference([MarshalAs(UnmanagedType.Bool)] bool optOut);
}

public static class MicControl {
    static IMMDeviceEnumerator NewEnum() {
        return (IMMDeviceEnumerator)(new MMDeviceEnumeratorCom());
    }
    static void Rel(object o) {
        if (o != null && Marshal.IsComObject(o)) {
            try { Marshal.ReleaseComObject(o); } catch { }
        }
    }
    static IMMDevice DefaultDevice(IMMDeviceEnumerator e) {
        IMMDevice d;
        // dataFlow 1 = capture, role 0 = eConsole (the default shown in
        // the Windows sound settings).
        int hr = e.GetDefaultAudioEndpoint(1, 0, out d);
        if (hr != 0) Marshal.ThrowExceptionForHR(hr);
        return d;
    }
    static IAudioEndpointVolume VolumeOf(IMMDevice d) {
        Guid iid = typeof(IAudioEndpointVolume).GUID;
        object o;
        int hr = d.Activate(ref iid, 23, IntPtr.Zero, out o);
        if (hr != 0) Marshal.ThrowExceptionForHR(hr);
        return (IAudioEndpointVolume)o;
    }
    public static string GetDefaultEndpointId() {
        IMMDeviceEnumerator e = NewEnum();
        IMMDevice d = null;
        try {
            d = DefaultDevice(e);
            string id;
            int hr = d.GetId(out id);
            if (hr != 0) Marshal.ThrowExceptionForHR(hr);
            return id;
        } finally { Rel(d); Rel(e); }
    }
    public static string[] GetCaptureEndpointIds() {
        // v0.10: enumerate from the MMDevices registry instead of
        // EnumAudioEndpoints. Correction (v0.15): the
        // E_NOINTERFACE seen then was caused by a wrong IID
        // constant for IMMDeviceCollection in this file, not
        // by the machine; the COM collection works with the
        // corrected IID but returns fewer endpoints (3 of 6
        // on the owner machine), so the registry route stays.
        // An endpoint counts as active when the low 4 bits of its
        // DeviceState value equal DEVICE_STATE_ACTIVE (1); the
        // stored value can carry extra high bits (an active
        // endpoint was observed as 0x10000001). The returned IDs
        // keep the COM form "{0.0.1.00000000}.{guid}".
        var ids = new System.Collections.Generic.List<string>();
        using (var root = Microsoft.Win32.Registry.LocalMachine.OpenSubKey(
            @"SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Capture", false)) {
            if (root == null) return ids.ToArray();
            foreach (string name in root.GetSubKeyNames()) {
                using (var sub = root.OpenSubKey(name, false)) {
                    if (sub == null) continue;
                    object v = sub.GetValue("DeviceState");
                    if (v is int && (((int)v) & 0xF) == 1) {
                        ids.Add("{0.0.1.00000000}." + name);
                    }
                }
            }
        }
        return ids.ToArray();
    }
    // Detection-only enumeration (v0.16, R1). Same registry
    // walk as GetCaptureEndpointIds, but failures are
    // reported instead of silently skipped: rootFailed is 1
    // when the Capture root key cannot be opened at all,
    // and failures counts subkeys that cannot be opened and
    // DeviceState values that are missing or not numbers.
    // A subkey with a known DeviceState whose low bits are
    // not ACTIVE is a legitimate exclusion, not a failure.
    public static string[] EnumCaptureEndpointsDetailed(out int rootFailed, out int failures) {
        rootFailed = 0;
        failures = 0;
        var ids = new System.Collections.Generic.List<string>();
        Microsoft.Win32.RegistryKey root = null;
        try {
            root = Microsoft.Win32.Registry.LocalMachine.OpenSubKey(
                @"SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Capture", false);
        } catch { rootFailed = 1; return ids.ToArray(); }
        if (root == null) { rootFailed = 1; return ids.ToArray(); }
        try {
            foreach (string name in root.GetSubKeyNames()) {
                Microsoft.Win32.RegistryKey sub = null;
                try { sub = root.OpenSubKey(name, false); }
                catch { failures++; continue; }
                if (sub == null) { failures++; continue; }
                try {
                    object v = sub.GetValue("DeviceState");
                    if (v == null || !(v is int)) { failures++; continue; }
                    if ((((int)v) & 0xF) == 1) {
                        ids.Add("{0.0.1.00000000}." + name);
                    }
                } catch { failures++; }
                finally { sub.Close(); }
            }
        } finally { root.Close(); }
        return ids.ToArray();
    }
    // Pure session classification (v0.16, R3).
    // IsSystemSoundsSession returns S_OK (0) for the system
    // sounds session and S_FALSE (1) otherwise.
    // AUDCLNT_S_NO_SINGLE_PROCESS (0x0889000D, 143196173)
    // is returned by GetProcessId for sessions shared by
    // several processes. Only a "single" result may be
    // attributed to the one process GetProcessId named.
    public static string ClassifySession(int sysHr, int pidHr, uint pid) {
        if (sysHr == 0) return "system";
        if (pidHr == 143196173) return "multi";
        if (sysHr == 1 && pidHr == 0 && pid > 0) return "single";
        return "unknown";
    }
    public static bool GetMuteById(string id) {
        IMMDeviceEnumerator e = NewEnum();
        IMMDevice d = null;
        IAudioEndpointVolume v = null;
        try {
            int hr = e.GetDevice(id, out d);
            if (hr != 0) Marshal.ThrowExceptionForHR(hr);
            v = VolumeOf(d);
            bool m;
            hr = v.GetMute(out m);
            if (hr != 0) Marshal.ThrowExceptionForHR(hr);
            return m;
        } finally { Rel(v); Rel(d); Rel(e); }
    }
    public static void SetMuteById(string id, bool mute) {
        IMMDeviceEnumerator e = NewEnum();
        IMMDevice d = null;
        IAudioEndpointVolume v = null;
        try {
            int hr = e.GetDevice(id, out d);
            if (hr != 0) Marshal.ThrowExceptionForHR(hr);
            v = VolumeOf(d);
            Guid g = Guid.Empty;
            hr = v.SetMute(mute, ref g);
            if (hr != 0) Marshal.ThrowExceptionForHR(hr);
        } finally { Rel(v); Rel(d); Rel(e); }
    }
    // Official friendly name via PKEY_Device_FriendlyName
    // ({A45C254E-DF1C-4EFD-8020-67D146A850E0}, pid 14). Returns null
    // when the name cannot be obtained.
    [DllImport("ole32.dll")]
    static extern int PropVariantClear(ref PROPVARIANT pv);
    public static string GetFriendlyNameById(string id) {
        IMMDeviceEnumerator e = NewEnum();
        IMMDevice d = null;
        IPropertyStore store = null;
        try {
            int hr = e.GetDevice(id, out d);
            if (hr != 0) return null;
            hr = d.OpenPropertyStore(0, out store);
            if (hr != 0 || store == null) return null;
            PROPERTYKEY key;
            key.fmtid = new Guid("A45C254E-DF1C-4EFD-8020-67D146A850E0");
            key.pid = 14;
            PROPVARIANT pv;
            hr = store.GetValue(ref key, out pv);
            if (hr != 0) return null;
            try {
                if (pv.vt == 31 && pv.pwszVal != IntPtr.Zero) {
                    return Marshal.PtrToStringUni(pv.pwszVal);
                }
                return null;
            } finally { PropVariantClear(ref pv); }
        } catch { return null; }
          finally { Rel(store); Rel(d); Rel(e); }
    }
    // Extracts the owner token from a session instance
    // identifier: "{device-id}|<exe path or #...>%b{guid>}".
    // Returns the exe file name, "#system" for the system
    // session, or "" when the shape is unknown (v0.14).
    public static string ParseSessionOwner(string siid) {
        if (siid == null) return "";
        int bar = siid.IndexOf('|');
        if (bar < 0) return "";
        string rest = siid.Substring(bar + 1);
        int pct = rest.IndexOf('%');
        if (pct >= 0) rest = rest.Substring(0, pct);
        if (rest.StartsWith("#")) return "#system";
        int bs = rest.LastIndexOf('\\');
        if (bs >= 0) rest = rest.Substring(bs + 1);
        return rest;
    }
    // Lists the audio sessions on every capture endpoint
    // (v0.15 contract, v0.16 failure accounting). The first
    // line is a summary: "summary <TAB> enumFailed <TAB>
    // okDevices <TAB> failDevices <TAB> sessionFailures".
    // Each following line is one session: "deviceName <TAB>
    // endpointId <TAB> state <TAB> sysKind <TAB> pidName
    // <TAB> siidOwner". Enumeration goes through
    // EnumCaptureEndpointsDetailed (R1): a missing root key
    // is an enumeration failure and unreadable subkeys count
    // as failed devices. A device counts as read only when
    // its whole session scan completes (R2); per-session
    // failures are counted and the scan continues. sysKind
    // comes from ClassifySession (R3); only "single"
    // sessions resolve a process name from the PID, and the
    // identifier-parsed owner stays a fallback.
    public static string[] ListCaptureSessions() {
        var lines = new System.Collections.Generic.List<string>();
        int okDev = 0, failDev = 0, sessFail = 0;
        bool enumFailed = false;
        string[] ids = null;
        int rootFailed = 0, enumFailures = 0;
        try { ids = EnumCaptureEndpointsDetailed(out rootFailed, out enumFailures); }
        catch { enumFailed = true; }
        if (ids == null) { enumFailed = true; ids = new string[0]; }
        if (rootFailed != 0) enumFailed = true;
        failDev += enumFailures;
        foreach (string id in ids) {
            string devName = null;
            try { devName = GetFriendlyNameById(id); } catch { }
            if (devName == null || devName == "") devName = id;
            IMMDeviceEnumerator e = NewEnum();
            IMMDevice dev = null;
            object o = null;
            IAudioSessionManager2 mgr = null;
            bool devFailed = false;
            try {
                int hr = e.GetDevice(id, out dev);
                if (hr != 0 || dev == null) { devFailed = true; }
                else {
                    Guid iid = typeof(IAudioSessionManager2).GUID;
                    hr = dev.Activate(ref iid, 23, IntPtr.Zero, out o);
                    if (hr != 0 || o == null) { devFailed = true; }
                    else {
                        mgr = (IAudioSessionManager2)o;
                        IAudioSessionEnumerator senum = null;
                        try {
                            hr = mgr.GetSessionEnumerator(out senum);
                            if (hr != 0 || senum == null) { devFailed = true; }
                            else {
                                int count = 0;
                                if (senum.GetCount(out count) != 0 || count < 0) { devFailed = true; }
                                else {
                                    for (int i = 0; i < count; i++) {
                                        IAudioSessionControl ctl = null;
                                        try {
                                            int gshr = senum.GetSession(i, out ctl);
                                            if (gshr != 0 || ctl == null) { sessFail++; continue; }
                                            try {
                                            int state = -1;
                                            if (ctl.GetState(out state) != 0 || state < 0 || state > 2) { state = -1; sessFail++; }
                                            string sysKind = "unknown";
                                            string pidName = "";
                                            string siidOwner = "";
                                            var ctl2 = ctl as IAudioSessionControl2;
                                            if (ctl2 != null) {
                                                int sysHr = int.MinValue;
                                                int pidHr = int.MinValue;
                                                uint pid = 0;
                                                try { sysHr = ctl2.IsSystemSoundsSession(); } catch { }
                                                try { pidHr = ctl2.GetProcessId(out pid); } catch { }
                                                sysKind = ClassifySession(sysHr, pidHr, pid);
                                                if (sysKind == "single") {
                                                    try {
                                                        using (var pr = System.Diagnostics.Process.GetProcessById((int)pid)) {
                                                            pidName = pr.ProcessName + ".exe";
                                                        }
                                                    } catch { }
                                                }
                                                try {
                                                    string siid = null;
                                                    if (ctl2.GetSessionInstanceIdentifier(out siid) == 0) {
                                                        siidOwner = ParseSessionOwner(siid);
                                                    }
                                                } catch { }
                                            }
                                            lines.Add(devName + "\t" + id + "\t" + state + "\t" + sysKind + "\t" + pidName + "\t" + siidOwner);
                                            } catch { sessFail++; }
                                        } catch { sessFail++; }
                                        finally { Rel(ctl); }
                                    }
                                }
                            }
                        } finally { Rel(senum); }
                    }
                }
            } catch { devFailed = true; }
              finally {
                  if (mgr != null) Rel(mgr); else Rel(o);
                  Rel(dev); Rel(e);
                  if (devFailed) failDev++; else okDev++;
              }
        }
        lines.Insert(0, "summary\t" + (enumFailed ? 1 : 0) + "\t" + okDev + "\t" + failDev + "\t" + sessFail);
        return lines.ToArray();
    }
}

}
"@
            Add-Type -TypeDefinition $code -ErrorAction Stop
        }
        $script:MicReady = $true
        return $true
    } catch {
        Write-Host "マイク制御の初期化に失敗しました: $($_.Exception.Message)"
        Write-Log 'mic' ('init failed: ' + $_.Exception.Message) 'error'
        return $false
    }
}

# ---------- camera current use (MF sensor activity monitor) ----------
$script:CamReady = $false
function Ensure-CamControl {
    if ($script:CamReady) { return $true }
    try {
        if (-not ('PrivacyGuard.CamNowControl' -as [type])) {
            $code = @"
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;

namespace PrivacyGuard {

// GUIDs and vtable order verified against Microsoft win32metadata
// (via windows-rs bindings), 2026-11-29. Same definitions as the
// research probe (cam-probe.ps1), which passed every live check.
[ComImport, Guid("D0CEF145-B3F4-4340-A2E5-7A5080CA05CB"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IMFSensorActivityMonitor {
    [PreserveSig] int Start();
    [PreserveSig] int Stop();
}

[ComImport, Guid("DE5072EE-DBE3-46DC-8A87-B6F631194751"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IMFSensorActivitiesReportCallback {
    [PreserveSig] int OnActivitiesReport(IMFSensorActivitiesReport report);
}

[ComImport, Guid("683F7A5E-4A19-43CD-B1A9-DBF4AB3F7777"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IMFSensorActivitiesReport {
    [PreserveSig] int GetCount(out uint count);
    [PreserveSig] int GetActivityReport(uint index, out IMFSensorActivityReport activityReport);
    [PreserveSig] int GetActivityReportByDeviceName([MarshalAs(UnmanagedType.LPWStr)] string deviceName, out IMFSensorActivityReport activityReport);
}

[ComImport, Guid("3E8C4BE1-A8C2-4528-90DE-2851BDE5FEAD"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IMFSensorActivityReport {
    [PreserveSig] int GetFriendlyName([Out, MarshalAs(UnmanagedType.LPWStr)] StringBuilder name, uint cch, out uint written);
    [PreserveSig] int GetSymbolicLink([Out, MarshalAs(UnmanagedType.LPWStr)] StringBuilder name, uint cch, out uint written);
    [PreserveSig] int GetProcessCount(out uint count);
    [PreserveSig] int GetProcessActivity(uint index, out IMFSensorProcessActivity processActivity);
}

[ComImport, Guid("39DC7F4A-B141-4719-813C-A7F46162A2B8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IMFSensorProcessActivity {
    [PreserveSig] int GetProcessId(out uint pid);
    [PreserveSig] int GetStreamingState(out int streaming);
    [PreserveSig] int GetStreamingMode(out int mode);
    [PreserveSig] int GetReportTime(out long reportTime);
}

[ComImport, Guid("97EC2EA4-0E42-4937-97AC-9D6D328824E1"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IMFShutdown {
    [PreserveSig] int Shutdown();
    [PreserveSig] int GetShutdownStatus(out int status);
}

public static class CamNative {
    [DllImport("mfplat.dll", PreserveSig = true)]
    public static extern int MFStartup(uint version, uint flags);

    [DllImport("mfplat.dll", PreserveSig = true)]
    public static extern int MFShutdown();

    [DllImport("mfsensorgroup.dll", PreserveSig = true)]
    public static extern int MFCreateSensorActivityMonitor(
        [MarshalAs(UnmanagedType.Interface)] IMFSensorActivitiesReportCallback callback,
        out IMFSensorActivityMonitor monitor);
}

// The monitor runs for the process lifetime on its own MTA thread.
// The callback extracts plain data from each report (the report
// object is only valid during the callback) and stores the latest
// rows; ListCameraUses reads the store. Line contract:
//   summary<TAB>failed|noreport|report<TAB>failedDevices<TAB>lastReportUnixMs
//   deviceName<TAB>pid (0 = unresolved)<TAB>processName (may be empty)<TAB>streaming 0|1|?
// Failure rules (v0.20, review K1-K3): a report-level failure
// (GetCount failure or a callback exception) marks the store
// failed until the next clean report arrives - stale rows are
// never served as current. Per-device read failures are counted
// once per device. A process whose streaming state cannot be
// read is still reported, with "?" as its state.
public static class CamNowControl {
    private static readonly object LockObj = new object();
    private static Thread _thread;
    private static volatile bool _stop;
    private static volatile int _state; // 0 = not started, 1 = running, 2 = failed
    private static volatile bool _hasReport;
    private static volatile bool _callbackError;
    private static volatile bool _graceDone;
    private static List<string> _rows = new List<string>();
    private static int _failDevices;
    private static long _lastReportMs;
    private static IMFSensorActivityMonitor _monitor;
    private static CamCallback _callback;
    private static readonly DateTime UnixEpoch = new DateTime(1970, 1, 1, 0, 0, 0, DateTimeKind.Utc);

    private class CamCallback : IMFSensorActivitiesReportCallback {
        public int OnActivitiesReport(IMFSensorActivitiesReport report) {
            try {
                uint count;
                int hr = report.GetCount(out count);
                if (hr < 0) {
                    lock (LockObj) { _callbackError = true; }
                    return 0;
                }
                var rows = new List<string>();
                int fails = 0;
                for (uint i = 0; i < count; i++) {
                    IMFSensorActivityReport one = null;
                    hr = report.GetActivityReport(i, out one);
                    if (hr < 0 || one == null) {
                        fails++;
                        if (one != null) { try { Marshal.ReleaseComObject(one); } catch { } }
                        continue;
                    }
                    bool deviceFailed = false;
                    try {
                        uint written;
                        var friendly = new StringBuilder(260);
                        int hrF = one.GetFriendlyName(friendly, 260, out written);
                        string device = hrF >= 0 ? friendly.ToString() : "";
                        if (device.Length == 0) { deviceFailed = true; }
                        uint pcount;
                        int hrC = one.GetProcessCount(out pcount);
                        if (hrC < 0) { fails++; continue; }
                        for (uint j = 0; j < pcount; j++) {
                            IMFSensorProcessActivity pa = null;
                            int hrP = one.GetProcessActivity(j, out pa);
                            if (hrP < 0 || pa == null) {
                                deviceFailed = true;
                                if (pa != null) { try { Marshal.ReleaseComObject(pa); } catch { } }
                                continue;
                            }
                            try {
                                uint pid; int streaming;
                                int hr1 = pa.GetProcessId(out pid);
                                int hr2 = pa.GetStreamingState(out streaming);
                                if (hr2 < 0) {
                                    deviceFailed = true;
                                    rows.Add(device + "\t0\t\t?");
                                    continue;
                                }
                                string pname = "";
                                uint pidOut = 0;
                                if (hr1 >= 0) {
                                    pidOut = pid;
                                    try {
                                        using (var proc = Process.GetProcessById((int)pid)) { pname = proc.ProcessName; }
                                    } catch { pname = ""; }
                                } else {
                                    deviceFailed = true;
                                }
                                rows.Add(device + "\t" + pidOut + "\t" + pname + "\t" + (streaming != 0 ? "1" : "0"));
                            } finally { Marshal.ReleaseComObject(pa); }
                        }
                    } finally { Marshal.ReleaseComObject(one); }
                    if (deviceFailed) { fails++; }
                }
                lock (LockObj) {
                    _rows = rows; _failDevices = fails; _hasReport = true;
                    _callbackError = false;
                    _lastReportMs = (long)(DateTime.UtcNow - UnixEpoch).TotalMilliseconds;
                }
            } catch {
                lock (LockObj) { _callbackError = true; }
            }
            return 0;
        }
    }

    private static void RunMonitor() {
        // Everything, MFStartup included, runs inside the try
        // (v0.20, K1): a P/Invoke exception on this background
        // thread must never escape and take the process down.
        // MFShutdown is called only when MFStartup succeeded.
        bool started = false;
        try {
            int hr = CamNative.MFStartup(0x00020070, 1);
            if (hr < 0) { _state = 2; return; }
            started = true;
            _callback = new CamCallback();
            IMFSensorActivityMonitor mon;
            hr = CamNative.MFCreateSensorActivityMonitor(_callback, out mon);
            if (hr < 0 || mon == null) { _state = 2; return; }
            _monitor = mon;
            hr = mon.Start();
            if (hr < 0) { _state = 2; return; }
            _state = 1;
            while (!_stop) { Thread.Sleep(200); }
            try { mon.Stop(); } catch { }
            try { var sd = mon as IMFShutdown; if (sd != null) sd.Shutdown(); } catch { }
        } catch { _state = 2; }
        finally {
            if (_monitor != null) { try { Marshal.ReleaseComObject(_monitor); } catch { } _monitor = null; }
            if (started) { try { CamNative.MFShutdown(); } catch { } }
        }
    }

    public static bool EnsureStarted() {
        lock (LockObj) {
            if (_state == 2) { return false; }
            if (_thread != null && _thread.IsAlive) { return true; }
            _stop = false;
            _thread = new Thread(RunMonitor);
            _thread.SetApartmentState(ApartmentState.MTA);
            _thread.IsBackground = true;
            _thread.Start();
            return true;
        }
    }

    public static string[] ListCameraUses() {
        EnsureStarted();
        // The grace wait for the first report applies to the
        // first call only (v0.20, K7); later calls read the
        // store immediately and may report "noreport".
        if (!_graceDone) {
            for (int i = 0; i < 20 && !_hasReport && _state != 2 && !_callbackError; i++) { Thread.Sleep(100); }
            _graceDone = true;
        }
        lock (LockObj) {
            var lines = new List<string>();
            string st = (_state == 2 || _callbackError) ? "failed" : (_hasReport ? "report" : "noreport");
            long ms = _hasReport ? _lastReportMs : 0;
            lines.Add("summary\t" + st + "\t" + _failDevices + "\t" + ms);
            if (st != "failed") { lines.AddRange(_rows); }
            return lines.ToArray();
        }
    }
}

}
"@
            Add-Type -TypeDefinition $code -ErrorAction Stop
        }
        $script:CamReady = $true
        return $true
    } catch {
        Write-Host "カメラ監視の初期化に失敗しました: $($_.Exception.Message)"
        Write-Log 'camera' ('init failed: ' + $_.Exception.Message) 'error'
        return $false
    }
}

# Friendly name for an endpoint. Primary source is the Core Audio
# property store; the MMDevices registry is a fallback and every known
# key shape is tried (full endpoint ID, {GUID}, bare GUID), because the
# capture subkey naming differs between Windows builds. Returns an
# object: Name (null when unknown) and Label (always displayable).
function Get-EndpointNameInfo([string]$endpointId) {
    if (Ensure-MicControl) {
        try {
            $n = [PrivacyGuard.MicControl]::GetFriendlyNameById($endpointId)
            if ($n) { return [pscustomobject]@{ Name = $n; Label = $n; Known = $true } }
        } catch { }
    }
    $candidates = @()
    $candidates += $endpointId
    if ($endpointId -match '\{0\.0\.1\.00000000\}\.(.+)$') {
        $candidates += $matches[1]
        $candidates += ($matches[1] -replace '^\{', '' -replace '\}$', '')
    }
    foreach ($cand in $candidates) {
        $base = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Capture\' + $cand + '\Properties'
        try {
            $p = Get-ItemProperty $base -ErrorAction Stop
            $name = $p.'{a45c254e-df1c-4efd-8020-67d146a850e0},14'
            $desc = $p.'{b3f8fa53-0004-438e-9003-51a46e139bfc},6'
            if ($name) {
                $label = "$name"
                if ($desc) { $label = "$name ($desc)" }
                return [pscustomobject]@{ Name = $name; Label = $label; Known = $true }
            }
        } catch { }
    }
    return [pscustomobject]@{ Name = $null; Label = 'マイク（名前不明）'; Known = $false }
}

function Get-EndpointLabel([string]$endpointId) {
    return (Get-EndpointNameInfo $endpointId).Label
}

$script:ProtectedPattern = 'CABLE|HiFi|VB-Audio|Voicemeeter|Virtual|仮想'
function Test-ProtectedName([string]$name) {
    if (-not $name) { return $false }
    return ($name -match $script:ProtectedPattern)
}

# ---------- mute record (which endpoint THIS tool muted, and its prior state) ----------
# Load-MuteState always returns ONE object with an explicit State:
# 'missing' (no record), 'ok' (Record is valid), 'corrupt' (the file is
# there but its content is not), 'error' (the file could not be read).
# Unmute is restore-only (v0.8): even 'missing' does not fall through
# to a manual operation, and a corrupt or unreadable record refuses as
# well, so an unmute can never silently land on whatever happens to be
# the default endpoint now.
function Load-MuteState {
    $raw = Read-TextFileSafe $MuteStatePath
    if ($raw.State -eq 'missing') {
        return [pscustomobject]@{ State = 'missing'; Record = $null }
    }
    if ($raw.State -eq 'error') {
        return [pscustomobject]@{ State = 'error'; Record = $null }
    }
    try {
        if ([string]::IsNullOrWhiteSpace($raw.Text)) { throw 'empty' }
        $j = $raw.Text | ConvertFrom-Json -ErrorAction Stop
        if ($null -eq $j) { throw 'null' }
        if (-not ($j.EndpointId -is [string] -and $j.EndpointId)) { throw 'schema' }
        if (-not ($j.WasMuted -is [bool])) { throw 'schema' }
        if (@('Pending','Confirmed','Unknown') -notcontains [string]$j.State) { throw 'schema' }
        $rec = [pscustomobject]@{
            EndpointId = $j.EndpointId
            WasMuted = $j.WasMuted
            State = [string]$j.State
        }
        return [pscustomobject]@{ State = 'ok'; Record = $rec }
    } catch {
        return [pscustomobject]@{ State = 'corrupt'; Record = $null }
    }
}

function Save-MuteState($rec) {
    if ($DryRun) { return $false }
    $obj = [pscustomobject]@{
        EndpointId = $rec.EndpointId
        WasMuted = $rec.WasMuted
        State = $rec.State
        MutedAt = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
    }
    $tmp = $MuteStatePath + '.' + [guid]::NewGuid().ToString('N') + '.tmp'
    try {
        ($obj | ConvertTo-Json) | Set-Content -LiteralPath $tmp -Encoding UTF8 -NoNewline -ErrorAction Stop
        Move-Item -LiteralPath $tmp -Destination $MuteStatePath -Force -ErrorAction Stop
        return $true
    } catch {
        try { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue } catch { }
        return $false
    }
}

# Returns $true only when the record file is confirmed gone (only an
# ItemNotFound result proves that). Anything else is "not confirmed".
function Clear-MuteState {
    if ($DryRun) { return $false }
    try { Remove-Item -LiteralPath $MuteStatePath -Force -ErrorAction Stop } catch { }
    try {
        $null = Get-Item -LiteralPath $MuteStatePath -ErrorAction Stop
        return $false
    } catch [System.Management.Automation.ItemNotFoundException] {
        return $true
    } catch {
        return $false
    }
}

# Resolves the ONE endpoint this operation will use, and validates it is
# a currently active capture endpoint. Nothing silently switches
# targets. Explicit = the user picked this endpoint in menu 11.
function Resolve-MicEndpoint {
    if (-not (Ensure-MicControl)) { return $null }
    try {
        $ids = @([PrivacyGuard.MicControl]::GetCaptureEndpointIds())
        $wantId = $script:Settings.MicEndpointId
        if ($script:MicIdOverride) { $wantId = $script:MicIdOverride }
        if ($wantId) {
            if ($ids -contains $wantId) {
                $script:MicWarned = $false
                $info = Get-EndpointNameInfo $wantId
                return [pscustomobject]@{
                    Id = $wantId
                    Label = $info.Label
                    Name = $info.Name
                    NameKnown = $info.Known
                    Explicit = $true
                }
            }
            if (-not $script:MicWarned) {
                Write-Host '設定で指定したマイクが見つかりません。対象を変えずに中止します。メニュー 11 で選び直してください。'
                $script:MicWarned = $true
            }
            Write-Log 'mic' 'configured endpoint not found' 'aborted'
            return $null
        }
        $script:MicWarned = $false
        $def = [PrivacyGuard.MicControl]::GetDefaultEndpointId()
        $info = Get-EndpointNameInfo $def
        return [pscustomobject]@{
            Id = $def; Label = $info.Label; Name = $info.Name
            NameKnown = $info.Known; Explicit = $false
        }
    } catch {
        Write-Log 'mic' ('resolve failed: ' + $_.Exception.Message) 'error'
        return $null
    }
}

function Get-MicMuted([string]$endpointId) {
    try { return [PrivacyGuard.MicControl]::GetMuteById($endpointId) } catch { return $null }
}

# Applies a mute state to one explicit endpoint and verifies it.
# Returns $true only when the verified state matches the request.
function Invoke-MuteOnEndpoint([string]$endpointId, [bool]$mute) {
    try {
        [PrivacyGuard.MicControl]::SetMuteById($endpointId, $mute)
        $now = Get-MicMuted $endpointId
        if ($null -ne $now -and $now -eq $mute) { return $true }
    } catch { }
    return $false
}

function Set-MicMuted([bool]$mute) {
    $script:OpFailed = $false
    if (-not $mute) { Invoke-Unmute; return }
    # --- mute transaction (record first, then act, then confirm) ---
    $preLockSettingId = $script:Settings.MicEndpointId
    if (-not (Enter-RecoveryMutex)) { $script:OpFailed = $true; return }
    try {
        # Re-read the settings under the lock: the target may have been
        # changed in another window since this process started.
        $script:Settings = Load-Settings
        $targetChanged = ($preLockSettingId -ne $script:Settings.MicEndpointId)
        $ms = Load-MuteState
        if ($ms.State -eq 'corrupt' -or $ms.State -eq 'error') {
            Write-Host 'ミュートの記録を確認できないため、安全のため中止します。'
            Write-Host "記録ファイル: $MuteStatePath"
            $script:OpFailed = $true
            return
        }
        $ep = Resolve-MicEndpoint
        if (-not $ep) { $script:OpFailed = $true; return }
        if ($ms.State -eq 'ok') {
            if ($ms.Record.EndpointId -ne $ep.Id) {
                Write-Host 'このツールでミュートしたままのマイクが他にあります。'
                Write-Host "先にそちらの解除（メニュー 4）を済ませてから、このマイクをミュートしてください。"
                $script:OpFailed = $true
                return
            }
            if ($DryRun) {
                Write-Host "[DryRun] マイクをミュートします（対象: $($ep.Label)）。実際には変更しません。"
                Write-Host "[DryRun] 対象ID: $($ep.Id)"
                return
            }
            # Same endpoint as the open record: reconcile with reality.
            $cur = Get-MicMuted $ep.Id
            if ($null -eq $cur) {
                Write-Host '現在のミュート状態を取得できないため、安全のため中止します。'
                $script:OpFailed = $true
                return
            }
            if ($cur) {
                Write-Host "このマイクは既にミュートされています（対象: $($ep.Label)、このツールの記録あり）。"
                return
            }
            Write-Host '記録はありますが、このマイクは今ミュートされていません（外で解除されたようです）。'
            Write-Host '古い記録を消してから、新しくミュートします。'
            if (-not (Clear-MuteState)) {
                Write-Host '古い記録を消せなかったため、安全のため中止します。'
                $script:OpFailed = $true
                return
            }
        }
        if ($DryRun) {
            Write-Host "[DryRun] マイクをミュートします（対象: $($ep.Label)）。実際には変更しません。"
            Write-Host "[DryRun] 対象ID: $($ep.Id)"
            return
        }
        if (-not $ep.Explicit) {
            Write-Host 'ミュート対象のマイクが、まだ明示的に選ばれていません。'
            Write-Host '誤って別のマイク（仮想ケーブル等）を止めないため、先にメニュー 11 で対象を選んでください。'
            $script:OpFailed = $true
            return
        }
        if ((Test-ProtectedName $ep.Name) -or (-not $ep.NameKnown)) {
            Write-Host '注意: この対象は仮想ケーブルの可能性があります。音声の通り道を止めてしまうかもしれません。'
            Write-Host "対象: $($ep.Label)"
            Write-Host "対象ID: $($ep.Id)"
            $ans = Read-Host 'それでもこのマイクをミュートしますか (y/N)'
            if ($ans -ne 'y') { Write-Host '中止しました。'; $script:OpFailed = $true; return }
        }
        if ($targetChanged) {
            Write-Host '注意: 対象マイクの設定が、別の窓で変更されています。この窓が起動した時とは対象が違います。'
            Write-Host "対象: $($ep.Label)"
            Write-Host "対象ID: $($ep.Id)"
            $ans = Read-Host '変更後のこの対象をミュートしますか (y/N)'
            if ($ans -ne 'y') { Write-Host '中止しました。'; $script:OpFailed = $true; return }
        }
        $before = Get-MicMuted $ep.Id
        if ($null -eq $before) {
            Write-Host '現在のミュート状態を取得できないため、安全のため中止します。'
            $script:OpFailed = $true
            return
        }
        if ($before) {
            Write-Host "このマイクは既にミュートされています（対象: $($ep.Label)）。"
            Write-Host 'このツールでミュートしたものではないため、解除の対象にはなりません。'
            return
        }
        Write-Host "対象: $($ep.Label)"
        Write-Host "対象ID: $($ep.Id)"
        # Record BEFORE acting. If the record cannot be saved, do not mute.
        $rec = [pscustomobject]@{ EndpointId = $ep.Id; WasMuted = $before; State = 'Pending' }
        if (-not (Save-MuteState $rec)) {
            Write-Host 'ミュートの記録を保存できなかったため、安全のためミュートしません。'
            $script:OpFailed = $true
            return
        }
        if (Invoke-MuteOnEndpoint $ep.Id $true) {
            Write-Host "マイクをミュートしました（対象: $($ep.Label)）。"
            Write-Log 'mic' 'mute' 'ok'
            $rec.State = 'Confirmed'
            if (-not (Save-MuteState $rec)) {
                Write-Host '警告: ミュートはできましたが、記録の更新保存に失敗しました。記録は「未確認」のまま残っています。'
                $script:OpFailed = $true
            }
        } else {
            # Three-way result: applied / not applied / unknown. Only a
            # CONFIRMED "not applied" may clear the record. An unknown
            # result keeps the record, always.
            $now = Get-MicMuted $ep.Id
            if ($now -eq $true) {
                $rec.State = 'Unknown'
                if (Save-MuteState $rec) {
                    Write-Host 'ミュートは反映されているようです。記録は残してあります（解除はメニュー 4）。'
                } else {
                    Write-Host '警告: ミュートは反映されているようですが、記録を更新できませんでした。記録は残してあります。'
                }
            } elseif ($now -eq $false) {
                if (Clear-MuteState) {
                    Write-Host 'ミュートは反映されませんでした。記録は消しました。'
                } else {
                    Write-Host 'ミュートは反映されませんでした。記録の削除を確認できなかったため、記録は残してあります。'
                }
            } else {
                Write-Host 'ミュートできたかどうか確認できませんでした。記録は残してあります。'
                Write-Host '状態が分かるまで、このマイクの解除はメニュー 4 で確認しながら行ってください。'
            }
            Write-Log 'mic' 'mute' 'not confirmed'
            $script:OpFailed = $true
        }
    } finally {
        Exit-RecoveryMutex
    }
}

# Unmute restores the endpoint THIS tool muted, back to the state it had
# before. It never touches whatever happens to be the default now.
function Invoke-UnmuteDirect {
    # Direct unmute of the selected microphone, used only for
    # a mute this tool did NOT set (no record): the restore
    # path has nothing to restore from, so an explicit user
    # action in the GUI comes here instead. The tool never
    # unmutes on its own; this runs only from the one-shot
    # behind a toggle the user flipped. An external mute is
    # called out in this window and confirmed before acting.
    $script:OpFailed = $false
    if (-not (Enter-RecoveryMutex)) { $script:OpFailed = $true; return }
    try {
        $script:Settings = Load-Settings
        $ms = Load-MuteState
        if ($ms.State -eq 'corrupt' -or $ms.State -eq 'error') {
            Write-Host 'ミュートの記録を確認できないため、安全のため中止します。'
            $script:OpFailed = $true
            return
        }
        if ($ms.State -eq 'ok') {
            Write-Host 'ミュートの記録があります。解除は通常の解除（記録からの復元）で行ってください。'
            $script:OpFailed = $true
            return
        }
        $ep = Resolve-MicEndpoint
        if (-not $ep) { $script:OpFailed = $true; return }
        if (-not $ep.Explicit) {
            Write-Host '対象のマイクが、まだ明示的に選ばれていません。先に対象を選んでください。'
            $script:OpFailed = $true
            return
        }
        $cur = Get-MicMuted $ep.Id
        if ($null -eq $cur) {
            Write-Host '現在のミュート状態を取得できないため、安全のため中止します。'
            $script:OpFailed = $true
            return
        }
        if (-not $cur) {
            Write-Host "このマイクはミュートされていません（対象: $($ep.Label)）。"
            return
        }
        if ($DryRun) {
            Write-Host "[DryRun] 外部でミュートされたマイクを解除します（対象: $($ep.Label)）。実際には変更しません。"
            return
        }
        Write-Host '注意: このマイクは、このツールではなく外部（他のアプリやWindowsの設定など）でミュートされています。'
        Write-Host "対象: $($ep.Label)"
        $ans = Read-Host 'このツールから解除しますか (y/N)'
        if ($ans -ne 'y') { Write-Host '中止しました。'; $script:OpFailed = $true; return }
        if (Invoke-MuteOnEndpoint $ep.Id $false) {
            Write-Host "ミュートを解除しました（対象: $($ep.Label)）。"
            Write-Log 'mic' 'direct-unmute' 'ok'
        } else {
            Write-Host '解除できませんでした。'
            Write-Log 'mic' 'direct-unmute' 'failed'
            $script:OpFailed = $true
        }
    } finally {
        Exit-RecoveryMutex
    }
}

function Invoke-Unmute {
    if (-not (Enter-RecoveryMutex)) { $script:OpFailed = $true; return }
    try {
        # (Settings are re-read under the lock for consistency; the
        # restore target itself comes only from the record.)
        $script:Settings = Load-Settings
        $ms = Load-MuteState
        if ($ms.State -eq 'corrupt' -or $ms.State -eq 'error') {
            Write-Host 'ミュートの記録が壊れているか読めないため、通常の解除はできません。'
            Write-Host '対象違いの解除を避けるための仕様です。'
            Write-Host "記録ファイル: $MuteStatePath"
            Write-Host '何もミュートされていないと確実に分かる場合は、このファイルを手で消してから、もう一度解除してください。'
            $script:OpFailed = $true
            return
        }
        if ($ms.State -eq 'ok') {
            $rec = $ms.Record
            if ($script:MicIdOverride -and $rec.EndpointId -ne $script:MicIdOverride) {
                Write-Host '指示された対象と、ミュートの記録の対象が一致しません。対象を変えずに中止します。'
                Write-Host "記録の対象ID: $($rec.EndpointId)"
                Write-Host "指示されたID: $($script:MicIdOverride)"
                $script:OpFailed = $true
                return
            }
            if (-not (Ensure-MicControl)) { $script:OpFailed = $true; return }
            $ids = @()
            try { $ids = @([PrivacyGuard.MicControl]::GetCaptureEndpointIds()) } catch { }
            $info = Get-EndpointNameInfo $rec.EndpointId
            if ($DryRun) {
                Write-Host "[DryRun] ミュート解除は、記録された対象に対して行います（対象: $($info.Label)）。実際には変更しません。"
                Write-Host "[DryRun] 対象ID: $($rec.EndpointId)"
                return
            }
            if ($ids -notcontains $rec.EndpointId) {
                Write-Host 'ミュートしたマイクが見つかりません。対象を変えずに中止します。記録は残します。'
                Write-Host "対象ID: $($rec.EndpointId)"
                $script:OpFailed = $true
                return
            }
            $cur = Get-MicMuted $rec.EndpointId
            if ($null -eq $cur) {
                Write-Host '現在のミュート状態を取得できないため、安全のため中止します。記録は残します。'
                $script:OpFailed = $true
                return
            }
            if ($rec.WasMuted) {
                if ($cur) {
                    Write-Host "このマイクは、ミュートする前からミュートされていました（対象: $($info.Label)）。"
                    Write-Host '元の状態のままなので、解除はしません。'
                } else {
                    Write-Host "このマイクは、ミュートする前からミュートされていたはずですが、今は解除されています（対象: $($info.Label)）。"
                    Write-Host '外で変更されたようです。勝手には戻しません。'
                }
                $ans = Read-Host '記録だけ消しますか (y/N)'
                if ($ans -eq 'y') {
                    if (Clear-MuteState) { Write-Host '記録を消しました。' }
                    else { Write-Host '記録を消せませんでした。'; $script:OpFailed = $true }
                } else {
                    Write-Host '記録は残します。'
                    $script:OpFailed = $true
                }
                return
            }
            if (-not $cur) {
                Write-Host "このマイクは今ミュートされていません（対象: $($info.Label)）。"
                Write-Host '外で解除されたようです。'
                $ans = Read-Host '記録だけ消しますか (y/N)'
                if ($ans -eq 'y') {
                    if (Clear-MuteState) { Write-Host '記録を消しました。' }
                    else { Write-Host '記録を消せませんでした。'; $script:OpFailed = $true }
                } else {
                    Write-Host '記録は残します。'
                    $script:OpFailed = $true
                }
                return
            }
            # Always confirm before restoring, for every record state:
            # while the record sat there, the mic may have been
            # unmuted and re-muted outside this tool, and the current
            # state alone cannot tell who set it.
            if ($rec.State -ne 'Confirmed') {
                Write-Host '注意: この記録は、ミュートの確認が取れていない状態で残ったものです。'
            }
            Write-Host "対象: $($info.Label)"
            Write-Host "対象ID: $($rec.EndpointId)"
            Write-Host "記録の状態: $($rec.State) / 現在: ミュート中"
            $ans = Read-Host 'このマイクのミュートを解除しますか (y/N)'
            if ($ans -ne 'y') {
                Write-Host '解除しませんでした。記録は残します。'
                $script:OpFailed = $true
                return
            }
            if (Invoke-MuteOnEndpoint $rec.EndpointId $false) {
                Write-Host "マイクのミュートを解除しました（対象: $($info.Label)）。"
                Write-Log 'mic' 'unmute (recorded target)' 'ok'
                if (-not (Clear-MuteState)) {
                    Write-Host '警告: 解除はできましたが、記録を消せませんでした。次回の解除で状態を照合します。'
                    $script:OpFailed = $true
                }
            } else {
                Write-Host 'ミュートを解除できませんでした。記録は残します。'
                Write-Log 'mic' 'unmute (recorded target)' 'not applied'
                $script:OpFailed = $true
            }
            return
        }
        # No record: unmute is restore-only. A mic this tool did not
        # mute is never unmuted here.
        Write-Host 'このツールでミュートした記録がありません。解除できる対象はありません。'
        Write-Host '手動で解除したい場合は、Windowsのサウンド設定から行ってください。'
        return
    } finally {
        Exit-RecoveryMutex
    }
}

function Select-MicEndpoint {
    if (-not (Ensure-MicControl)) { return }
    try {
        $ids = @([PrivacyGuard.MicControl]::GetCaptureEndpointIds())
    } catch {
        Write-Host 'マイクの一覧を取得できませんでした。'
        return
    }
    if ($ids.Count -eq 0) { Write-Host '録音デバイスが見つかりません。'; return }
    $defId = ''
    try { $defId = [PrivacyGuard.MicControl]::GetDefaultEndpointId() } catch { }
    Write-Host ''
    Write-Host 'ミュート対象のマイクを選んでください:'
    Write-Host '  0: 既定のマイクを使う（自動）※ この場合、実際のミュートはできません'
    for ($i = 0; $i -lt $ids.Count; $i++) {
        $info = Get-EndpointNameInfo $ids[$i]
        $mark = ''
        if ($ids[$i] -eq $script:Settings.MicEndpointId) { $mark += '（現在指定中）' }
        if ($ids[$i] -eq $defId) { $mark += '（既定）' }
        if (Test-ProtectedName $info.Name) { $mark += '（仮想ケーブルの可能性）' }
        Write-Host ("  {0}: {1} {2}" -f ($i + 1), $info.Label, $mark)
        Write-Host ("      ID: {0}" -f $ids[$i])
    }
    $sel = Read-Host '番号を入力（空でキャンセル）'
    if ($sel -eq '') { return }
    $n = 0
    if (-not [int]::TryParse($sel, [ref]$n)) { Write-Host '番号を入力してください。'; return }
    $candidate = Copy-Settings $script:Settings
    if ($n -eq 0) {
        $candidate.MicEndpointId = ''
        if (Update-Settings $candidate) { Write-Host 'ミュート対象を「既定のマイク」に戻しました。' }
    } elseif ($n -ge 1 -and $n -le $ids.Count) {
        $candidate.MicEndpointId = $ids[$n - 1]
        if (Update-Settings $candidate) {
            Write-Host ("ミュート対象を固定しました: {0}" -f (Get-EndpointLabel $ids[$n - 1]))
        }
    } else {
        Write-Host '一覧にある番号を入力してください。'
    }
}

# ---------- usage records (ConsentStore) ----------
# Reads one capability key and counts failures per key, so a partial
# read is never shown as a complete one. Each entry keeps the real
# process name (no extension, exactly what Get-Process reports) and a
# display name, as separate fields.
function Get-UsageEntries([string]$basePath) {
    $result = [pscustomobject]@{ Entries = @(); Failures = 0; MaxStart = [int64]0; MaxStop = [int64]0 }
    $nowFt = [DateTime]::UtcNow.ToFileTimeUtc()
    $subKeys = $null
    try { $subKeys = Get-ChildItem $basePath -ErrorAction Stop } catch {
        $result.Failures++
        return $result
    }
    foreach ($k in $subKeys) {
        try {
            $p = Get-ItemProperty $k.PSPath -ErrorAction Stop
            $propNames = @($p.PSObject.Properties.Name)
            if ($propNames -notcontains 'LastUsedTimeStart' -or $propNames -notcontains 'LastUsedTimeStop') {
                $result.Failures++
                continue
            }
            $start = 0
            $stop = 0
            if (-not [int64]::TryParse([string]$p.LastUsedTimeStart, [ref]$start) -or
                -not [int64]::TryParse([string]$p.LastUsedTimeStop, [ref]$stop)) {
                $result.Failures++
                continue
            }
            # Time sanity (v0.13, U4; v0.14, V2): negative
            # values, a stop before its start, or a start or
            # stop in the future are not usable records; they
            # count as read failures.
            if ($start -lt 0 -or $stop -lt 0 -or
                ($stop -gt 0 -and $stop -lt $start) -or
                $start -gt $nowFt -or $stop -gt $nowFt) {
                $result.Failures++
                continue
            }
            if ($start -gt $result.MaxStart) { $result.MaxStart = $start }
            if ($stop -gt $result.MaxStop) { $result.MaxStop = $stop }
            # A key with no start record is usage history, not current use.
            if ($start -gt 0 -and $stop -eq 0) {
                $fullPath = ($k.PSChildName -replace '#', '\')
                $fileName = [IO.Path]::GetFileName($fullPath)
                $procName = [IO.Path]::GetFileNameWithoutExtension($fileName)
                if ($procName) {
                    $result.Entries += [pscustomobject]@{
                        Proc = $procName
                        Display = (ConvertTo-FriendlyName $procName)
                        Path = $fullPath
                        Start = $start
                    }
                }
            }
        } catch {
            $result.Failures++
        }
    }
    return $result
}

$script:BootFileTime = $null
$script:BootFailAt = $null
function Get-BootFileTime {
    # Only a successful read is cached (v0.13, U1): a transient
    # failure must not disable the freshness check for the whole
    # process. Failures are retried at most once a minute.
    if ($null -ne $script:BootFileTime) { return $script:BootFileTime }
    if ($null -ne $script:BootFailAt -and
        ((Get-Date) - $script:BootFailAt).TotalSeconds -lt 60) {
        return $null
    }
    try {
        $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $bootFt = $os.LastBootUpTime.ToFileTimeUtc()
        $nowFt = [DateTime]::UtcNow.ToFileTimeUtc()
        if ($bootFt -le 0 -or $bootFt -gt $nowFt) {
            # An implausible boot time is not cached (v0.14,
            # V4); it is treated like a failed read.
            $script:BootFailAt = Get-Date
            $script:BootFileTime = $null
        } else {
            $script:BootFileTime = $bootFt
        }
    } catch {
        $script:BootFailAt = Get-Date
        $script:BootFileTime = $null
    }
    return $script:BootFileTime
}

function Resolve-UsageState($res, $boot, $now) {
    # Pure decision step for one capability's usage records
    # (v0.12 finding B; v0.13 findings U1-U4), kept separate
    # from the registry read so the mock tests can cover it.
    # $res is a Get-UsageEntries result; $boot and $now are
    # FILETIME values. The records are reference history only:
    # no state returned here certifies current use (U2). The
    # result separates the state from the reason for it (U3).
    if ($null -eq $boot -or $boot -le 0) {
        # Boot time unknown: fail-safe (U1). Nothing counts
        # as a current indication.
        return [pscustomobject]@{ State = 'unconfirmed'; Apps = @(); Reason = 'boot-unknown' }
    }
    $current = @()
    $stale = $false
    $badTime = $false
    foreach ($e in @($res.Entries)) {
        if ($e.Start -lt 0 -or $e.Start -gt $now) { $badTime = $true; continue }
        if ($e.Start -gt $boot) { $current += $e }
        else { $stale = $true }
    }
    $postBoot = ($res.MaxStart -gt $boot) -or ($res.MaxStop -gt $boot)
    $anyRecords = ($res.MaxStart -gt 0) -or ($res.MaxStop -gt 0) -or $stale
    $state = 'ok'
    $reason = 'records-current'
    if ($res.Failures -gt 0 -or $badTime) {
        $state = 'partial'
        $reason = 'read-or-time-errors'
    } elseif ($current.Count -eq 0 -and -not $postBoot -and $anyRecords) {
        $state = 'unconfirmed'
        $reason = 'no-postboot-records'
    } elseif ($current.Count -eq 0) {
        $reason = 'no-indication'
    }
    return [pscustomobject]@{ State = $state; Apps = $current; Reason = $reason }
}

function Get-UsageInfo {
    $info = [pscustomobject]@{
        CameraState = 'ok'; CameraApps = @(); CameraReason = ''; CameraFailures = 0
        MicState = 'ok'; MicApps = @(); MicReason = ''; MicFailures = 0
    }
    $cam = $null
    $mic = $null
    try {
        $cam = Get-UsageEntries 'HKCU:\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\webcam\NonPackaged'
    } catch { }
    try {
        $mic = Get-UsageEntries 'HKCU:\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone\NonPackaged'
    } catch { }
    $boot = Get-BootFileTime
    $nowFt = [DateTime]::UtcNow.ToFileTimeUtc()
    if ($null -eq $cam) { $info.CameraState = 'unknown' }
    else {
        $rc = Resolve-UsageState $cam $boot $nowFt
        $info.CameraApps = @($rc.Apps)
        $info.CameraState = $rc.State
        $info.CameraReason = $rc.Reason
        $info.CameraFailures = $cam.Failures
    }
    if ($null -eq $mic) { $info.MicState = 'unknown' }
    else {
        $rm = Resolve-UsageState $mic $boot $nowFt
        $info.MicApps = @($rm.Apps)
        $info.MicState = $rm.State
        $info.MicReason = $rm.Reason
        $info.MicFailures = $mic.Failures
    }
    return $info
}

function Get-UsageSectionText($state, $apps, $failures = 0, $reason = '') {
    # Reference-only wording (v0.13, U2): the records can
    # indicate use, but they never certify that an app is
    # using a device right now.
    $names = @($apps | ForEach-Object { $_.Display })
    switch ($state) {
        'unknown' { return '使用記録: 状態不明（記録を読めませんでした）' }
        'unconfirmed' {
            $base = '使用記録の更新が確認できていません'
            if ($reason -eq 'boot-unknown') {
                $base = '起動時刻が分からないため、記録が新しいか判断できません'
            }
            if ($failures -gt 0) { $base += '。一部読めなかった記録があります' }
            return "使用記録: 現在の使用は確認できません（$base）"
        }
        'partial' {
            if ($names.Count -gt 0) {
                return "使用記録: 一部読めませんでした。使用中を示す記録: $($names -join ', ')（現在の使用は未確認）"
            }
            return '使用記録: 一部読めませんでした（現在の使用は未確認）'
        }
        default {
            if ($names.Count -gt 0) {
                return "使用中を示す記録: $($names -join ', ')（現在の使用は未確認）"
            }
            return '使用中を示す記録: ありません（現在の使用は未確認）'
        }
    }
}

# ---------- microphone current use (audio sessions) ----------
# The usage records above are history. The audio-session list
# is the only source that shows which app holds a capture
# session right now (v0.14; verified live on the owner
# machine). The owner of record is the PID-resolved process
# name; the session instance identifier is only a fallback
# for single-process sessions and is marked as an estimate.
function Resolve-MicNowState($enumFailed, $okDevices, $failDevices, $sessionFailures) {
    # Pure decision step for the session-read contract
    # (v0.15, P0-2), so the mock tests can cover it. A failed
    # read is never reported as "no apps".
    if ($enumFailed) { return 'error' }
    if ($okDevices -eq 0 -and $failDevices -gt 0) { return 'error' }
    if ($failDevices -gt 0 -or $sessionFailures -gt 0) { return 'partial' }
    return 'ok'
}

function Parse-MicSessionLines($lines) {
    # The single place where session lines are validated
    # (v0.17, P1-C). The summary must be the first line, with
    # counts that parse as non-negative integers. A session
    # line is a row only with exactly 6 fields, a non-empty
    # endpoint ID, a state of -1/0/1/2 and one of the four
    # kinds; anything else is malformed, never a row.
    $parsed = [pscustomobject]@{ SummaryOk = $false; EnumFailed = $true; OkDevices = 0; FailDevices = 0; SessionFailures = 0; Malformed = 0; Rows = @() }
    $arr = @($lines)
    if ($arr.Count -eq 0) { return $parsed }
    $f = $arr[0] -split "`t"
    $n1 = 0; $n2 = 0; $n3 = 0
    $countsOk = ($f.Count -eq 5 -and $f[0] -eq 'summary' -and $f[1] -in @('0', '1') -and
        [int]::TryParse($f[2], [ref]$n1) -and [int]::TryParse($f[3], [ref]$n2) -and [int]::TryParse($f[4], [ref]$n3) -and
        $n1 -ge 0 -and $n2 -ge 0 -and $n3 -ge 0)
    if (-not $countsOk) { return $parsed }
    $parsed.SummaryOk = $true
    $parsed.EnumFailed = ($f[1] -ne '0')
    $parsed.OkDevices = $n1
    $parsed.FailDevices = $n2
    $parsed.SessionFailures = $n3
    $rows = @()
    for ($i = 1; $i -lt $arr.Count; $i++) {
        $lf = $arr[$i] -split "`t"
        if ($lf.Count -ne 6) { $parsed.Malformed++; continue }
        if ($lf[0] -eq 'summary') { $parsed.Malformed++; continue }
        if ([string]::IsNullOrWhiteSpace($lf[1])) { $parsed.Malformed++; continue }
        if ($lf[2] -notin @('-1', '0', '1', '2')) { $parsed.Malformed++; continue }
        if ($lf[3] -notin @('system', 'single', 'multi', 'unknown')) { $parsed.Malformed++; continue }
        $rows += [pscustomobject]@{ Device = $lf[0]; EndpointId = $lf[1]; State = [int]$lf[2]; Kind = $lf[3]; PidName = $lf[4]; SiidOwner = $lf[5] }
    }
    $parsed.Rows = $rows
    return $parsed
}

function Select-ActiveMicUsers($rows) {
    # Pure filter step over parsed session rows (v0.17,
    # P1-B). Only a session confirmed as single-process may
    # be attributed to an app: the PID-resolved name is the
    # owner of record, and the identifier parse is a fallback
    # marked as an estimate. Multi-process and unknown-kind
    # sessions count as unknown use, never as a named app.
    $apps = @()
    $system = @()
    $unknown = 0
    foreach ($r in @($rows)) {
        if ($r.State -eq -1) { $unknown++; continue }
        if ($r.Kind -eq 'system') { continue }
        if ($r.State -ne 1) { continue }
        if ($r.Kind -ne 'single') { $unknown++; continue }
        $owner = $r.PidName
        $estimated = $false
        if ($owner -eq '') { $owner = $r.SiidOwner; $estimated = $true }
        if ($owner -eq '' -or $owner -eq '#system') { $unknown++; continue }
        $item = [pscustomobject]@{ Owner = $owner; Device = $r.Device; Estimated = $estimated; EndpointId = $r.EndpointId }
        if ($owner -in @('svchost.exe', 'rundll32.exe', 'audiodg.exe')) {
            $system += $item
        } else {
            $apps += $item
        }
    }
    return [pscustomobject]@{ Apps = $apps; System = $system; UnknownCount = $unknown }
}

function Get-MicCurrentUse {
    # The state is decided only after the result is fully
    # built: lines are validated by Parse-MicSessionLines,
    # malformed lines downgrade an ok to partial, and any
    # exception leaves the state at error.
    $result = [pscustomobject]@{ State = 'error'; Apps = @(); System = @(); UnknownCount = 0; FailDevices = 0 }
    try {
        if (-not (Ensure-MicControl)) { return $result }
        $lines = @([PrivacyGuard.MicControl]::ListCaptureSessions())
        $parsed = Parse-MicSessionLines $lines
        if (-not $parsed.SummaryOk) { return $result }
        $state = Resolve-MicNowState $parsed.EnumFailed $parsed.OkDevices $parsed.FailDevices $parsed.SessionFailures
        if ($parsed.Malformed -gt 0 -and $state -eq 'ok') { $state = 'partial' }
        $apps = @()
        $system = @()
        $unknown = 0
        if ($state -ne 'error') {
            $sel = Select-ActiveMicUsers $parsed.Rows
            $apps = @($sel.Apps)
            $system = @($sel.System)
            $unknown = $sel.UnknownCount
        }
        $result.Apps = $apps
        $result.System = $system
        $result.UnknownCount = $unknown
        $result.FailDevices = $parsed.FailDevices
        $result.State = $state
    } catch {
        $result.State = 'error'
        $result.Apps = @()
        $result.System = @()
        $result.UnknownCount = 0
    }
    return $result
}

function Get-MicNowZeroText($state) {
    # The line shown when no app was detected (v0.16, R4).
    # Pure, so the mock tests can pin the wording: a partial
    # read never claims a plain "none", and even a clean
    # read speaks only for the range this method can see.
    if ($state -eq 'partial') {
        return '取得できた範囲では、使っているアプリは見つかりませんでした（全体は確認できていません）'
    }
    return '列挙できた範囲では検出されませんでした（すべての録音経路の非使用を保証するものではありません）'
}

function Parse-CamUseLines($lines) {
    # The single place where camera-use lines are validated,
    # mirroring Parse-MicSessionLines. The summary must be the
    # first line: "summary", a monitor state of failed /
    # noreport / report, a non-negative failed-device count
    # and a non-negative last-report time (unix ms, 0 = none).
    # A row is exactly 4 fields (device, pid, process name,
    # streaming 0/1/?) with a non-negative pid (0 means the
    # pid could not be read); "?" parses to -1, the state
    # unknown marker, mirroring the mic session states.
    # Anything else is malformed, never a row.
    $parsed = [pscustomobject]@{ SummaryOk = $false; MonitorState = 'failed'; FailDevices = 0; LastReportMs = 0; Malformed = 0; Rows = @() }
    $arr = @($lines)
    if ($arr.Count -eq 0) { return $parsed }
    $f = $arr[0] -split "`t"
    $n = 0
    $ms = [long]0
    $countsOk = ($f.Count -eq 4 -and $f[0] -eq 'summary' -and $f[1] -in @('failed', 'noreport', 'report') -and
        [int]::TryParse($f[2], [ref]$n) -and $n -ge 0 -and
        [long]::TryParse($f[3], [ref]$ms) -and $ms -ge 0)
    if (-not $countsOk) { return $parsed }
    $parsed.SummaryOk = $true
    $parsed.MonitorState = $f[1]
    $parsed.FailDevices = $n
    $parsed.LastReportMs = $ms
    $rows = @()
    for ($i = 1; $i -lt $arr.Count; $i++) {
        $lf = $arr[$i] -split "`t"
        if ($lf.Count -ne 4) { $parsed.Malformed++; continue }
        $pidVal = 0
        if (-not [int]::TryParse($lf[1], [ref]$pidVal) -or $pidVal -lt 0) { $parsed.Malformed++; continue }
        if ($lf[3] -notin @('0', '1', '?')) { $parsed.Malformed++; continue }
        $streaming = -1
        if ($lf[3] -ne '?') { $streaming = [int]$lf[3] }
        $rows += [pscustomobject]@{ Device = $lf[0]; Pid = $pidVal; ProcessName = $lf[2]; Streaming = $streaming }
    }
    $parsed.Rows = $rows
    return $parsed
}

function Resolve-CamNowState($monitorState, $failDevices, $unknownStateCount) {
    # Pure decision step, mirroring Resolve-MicNowState. A
    # monitor that has not reported yet is "checking", never
    # "no apps": absence of a report proves nothing. A row
    # whose streaming state could not be read also keeps the
    # result at partial, never a clean ok (v0.20, K2).
    if ($monitorState -eq 'failed') { return 'error' }
    if ($monitorState -eq 'noreport') { return 'checking' }
    if ($failDevices -gt 0 -or $unknownStateCount -gt 0) { return 'partial' }
    return 'ok'
}

function Select-ActiveCamUsers($rows) {
    # Pure filter step, mirroring Select-ActiveMicUsers. Only
    # rows confirmed as streaming count as named use. A row
    # whose streaming state is unknown (-1), and a streaming
    # process whose name could not be resolved, count as
    # unknown use, never as a named app. A device whose name
    # could not be read is shown with an explicit label
    # (v0.20, K6), never as an empty pair of brackets.
    $apps = @()
    $unknown = 0
    foreach ($r in @($rows)) {
        if ($r.Streaming -eq 0) { continue }
        if ($r.Streaming -eq -1) { $unknown++; continue }
        $name = $r.ProcessName
        if ([string]::IsNullOrWhiteSpace($name)) { $unknown++; continue }
        if (-not $name.EndsWith('.exe')) { $name += '.exe' }
        $device = $r.Device
        if ([string]::IsNullOrWhiteSpace($device)) { $device = '（名前を取得できませんでした）' }
        $apps += [pscustomobject]@{ Owner = $name; Device = $device }
    }
    return [pscustomobject]@{ Apps = $apps; UnknownCount = $unknown }
}

function Get-CamCurrentUse {
    # Mirrors Get-MicCurrentUse: the state is decided only
    # after the result is fully built, malformed lines
    # downgrade an ok to partial, and any exception leaves
    # the state at error.
    $result = [pscustomobject]@{ State = 'error'; Apps = @(); UnknownCount = 0; FailDevices = 0; LastReportMs = 0; Malformed = 0 }
    try {
        if (-not (Ensure-CamControl)) { return $result }
        $lines = @([PrivacyGuard.CamNowControl]::ListCameraUses())
        $parsed = Parse-CamUseLines $lines
        if (-not $parsed.SummaryOk) { return $result }
        $unknownState = @($parsed.Rows | Where-Object { $_.Streaming -eq -1 }).Count
        $state = Resolve-CamNowState $parsed.MonitorState $parsed.FailDevices $unknownState
        if ($parsed.Malformed -gt 0 -and $state -eq 'ok') { $state = 'partial' }
        $apps = @()
        $unknown = 0
        if ($state -eq 'ok' -or $state -eq 'partial') {
            $sel = Select-ActiveCamUsers $parsed.Rows
            $apps = @($sel.Apps)
            $unknown = $sel.UnknownCount
        }
        $result.Apps = $apps
        $result.UnknownCount = $unknown
        $result.FailDevices = $parsed.FailDevices
        $result.LastReportMs = $parsed.LastReportMs
        $result.Malformed = $parsed.Malformed
        $result.State = $state
    } catch {
        $result.State = 'error'
        $result.Apps = @()
        $result.UnknownCount = 0
    }
    return $result
}

function Get-CamNowZeroText($state) {
    # The line shown when no app was detected, mirroring
    # Get-MicNowZeroText: a partial read never claims a plain
    # "none", and even a clean read speaks only for what this
    # method can see (MF sensor framework devices; DirectShow
    # virtual cameras are outside its range).
    if ($state -eq 'partial') {
        return '取得できた範囲では、使っているアプリは見つかりませんでした（全体は確認できていません）'
    }
    return 'この方式で確認できる範囲では、使っているアプリは見つかりませんでした（仮想カメラなど、方式の異なる使用は含まれません）'
}

# ---------- PnP devices ----------
# All present devices are fetched ONCE and filtered in memory, so a
# per-class query failure can never be mistaken for "no devices".
function Get-AllPnpDevices {
    try {
        $all = @(Get-PnpDevice -PresentOnly -ErrorAction Stop)
        return [pscustomobject]@{ State = 'ok'; Devices = $all }
    } catch {
        return [pscustomobject]@{ State = 'error'; Devices = @() }
    }
}

function Get-PnpDevicesByClass([string]$class, $all) {
    if ($all.State -ne 'ok') {
        return [pscustomobject]@{ State = $all.State; Devices = @() }
    }
    $list = @($all.Devices | Where-Object { $_.Class -eq $class })
    return [pscustomobject]@{ State = 'ok'; Devices = $list }
}

# The problem code read used to go through the PnP
# property provider, at about a second per call on
# the test machine. Since v0.95 the read goes
# through the Configuration Manager API (cfgmgr32):
# CM_Locate_DevNodeW with the normal locate flag
# finds the device node, CM_Get_DevNode_Status
# returns its status flags and, only when the
# DN_HAS_PROBLEM flag (0x400) is set, a valid
# problem number. Not found and call failure both
# read as unknown (-1), exactly like the property
# read. The compile happens once per process; if
# it fails, the property read below stays in use.
$script:CmNativeState = ''
function Initialize-CmNative {
    if ($script:CmNativeState -ne '') { return ($script:CmNativeState -eq 'ok') }
    try {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class PrivacyGuardCm {
    [DllImport("cfgmgr32.dll", CharSet = CharSet.Unicode, ExactSpelling = true)]
    public static extern uint CM_Locate_DevNodeW(out uint devInst, string deviceId, uint flags);
    [DllImport("cfgmgr32.dll", ExactSpelling = true)]
    public static extern uint CM_Get_DevNode_Status(out uint status, out uint problem, uint devInst, uint flags);
}
'@ -ErrorAction Stop
        $script:CmNativeState = 'ok'
        return $true
    } catch {
        $script:CmNativeState = 'failed'
        return $false
    }
}

function Get-DeviceProblemCodeNative([string]$instanceId) {
    if ([string]::IsNullOrWhiteSpace($instanceId)) { return -1 }
    $inst = [uint32]0
    $cr = [PrivacyGuardCm]::CM_Locate_DevNodeW([ref]$inst, $instanceId, 0)
    if ($cr -ne 0) { return -1 }
    $status = [uint32]0; $problem = [uint32]0
    $cr2 = [PrivacyGuardCm]::CM_Get_DevNode_Status([ref]$status, [ref]$problem, $inst, 0)
    if ($cr2 -ne 0) { return -1 }
    if (($status -band 0x400) -ne 0) { return [int]$problem }
    return 0
}

function Get-DeviceProblemCode($d) {
    if ([string]::IsNullOrWhiteSpace([string]$d.InstanceId)) { return -1 }
    if ($script:CmNativeState -ne 'failed') {
        try {
            if (Initialize-CmNative) {
                return (Get-DeviceProblemCodeNative ([string]$d.InstanceId))
            }
        } catch {
            $script:CmNativeState = 'failed'
            Write-Log 'pnp' 'native problem-code read failed; the property read is used in this process' 'warn'
        }
    }
    return (Get-DeviceProblemCodeLegacy $d)
}

# The problem code is validated before it is used: the property must
# exist, hold exactly one value, and that value must be numeric. A null
# or malformed value is unknown (-1), never 0.
function Get-DeviceProblemCodeLegacy($d) {
    try {
        $v = Get-PnpDeviceProperty -InstanceId $d.InstanceId -KeyName 'DEVPKEY_Device_ProblemCode' -ErrorAction Stop
        if ($null -eq $v) { return -1 }
        if ($v -is [System.Array]) {
            if ($v.Count -ne 1) { return -1 }
            $v = $v[0]
        }
        $data = $v.Data
        if ($null -eq $data) { return -1 }
        if ($data -is [int] -or $data -is [long] -or $data -is [uint32] -or $data -is [uint64]) {
            return [int]$data
        }
        $parsed = 0
        if ([int]::TryParse([string]$data, [ref]$parsed)) { return $parsed }
        return -1
    } catch {
        return -1
    }
}

function Get-PnpDeviceById([string]$instanceId) {
    try {
        $d = Get-PnpDevice -InstanceId $instanceId -PresentOnly -ErrorAction Stop
        if ($null -eq $d) { return $null }
        return $d
    } catch {
        return $null
    }
}

# ---------- administrator ----------
function Test-IsAdmin {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($id)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Hand-off elevation. Returns 'admin', 'handed' (an elevated copy was
# started and this process must stop), or 'denied'. A non-zero exit
# code from the elevated child is propagated into OpFailed.
function Resolve-Admin([string]$actionArgs) {
    if (Test-IsAdmin) { return 'admin' }
    if ($NoElevate) {
        Write-Host '管理者権限が必要です。この窓では昇格しません（-NoElevate）。'
        return 'denied'
    }
    if (-not $script:SelfPath) {
        Write-Host 'スクリプト自身の場所が分からないため、昇格できません。中止します。'
        return 'denied'
    }
    Write-Host 'この操作には管理者権限が必要です。管理者の確認画面が出ます。'
    $ans = 'y'
    if (-not $NoConfirm) { $ans = Read-Host '続けますか (y/N)' }
    if ($ans -ne 'y') { Write-Host '中止しました。'; return 'denied' }
    $argLine = '-NoProfile -ExecutionPolicy Bypass -File "' + $script:SelfPath + '" ' + $actionArgs
    $argLine += ' -SettingsPath "' + $SettingsPath + '" -NoElevate'
    if ($script:CamIdOverride) { $argLine += ' -CameraId "' + $script:CamIdOverride + '"' }
    if ($NoConfirm) { $argLine += ' -NoConfirm' }
    if ($DryRun) { $argLine += ' -DryRun' }
    try {
        $proc = if ($NoConfirm) { Start-Process powershell.exe -Verb RunAs -WindowStyle Hidden -ArgumentList $argLine -Wait -PassThru -ErrorAction Stop }
                else { Start-Process powershell.exe -Verb RunAs -ArgumentList $argLine -Wait -PassThru -ErrorAction Stop }
        Write-Host "管理者側の処理が終わりました（終了コード: $($proc.ExitCode)）。"
        if ($proc.ExitCode -ne 0) {
            Write-Host '管理者側で操作が完了しませんでした。'
            Write-Log 'pnp' ("elevated child exit code " + $proc.ExitCode) 'failed'
            $script:OpFailed = $true
        }
        return 'handed'
    } catch {
        Write-Host '管理者として開けませんでした。この窓での操作は中止します。'
        Write-Log 'pnp' ('elevation failed: ' + $_.Exception.Message) 'error'
        return 'denied'
    }
}

# ---------- app running state ----------
# Distinguishes "not running" from "could not check". Get-Process -Name
# throws a NoProcessFoundForGivenName error when nothing matches; any
# other failure means the state is unknown.
function Get-AppRunningState([string]$processName) {
    try {
        $found = @(Get-Process -Name $processName -ErrorAction Stop)
        if ($found.Count -gt 0) { return 'running' }
        return 'stopped'
    } catch {
        if ($_.FullyQualifiedErrorId -match 'NoProcessFoundForGivenName') { return 'stopped' }
        return 'unknown'
    }
}

# ---------- status snapshot ----------
# One snapshot feeds both the display and the watch-mode change key.
function Get-Snapshot {
    $ms = Load-MuteState
    $snap = [pscustomobject]@{
        Usage = Get-UsageInfo
        MicNow = Get-MicCurrentUse
        CamNow = Get-CamCurrentUse
        MicId = $null
        MicLabel = $null
        MicMuted = $null
        MuteRecState = $ms.State
        MuteRec = $ms.Record
        Apps = @()
        PnpEnabled = $script:Settings.EnablePnpDeviceControl
        AllowCount = @($script:Settings.CameraAllowList).Count
    }
    $ep = Resolve-MicEndpoint
    if ($ep) {
        $snap.MicId = $ep.Id
        $snap.MicLabel = $ep.Label
        $snap.MicMuted = Get-MicMuted $ep.Id
    }
    foreach ($a in $script:Settings.WatchApps) {
        $snap.Apps += [pscustomobject]@{
            Name = $a.Name
            Process = $a.Process
            State = (Get-AppRunningState $a.Process)
        }
    }
    return $snap
}

function Get-WatchKey($snap) {
    $camSet = (@($snap.Usage.CameraApps) | ForEach-Object { $_.Display } | Sort-Object -Unique) -join '|'
    $micSet = (@($snap.Usage.MicApps) | ForEach-Object { $_.Display } | Sort-Object -Unique) -join '|'
    $appSet = (@($snap.Apps) | ForEach-Object { "$($_.Name)|$($_.Process)=$($_.State)" }) -join '|'
    $micNowSet = (@($snap.MicNow.Apps) | ForEach-Object { "$($_.Owner)@$($_.Device)$(if ($_.Estimated) { '~est' })" } | Sort-Object -Unique) -join '|'
    $camNowSet = (@($snap.CamNow.Apps) | ForEach-Object { "$($_.Owner)@$($_.Device)" } | Sort-Object -Unique) -join '|'
    $micSysSet = (@($snap.MicNow.System) | ForEach-Object { "$($_.Owner)@$($_.Device)$(if ($_.Estimated) { '~est' })" } | Sort-Object -Unique) -join '|'
    $recKey = $snap.MuteRecState
    if ($snap.MuteRec) { $recKey += ":$($snap.MuteRec.EndpointId):$($snap.MuteRec.State)" }
    return (@(
        "camState=$($snap.Usage.CameraState)", "cam=$camSet",
        "micState=$($snap.Usage.MicState)", "mic=$micSet",
        "micId=$($snap.MicId)",
        "mute=$($snap.MicMuted)", "muteRec=$recKey",
        "apps=$appSet",
        "micNowState=$($snap.MicNow.State)", "micNow=$micNowSet", "micSys=$micSysSet",
        "camNowState=$($snap.CamNow.State)", "camNow=$camNowSet",
        "camNowUnknown=$($snap.CamNow.UnknownCount)", "camNowFail=$($snap.CamNow.FailDevices)",
        "micNowUnknown=$($snap.MicNow.UnknownCount)", "micNowFail=$($snap.MicNow.FailDevices)",
        "pnp=$($snap.PnpEnabled)", "allow=$($snap.AllowCount)"
    ) -join ';')
}

function Show-Status($snap) {
    Write-Host ''
    Write-Host '=== privacy-guard v0.40 状態 ==='
    if ($DryRun) { Write-Host '（DryRun: 読み取りのみ。変更は行いません）' }
    Write-Host '[カメラ]'
    Write-Host ('  ' + (Get-UsageSectionText $snap.Usage.CameraState $snap.Usage.CameraApps $snap.Usage.CameraFailures $snap.Usage.CameraReason))
    Write-Host '[今カメラを使っているアプリ]'
    if ($snap.CamNow.State -eq 'error') {
        Write-Host '  確認できませんでした'
    } elseif ($snap.CamNow.State -eq 'checking') {
        Write-Host '  確認中です（まだ結果が届いていません）'
    } else {
        $camLines = @($snap.CamNow.Apps | ForEach-Object { "$($_.Owner)（$($_.Device)）" } | Sort-Object -Unique)
        if ($camLines.Count -eq 0 -and $snap.CamNow.UnknownCount -gt 0) {
            Write-Host "  名前の分からない使用が $($snap.CamNow.UnknownCount) 件あります（使っていることは確認できていますが、アプリを特定できていません）"
        } elseif ($camLines.Count -eq 0) {
            Write-Host ('  ' + (Get-CamNowZeroText $snap.CamNow.State))
        } else {
            foreach ($l in $camLines) { Write-Host "  $l" }
            if ($snap.CamNow.UnknownCount -gt 0) {
                Write-Host "  ※ 名前の分からない使用が $($snap.CamNow.UnknownCount) 件あります"
            }
        }
        if ($snap.CamNow.State -eq 'partial') {
            Write-Host '  ※ 一部のカメラを確認できませんでした'
        }
        if ($snap.CamNow.LastReportMs -gt 0) {
            $camTime = [DateTimeOffset]::FromUnixTimeMilliseconds($snap.CamNow.LastReportMs).LocalDateTime.ToString('HH:mm:ss')
            Write-Host "  ※ 最終確認: $camTime"
        }
    }
    Write-Host '[マイク]'
    Write-Host ('  ' + (Get-UsageSectionText $snap.Usage.MicState $snap.Usage.MicApps $snap.Usage.MicFailures $snap.Usage.MicReason))
    if ($null -ne $snap.MicLabel) {
        $mstat = '不明（取得できませんでした）'
        if ($snap.MicMuted -eq $true) { $mstat = 'ミュート中' }
        elseif ($snap.MicMuted -eq $false) { $mstat = 'ミュートされていません' }
        Write-Host "  対象マイク: $($snap.MicLabel) / 状態: $mstat"
        Write-Host '  ※ この状態表示は、対象マイク1つについてのものです。全ての録音経路を保証するものではありません。'
    } else {
        Write-Host '  対象マイク: 取得できませんでした'
    }
    if ($snap.MuteRecState -eq 'ok' -and $snap.MuteRec) {
        $recLabel = Get-EndpointLabel $snap.MuteRec.EndpointId
        Write-Host "  [ミュートの記録] 対象: $recLabel / 記録の状態: $($snap.MuteRec.State)（解除はメニュー 4）"
    } elseif ($snap.MuteRecState -eq 'corrupt' -or $snap.MuteRecState -eq 'error') {
        Write-Host '  [ミュートの記録] 確認できません（解除は安全のため拒否されます）'
    }
    Write-Host '[今マイクを使っているアプリ]'
    if ($snap.MicNow.State -eq 'error') {
        Write-Host '  確認できませんでした'
    } else {
        $appLines = @($snap.MicNow.Apps | ForEach-Object { if ($_.Estimated) { "$($_.Owner)（識別子から推定）（$($_.Device)）" } else { "$($_.Owner)（$($_.Device)）" } } | Sort-Object -Unique)
        if ($appLines.Count -eq 0) {
            Write-Host ('  ' + (Get-MicNowZeroText $snap.MicNow.State))
        } else {
            foreach ($l in $appLines) { Write-Host "  $l" }
        }
        $sysLines = @($snap.MicNow.System | ForEach-Object { if ($_.Estimated) { "$($_.Owner)（識別子から推定）（$($_.Device)）" } else { "$($_.Owner)（$($_.Device)）" } } | Sort-Object -Unique)
        if ($sysLines.Count -gt 0) {
            Write-Host "  ※ Windows の動作として使っているもの: $($sysLines -join ', ')"
        }
        if ($snap.MicNow.UnknownCount -gt 0) {
            Write-Host "  ※ 名前の分からない使用が $($snap.MicNow.UnknownCount) 件あります"
        }
        if ($snap.MicNow.State -eq 'partial') {
            Write-Host '  ※ 一部のデバイスまたはセッションを確認できませんでした'
        }
    }
    Write-Host '[共有できそうなアプリの起動状態]'
    $anyRunning = $false
    $anyUnknown = $false
    foreach ($a in $snap.Apps) {
        if ($a.State -eq 'running') {
            Write-Host "  起動中: $($a.Name) ($($a.Process))"
            $anyRunning = $true
        } elseif ($a.State -eq 'unknown') {
            $anyUnknown = $true
        }
    }
    if (-not $anyRunning -and -not $anyUnknown) { Write-Host '  起動中のものはありません' }
    if ($anyUnknown) { Write-Host '  ※ 一部のアプリは起動状態を確認できませんでした' }
    Write-Host '  ※ 共有中かどうかまでは分かりません。目安として見てください。'
    Write-Host '[デバイス操作]'
    if ($snap.PnpEnabled) {
        Write-Host "  デバイスの無効化: 許可（対象カメラ $($snap.AllowCount) 台が許可リストに登録済み）"
    } else {
        Write-Host '  デバイスの無効化: 停止中（安全のため既定でオフ）'
    }
    Write-Host '  ※ 使用記録は参考情報です。記録があることと、今使っていることは別です。'
    Write-Host '  ※ 使用記録の対象は通常のアプリ（NonPackaged）です。ストアアプリ等は含まれません。'
}

# ---------- device disable ----------
function Invoke-PnpDisable([string]$kind) {
    $script:OpFailed = $false
    if ($kind -eq 'audio') {
        Write-Host '音声デバイスの無効化は、対象を誤る危険が大きいため、この版では封印しています。'
        Write-Host 'マイクを止めたい場合は、メニュー 3 のミュートを使ってください。'
        $script:OpFailed = $true
        return
    }
    if (-not $script:Settings.EnablePnpDeviceControl) {
        Write-Host 'デバイスの無効化は、設定で停止中です。使う場合はメニュー 10 で許可してください。'
        $script:OpFailed = $true
        return
    }
    if ($DryRun) {
        Write-Host '[DryRun] 対象の選択画面は省略します。実際には変更しません。'
        return
    }
    $adm = Resolve-Admin '-DisableCamera'
    if ($adm -eq 'handed') { return }
    if ($adm -ne 'admin') { $script:OpFailed = $true; return }
    if (-not (Enter-RecoveryMutex)) { $script:OpFailed = $true; return }
    try {
        # Re-read the safety inputs under the lock: another window may
        # have changed them since this process started.
        $script:Settings = Load-Settings
        if (-not $script:Settings.EnablePnpDeviceControl) {
            Write-Host 'デバイスの無効化は、設定で停止中です。中止します。'
            $script:OpFailed = $true
            return
        }
        $rec = Load-Recovery
        if ($rec.State -ne 'ok') {
            Write-Host '復旧用の記録を確認できないため、安全のため中止します。'
            $script:OpFailed = $true
            return
        }
        $entries = @($rec.Entries)
        if ($script:CamIdOverride) {
            # v0.91 (review B): a named target is
            # fetched on its own; the full enumeration
            # remains only for the console pick list.
            # Every check below (allow list, already
            # recorded, the candidate filter) still
            # applies to this one device.
            $oneDev = Get-PnpDeviceById $script:CamIdOverride
            if ($null -eq $oneDev -or [string]$oneDev.InstanceId -ne [string]$script:CamIdOverride -or ($oneDev.Class -ne 'Camera' -and $oneDev.Class -ne 'Image')) {
                Write-Host '指定されたカメラが見つかりません。中止します。'
                $script:OpFailed = $true
                return
            }
            $camRes = [pscustomobject]@{ State = 'ok'; Devices = @($oneDev) }
            $imgRes = [pscustomobject]@{ State = 'ok'; Devices = @() }
        } else {
            $all = Get-AllPnpDevices
            $camRes = Get-PnpDevicesByClass 'Camera' $all
            $imgRes = Get-PnpDevicesByClass 'Image' $all
        }
        if ($camRes.State -ne 'ok' -or $imgRes.State -ne 'ok') {
            Write-Host 'デバイスの一覧を取得できなかったため、安全のため中止します。'
            $script:OpFailed = $true
            return
        }
        $cands = @()
        $seen = @{}
        foreach ($d in @($camRes.Devices) + @($imgRes.Devices)) {
            if ($seen.ContainsKey($d.InstanceId)) { continue }
            $seen[$d.InstanceId] = $true
            if (@($script:Settings.CameraAllowList) -notcontains $d.InstanceId) { continue }
            if ($entries | Where-Object { $_.InstanceId -eq $d.InstanceId }) { continue }
            $cands += $d
        }
        if ($script:CamIdOverride) {
            $cands = @($cands | Where-Object { $_.InstanceId -eq $script:CamIdOverride })
        }
        if ($cands.Count -eq 0) {
            Write-Host '無効化できるカメラがありません（許可リストに登録され、このツールで無効化済みでないものが対象です）。'
            $script:OpFailed = $true
            return
        }
        if ($script:CamIdOverride -and $cands.Count -eq 1) {
            # A device was specified by the caller (the small
            # window's registered camera): no pick list, the
            # re-verifications and the (y/N) confirm below
            # still apply unchanged.
            $target = $cands[0]
        } else {
            Write-Host ''
            Write-Host '無効化するカメラを選んでください:'
            for ($i = 0; $i -lt $cands.Count; $i++) {
                Write-Host ("  {0}: {1} [{2}]" -f ($i + 1), $cands[$i].FriendlyName, $cands[$i].Class)
                Write-Host ("      ID: {0}" -f $cands[$i].InstanceId)
            }
            $sel = Read-Host '番号を入力（空でキャンセル）'
            if ($sel -eq '') { Write-Host 'キャンセルしました。'; $script:OpFailed = $true; return }
            $n = 0
            if (-not [int]::TryParse($sel, [ref]$n) -or $n -lt 1 -or $n -gt $cands.Count) {
                Write-Host '一覧にある番号を入力してください。'
                $script:OpFailed = $true
                return
            }
            $target = $cands[$n - 1]
        }
        if ($script:CamIdOverride) {
            # Direct toggle: the target was fixed and
            # fetched when this copy started, and
            # nothing waits for the user on this path,
            # so the first re-verification pair below
            # would only repeat it. The final pair
            # after the confirm step stays as the one
            # verification before acting (v0.94).
            $fresh = $target
        } else {
            # Re-verify class and state immediately before acting.
            $fresh = Get-PnpDeviceById $target.InstanceId
            if (-not $fresh -or ($fresh.Class -ne 'Camera' -and $fresh.Class -ne 'Image')) {
                Write-Host '対象デバイスの状態が変わっているため、安全のため中止します。'
                $script:OpFailed = $true
                return
            }
            $pre = Get-DeviceProblemCode $fresh
            if ($pre -ne 0) {
                Write-Host "このデバイスは今、正常な状態（問題コード 0）ではありません（現在: $pre）。安全のため中止します。"
                $script:OpFailed = $true
                return
            }
        }
        Write-Host "対象: $($fresh.FriendlyName)"
        Write-Host "ID: $($fresh.InstanceId)"
        $ans = 'y'
        if (-not $NoConfirm) { $ans = Read-Host 'このカメラを無効化しますか (y/N)' }
        if ($ans -ne 'y') { Write-Host '中止しました。'; $script:OpFailed = $true; return }
        # One last re-check after the user has decided.
        $fresh2 = Get-PnpDeviceById $target.InstanceId
        $pre2 = -1
        if ($fresh2) { $pre2 = Get-DeviceProblemCode $fresh2 }
        if (-not $fresh2 -or ($fresh2.Class -ne 'Camera' -and $fresh2.Class -ne 'Image') -or $pre2 -ne 0) {
            Write-Host '直前の再確認で状態が変わっていたため、安全のため中止します。'
            $script:OpFailed = $true
            return
        }
        $entry = [pscustomobject]@{
            InstanceId = $fresh2.InstanceId
            FriendlyName = [string]$fresh2.FriendlyName
            Kind = $kind
            DisabledAt = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
            DisabledByPrivacyGuard = $true
            WasProblemCode = $pre2
            State = 'Pending'
        }
        $entries = @($entries) + @($entry)
        if (-not (Save-Recovery $entries)) {
            Write-Host '復旧用の記録を保存できなかったため、安全のため中止します。デバイスは変更していません。'
            $script:OpFailed = $true
            return
        }
        $cmdError = $null
        try {
            Disable-PnpDevice -InstanceId $fresh2.InstanceId -Confirm:$false -ErrorAction Stop
        } catch {
            $cmdError = $_.Exception.Message
        }
        $verified = $false
        for ($i = 0; $i -lt 5; $i++) {
            $code = Get-DeviceProblemCode $fresh2
            if ($code -eq 22) { $verified = $true; break }
            Start-Sleep -Milliseconds 500
        }
        if ($verified) {
            $entry.State = 'ConfirmedDisabled'
            if (Save-Recovery $entries) {
                Write-Host "カメラを無効化しました: $($fresh2.FriendlyName)"
                Write-Log 'pnp' ("disable camera: " + $fresh2.FriendlyName) 'ok'
            } else {
                Write-Host '無効化はできましたが、記録の更新保存に失敗しました。画面に表示してから手で記録してください。'
                Write-Host "記録: $($fresh2.InstanceId) / $($fresh2.FriendlyName)"
                Write-Log 'pnp' ("disable camera (record update failed): " + $fresh2.FriendlyName) 'error'
                $script:OpFailed = $true
            }
        } else {
            $after = Get-DeviceProblemCode $fresh2
            if ($after -eq 22) { $entry.State = 'Unknown' }
            else { $entry.State = 'Failed' }
            if (Save-Recovery $entries) {
                Write-Host '無効化できたか確認できませんでした。記録は残してあります。'
            } else {
                Write-Host '無効化できたか確認できず、記録の更新保存にも失敗しました。'
                Write-Host "手で記録してください: $($fresh2.InstanceId) / $($fresh2.FriendlyName)"
            }
            if ($cmdError) { Write-Host "（コマンドのエラー: $cmdError）" }
            Write-Log 'pnp' ("disable camera unverified: " + $fresh2.FriendlyName) 'error'
            $script:OpFailed = $true
        }
    } finally {
        Exit-RecoveryMutex
    }
}

# ---------- device restore ----------
# Fail-closed: a record is acted on only when the device is positively
# re-identified on this machine (fetched directly by ID, class matches
# the record, and the record says the device was at problem code 0
# before this tool disabled it). Records of other kinds are never
# touched by this flow and are always carried over on every save.
function Invoke-PnpRestore {
    $script:OpFailed = $false
    if ($DryRun) {
        Write-Host '[DryRun] 復元は行いません。'
        return
    }
    $adm = Resolve-Admin '-EnableCamera'
    if ($adm -eq 'handed') { return }
    if ($adm -ne 'admin') { $script:OpFailed = $true; return }
    if (-not (Enter-RecoveryMutex)) { $script:OpFailed = $true; return }
    try {
        $rec = Load-Recovery
        if ($rec.State -ne 'ok') {
            Write-Host '復旧用の記録を確認できないため、安全のため中止します。'
            Write-Host "記録ファイル: $RecoveryPath"
            $script:OpFailed = $true
            return
        }
        $targets = @($rec.Entries | Where-Object { $_.Kind -eq 'camera' })
        if ($script:CamIdOverride) {
            $targets = @($targets | Where-Object { $_.InstanceId -eq $script:CamIdOverride })
        }
        # Everything that is NOT a restore target this time (audio
        # records from older versions, etc.) is kept from the start, so
        # no save in this flow can ever drop it.
        $kept = @($rec.Entries | Where-Object { $_.Kind -ne 'camera' })
        if ($script:CamIdOverride) {
            $kept += @($rec.Entries | Where-Object { $_.Kind -eq 'camera' -and $_.InstanceId -ne $script:CamIdOverride })
        }
        if (@($kept | Where-Object { $_.Kind -ne 'camera' }).Count -gt 0) {
            Write-Host 'カメラ以外の復旧記録があります。この操作では触れず、そのまま保持します。'
            Write-Host '音声の旧記録がある場合は、デバイスマネージャーで状態を確認し、手動で復旧してください。'
        }
        if ($targets.Count -eq 0) {
            Write-Host 'このツールで無効化したカメラの記録はありません。何もしません。'
            return
        }
        $didSomething = $false
        $skipped = 0
        for ($ti = 0; $ti -lt $targets.Count; $ti++) {
            $t = $targets[$ti]
            $rest = @()
            for ($tj = $ti + 1; $tj -lt $targets.Count; $tj++) { $rest += $targets[$tj] }
            # Positive re-identification before anything is offered.
            $dev = Get-PnpDeviceById $t.InstanceId
            if (-not $dev) {
                Write-Host "デバイスを取得できませんでした。記録は残します: $($t.FriendlyName)"
                Write-Host "  ID: $($t.InstanceId)"
                $kept += $t
                $script:OpFailed = $true
                continue
            }
            $classOk = ($t.Kind -eq 'camera' -and ($dev.Class -eq 'Camera' -or $dev.Class -eq 'Image'))
            if (-not $classOk) {
                Write-Host "記録の種類と実機の種類が一致しません。記録は残します: $($t.FriendlyName)（実機クラス: $($dev.Class)）"
                $kept += $t
                $script:OpFailed = $true
                continue
            }
            if ($t.WasProblemCode -ne 0) {
                Write-Host "この記録は、無効化前の状態が正常（問題コード 0）と確認できない形式です: $($t.FriendlyName)"
                Write-Host '自動の復元はしません。デバイスマネージャーで状態を確認し、手動で有効化してください。記録は残します。'
                $kept += $t
                $script:OpFailed = $true
                continue
            }
            $code = Get-DeviceProblemCode $dev
            if ($code -eq 0) {
                # Confirmed back to normal: only now may the record go.
                $candidate = @($kept) + @($rest)
                if (Save-Recovery $candidate) {
                    Write-Host "既に正常な状態に戻っていました。記録を削除しました: $($t.FriendlyName)"
                    $didSomething = $true
                } else {
                    Write-Host "状態は正常でしたが、記録の保存に失敗しました。記録は残します: $($t.FriendlyName)"
                    $kept += $t
                    $script:OpFailed = $true
                }
                continue
            }
            if ($code -ne 22) {
                Write-Host "このデバイスは無効化状態（問題コード 22）ではありません（現在: $code）。操作せず、記録は残します: $($t.FriendlyName)"
                $kept += $t
                $script:OpFailed = $true
                continue
            }
            if ($t.State -eq 'Pending' -or $t.State -eq 'Unknown') {
                Write-Host '注意: この記録は、無効化の確認が取れていない状態で残ったものです。'
                Write-Host 'デバイスマネージャーでも状態を確認してから復元してください。'
            }
            if ($t.State -eq 'Failed') {
                Write-Host '注意: この記録は「無効化できなかった」はずですが、実機は無効化状態（問題コード 22）です。実機の状態を優先します。'
            }
            Write-Host "復元対象: $($t.FriendlyName) / 状態: 無効化中（問題コード 22）"
            Write-Host "  ID: $($t.InstanceId)"
            $ans = 'y'
            if (-not $NoConfirm) { $ans = Read-Host 'このデバイスを有効化しますか (y/N)' }
            if ($ans -ne 'y') {
                Write-Host 'このデバイスは飛ばします。'
                $kept += $t
                $skipped++
                continue
            }
            # Final re-verification immediately before acting.
            # On the no-wait path nothing has waited since
            # the first verification pair above, so that
            # pair doubles as the final one (v0.94).
            if ($NoConfirm) {
                $dev2 = $dev
                $code2 = $code
            } else {
                $dev2 = Get-PnpDeviceById $t.InstanceId
                $code2 = -1
                if ($dev2) { $code2 = Get-DeviceProblemCode $dev2 }
            }
            if (-not $dev2 -or ($dev2.Class -ne 'Camera' -and $dev2.Class -ne 'Image') -or $code2 -ne 22) {
                Write-Host '直前の再確認で状態が変わっていたため、このデバイスは操作しません。記録は残します。'
                $kept += $t
                $script:OpFailed = $true
                continue
            }
            try {
                Enable-PnpDevice -InstanceId $t.InstanceId -Confirm:$false -ErrorAction Stop
            } catch {
                Write-Host "有効化コマンドが失敗しました: $($_.Exception.Message)"
            }
            $verified = $false
            for ($i = 0; $i -lt 5; $i++) {
                $after = Get-DeviceProblemCode $dev2
                if ($after -eq 0) { $verified = $true; break }
                Start-Sleep -Milliseconds 500
            }
            if ($verified) {
                $candidate = @($kept) + @($rest)
                if (Save-Recovery $candidate) {
                    Write-Host "復元しました。記録を削除しました: $($t.FriendlyName)"
                    Write-Log 'pnp' ("restore camera: " + $t.FriendlyName) 'ok'
                    $didSomething = $true
                } else {
                    Write-Host "復元はできましたが、記録の保存に失敗しました。記録は残します: $($t.FriendlyName)"
                    $kept += $t
                    $script:OpFailed = $true
                }
            } else {
                Write-Host "復元できたか確認できませんでした（現在の問題コード: $(Get-DeviceProblemCode $dev2)）。記録は残します: $($t.FriendlyName)"
                Write-Log 'pnp' ("restore unverified: " + $t.FriendlyName) 'error'
                $kept += $t
                $script:OpFailed = $true
            }
        }
        if (-not $didSomething -and -not $script:OpFailed) {
            Write-Host '何も復元しませんでした（全てキャンセル）。'
            $script:OpFailed = $true
        }
        if ($didSomething -and $skipped -gt 0) {
            Write-Host '一部のデバイスはキャンセルされたため、部分完了として扱います。'
            $script:OpFailed = $true
        }
    } finally {
        Exit-RecoveryMutex
    }
}

# ---------- end an app that is using a device ----------
# Process enumeration returns an explicit state: an enumeration failure
# is never reported as "no such app" or as "the app has ended".
function Get-ExactProcesses([string]$name) {
    try {
        $all = @(Get-Process -ErrorAction Stop)
        $list = @($all | Where-Object { $_.ProcessName -eq $name })
        return [pscustomobject]@{ State = 'ok'; Procs = $list }
    } catch {
        return [pscustomobject]@{ State = 'error'; Procs = @() }
    }
}

function Get-ProcessIdentity($p) {
    $idn = [pscustomobject]@{
        Id = $p.Id
        Name = $p.ProcessName
        StartTime = $null
        SessionId = $null
        Path = ''
    }
    try { $idn.StartTime = $p.StartTime } catch { }
    try { $idn.SessionId = $p.SessionId } catch { }
    try { if ($p.Path) { $idn.Path = [string]$p.Path } } catch { }
    return $idn
}

# Looks up one process by ID and reports exactly one of:
# 'found' (Proc set), 'gone' (proven not to exist), 'unknown'.
function Get-ProcessByIdState([int]$procId) {
    try {
        $p = Get-Process -Id $procId -ErrorAction Stop
        return [pscustomobject]@{ State = 'found'; Proc = $p }
    } catch {
        if ($_.FullyQualifiedErrorId -match 'NoProcessFoundForGivenId') {
            return [pscustomobject]@{ State = 'gone'; Proc = $null }
        }
        return [pscustomobject]@{ State = 'unknown'; Proc = $null }
    }
}

$script:CriticalProcesses = @('System','Registry','smss','csrss','wininit','winlogon','services','lsass','svchost','dwm')

# Shared path verification for app-ending (v0.9, R2). The path that
# must still match is the explicitly expected path when one was given,
# otherwise the path captured when the process was first listed. When
# neither exists there is nothing to verify against (name-only CLI
# use; path matching is not guaranteed there) and the check passes.
# When a path IS required, a fresh path that cannot be read fails the
# check: the close/stop must not proceed on an unverified process.
function Test-ProcessPathStillMatches($firstIdentity, $freshIdentity, [string]$expectedPath = '') {
    $want = $expectedPath
    if (-not $want) { $want = [string]$firstIdentity.Path }
    if (-not $want) { return $true }
    $now = ''
    try { if ($freshIdentity.Path) { $now = [string]$freshIdentity.Path } } catch { }
    if (-not $now) { return $false }
    return ($now -ieq $want)
}

function Invoke-KillApp([string]$name, [string]$expectedPath = '') {
    $script:OpFailed = $false
    if (-not $name) { return }
    if ($name -match '[\*\?\[\]]') {
        Write-Host 'アプリ名にワイルドカード文字は使えません。完全な名前を指定してください。'
        $script:OpFailed = $true
        return
    }
    if ($script:CriticalProcesses -contains $name) {
        Write-Host 'この名前はWindowsの基幹プロセスのため、対象にできません。'
        $script:OpFailed = $true
        return
    }
    $mySession = $null
    try { $mySession = (Get-Process -Id $PID -ErrorAction Stop).SessionId } catch { }
    if ($null -eq $mySession) {
        Write-Host '自分のセッションを確認できないため、安全のため中止します。'
        $script:OpFailed = $true
        return
    }
    $res = Get-ExactProcesses $name
    if ($res.State -ne 'ok') {
        Write-Host 'プロセスの一覧を取得できなかったため、安全のため中止します。'
        $script:OpFailed = $true
        return
    }
    $procs = @($res.Procs)
    if ($procs.Count -eq 0) {
        Write-Host "「$name」という名前のアプリは見つかりませんでした。"
        $script:OpFailed = $true
        return
    }
    if ($expectedPath) {
        # Only processes actually running from the recorded path are
        # candidates. A same-named process from somewhere else, and a
        # process whose path cannot be read, are both excluded.
        $matched = @()
        foreach ($p in $procs) {
            $pp = ''
            try { if ($p.Path) { $pp = [string]$p.Path } } catch { }
            if ($pp -and ($pp -ieq $expectedPath)) { $matched += $p }
        }
        if ($matched.Count -eq 0) {
            Write-Host '使用記録の場所と一致するプロセスが見つかりませんでした。同名でも別のアプリは対象にしません。'
            $script:OpFailed = $true
            return
        }
        $procs = $matched
    }
    $ended = 0
    $declined = 0
    foreach ($p in $procs) {
        if ($p.Id -eq $PID) {
            Write-Host 'privacy-guard 自身は対象にできません。飛ばします。'
            continue
        }
        $idn = Get-ProcessIdentity $p
        if ($null -eq $idn.SessionId) {
            Write-Host "セッションを確認できないプロセスは対象にできません。飛ばします（PID: $($idn.Id)）。"
            $script:OpFailed = $true
            continue
        }
        if ($idn.SessionId -ne $mySession) {
            Write-Host "別のセッションのプロセスは対象にしません（PID: $($idn.Id)）。"
            continue
        }
        if ($null -eq $idn.StartTime) {
            Write-Host "開始時刻を確認できないプロセスは対象にできません。飛ばします（PID: $($idn.Id)）。"
            $script:OpFailed = $true
            continue
        }
        Write-Host ''
        Write-Host "対象: $($idn.Name)（PID: $($idn.Id)）"
        Write-Host "  開始: $($idn.StartTime)"
        if ($idn.Path) { Write-Host "  場所: $($idn.Path)" }
        Write-Host '  ※ 保存していない作業があるアプリは、先に保存してください。'
        Write-Host '  ※ 同じ名前のアプリが複数ある場合は、1つずつ確認します。ブラウザは全体が終了することがあります。'
        if ($DryRun) {
            Write-Host '[DryRun] このアプリは終了しません。'
            continue
        }
        $ans = Read-Host 'このアプリを終了しますか (y/N)'
        if ($ans -ne 'y') { Write-Host 'このプロセスは飛ばします。'; $declined++; continue }
        # Re-verify the identity immediately before acting.
        $st = Get-ProcessByIdState $idn.Id
        if ($st.State -eq 'gone') {
            Write-Host 'そのプロセスは既に終了しているようです。'
            $ended++
            continue
        }
        if ($st.State -ne 'found') {
            Write-Host 'プロセスの状態を確認できないため、このプロセスは操作しません。'
            $script:OpFailed = $true
            continue
        }
        $fresh = $st.Proc
        $fidn = Get-ProcessIdentity $fresh
        if ($fidn.Name -ne $idn.Name -or $fidn.StartTime -ne $idn.StartTime -or $fidn.SessionId -ne $idn.SessionId) {
            Write-Host 'プロセスの同一性が変わっているため、このプロセスは操作しません。'
            $script:OpFailed = $true
            continue
        }
        if (-not (Test-ProcessPathStillMatches $idn $fidn $expectedPath)) {
            Write-Host 'プロセスの場所を確認できない、または変わっているため、このプロセスは操作しません。'
            $script:OpFailed = $true
            continue
        }
        try { $fresh.CloseMainWindow() | Out-Null } catch { }
        $gone = $false
        $unknown = $false
        for ($i = 0; $i -lt 6; $i++) {
            Start-Sleep -Milliseconds 500
            $chk = Get-ProcessByIdState $idn.Id
            if ($chk.State -eq 'gone') { $gone = $true; break }
            if ($chk.State -eq 'unknown') { $unknown = $true }
        }
        if ($gone) {
            Write-Host '終了しました。'
            Write-Log 'kill' ("$name pid $($idn.Id) closed") 'ok'
            $ended++
            continue
        }
        if ($unknown) {
            Write-Host '終了したかどうかを確認できませんでした。'
            $script:OpFailed = $true
            continue
        }
        Write-Host '通常の終了で閉じませんでした。'
        $ans2 = Read-Host '強制終了しますか (y/N)'
        if ($ans2 -ne 'y') { Write-Host '強制終了はしませんでした。'; $declined++; continue }
        $st2 = Get-ProcessByIdState $idn.Id
        if ($st2.State -eq 'gone') { Write-Host 'そのプロセスは既に終了しているようです。'; $ended++; continue }
        if ($st2.State -ne 'found') {
            Write-Host 'プロセスの状態を確認できないため、強制終了はしません。'
            $script:OpFailed = $true
            continue
        }
        $f2idn = Get-ProcessIdentity $st2.Proc
        if ($f2idn.Name -ne $idn.Name -or $f2idn.StartTime -ne $idn.StartTime -or $f2idn.SessionId -ne $idn.SessionId) {
            Write-Host 'プロセスの同一性が変わっているため、強制終了はしません。'
            $script:OpFailed = $true
            continue
        }
        if (-not (Test-ProcessPathStillMatches $idn $f2idn $expectedPath)) {
            Write-Host 'プロセスの場所を確認できない、または変わっているため、強制終了はしません。'
            $script:OpFailed = $true
            continue
        }
        try {
            # Act on the verified process object, not a fresh ID lookup.
            Stop-Process -InputObject $st2.Proc -Force -ErrorAction Stop
        } catch {
            Write-Host "強制終了できませんでした: $($_.Exception.Message)"
            Write-Log 'kill' ("$name pid $($idn.Id) force failed") 'error'
            $script:OpFailed = $true
            continue
        }
        Start-Sleep -Milliseconds 500
        $fin = Get-ProcessByIdState $idn.Id
        if ($fin.State -eq 'gone') {
            Write-Host '強制終了しました。'
            Write-Log 'kill' ("$name pid $($idn.Id) forced") 'ok'
            $ended++
        } elseif ($fin.State -eq 'unknown') {
            Write-Host '終了したかどうかを確認できませんでした。'
            $script:OpFailed = $true
        } else {
            Write-Host 'まだ終了していません。'
            $script:OpFailed = $true
        }
    }
    if ($ended -eq 0 -and -not $DryRun) {
        if (-not $script:OpFailed) { $script:OpFailed = $true }
        Write-Host '対象のアプリは終了しませんでした。'
    }
    if ($ended -gt 0 -and $declined -gt 0 -and -not $DryRun) {
        Write-Host '一部のプロセスはキャンセルされたため、部分完了として扱います。'
        $script:OpFailed = $true
    }
}

# ---------- device list ----------
function Show-Devices {
    $all = Get-AllPnpDevices
    if ($all.State -ne 'ok') {
        Write-Host 'デバイスの一覧を取得できませんでした。'
        $script:OpFailed = $true
        return
    }
    Write-Host ''
    Write-Host '[カメラとして扱われるデバイス]'
    $camRes = Get-PnpDevicesByClass 'Camera' $all
    $imgRes = Get-PnpDevicesByClass 'Image' $all
    $seen = @{}
    $rows = @()
    foreach ($d in @($camRes.Devices) + @($imgRes.Devices)) {
        if ($seen.ContainsKey($d.InstanceId)) { continue }
        $seen[$d.InstanceId] = $true
        $rows += $d
    }
    if ($rows.Count -eq 0) { Write-Host '  （なし）' }
    foreach ($d in $rows) {
        $code = Get-DeviceProblemCode $d
        $stat = switch ($code) {
            0  { '正常' }
            22 { '無効化されています' }
            default { "要確認（問題コード: $code）" }
        }
        $allow = ''
        if (@($script:Settings.CameraAllowList) -contains $d.InstanceId) { $allow = ' / 無効化の許可: あり' }
        Write-Host "  - $($d.FriendlyName) [$($d.Class)] $stat$allow"
        Write-Host "    ID: $($d.InstanceId)"
    }
    Write-Host '[録音デバイス]'
    if (Ensure-MicControl) {
        try {
            $ids = @([PrivacyGuard.MicControl]::GetCaptureEndpointIds())
            if ($ids.Count -eq 0) { Write-Host '  （なし）' }
            $defId = ''
            try { $defId = [PrivacyGuard.MicControl]::GetDefaultEndpointId() } catch { }
            foreach ($id in $ids) {
                $label = Get-EndpointLabel $id
                $muted = Get-MicMuted $id
                $mstat = '不明'
                if ($muted -eq $true) { $mstat = 'ミュート中' }
                elseif ($muted -eq $false) { $mstat = 'ミュートされていません' }
                $tags = @()
                if ($id -eq $defId) { $tags += '既定' }
                if ($id -eq $script:Settings.MicEndpointId) { $tags += 'ミュート対象に指定中' }
                $tagText = ''
                if ($tags.Count -gt 0) { $tagText = '（' + ($tags -join ' / ') + '）' }
                Write-Host "  - $label 状態: $mstat $tagText"
                Write-Host "    ID: $id"
            }
        } catch {
            Write-Host '  録音デバイスの一覧を取得できませんでした。'
            $script:OpFailed = $true
        }
    } else {
        Write-Host '  録音デバイスの一覧を取得できませんでした。'
        $script:OpFailed = $true
    }
}

function Manage-CameraAllowList {
    $all = Get-AllPnpDevices
    if ($all.State -ne 'ok') {
        Write-Host 'デバイスの一覧を取得できなかったため、許可リストは変更しません。'
        return
    }
    $camRes = Get-PnpDevicesByClass 'Camera' $all
    $imgRes = Get-PnpDevicesByClass 'Image' $all
    $seen = @{}
    $rows = @()
    foreach ($d in @($camRes.Devices) + @($imgRes.Devices)) {
        if ($seen.ContainsKey($d.InstanceId)) { continue }
        $seen[$d.InstanceId] = $true
        $rows += $d
    }
    if ($rows.Count -eq 0) { Write-Host 'カメラが見つかりません。'; return }
    Write-Host ''
    Write-Host '無効化を許可するカメラを選びます（番号でオン/オフが切り替わります）:'
    for ($i = 0; $i -lt $rows.Count; $i++) {
        $on = ''
        if (@($script:Settings.CameraAllowList) -contains $rows[$i].InstanceId) { $on = '（許可中）' }
        Write-Host ("  {0}: {1} [{2}] {3}" -f ($i + 1), $rows[$i].FriendlyName, $rows[$i].Class, $on)
        Write-Host ("      ID: {0}" -f $rows[$i].InstanceId)
    }
    $sel = Read-Host '番号を入力（空でキャンセル）'
    if ($sel -eq '') { return }
    $n = 0
    if (-not [int]::TryParse($sel, [ref]$n) -or $n -lt 1 -or $n -gt $rows.Count) {
        Write-Host '一覧にある番号を入力してください。'
        return
    }
    $id = $rows[$n - 1].InstanceId
    $candidate = Copy-Settings $script:Settings
    $list = @($candidate.CameraAllowList)
    if ($list -contains $id) {
        $candidate.CameraAllowList = @($list | Where-Object { $_ -ne $id })
        if (Update-Settings $candidate) { Write-Host "許可を取り消しました: $($rows[$n - 1].FriendlyName)" }
    } else {
        $candidate.CameraAllowList = @($list) + @($id)
        if (Update-Settings $candidate) { Write-Host "無効化を許可しました: $($rows[$n - 1].FriendlyName)" }
    }
}

# ---------- watch ----------
function Show-SnapshotChanges($prevKey, $snap) {
    $key = Get-WatchKey $snap
    if ($null -ne $prevKey -and $key -ne $prevKey) {
        Write-Host ("`n--- 変化がありました {0} ---" -f (Get-Date -Format 'HH:mm:ss'))
        Show-Status $snap
    }
    return $key
}

function Invoke-Watch {
    Write-Host "監視を開始します（$IntervalSec 秒おき）。止めるには Ctrl+C を押してください。"
    if ($DryRun) { Write-Host '[DryRun] 読み取りのみ行います。' }
    $prevKey = $null
    $shown = $false
    while ($true) {
        try {
            # Pick up settings changed in another window (read-only
            # refresh; watch mode itself never saves settings).
            $script:Settings = Load-Settings
            $snap = Get-Snapshot
            if (-not $shown) {
                Show-Status $snap
                $shown = $true
                $prevKey = Get-WatchKey $snap
            } else {
                $prevKey = Show-SnapshotChanges $prevKey $snap
            }
        } catch {
            Write-Host "（状態の取得に失敗しました: $($_.Exception.Message)）"
        }
        Start-Sleep -Seconds $IntervalSec
    }
}

# ---------- companion mode ----------
function Invoke-Companion {
    $apps = @($script:Settings.WatchApps)
    if ($apps.Count -eq 0) {
        Write-Host '監視するアプリが設定にありません。'
        return
    }
    $appsKey = (@($apps) | ForEach-Object { "$($_.Name)=$($_.Process)" } | Sort-Object) -join '|'
    Write-Host '連動モードを開始します。監視するアプリ:'
    foreach ($a in $apps) { Write-Host "  - $($a.Name) ($($a.Process))" }
    Write-Host '止めるには Ctrl+C を押してください。'
    $prevObs = @{}
    $lastKnown = @{}
    $first = $true
    while ($true) {
        # Same read-only settings refresh as watch mode.
        $script:Settings = Load-Settings
        # Companion settings are a continuing permission (v0.9, R1):
        # if the mode was turned off in another window, or the watched
        # set changed, say so and stop safely. The running loop never
        # silently follows a new set, so a removed app's state can
        # never be reported as another app's stop.
        if (-not $script:Settings.CompanionEnabled) {
            Write-Host "`n連動モードの設定がオフに変更されたため、連動モードを停止します。"
            return
        }
        $nowAppsKey = (@($script:Settings.WatchApps) | ForEach-Object { "$($_.Name)=$($_.Process)" } | Sort-Object) -join '|'
        if ($nowAppsKey -ne $appsKey) {
            Write-Host "`n監視するアプリの設定が変更されたため、連動モードを停止します。新しい設定で使うには、連動モードを開始し直してください。"
            return
        }
        $snap = Get-Snapshot
        $anyRunning = $false
        $anyUnknown = $false
        foreach ($a in $apps) {
            # State is tracked per Name + Process pair (v0.11, N2), so
            # two entries sharing a display name are never confused.
            $appKey = "$($a.Name)|$($a.Process)"
            $entry = $snap.Apps | Where-Object { $_.Name -eq $a.Name -and $_.Process -eq $a.Process } | Select-Object -First 1
            $now = 'unknown'
            if ($entry) { $now = $entry.State }
            if ($now -eq 'running') { $anyRunning = $true }
            if ($now -eq 'unknown') { $anyUnknown = $true }
            if (-not $first) {
                if ($now -eq 'unknown' -and $prevObs[$appKey] -ne 'unknown') {
                    Write-Host "`n（$($a.Name) ($($a.Process)) の起動状態が確認できなくなりました）"
                }
                if ($now -ne 'unknown' -and $lastKnown.ContainsKey($appKey) -and $lastKnown[$appKey] -ne $now) {
                    if ($now -eq 'running') {
                        Write-Host "`n=== $($a.Name) ($($a.Process)) が起動しました $(Get-Date -Format 'HH:mm:ss') ==="
                        Show-Status $snap
                    } else {
                        Write-Host "`n=== $($a.Name) ($($a.Process)) は、前回確認できた時は起動中で、現在は終了しています。マイクとカメラの状態を確認してください $(Get-Date -Format 'HH:mm:ss') ==="
                        Show-Status $snap
                    }
                }
            }
            if ($now -ne 'unknown') { $lastKnown[$appKey] = $now }
            $prevObs[$appKey] = $now
        }
        if ($first) {
            if ($anyRunning) {
                Write-Host '（起動中のアプリがあります。現在の状態を表示します）'
                Show-Status $snap
            } elseif ($anyUnknown) {
                Write-Host '（一部のアプリは起動状態を確認できませんでした）'
            } else {
                Write-Host '（監視中のアプリは、どれも起動していません）'
            }
            $first = $false
        }
        Start-Sleep -Seconds $IntervalSec
    }
}

# ---------- startup splash (v0.21) ----------
# Plain-design splash shown on the interactive launch only.
# It runs in its own STA runspace so the console thread is
# free to start the monitors. State is shared through a
# synchronized hashtable. Every step is best-effort: the
# splash must never break or block the startup.
$script:SplashSync = $null
$script:SplashRs = $null
$script:SplashPs = $null
$script:SplashHandle = $null

function Start-SplashScreen {
    try {
        $sync = [hashtable]::Synchronized(@{ Close = $false })
        $sb = {
            param($sync)
            try {
                Add-Type -AssemblyName System.Windows.Forms
                Add-Type -AssemblyName System.Drawing
                $started = Get-Date
                $form = New-Object System.Windows.Forms.Form
                $form.FormBorderStyle = 'None'
                $form.StartPosition = 'CenterScreen'
                $form.Size = New-Object System.Drawing.Size(400, 216)
                $form.BackColor = [System.Drawing.Color]::FromArgb(15, 20, 32)
                $form.TopMost = $true
                $title = New-Object System.Windows.Forms.Label
                $title.Text = 'BaiYu_rSide'
                $title.Font = New-Object System.Drawing.Font('Segoe UI', 20, [System.Drawing.FontStyle]::Bold)
                $title.ForeColor = [System.Drawing.Color]::White
                $title.AutoSize = $true
                $title.Location = New-Object System.Drawing.Point(24, 28)
                $form.Controls.Add($title)
                $sub = New-Object System.Windows.Forms.Label
                $sub.Text = '配信確認ソフト'
                $sub.Font = New-Object System.Drawing.Font('Segoe UI', 11)
                $sub.ForeColor = [System.Drawing.Color]::FromArgb(170, 180, 195)
                $sub.AutoSize = $true
                $sub.Location = New-Object System.Drawing.Point(26, 70)
                $form.Controls.Add($sub)
                $ver = New-Object System.Windows.Forms.Label
                $ver.Text = 'Version 0.99'
                $ver.Font = New-Object System.Drawing.Font('Segoe UI', 9)
                $ver.ForeColor = [System.Drawing.Color]::FromArgb(120, 130, 145)
                $ver.AutoSize = $true
                $ver.Location = New-Object System.Drawing.Point(26, 96)
                $form.Controls.Add($ver)
                $tag = New-Object System.Windows.Forms.Label
                $tag.Text = 'Always by you.'
                $tag.Font = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Italic)
                $tag.ForeColor = [System.Drawing.Color]::FromArgb(140, 150, 165)
                $tag.AutoSize = $true
                $tag.Location = New-Object System.Drawing.Point(26, 120)
                $form.Controls.Add($tag)
                $status = New-Object System.Windows.Forms.Label
                $status.Text = '確認中…'
                $status.Font = New-Object System.Drawing.Font('Segoe UI', 9)
                $status.ForeColor = [System.Drawing.Color]::FromArgb(170, 180, 195)
                $status.AutoSize = $true
                $status.Location = New-Object System.Drawing.Point(26, 152)
                $form.Controls.Add($status)
                $bar = New-Object System.Windows.Forms.ProgressBar
                $bar.Style = 'Marquee'
                $bar.MarqueeAnimationSpeed = 30
                $bar.Location = New-Object System.Drawing.Point(24, 178)
                $bar.Size = New-Object System.Drawing.Size(352, 6)
                $form.Controls.Add($bar)
                $timer = New-Object System.Windows.Forms.Timer
                $timer.Interval = 100
                $onTick = {
                    $elapsed = ((Get-Date) - $started).TotalSeconds
                    if ($sync.Close -or $elapsed -gt 60) {
                        $timer.Stop()
                        $form.Close()
                    }
                }.GetNewClosure()
                $timer.Add_Tick($onTick)
                $timer.Start()
                [void]$form.ShowDialog()
            } catch { }
        }
        $rs = [runspacefactory]::CreateRunspace()
        $rs.ApartmentState = 'STA'
        $rs.Open()
        $ps = [powershell]::Create()
        $ps.Runspace = $rs
        [void]$ps.AddScript($sb).AddArgument($sync)
        $script:SplashSync = $sync
        $script:SplashRs = $rs
        $script:SplashPs = $ps
        $script:SplashHandle = $ps.BeginInvoke()
    } catch {
        $script:SplashSync = $null
        $script:SplashRs = $null
        $script:SplashPs = $null
        $script:SplashHandle = $null
    }
}

function Close-SplashScreen {
    try {
        if ($null -ne $script:SplashSync) { $script:SplashSync.Close = $true }
        if ($null -ne $script:SplashPs -and $null -ne $script:SplashHandle) {
            [void]$script:SplashHandle.AsyncWaitHandle.WaitOne(3000)
            try { $script:SplashPs.EndInvoke($script:SplashHandle) } catch { }
        }
    } catch { }
    try { if ($null -ne $script:SplashPs) { $script:SplashPs.Dispose() } } catch { }
    try { if ($null -ne $script:SplashRs) { $script:SplashRs.Close(); $script:SplashRs.Dispose() } } catch { }
    $script:SplashSync = $null
    $script:SplashRs = $null
    $script:SplashPs = $null
    $script:SplashHandle = $null
}


# ---------- menu ----------
function Show-Menu {
    Write-Host ''
    Write-Host '===== privacy-guard v0.40 ====='
    Write-Host ' 1: 状態を見る'
    Write-Host ' 2: 監視する（変化があったら知らせる）'
    Write-Host ' 3: マイクをミュートする'
    Write-Host ' 4: マイクのミュートを解除する（このツールでミュートした対象だけ）'
    Write-Host ' 5: カメラを無効化する（許可リストのカメラだけ）'
    Write-Host ' 6: カメラを復元する（このツールで無効化したものだけ）'
    Write-Host ' 7: カメラやマイクを使っているアプリを終了する（現在は利用保留）'
    Write-Host ' 8: 連動モード（OBS等を見張る）'
    Write-Host ' 9: デバイスの一覧を見る'
    Write-Host '10: デバイスの無効化を許可/停止する'
    Write-Host '11: ミュート対象のマイクを選ぶ'
    Write-Host '12: カメラの許可リストを編集する'
    Write-Host ' 0: 終了'
}

function Invoke-Menu {
    while ($true) {
        Show-Menu
        $sel = Read-Host '番号を入力'
        switch ($sel) {
            '1' { Show-Status (Get-Snapshot) }
            '2' { Invoke-Watch }
            '3' { Set-MicMuted $true }
            '4' { Set-MicMuted $false }
            '5' { Invoke-PnpDisable 'camera' }
            '6' { Invoke-PnpRestore }
            '7' {
                # ON HOLD (v0.13, U2): the usage records cannot
                # confirm that an app is using a device right
                # now, so no kill candidates are built from
                # them. The candidate flow returns together
                # with a way to confirm current use.
                Write-Host ''
                Write-Host '【カメラやマイクを使っているアプリの終了】'
                Write-Host 'この機能は現在、利用を保留しています。'
                Write-Host '使用記録だけでは、そのアプリが今この瞬間にカメラやマイクを'
                Write-Host '使っていることを確認できないためです。記録の更新が止まって'
                Write-Host 'しまう環境もあるので、古い記録をもとに終了候補は出しません。'
                Write-Host '現在の使用を確認できる方法が用意できたら再開します。'
            }
            '8' {
                if ($script:Settings.CompanionEnabled) {
                    Invoke-Companion
                } else {
                    Write-Host '連動モードは設定でオフになっています。'
                    $ans = Read-Host 'オンにして開始しますか (y/N)'
                    if ($ans -eq 'y') {
                        $candidate = Copy-Settings $script:Settings
                        $candidate.CompanionEnabled = $true
                        if (Update-Settings $candidate) { Invoke-Companion }
                    }
                }
            }
            '9' { Show-Devices }
            '10' {
                $now = $script:Settings.EnablePnpDeviceControl
                if ($now) {
                    Write-Host 'デバイスの無効化は現在「許可」です。'
                    $ans = Read-Host '停止しますか (y/N)'
                    if ($ans -eq 'y') {
                        $candidate = Copy-Settings $script:Settings
                        $candidate.EnablePnpDeviceControl = $false
                        if (Update-Settings $candidate) { Write-Host 'デバイスの無効化を停止しました。' }
                    }
                } else {
                    Write-Host 'デバイスの無効化は現在「停止中」です。'
                    Write-Host '許可すると、メニュー 5 で許可リストのカメラだけを無効化できるようになります（管理者権限が必要）。'
                    Write-Host '音声デバイスの無効化は、どの設定でも封印されたままです。'
                    $ans = Read-Host '許可しますか (y/N)'
                    if ($ans -eq 'y') {
                        $candidate = Copy-Settings $script:Settings
                        $candidate.EnablePnpDeviceControl = $true
                        if (Update-Settings $candidate) { Write-Host 'デバイスの無効化を許可しました。' }
                    }
                }
            }
            '11' { Select-MicEndpoint }
            '12' { Manage-CameraAllowList }
            '0' { return }
            default { Write-Host '番号を入力してください。' }
        }
    }
}



# ---------- OBS output state (v0.41) ----------
# Design reviewed before implementation (ChatGPT design
# review, 2026-11-30): the OBS link is an OPTIONAL feature,
# off by default. It only READS output state through
# obs-websocket (GetVersion / GetStreamStatus /
# GetRecordStatus / GetVirtualCamStatus); it never sends an
# OBS control request. The password lives only in a
# DPAPI-encrypted file (CurrentUser) under
# %LOCALAPPDATA%\BaiYu_rSide, never in settings.json, never
# in the log (fixed codes only), never in child-process
# arguments. The websocket runs in a background runspace;
# the GUI reads the latest shared state and never blocks on
# the network. A state that could not be read is unknown,
# never "not in use".

$script:ObsShared = [hashtable]::Synchronized(@{
    Gen = 0; Stop = $true; Phase = 'stopped'
    Stream = $null; Record = $null; Vcam = $null
    LastOk = [datetime]::MinValue; Code = ''
})
$script:ObsWorkerPs = $null
$script:ObsWorkerRs = $null

function Get-ObsCredPath {
    $dir = Join-Path $env:LOCALAPPDATA 'BaiYu_rSide'
    return (Join-Path $dir 'obs-credential.dat')
}

function Test-ObsCredentialExists {
    try { return (Test-Path -LiteralPath (Get-ObsCredPath) -PathType Leaf) } catch { return $false }
}

function Save-ObsCredential([System.Security.SecureString]$sec) {
    if ($DryRun) { return $false }
    try {
        $dir = Join-Path $env:LOCALAPPDATA 'BaiYu_rSide'
        if (-not (Test-Path -LiteralPath $dir -PathType Container)) {
            New-Item -ItemType Directory -Path $dir -Force -ErrorAction Stop | Out-Null
        }
        $enc = ConvertFrom-SecureString $sec -ErrorAction Stop
        $path = Get-ObsCredPath
        $tmp = $path + '.' + [guid]::NewGuid().ToString('N') + '.tmp'
        try {
            $enc | Set-Content -LiteralPath $tmp -Encoding UTF8 -NoNewline -ErrorAction Stop
            Move-Item -LiteralPath $tmp -Destination $path -Force -ErrorAction Stop
        } catch {
            try { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue } catch { }
            throw
        }
        Write-Log 'obs' 'credential saved' 'ok'
        return $true
    } catch {
        Write-Log 'obs' 'credential save failed' 'error'
        return $false
    }
}

function Load-ObsCredentialSecure {
    # Returns a SecureString, or $null. A file that cannot be
    # decrypted (another PC, another user, reinstall) is a
    # fixed log code and a re-register request, never a
    # fallback to plaintext or to an unauthenticated connect.
    try {
        $path = Get-ObsCredPath
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return $null }
        $raw = Read-TextFileSafe $path
        if ($raw.State -ne 'ok') { return $null }
        $enc = $raw.Text.Trim()
        if (-not $enc) { return $null }
        return (ConvertTo-SecureString $enc -ErrorAction Stop)
    } catch {
        Write-Log 'obs' 'OBS credential decryption failed' 'error'
        return $null
    }
}

function Remove-ObsCredential {
    # Returns $true when the credential is gone
    # afterwards (deleted here, or never existed) and
    # $false when the delete failed: the caller must
    # not present a failed delete as "not registered"
    # (review F04).
    if ($DryRun) { return $true }
    try {
        $path = Get-ObsCredPath
        if (Test-Path -LiteralPath $path -PathType Leaf) {
            Remove-Item -LiteralPath $path -Force -ErrorAction Stop
            Write-Log 'obs' 'credential deleted' 'ok'
        }
        return $true
    } catch {
        Write-Log 'obs' 'credential delete failed' 'error'
        return $false
    }
}

function Get-ObsPlainFromSecure([System.Security.SecureString]$sec) {
    # The auth hash needs the plain password once. The plain
    # copy is a local string the caller drops immediately;
    # SecureString cannot fully protect memory (review note).
    if ($null -eq $sec) { return '' }
    $bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
    try { return [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr) }
    finally { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
}

function Get-ObsCombinedMode([bool]$enabled, [bool]$hasCred, [string]$phase, $stream, $record, $vcam, [bool]$fresh) {
    # Pure combination of the OBS facts into one display
    # mode (review section 9). Unknown is never folded into
    # "not in use": a missing or mistyped outputActive stays
    # $null all the way here.
    if (-not $enabled) { return 'off' }
    if (-not $hasCred) { return 'nocred' }
    if ($phase -eq 'authfail') { return 'authfail' }
    if (-not $fresh) { return 'unknown' }
    if ($stream -eq $true -or $record -eq $true -or $vcam -eq $true) { return 'inuse' }
    if ($stream -eq $false -and $record -eq $false -and $vcam -eq $false) { return 'safe' }
    if ($null -eq $stream -and $null -eq $record -and $null -eq $vcam) { return 'unknown' }
    return 'partial'
}

function Get-ObsDisplayState {
    $sh = $script:ObsShared
    $enabled = [bool]$script:Settings.ObsEnabled
    $hasCred = ($script:Settings.ObsCredId -eq 'obs') -and (Test-ObsCredentialExists)
    $fresh = $false
    try { $fresh = (((Get-Date) - [datetime]$sh.LastOk).TotalSeconds -le 6) } catch { }
    # Stale values are never shown as current (review
    # F03): without a fresh snapshot the three outputs
    # are unknown, whatever the worker last stored.
    # A broken connection (phase not ok) blanks them
    # at once too, even inside the freshness window
    # (v0.83).
    $stStream = $sh.Stream; $stRecord = $sh.Record; $stVcam = $sh.Vcam
    if ((-not $fresh) -or ([string]$sh.Phase -ne 'ok')) { $stStream = $null; $stRecord = $null; $stVcam = $null }
    # The combined mode reads the same blanked values
    # (v0.84): computing it from the raw worker values
    # let the mode disagree with the display for a few
    # seconds after a disconnect.
    $mode = Get-ObsCombinedMode $enabled $hasCred ([string]$sh.Phase) $stStream $stRecord $stVcam $fresh
    return [pscustomobject]@{
        Mode = $mode
        Stream = $stStream; Record = $stRecord; Vcam = $stVcam
    }
}

function Test-ObsConnection([int]$port, [System.Security.SecureString]$sec) {
    # One-shot probe for the settings dialog test button:
    # connect, identify, one GetVersion. Returns 'ok',
    # 'authfail' or 'fail'. Runs synchronously on the dialog;
    # every step has a 3 second timeout.
    $ws = $null
    try {
        $plain = Get-ObsPlainFromSecure $sec
        $ws = New-Object System.Net.WebSockets.ClientWebSocket
        $cts = New-Object System.Threading.CancellationTokenSource
        $cts.CancelAfter(3000)
        try {
            $ws.ConnectAsync((New-Object System.Uri("ws://localhost:$port")), $cts.Token).GetAwaiter().GetResult()
        } finally { $cts.Dispose() }
        $hello = Receive-ObsMessage $ws 3000
        if ($null -eq $hello -or $hello.Close -or $hello.Error) {
            if ($null -ne $hello -and $hello.Close -and ($hello.Code -eq 4009 -or $hello.Code -eq 4011)) { return 'authfail' }
            return 'fail'
        }
        if ([int]$hello.Op -ne 0) { return 'fail' }
        $identify = @{ rpcVersion = 1; eventSubscriptions = 0 }
        if ($null -ne $hello.D.authentication) {
            if (-not $plain) { return 'authfail' }
            $identify['authentication'] = Get-ObsAuthString $plain ([string]$hello.D.authentication.salt) ([string]$hello.D.authentication.challenge)
        }
        $plain = $null
        if (-not (Send-ObsMessage $ws @{ op = 1; d = $identify } 3000)) { return 'fail' }
        $ident = Receive-ObsMessage $ws 3000
        if ($null -eq $ident -or $ident.Close -or $ident.Error) {
            if ($null -ne $ident -and $ident.Close -and ($ident.Code -eq 4009 -or $ident.Code -eq 4011)) { return 'authfail' }
            if ($null -ne $hello.D.authentication) { return 'authfail' }
            return 'fail'
        }
        if ([int]$ident.Op -ne 2) { return 'fail' }
        if (-not (Send-ObsMessage $ws @{ op = 6; d = @{ requestType = 'GetVersion'; requestId = 'test1'; requestData = @{} } } 3000)) { return 'fail' }
        $deadline = (Get-Date).AddSeconds(3)
        while ((Get-Date) -lt $deadline) {
            $left = [int](($deadline - (Get-Date)).TotalMilliseconds)
            if ($left -le 0) { break }
            $msg = Receive-ObsMessage $ws $left
            if ($null -eq $msg -or $msg.Close -or $msg.Error) { return 'fail' }
            if ([int]$msg.Op -eq 7 -and [string]$msg.D.requestId -eq 'test1') {
                if ($msg.D.requestStatus.result -eq $true) { return 'ok' }
                return 'fail'
            }
        }
        return 'fail'
    } catch {
        return 'fail'
    } finally {
        $plain = $null
        if ($null -ne $ws) {
            try { $ws.Abort() } catch { }
            try { $ws.Dispose() } catch { }
        }
    }
}

function Send-ObsMessage($ws, $obj, [int]$timeoutMs) {
    try {
        $json = $obj | ConvertTo-Json -Depth 6 -Compress
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($json)
        $seg = [System.ArraySegment[byte]]::new($bytes)
        $cts = New-Object System.Threading.CancellationTokenSource
        $cts.CancelAfter($timeoutMs)
        try {
            $ws.SendAsync($seg, [System.Net.WebSockets.WebSocketMessageType]::Text, $true, $cts.Token).GetAwaiter().GetResult()
            return $true
        } finally { $cts.Dispose() }
    } catch { return $false }
}

function Receive-ObsMessage($ws, [int]$timeoutMs) {
    # One complete message, or a close / error marker. Raw
    # payloads are never returned to any log: callers only
    # ever see Op, D, Close, Code, Error.
    $cts = New-Object System.Threading.CancellationTokenSource
    $cts.CancelAfter($timeoutMs)
    $ms = New-Object System.IO.MemoryStream
    try {
        while ($true) {
            $buf = New-Object byte[] 16384
            $seg = [System.ArraySegment[byte]]::new($buf)
            $res = $ws.ReceiveAsync($seg, $cts.Token).GetAwaiter().GetResult()
            if ($res.MessageType -eq [System.Net.WebSockets.WebSocketMessageType]::Close) {
                $code = 0
                try { $code = [int]$ws.CloseStatus } catch { }
                return @{ Close = $true; Code = $code; Op = -1; D = $null; Error = $null }
            }
            $ms.Write($buf, 0, $res.Count)
            if ($ms.Length -gt 262144) { return @{ Close = $false; Code = 0; Op = -1; D = $null; Error = 'toobig' } }
            if ($res.EndOfMessage) { break }
        }
        $text = [System.Text.Encoding]::UTF8.GetString($ms.ToArray())
        $obj = $text | ConvertFrom-Json -ErrorAction Stop
        return @{ Close = $false; Code = 0; Op = [int]$obj.op; D = $obj.d; Error = $null }
    } catch {
        return @{ Close = $false; Code = 0; Op = -1; D = $null; Error = 'io' }
    } finally {
        $cts.Dispose()
        $ms.Dispose()
    }
}

function Get-ObsAuthString([string]$password, [string]$salt, [string]$challenge) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $h1 = $sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($password + $salt))
        $secret = [System.Convert]::ToBase64String($h1)
        $h2 = $sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($secret + $challenge))
        return [System.Convert]::ToBase64String($h2)
    } finally { $sha.Dispose() }
}

$script:ObsWorkerCode = {
    param($shared, [int]$port, [string]$encPw, [int]$myGen)
    # Self-contained background worker (own runspace): holds
    # one websocket, polls the three output states every 2
    # seconds, writes only the shared table. No logging here
    # (no path to the app log): outcomes are fixed phase and
    # code strings in the shared table only.
    function Send-Ws($ws, $obj, [int]$timeoutMs) {
        try {
            $json = $obj | ConvertTo-Json -Depth 6 -Compress
            $bytes = [System.Text.Encoding]::UTF8.GetBytes($json)
            $seg = [System.ArraySegment[byte]]::new($bytes)
            $cts = New-Object System.Threading.CancellationTokenSource
            $cts.CancelAfter($timeoutMs)
            try {
                $ws.SendAsync($seg, [System.Net.WebSockets.WebSocketMessageType]::Text, $true, $cts.Token).GetAwaiter().GetResult()
                return $true
            } finally { $cts.Dispose() }
        } catch { return $false }
    }
    function Receive-Ws($ws, [int]$timeoutMs) {
        $cts = New-Object System.Threading.CancellationTokenSource
        $cts.CancelAfter($timeoutMs)
        $ms = New-Object System.IO.MemoryStream
        try {
            while ($true) {
                $buf = New-Object byte[] 16384
                $seg = [System.ArraySegment[byte]]::new($buf)
                $res = $ws.ReceiveAsync($seg, $cts.Token).GetAwaiter().GetResult()
                if ($res.MessageType -eq [System.Net.WebSockets.WebSocketMessageType]::Close) {
                    $code = 0
                    try { $code = [int]$ws.CloseStatus } catch { }
                    return @{ Close = $true; Code = $code; Op = -1; D = $null; Error = $null }
                }
                $ms.Write($buf, 0, $res.Count)
                if ($ms.Length -gt 262144) { return @{ Close = $false; Code = 0; Op = -1; D = $null; Error = 'toobig' } }
                if ($res.EndOfMessage) { break }
            }
            $text = [System.Text.Encoding]::UTF8.GetString($ms.ToArray())
            $obj = $text | ConvertFrom-Json -ErrorAction Stop
            return @{ Close = $false; Code = 0; Op = [int]$obj.op; D = $obj.d; Error = $null }
        } catch {
            return @{ Close = $false; Code = 0; Op = -1; D = $null; Error = 'io' }
        } finally {
            $cts.Dispose()
            $ms.Dispose()
        }
    }
    function Get-Auth([string]$password, [string]$salt, [string]$challenge) {
        $sha = [System.Security.Cryptography.SHA256]::Create()
        try {
            $h1 = $sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($password + $salt))
            $secret = [System.Convert]::ToBase64String($h1)
            $h2 = $sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($secret + $challenge))
            return [System.Convert]::ToBase64String($h2)
        } finally { $sha.Dispose() }
    }
    function Wait-Slice([int]$ms) {
        $end = (Get-Date).AddMilliseconds($ms)
        while ((Get-Date) -lt $end) {
            if ($shared.Stop -or $shared.Gen -ne $myGen) { return $false }
            Start-Sleep -Milliseconds 200
        }
        return (-not $shared.Stop -and $shared.Gen -eq $myGen)
    }
    $plain = ''
    try {
        $sec = ConvertTo-SecureString $encPw -ErrorAction Stop
        $bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
        try { $plain = [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr) }
        finally { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
    } catch {
        $shared.Phase = 'down'; $shared.Code = 'credential'
        return
    }
    $backoffs = @(2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 5, 10, 30)
    $bIdx = 0
    while (-not $shared.Stop -and $shared.Gen -eq $myGen) {
        $ws = $null
        try {
            $shared.Phase = 'connecting'
            $ws = New-Object System.Net.WebSockets.ClientWebSocket
            $cts = New-Object System.Threading.CancellationTokenSource
            $cts.CancelAfter(3000)
            try {
                $ws.ConnectAsync((New-Object System.Uri("ws://localhost:$port")), $cts.Token).GetAwaiter().GetResult()
            } finally { $cts.Dispose() }
            $hello = Receive-Ws $ws 3000
            if ($null -eq $hello -or $hello.Error) { throw 'hello' }
            if ($hello.Close) {
                if ($hello.Code -eq 4009 -or $hello.Code -eq 4011) { $shared.Phase = 'authfail'; $shared.Code = 'closed'; return }
                throw 'closed'
            }
            if ([int]$hello.Op -ne 0) { throw 'hello-op' }
            $needAuth = ($null -ne $hello.D.authentication)
            $identify = @{ rpcVersion = 1; eventSubscriptions = 0 }
            if ($needAuth) {
                if (-not $plain) { $shared.Phase = 'authfail'; $shared.Code = 'nopassword'; return }
                $identify['authentication'] = Get-Auth $plain ([string]$hello.D.authentication.salt) ([string]$hello.D.authentication.challenge)
            }
            if (-not (Send-Ws $ws @{ op = 1; d = $identify } 3000)) { throw 'identify-send' }
            $ident = Receive-Ws $ws 3000
            if ($null -eq $ident -or $ident.Error) {
                if ($needAuth) { $shared.Phase = 'authfail'; $shared.Code = 'identify'; return }
                throw 'identify'
            }
            if ($ident.Close) {
                if ($ident.Code -eq 4009 -or $ident.Code -eq 4011) { $shared.Phase = 'authfail'; $shared.Code = 'closed'; return }
                throw 'closed'
            }
            if ([int]$ident.Op -ne 2) {
                if ($needAuth) { $shared.Phase = 'authfail'; $shared.Code = 'identify'; return }
                throw 'identify-op'
            }
            # GetVersion once per connection: proves the
            # request path before the poll loop trusts it.
            if (-not (Send-Ws $ws @{ op = 6; d = @{ requestType = 'GetVersion'; requestId = 'ver'; requestData = @{} } } 3000)) { throw 'version-send' }
            $verOk = $false
            $vDeadline = (Get-Date).AddSeconds(3)
            while ((Get-Date) -lt $vDeadline -and -not $verOk) {
                $left = [int](($vDeadline - (Get-Date)).TotalMilliseconds)
                if ($left -le 0) { break }
                $m = Receive-Ws $ws $left
                if ($null -eq $m -or $m.Close -or $m.Error) { throw 'version' }
                if ([int]$m.Op -eq 7 -and [string]$m.D.requestId -eq 'ver' -and [string]$m.D.requestType -eq 'GetVersion') {
                    if ($m.D.requestStatus.result -eq $true) { $verOk = $true }
                }
            }
            if (-not $verOk) { throw 'version-result' }
            $shared.Phase = 'ok'
            $bIdx = 0
            while (-not $shared.Stop -and $shared.Gen -eq $myGen) {
                $reqs = @(
                    @{ Key = 'Stream'; Type = 'GetStreamStatus' },
                    @{ Key = 'Record'; Type = 'GetRecordStatus' },
                    @{ Key = 'Vcam'; Type = 'GetVirtualCamStatus' }
                )
                $vals = @{ Stream = $null; Record = $null; Vcam = $null }
                $pending = @{}
                $n = 0
                foreach ($r in $reqs) {
                    $n++
                    $id = 'p' + $n
                    $pending[$id] = $r
                    if (-not (Send-Ws $ws @{ op = 6; d = @{ requestType = $r.Type; requestId = $id; requestData = @{} } } 3000)) { throw 'poll-send' }
                }
                $pDeadline = (Get-Date).AddSeconds(3)
                while ($pending.Count -gt 0 -and (Get-Date) -lt $pDeadline) {
                    $left = [int](($pDeadline - (Get-Date)).TotalMilliseconds)
                    if ($left -le 0) { break }
                    $m = Receive-Ws $ws $left
                    if ($null -eq $m -or $m.Error) { throw 'poll' }
                    if ($m.Close) {
                        if ($m.Code -eq 4009 -or $m.Code -eq 4011) { $shared.Phase = 'authfail'; $shared.Code = 'closed'; return }
                        throw 'closed'
                    }
                    if ([int]$m.Op -ne 7) { continue }
                    $rid = [string]$m.D.requestId
                    if (-not $pending.ContainsKey($rid)) { continue }
                    $r = $pending[$rid]
                    if ([string]$m.D.requestType -ne $r.Type) { continue }
                    $pending.Remove($rid)
                    if ($m.D.requestStatus.result -eq $true) {
                        $oa = $m.D.responseData.outputActive
                        if ($oa -is [bool]) { $vals[$r.Key] = [bool]$oa }
                    }
                }
                if ($shared.Gen -ne $myGen -or $shared.Stop) { break }
                $shared.Stream = $vals.Stream
                $shared.Record = $vals.Record
                $shared.Vcam = $vals.Vcam
                $shared.LastOk = Get-Date
                $shared.Code = ''
                if (-not (Wait-Slice 2000)) { break }
            }
        } catch {
            if ($shared.Gen -eq $myGen -and -not $shared.Stop) {
                $shared.Phase = 'down'; $shared.Code = 'io'
                $shared.Stream = $null; $shared.Record = $null; $shared.Vcam = $null
            }
        } finally {
            if ($null -ne $ws) {
                try { $ws.Abort() } catch { }
                try { $ws.Dispose() } catch { }
            }
        }
        if ($shared.Stop -or $shared.Gen -ne $myGen) { break }
        if ($shared.Phase -eq 'authfail') { break }
        $wait = $backoffs[[math]::Min($bIdx, $backoffs.Count - 1)]
        $bIdx++
        if (-not (Wait-Slice ($wait * 1000))) { break }
    }
    $plain = ''
    if ($shared.Gen -eq $myGen) { $shared.Phase = 'stopped' }
}

function Stop-ObsWorker {
    try { $script:ObsShared.Stop = $true } catch { }
    try {
        if ($null -ne $script:ObsWorkerPs) { $script:ObsWorkerPs.Stop() }
    } catch { }
    try {
        if ($null -ne $script:ObsWorkerRs) { $script:ObsWorkerRs.Close() }
    } catch { }
    $script:ObsWorkerPs = $null
    $script:ObsWorkerRs = $null
}

function Start-ObsWorker {
    Stop-ObsWorker
    if ($DryRun) { return }
    if (-not [bool]$script:Settings.ObsEnabled) { $script:ObsShared.Phase = 'stopped'; return }
    if ($script:Settings.ObsCredId -ne 'obs') { $script:ObsShared.Phase = 'stopped'; return }
    $sec = Load-ObsCredentialSecure
    if ($null -eq $sec) { $script:ObsShared.Phase = 'down'; $script:ObsShared.Code = 'credential'; return }
    try {
        $enc = ConvertFrom-SecureString $sec -ErrorAction Stop
        $script:ObsShared.Gen = [int]$script:ObsShared.Gen + 1
        $gen = [int]$script:ObsShared.Gen
        $script:ObsShared.Stop = $false
        $script:ObsShared.Phase = 'connecting'
        $script:ObsShared.Stream = $null; $script:ObsShared.Record = $null; $script:ObsShared.Vcam = $null
        $rs = [runspacefactory]::CreateRunspace()
        $rs.Open()
        $ps = [powershell]::Create()
        $ps.Runspace = $rs
        [void]$ps.AddScript($script:ObsWorkerCode).AddArgument($script:ObsShared).AddArgument([int]$script:Settings.ObsPort).AddArgument($enc).AddArgument($gen)
        $script:ObsWorkerRs = $rs
        $script:ObsWorkerPs = $ps
        [void]$ps.BeginInvoke()
        Write-Log 'obs' 'worker started' 'ok'
    } catch {
        Write-Log 'obs' 'worker start failed' 'error'
        $script:ObsShared.Phase = 'down'
    }
}

function Restart-ObsWorker {
    Start-ObsWorker
}

# ---------- GUI (v0.41, WPF) ----------
# WPF GUI layer (the engine is untouched). v0.29 fixes the
# v0.29 review findings: card rows were lost to unsuppressed
# collection outputs (G2), GUI child processes dropped the
# -DryRun / -NoElevate constraints (G1), the mic toggle fought
# the engine's safety rules (G3: mute needs an explicitly
# chosen microphone and runs through the console one-shot so
# its questions and messages stay visible), the overall lamp
# claimed safety it had not confirmed (G4: red only for
# confirmed use, yellow for anything unconfirmed), row caches
# missed state changes (G5), the small window overflowed its
# own width (G7: SizeToContent, smaller frames), and a
# language setting (Japanese / English) was added for the
# GUI texts (the engine CLI stays Japanese).

$script:Gui = $null
$script:BrushConv = $null
$script:GuiLang = 'ja'

$script:GuiText = @{
    ja = @{
        Mic = 'マイク'; Cam = 'カメラ'; Scr = '画面共有'
        ScrSub = 'OBS連携で出力状態を確認できます'
        PullApps = '使用中のアプリ'; PullCameras = 'カメラの一覧'; CamOffSuffix = '（無効化中）'; CamOffOtherSuffix = '（他で無効化）'; CamBusySuffix = '（操作中）'; PullSharing = '共有中のアプリ'
        CamUnknownSuffix = '（状態不明）'
        CamCheckSuffix = '（要確認）'
        CamStuckSuffix = '（終了を確認できません）'
        ObsNotice = '【OBSについての注意】OBS連携を使うかどうかは任意です。ただし、連携していないと、OBSで配信・録画をしていても、その使用状況はこのアプリには伝わりません（OBSの部分は反応しません）。連携をオンにしても、パスワード未登録や接続できない間は「確認できません」の表示になり、注意の表示が残ります。OBSを使う方は、設定で連携を有効にしてパスワードを登録してください。'; ChipSafe = '検出なし'; ChipUnknownUse = '使用中（アプリ不明）'; ChipUnconfirmed = '確認できません'
        ChipInUse = '{0}個のアプリが使用中'
        SubInUse = '現在アクセス中のアプリ {0}件'; SubNone = 'アクセスは検出されていません'; SubFailed = '確認できませんでした'
        MicTarget = '対象マイク'; MicAuto = '既定のマイク（自動）'
        MicNote = 'ミュートを使うには、対象マイクを選んでください（自動のままでは安全のため操作できません）'
        RecOther = '別のマイク「{0}」のミュート記録が残っています。新しいミュートの前に解除してください'
        RecMismatch = 'ミュートの記録が残っています（外で解除されたようです）。下のボタンで片付けられます'
        RecCorrupt = 'ミュートの記録が読めません。新しいミュートは安全のため止まります'
        RecBtn = '記録のマイクを解除する'
        RecMicUnknown = '不明なマイク'
        CamDisable = 'カメラを無効化する'; CamRestore = 'カメラを復帰する'
        CamNote = '※ トグルで操作できるのは、設定の許可リストに登録したカメラだけです'
        ScrBody = '設定でOBS連携を有効にすると、このPCのOBSの出力状態（配信・録画・仮想カメラ）をここで確認できます。OBS以外のアプリによる画面共有は確認できません。'
        BtnSettings = '⚙ 設定'; BtnSmall = '小画面化'; BtnScan = '⟳ スキャン再実行'; LinkBlog = 'https://ai-partner-diary.sakura.ne.jp/'; LinkDonate = 'きふ'; LinkBlogPre = 'ブログ'; LinkSnsPre = 'X'
        Opacity = '窓の透過率'
        Hint = '💡 配信・会議アプリを使用後は必ずチェックしましょう！'
        SmallInUse = '使用中'; SmallSafe = '検出なし'; SmallUnknown = '不明'; SmallChecking = '確認中'
        TrayBig = '大きい画面を開く'; TraySmall = '小さい画面を表示'; TrayExit = '終了'
        RowUnknownApp = '不明なアプリ'; RowUnknownUse = 'アプリ名が分からない使用'; RowCount = '{0}件'
        RowEstimated = '（推定）'; RowSystem = 'Windowsの動作'; MutedSuffix = '（ミュート中）'; MutedExtSuffix = '（ミュート中・外部でミュートされています）'; BannerRecording = '⚠ RECORDING'; BannerMuted = '⚠ 接続中（ミュート済み）'; PullDevices = 'マイクの一覧'; DlgSmallMic = '小画面の対象マイク'; DlgSmallCam = '小画面の対象カメラ'; DlgNone = '（未登録）'
        ZeroMicPartial = '取得できた範囲では、使っているアプリは見つかりませんでした（全体は確認できていません）'
        ZeroMicDefault = '列挙できた範囲では検出されませんでした（すべての録音経路の非使用を保証するものではありません）'
        ZeroCamPartial = '取得できた範囲では、使っているアプリは見つかりませんでした（全体は確認できていません）'
        ZeroCamDefault = 'この方式で確認できる範囲では、使っているアプリは見つかりませんでした（仮想カメラなど、方式の異なる使用は含まれません）'
        DlgTitle = 'BaiYu_rSide 設定'; DlgAppearance = '外観'
        DlgShiro = 'Shiro Ver（イラストあり）'; DlgPlain = '無印（イラストなし）'
        DlgLang = '言語'; DlgJa = '日本語'; DlgEn = 'English'
        DlgPnp = 'カメラの無効化を許可する（管理者権限が必要）'
        DlgAllow = 'カメラの許可リスト（無効化できるのはこのリストだけ）'
        DlgCams = 'このPCのカメラ'; DlgAdd = '追加'; DlgDel = '選択したカメラを削除'
        DlgLog = 'ログを開く'; DlgSave = '保存して閉じる'; DlgCancel = 'キャンセル'
        ObsChipInUse = '出力中'; ObsChipNone = '出力なし'; ObsChipOff = '連携なし'; ObsChipNoCred = '未設定'; ObsChipAuth = '認証失敗'; ObsChipPartial = '一部不明'
        ObsSubNoCred = 'パスワードが未登録です'; ObsSubAuth = 'OBSのパスワードが合っていないようです'; ObsSubUnknown = 'OBSの状態を確認できません'; ObsSubPartial = '一部の出力状態が確認できません'; ObsSubNone = 'OBSの出力は検出されていません'; ObsSubInUse = 'OBSが出力中です'; CamLastCheck = '（最終確認 {0}）'; ObsDelFail = 'パスワードを削除できませんでした'; ObsDelSaveFail = 'パスワードは削除しましたが、設定の保存に失敗しました'; ObsSetSaveFail = '設定を保存できなかったため、パスワードの変更も取り消しました'; ObsRollbackFail = '設定を保存できず、パスワードの巻き戻しにも失敗しました。設定を開き直して確認してください'
        ObsStream = '配信'; ObsRecord = '録画'; ObsVcam = '仮想カメラ'; ObsOn = '稼働中'; ObsOff = '停止中'; ObsUnknown = '不明'
        ObsBodyNote = 'OBS以外のアプリによる画面共有は確認できません。'
        DlgObs = 'OBS連携'; DlgObsEnable = 'OBS連携を有効にする'; DlgObsPort = 'ポート番号'; DlgObsPw = 'WebSocketパスワード'; DlgObsPwSet = '● パスワード：登録済み'; DlgObsPwNone = '● パスワード：未登録'; DlgObsTest = '接続テスト'; DlgObsDel = '登録情報を削除'; DlgObsNotePw = 'パスワードはこのPCの中だけで暗号化して保存されます。'; DlgObsNoteScope = 'OBS以外のアプリによる画面共有は検出できません。'
        ObsTestOk = '認証・状態取得に成功しました'; ObsTestAuth = '認証に失敗しました。パスワードを確認してください'; ObsTestFail = '接続できませんでした。OBSの起動とポートを確認してください'; ObsTestNoPw = 'パスワードを入力するか、先に登録してください'; ObsSaveFail = 'パスワードを保存できなかったため、設定の保存を中止しました'
        DlgVersion = 'BaiYu_rSide Version 0.99'
    }
    en = @{
        Mic = 'Microphone'; Cam = 'Camera'; Scr = 'Screen share'
        ScrSub = 'OBS output state via the OBS link'
        PullApps = 'Apps in use'; PullCameras = 'Cameras'; CamOffSuffix = ' (disabled)'; CamOffOtherSuffix = ' (disabled elsewhere)'; CamBusySuffix = ' (working)'; PullSharing = 'Apps sharing'
        CamUnknownSuffix = '（状態不明）'
        CamCheckSuffix = '（要確認）'
        CamStuckSuffix = '（終了を確認できません）'
        ObsNotice = 'Note about OBS: the OBS link is optional. Without it, this app cannot see OBS at all - streaming or recording in OBS will not register here. Even with the link on, an unregistered password or a failed connection shows as "cannot confirm" and keeps the caution state. To watch OBS here, enable the link in Settings and register the password.'; ChipSafe = 'None detected'; ChipUnknownUse = 'In use (app unknown)'; ChipUnconfirmed = 'Cannot confirm'
        ChipInUse = '{0} apps in use'
        SubInUse = '{0} apps are accessing now'; SubNone = 'No access detected'; SubFailed = 'Could not confirm'
        MicTarget = 'Microphone'; MicAuto = 'Default microphone (automatic)'
        MicNote = 'To use mute, choose a microphone above (disabled on automatic, for safety)'
        RecOther = 'A mute record for another microphone "{0}" is still open. Clear it before muting a new one.'
        RecMismatch = 'A mute record remains (it looks like it was unmuted outside this tool). Use the button below to clear it.'
        RecCorrupt = 'The mute record cannot be read. New mutes are stopped for safety.'
        RecBtn = 'Unmute the recorded mic'
        RecMicUnknown = 'unknown microphone'
        CamDisable = 'Disable camera'; CamRestore = 'Restore camera'
        CamNote = '* A toggle works only for cameras registered in the allow list in Settings'
        ScrBody = 'Enable the OBS link in Settings to see this PC''s OBS output state (stream, recording, virtual camera) here. Screen sharing by apps other than OBS cannot be confirmed.'
        BtnSettings = '⚙ Settings'; BtnSmall = 'Small window'; BtnScan = '⟳ Rescan'; LinkBlog = 'https://ai-partner-diary.sakura.ne.jp/'; LinkDonate = 'Donate'; LinkBlogPre = 'Blog'; LinkSnsPre = 'X'
        Opacity = 'Opacity'
        Hint = '💡 Always check after using a streaming or meeting app!'
        SmallInUse = 'In use'; SmallSafe = 'None detected'; SmallUnknown = 'Unknown'; SmallChecking = 'Checking'
        TrayBig = 'Open the big window'; TraySmall = 'Show the small window'; TrayExit = 'Exit'
        RowUnknownApp = 'Unknown app'; RowUnknownUse = 'Use by an unknown app'; RowCount = '{0}'
        RowEstimated = ' (estimated)'; RowSystem = 'Windows activity'; MutedSuffix = ' (muted)'; MutedExtSuffix = ' (muted - set outside this tool)'; BannerRecording = '⚠ RECORDING'; BannerMuted = '⚠ CONNECTED (MUTED)'; PullDevices = 'Microphones'; DlgSmallMic = 'Small-window microphone'; DlgSmallCam = 'Small-window camera'; DlgNone = '(not registered)'
        ZeroMicPartial = 'No app was found in the range that could be read (not fully confirmed)'
        ZeroMicDefault = 'Not detected in the range that could be enumerated (does not guarantee every recording path is unused)'
        ZeroCamPartial = 'No app was found in the range that could be read (not fully confirmed)'
        ZeroCamDefault = 'No app was found in the range this method can check (uses of other kinds, such as virtual cameras, are not included)'
        DlgTitle = 'BaiYu_rSide Settings'; DlgAppearance = 'Appearance'
        DlgShiro = 'Shiro Ver (with illustration)'; DlgPlain = 'Plain (no illustration)'
        DlgLang = 'Language'; DlgJa = 'Japanese'; DlgEn = 'English'
        DlgPnp = 'Allow disabling the camera (admin rights required)'
        DlgAllow = 'Camera allow list (only these can be disabled)'
        DlgCams = 'Cameras on this PC'; DlgAdd = 'Add'; DlgDel = 'Remove selected camera'
        DlgLog = 'Open log'; DlgSave = 'Save and close'; DlgCancel = 'Cancel'
        ObsChipInUse = 'Output active'; ObsChipNone = 'No output'; ObsChipOff = 'Link off'; ObsChipNoCred = 'Not set up'; ObsChipAuth = 'Auth failed'; ObsChipPartial = 'Partly unknown'
        ObsSubNoCred = 'No password registered'; ObsSubAuth = 'The OBS password does not seem to match'; ObsSubUnknown = 'The OBS state cannot be confirmed'; ObsSubPartial = 'Some output states cannot be confirmed'; ObsSubNone = 'No OBS output detected'; ObsSubInUse = 'OBS is outputting'; CamLastCheck = ' (last check {0})'; ObsDelFail = 'Could not delete the password'; ObsDelSaveFail = 'Password deleted, but saving the settings failed'; ObsSetSaveFail = 'Settings could not be saved, so the password change was rolled back'; ObsRollbackFail = 'Settings could not be saved, and rolling the password back also failed. Reopen the settings and check'
        ObsStream = 'Stream'; ObsRecord = 'Recording'; ObsVcam = 'Virtual camera'; ObsOn = 'Active'; ObsOff = 'Stopped'; ObsUnknown = 'Unknown'
        ObsBodyNote = 'Screen sharing by apps other than OBS cannot be confirmed.'
        DlgObs = 'OBS link'; DlgObsEnable = 'Enable the OBS link'; DlgObsPort = 'Port'; DlgObsPw = 'WebSocket password'; DlgObsPwSet = '● Password: registered'; DlgObsPwNone = '● Password: not registered'; DlgObsTest = 'Test connection'; DlgObsDel = 'Delete credentials'; DlgObsNotePw = 'The password is stored encrypted on this PC only.'; DlgObsNoteScope = 'Screen sharing by apps other than OBS cannot be detected.'
        ObsTestOk = 'Authentication and state read succeeded'; ObsTestAuth = 'Authentication failed. Check the password'; ObsTestFail = 'Could not connect. Check that OBS is running and the port'; ObsTestNoPw = 'Enter a password, or register one first'; ObsSaveFail = 'The password could not be saved, so the settings save was stopped'
        DlgVersion = 'BaiYu_rSide Version 0.99'
    }
}

function T([string]$key) {
    $tab = $script:GuiText[$script:GuiLang]
    if ($null -ne $tab -and $tab.ContainsKey($key)) { return $tab[$key] }
    $ja = $script:GuiText['ja']
    if ($ja.ContainsKey($key)) { return $ja[$key] }
    return $key
}

function GuiZeroText([string]$kind, $state) {
    if ($script:GuiLang -eq 'en') {
        if ($kind -eq 'mic') {
            if ($state -eq 'partial') { return T 'ZeroMicPartial' }
            return T 'ZeroMicDefault'
        }
        if ($state -eq 'partial') { return T 'ZeroCamPartial' }
        return T 'ZeroCamDefault'
    }
    if ($kind -eq 'mic') { return Get-MicNowZeroText $state }
    return Get-CamNowZeroText $state
}

function Wpf-Brush([string]$hex) {
    if ($null -eq $script:BrushConv) { $script:BrushConv = New-Object System.Windows.Media.BrushConverter }
    return $script:BrushConv.ConvertFromString($hex)
}

function Get-GuiCardState($now) {
    # Mode: danger = confirmed apps in use; unknownuse = a use
    # is confirmed but the app is not; warn = could not confirm;
    # safe = confirmed nothing in use.
    $apps = @($now.Apps)
    $unknown = 0
    if ($null -ne $now.UnknownCount) { $unknown = [int]$now.UnknownCount }
    if ($apps.Count -gt 0) {
        return @{ Mode = 'danger'; Text = ((T 'ChipInUse') -f $apps.Count); Count = $apps.Count; Unknown = $unknown }
    }
    if ($unknown -gt 0) {
        return @{ Mode = 'unknownuse'; Text = (T 'ChipUnknownUse'); Count = 0; Unknown = $unknown }
    }
    if ($now.State -eq 'ok') {
        return @{ Mode = 'safe'; Text = (T 'ChipSafe'); Count = 0; Unknown = 0 }
    }
    return @{ Mode = 'warn'; Text = (T 'ChipUnconfirmed'); Count = 0; Unknown = 0 }
}

function Start-GuiChildProcess([string]$action, [string]$deviceId = '', [string]$cameraId = '', [switch]$direct) {
    # While a camera operation is pending, a second
    # one is refused here as well, not only by the
    # locked toggles: a fast double click must not
    # start two elevated copies (v0.94).
    if (($action -eq '-DisableCamera' -or $action -eq '-EnableCamera') -and $script:Gui -and $script:Gui.PnpPendingProc) { return }
    # Operations run in their own console window through the
    # existing one-shot CLI paths, so their questions, messages
    # and elevation prompts stay visible. The DryRun and
    # NoElevate constraints of this process are always passed
    # on (review G1).
    try {
        $argLine = '-NoProfile -ExecutionPolicy Bypass -File "' + $script:SelfPath + '" ' + $action + ' -SettingsPath "' + $SettingsPath + '"'
        if ($deviceId) { $argLine += ' -MicDeviceId "' + $deviceId + '"' }
        if ($cameraId) { $argLine += ' -CameraId "' + $cameraId + '"' }
        if ($NoElevate) { $argLine += ' -NoElevate' }
        if ($DryRun) { $argLine += ' -DryRun' }
        # A direct GUI toggle already names its target
        # and IS the confirmation (v0.87): the child
        # then asks nothing in its console.
        if ($direct) { $argLine += ' -NoConfirm' }
        if ($direct -and -not $NoElevate -and ($action -eq '-DisableCamera' -or $action -eq '-EnableCamera')) {
            # v0.91 (review A): a direct camera toggle
            # goes straight to the elevated copy. The
            # non-elevated middleman only handed the
            # request over, at the cost of a second
            # full script load. The elevated copy gets
            # -NoElevate so it cannot hand off again,
            # and its process is kept so the GUI can
            # refresh the one camera when it ends (C).
            try {
                $proc = Start-Process powershell.exe -Verb RunAs -WindowStyle Hidden -ArgumentList ($argLine + ' -NoElevate') -PassThru -ErrorAction Stop
                if ($script:Gui) {
                    $script:Gui.PnpPendingId = $cameraId
                    $script:Gui.PnpPendingProc = $proc
                    $script:Gui.PnpPendingSince = [DateTime]::UtcNow
                    $script:Gui.PnpTimeoutLogged = $false; $script:Gui.PnpUnknownLogged = $false; $script:Gui.PnpStuck = $false
                    if ($script:Gui.PendTimer) { $script:Gui.PendTimer.Start() }
                }
            } catch {
                # UAC declined or the start failed:
                # nothing runs, and no pending state
                # is left behind.
                if ($script:Gui) { $script:Gui.PnpPendingId = ''; $script:Gui.PnpPendingProc = $null }
            }
        }
        elseif ($direct) { Start-Process powershell.exe -WindowStyle Hidden -ArgumentList $argLine | Out-Null }
        else { Start-Process powershell.exe -ArgumentList $argLine | Out-Null }
    } catch { }
}

function Save-GuiOpacity([double]$op) {
    $cand = Copy-Settings $script:Settings
    $cand.WindowOpacity = $op
    [void](Update-Settings $cand)
}

function Save-GuiBigSize([double]$w, [double]$h) {
    if (-not ($w -ge 200 -and $h -ge 200)) { return }
    $cand = Copy-Settings $script:Settings
    $cand.BigWinWidth = [int][math]::Round($w)
    $cand.BigWinHeight = [int][math]::Round($h)
    [void](Update-Settings $cand)
}

function Invalidate-GuiRows {
    $script:Gui.MicRowSig = $null
    $script:Gui.CamRowSig = $null
    $script:Gui.CamDevTick = 999
}

function Invalidate-GuiCamRows {
    # Rebuild the camera rows from what is already
    # known, without forcing a device enumeration:
    # used right after a toggle click, where an
    # enumeration would only race the operation
    # itself (v0.91, review C).
    $script:Gui.CamRowSig = $null
}

function Start-GuiMicDeviceMute([string]$deviceId, [bool]$mute) {
    # The toggle on a device row acts on that row's device
    # only (v0.30). The device ID travels with the request
    # and the child binds to it (review J1). Unmuting the
    # recorded device is the record restore; unmuting any
    # other device goes through the direct path, which
    # shows the external-mute caution and confirms first.
    if ($mute) {
        Start-GuiChildProcess '-MuteMic' $deviceId
    } else {
        $ms = Load-MuteState
        if ($ms.State -eq 'ok' -and $null -ne $ms.Record -and $ms.Record.EndpointId -eq $deviceId) {
            Start-GuiChildProcess '-UnmuteMic' $deviceId
        } else {
            Start-GuiChildProcess '-UnmuteMicDirect' $deviceId
        }
    }
    Invalidate-GuiRows
}


function Set-WpfChip($chipBorder, $chipText, [string]$mode, [string]$text) {
    $full = '● ' + $text
    switch ($mode) {
        'danger' { $chipBorder.Background = Wpf-Brush '#4A1A16'; $chipText.Foreground = Wpf-Brush '#FF8A7D' }
        'safe'   { $chipBorder.Background = Wpf-Brush '#1E4634'; $chipText.Foreground = Wpf-Brush '#4ADE80' }
        default  { $chipBorder.Background = Wpf-Brush '#4A3F14'; $chipText.Foreground = Wpf-Brush '#FFD65A' }
    }
    $chipText.Text = $full
}

function Get-WpfBigXaml {
    return @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="BaiYu_rSide" Width="880" Height="640" WindowStyle="None" AllowsTransparency="True" Background="Transparent" ResizeMode="CanResize" MinWidth="440" MinHeight="320" MaxWidth="1320" MaxHeight="960" ShowInTaskbar="False">
  <Window.Resources>
    <Style x:Key="Switch" TargetType="ToggleButton">
      <Setter Property="Width" Value="48"/>
      <Setter Property="Height" Value="27"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ToggleButton">
            <Border x:Name="Track" CornerRadius="13.5" Background="#465064">
              <Ellipse x:Name="Knob" Width="21" Height="21" Fill="#C8D0DE" HorizontalAlignment="Left" Margin="3,0,0,0"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="Track" Property="Background" Value="#22B573"/>
                <Setter TargetName="Knob" Property="HorizontalAlignment" Value="Right"/>
                <Setter TargetName="Knob" Property="Margin" Value="0,0,3,0"/>
                <Setter TargetName="Knob" Property="Fill" Value="#F5FAF8"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="Track" Property="Background" Value="#333B4A"/>
                <Setter TargetName="Knob" Property="Fill" Value="#69738A"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="FlatBtn" TargetType="Button">
      <Setter Property="Background" Value="Transparent"/>
      <Setter Property="Foreground" Value="#D2DAEB"/>
      <Setter Property="BorderBrush" Value="#2E3B52"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="FontFamily" Value="Yu Gothic UI"/>
      <Setter Property="FontSize" Value="13"/>
      <Setter Property="Height" Value="40"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="9">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Bd" Property="Background" Value="#2E3B52"/>
                <Setter TargetName="Bd" Property="BorderBrush" Value="#6FE3FF"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="Bd" Property="Background" Value="#3D4E6B"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="Bd" Property="Opacity" Value="0.45"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="PrimaryBtn" TargetType="Button" BasedOn="{StaticResource FlatBtn}">
      <Setter Property="Background" Value="#1D9BF0"/>
      <Setter Property="Foreground" Value="#FFFFFF"/>
      <Setter Property="BorderBrush" Value="#1D9BF0"/>
      <Setter Property="FontWeight" Value="Bold"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="9">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Bd" Property="Background" Value="#3AA9F5"/>
                <Setter TargetName="Bd" Property="BorderBrush" Value="#7CC4FA"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="Bd" Property="Background" Value="#1685D6"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="Bd" Property="Opacity" Value="0.45"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="PullBtn" TargetType="Button">
      <Setter Property="Background" Value="#131B2A"/>
      <Setter Property="Foreground" Value="#C8D2E4"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="FontFamily" Value="Yu Gothic UI"/>
      <Setter Property="FontSize" Value="12.5"/>
      <Setter Property="Height" Value="36"/>
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border Background="{TemplateBinding Background}" CornerRadius="8">
              <ContentPresenter HorizontalAlignment="Stretch" VerticalAlignment="Center" Margin="12,0,12,0"/>
            </Border>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>
  <Viewbox Stretch="Uniform" RenderOptions.BitmapScalingMode="Linear">
    <Grid x:Name="BigCanvas" Width="880" Height="640">
  <Border Margin="10" CornerRadius="14" Background="#131824" BorderBrush="#2E3B52" BorderThickness="1">
    <Border.Effect>
      <DropShadowEffect BlurRadius="18" ShadowDepth="2" Opacity="0.55" Color="#000000"/>
    </Border.Effect>
    <Grid>
      <Grid.RowDefinitions>
        <RowDefinition Height="48"/>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="*"/>
        <RowDefinition Height="Auto"/>
      </Grid.RowDefinitions>
      <Border Grid.Row="0" x:Name="TitleBar" Background="#1B1F27" CornerRadius="13,13,0,0">
        <Grid>
          <StackPanel Orientation="Horizontal" VerticalAlignment="Center" Margin="14,0,0,0">
            <TextBlock Text="🛡" FontFamily="Segoe UI Emoji" FontSize="16" Foreground="#4FB3FF" VerticalAlignment="Center"/>
            <TextBlock Text="BaiYu_rSide" FontSize="16.5" Foreground="#EEF2FA" Margin="9,0,0,0" VerticalAlignment="Center"/>
          </StackPanel>
          <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,10,0">
            <Button x:Name="BtnMin" Content="―" Width="42" Height="30" Background="Transparent" BorderThickness="0" Foreground="#B4BECD" FontSize="14"/>
            <Button x:Name="BtnClose" Content="×" Width="42" Height="30" Background="Transparent" BorderThickness="0" Foreground="#B4BECD" FontSize="15"/>
          </StackPanel>
        </Grid>
      </Border>
      <Border Grid.Row="1" x:Name="Banner" Visibility="Collapsed">
        <Border.Background>
          <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
            <GradientStop Color="#C0272D" Offset="0"/>
            <GradientStop Color="#9E1B23" Offset="1"/>
          </LinearGradientBrush>
        </Border.Background>
        <TextBlock x:Name="BannerText" Text="⚠ RECORDING" FontSize="21" FontWeight="Bold" Foreground="#FFF5F5" TextAlignment="Center" Margin="0,11,0,11"/>
      </Border>
      <Border Grid.Row="2" x:Name="ObsNotice" Visibility="Collapsed" Background="#2A2410" BorderBrush="#8A6D1F" BorderThickness="0,0,0,1">
        <Grid Margin="12,7,8,7">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/>
            <ColumnDefinition Width="Auto"/>
          </Grid.ColumnDefinitions>
          <TextBlock x:Name="ObsNoticeText" TextWrapping="Wrap" FontSize="12" Foreground="#F2D98C" VerticalAlignment="Center"/>
          <Button Grid.Column="1" x:Name="ObsNoticeClose" Content="×" Width="30" Height="26" Background="Transparent" BorderThickness="0" Foreground="#F2D98C" FontSize="13" VerticalAlignment="Top"/>
        </Grid>
      </Border>
      <Grid Grid.Row="3" Margin="14,8,14,6">
        <Grid.ColumnDefinitions>
          <ColumnDefinition Width="505"/>
          <ColumnDefinition Width="*"/>
        </Grid.ColumnDefinitions>
        <Grid Grid.Column="0">
          <Grid.RowDefinitions>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
          </Grid.RowDefinitions>
          <ScrollViewer Grid.Row="0" VerticalScrollBarVisibility="Auto" Padding="0,0,6,0">
            <StackPanel x:Name="LeftColumn">
            <Border CornerRadius="14" Background="#1A2233" BorderBrush="#2E3B52" BorderThickness="1" Margin="0,0,0,5">
              <StackPanel>
                <Grid Margin="12,10,12,8">
                  <StackPanel Orientation="Horizontal">
                    <Border Width="38" Height="38" CornerRadius="9" Background="Transparent">
                      <Image x:Name="MicIcon" Width="34" Height="34" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                    </Border>
                    <StackPanel Margin="11,0,0,0" VerticalAlignment="Center">
                      <TextBlock x:Name="MicTitle" Text="マイク" FontSize="16" FontWeight="Bold" Foreground="#EDF1F7"/>
                      <TextBlock x:Name="MicSub" Text="" FontSize="11.5" Foreground="#93A0B4"/>
                    </StackPanel>
                  </StackPanel>
                  <Border x:Name="MicChip" CornerRadius="14" HorizontalAlignment="Right" VerticalAlignment="Center" Padding="11,5,11,5">
                    <TextBlock x:Name="MicChipText" FontSize="11.5" FontWeight="Bold"/>
                  </Border>
                </Grid>
                <Button x:Name="MicPull" Style="{StaticResource PullBtn}" Margin="8,0,8,0">
                  <Grid>
                    <TextBlock x:Name="MicPullText" Text="使用中のアプリ" VerticalAlignment="Center"/>
                    <TextBlock x:Name="MicArrow" Text="▼" HorizontalAlignment="Right" VerticalAlignment="Center" Foreground="#93A0B4"/>
                  </Grid>
                </Button>
                <StackPanel x:Name="MicBody" Visibility="Collapsed" Margin="8,4,8,8">
                  <StackPanel x:Name="MicRows"/>
                </StackPanel>
              </StackPanel>
            </Border>
            <Border CornerRadius="14" Background="#1A2233" BorderBrush="#2E3B52" BorderThickness="1" Margin="0,0,0,5">
              <StackPanel>
                <Grid Margin="12,10,12,8">
                  <StackPanel Orientation="Horizontal">
                    <Border Width="38" Height="38" CornerRadius="9" Background="Transparent">
                      <Image x:Name="CamIcon" Width="34" Height="34" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                    </Border>
                    <StackPanel Margin="11,0,0,0" VerticalAlignment="Center">
                      <TextBlock x:Name="CamTitle" Text="カメラ" FontSize="16" FontWeight="Bold" Foreground="#EDF1F7"/>
                      <TextBlock x:Name="CamSub" Text="" FontSize="11.5" Foreground="#93A0B4"/>
                    </StackPanel>
                  </StackPanel>
                  <Border x:Name="CamChip" CornerRadius="14" HorizontalAlignment="Right" VerticalAlignment="Center" Padding="11,5,11,5">
                    <TextBlock x:Name="CamChipText" FontSize="11.5" FontWeight="Bold"/>
                  </Border>
                </Grid>
                <Button x:Name="CamPull" Style="{StaticResource PullBtn}" Margin="8,0,8,0">
                  <Grid>
                    <TextBlock x:Name="CamPullText" Text="使用中のアプリ" VerticalAlignment="Center"/>
                    <TextBlock x:Name="CamArrow" Text="▼" HorizontalAlignment="Right" VerticalAlignment="Center" Foreground="#93A0B4"/>
                  </Grid>
                </Button>
                <StackPanel x:Name="CamBody" Visibility="Collapsed" Margin="8,4,8,8">
                  <StackPanel x:Name="CamRows"/>
                  <TextBlock x:Name="CamNoteText" Text="※ 確認と管理者権限のため、別のウィンドウで操作します" FontSize="10.5" Foreground="#93A0B4" Margin="2,6,0,0"/>
                </StackPanel>
              </StackPanel>
            </Border>
            <Border CornerRadius="14" Background="#1A2233" BorderBrush="#2E3B52" BorderThickness="1" Margin="0,0,0,5">
              <StackPanel>
                <Grid Margin="12,10,12,8">
                  <StackPanel Orientation="Horizontal">
                    <Border Width="38" Height="38" CornerRadius="9" Background="Transparent">
                      <Image x:Name="ScrIcon" Width="34" Height="34" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                    </Border>
                    <StackPanel Margin="11,0,0,0" VerticalAlignment="Center">
                      <TextBlock x:Name="ScrTitle" Text="画面共有" FontSize="16" FontWeight="Bold" Foreground="#EDF1F7"/>
                      <TextBlock x:Name="ScrSub" Text="検出は今後の更新で対応" FontSize="11.5" Foreground="#93A0B4"/>
                    </StackPanel>
                  </StackPanel>
                  <Border x:Name="ScrChip" CornerRadius="14" HorizontalAlignment="Right" VerticalAlignment="Center" Padding="11,5,11,5">
                    <TextBlock x:Name="ScrChipText" FontSize="11.5" FontWeight="Bold"/>
                  </Border>
                </Grid>
                <Button x:Name="ScrPull" Style="{StaticResource PullBtn}" Margin="8,0,8,8">
                  <Grid>
                    <TextBlock x:Name="ScrPullText" Text="共有中のアプリ" VerticalAlignment="Center"/>
                    <TextBlock x:Name="ScrArrow" Text="▼" HorizontalAlignment="Right" VerticalAlignment="Center" Foreground="#93A0B4"/>
                  </Grid>
                </Button>
                <StackPanel x:Name="ScrBody" Visibility="Collapsed" Margin="8,0,8,8">
                  <TextBlock x:Name="ScrBodyText" Text="画面共有の検出は今後の更新で対応します。今はこのPCが共有中かどうかを確認できません。" FontSize="12" Foreground="#C8D2E4" TextWrapping="Wrap" Margin="2,2,2,2"/>
                </StackPanel>
              </StackPanel>
            </Border>
            </StackPanel>
          </ScrollViewer>
          <Grid Grid.Row="1" Margin="0,2,0,0">
              <Grid.ColumnDefinitions>
                <ColumnDefinition Width="104"/>
                <ColumnDefinition Width="118"/>
                <ColumnDefinition Width="*"/>
              </Grid.ColumnDefinitions>
              <Button Grid.Column="0" x:Name="BtnSettings" Content="⚙ 設定" Style="{StaticResource FlatBtn}"/>
              <Button Grid.Column="1" x:Name="BtnSmall" Content="小画面化" Style="{StaticResource FlatBtn}" Margin="8,0,0,0"/>
              <Button Grid.Column="2" x:Name="BtnScan" Content="⟳ スキャン再実行" Style="{StaticResource PrimaryBtn}" Margin="8,0,0,0"/>
            </Grid>
          <Grid Grid.Row="2" Margin="0,6,0,0">
              <Grid.ColumnDefinitions>
                <ColumnDefinition Width="76"/>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="46"/>
              </Grid.ColumnDefinitions>
              <TextBlock Grid.Column="0" x:Name="OpacityLabel" Text="窓の透過率" FontSize="11.5" Foreground="#93A0B4" VerticalAlignment="Center"/>
              <Slider Grid.Column="1" x:Name="OpacitySlider" Minimum="40" Maximum="100" Value="100" VerticalAlignment="Center"/>
              <TextBlock Grid.Column="2" x:Name="OpacityPct" Text="100%" FontSize="12" Foreground="#C8D2E4" VerticalAlignment="Center" HorizontalAlignment="Right"/>
            </Grid>
            <Grid Grid.Row="3" Margin="2,6,0,0">
              <Button x:Name="BtnDonate" Style="{StaticResource FlatBtn}" HorizontalAlignment="Right" Width="118" Height="58" Padding="4,3,6,3">
                <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                  <TextBlock x:Name="DonateText" Text="きふ" FontSize="15" Foreground="#EEF2FA" VerticalAlignment="Center"/>
                  <Image x:Name="DonateImage" Height="28" Margin="10,0,0,0" VerticalAlignment="Center"/>
                </StackPanel>
              </Button>
            </Grid>
        </Grid>
        <Grid Grid.Column="1" Margin="10,0,0,0">
          <Grid.RowDefinitions>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
          </Grid.RowDefinitions>
          <Image Grid.Row="0" x:Name="CharImage" Stretch="Uniform" VerticalAlignment="Bottom"/>
          <TextBlock Grid.Row="1" x:Name="CharName" Text="白羽（バイ・ユー）" FontSize="13" FontWeight="Bold" Foreground="#FFD65A" HorizontalAlignment="Center" Margin="0,8,0,0"/>
          <Border Grid.Row="2" CornerRadius="10" BorderBrush="#2E3B52" BorderThickness="1" Margin="0,10,0,0" Padding="10,8,10,8">
            <TextBlock x:Name="HintText" Text="💡 ヒント：マイクは使用後にオフにしましょう" FontSize="11.5" Foreground="#C7D0DE" TextWrapping="Wrap"/>
          </Border>
        </Grid>
      </Grid>
      <StackPanel Grid.Row="4" Orientation="Vertical" Margin="18,0,18,8">
        <StackPanel Orientation="Horizontal">
          <TextBlock x:Name="LinkBlogPre" Text="ブログ" FontSize="10.5" Foreground="#93A0B4" Width="36" VerticalAlignment="Center"/>
          <TextBlock x:Name="LinkBlog" Text="https://ai-partner-diary.sakura.ne.jp/" FontSize="11.5" Foreground="#7CC4FA" TextDecorations="Underline" Cursor="Hand"/>
        </StackPanel>
        <StackPanel Orientation="Horizontal" Margin="0,2,0,0">
          <TextBlock x:Name="LinkSnsPre" Text="X" FontSize="10.5" Foreground="#93A0B4" Width="36" VerticalAlignment="Center"/>
          <TextBlock x:Name="LinkX" Text="https://x.com/baiyu_shiro" FontSize="11.5" Foreground="#7CC4FA" TextDecorations="Underline" Cursor="Hand"/>
        </StackPanel>
      </StackPanel>
    </Grid>
  </Border>
    <Grid Margin="3">
      <Grid.RowDefinitions>
        <RowDefinition Height="14"/>
        <RowDefinition Height="*"/>
        <RowDefinition Height="14"/>
      </Grid.RowDefinitions>
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="14"/>
        <ColumnDefinition Width="*"/>
        <ColumnDefinition Width="14"/>
      </Grid.ColumnDefinitions>
      <Border x:Name="GripTL" Grid.Row="0" Grid.Column="0" Background="Transparent" Cursor="SizeNWSE"/>
      <Border x:Name="GripT" Grid.Row="0" Grid.Column="1" Background="Transparent" Cursor="SizeNS"/>
      <Border x:Name="GripTR" Grid.Row="0" Grid.Column="2" Background="Transparent" Cursor="SizeNESW"/>
      <Border x:Name="GripL" Grid.Row="1" Grid.Column="0" Background="Transparent" Cursor="SizeWE"/>
      <Border x:Name="GripR" Grid.Row="1" Grid.Column="2" Background="Transparent" Cursor="SizeWE"/>
      <Border x:Name="GripBL" Grid.Row="2" Grid.Column="0" Background="Transparent" Cursor="SizeNESW"/>
      <Border x:Name="GripB" Grid.Row="2" Grid.Column="1" Background="Transparent" Cursor="SizeNS"/>
      <Border x:Name="GripBR" Grid.Row="2" Grid.Column="2" Background="Transparent" Cursor="SizeNWSE"/>
    </Grid>
    </Grid>
  </Viewbox>
</Window>
'@
}

function Wire-BigResizeGrip($el, [int]$hit, [string]$axis) {
    if ($null -eq $el) { return }
    $el.Tag = ('{0}|{1}' -f $hit, $axis)
    $el.Add_MouseLeftButtonDown({
        try {
            $parts = ([string]$_.Source.Tag) -split '\|'
            $script:Gui.BigDragAxis = $parts[1]
            $helper = New-Object System.Windows.Interop.WindowInteropHelper($script:Gui.BigWin)
            [PrivacyGuard.ResizeDrag]::Begin($helper.Handle, [int]$parts[0])
        } catch { }
        try { $script:Gui.BigDragAxis = '' } catch { }
        Save-GuiBigSize $script:Gui.BigWin.Width $script:Gui.BigWin.Height
    })
}

function Wire-WpfPull($btn, $body, $arrow) {
    $h = {
        if ($body.Visibility -eq 'Visible') {
            $body.Visibility = 'Collapsed'
            $arrow.Text = '▼'
        } else {
            $body.Visibility = 'Visible'
            $arrow.Text = '▲'
        }
    }.GetNewClosure()
    $btn.Add_Click($h)
}

function New-WpfToggle([bool]$on, [bool]$enabled, [scriptblock]$onClick, $style) {
    $tb = New-Object System.Windows.Controls.Primitives.ToggleButton
    if ($null -ne $style) { $tb.Style = $style }
    $tb.IsChecked = $on
    $tb.IsEnabled = $enabled
    if ($null -ne $onClick) {
        $h = { & $onClick $tb.IsChecked }.GetNewClosure()
        $tb.Add_Click($h)
    }
    return $tb
}

function New-WpfRow([string]$name, [string]$stateText, [string]$dotHex, $toggle) {
    # Every collection Add returns a value in .NET; left
    # unsuppressed those values become part of this function's
    # output and the row is no longer a single Border (review
    # G2 - this was the v0.29 missing-rows bug). All Adds are
    # voided, and the only output is the final return.
    $border = New-Object System.Windows.Controls.Border
    $border.BorderBrush = Wpf-Brush '#26314A'
    $border.BorderThickness = New-Object System.Windows.Thickness(0, 0, 0, 1)
    $border.Padding = New-Object System.Windows.Thickness(2, 7, 2, 7)
    $grid = New-Object System.Windows.Controls.Grid
    $c1 = New-Object System.Windows.Controls.ColumnDefinition
    $c1.Width = New-Object System.Windows.GridLength(24)
    $c2 = New-Object System.Windows.Controls.ColumnDefinition
    $c2.Width = New-Object System.Windows.GridLength(1, 'Star')
    $c3 = New-Object System.Windows.Controls.ColumnDefinition
    $c3.Width = New-Object System.Windows.GridLength(58)
    [void]$grid.ColumnDefinitions.Add($c1)
    [void]$grid.ColumnDefinitions.Add($c2)
    [void]$grid.ColumnDefinitions.Add($c3)
    $dot = New-Object System.Windows.Controls.TextBlock
    $dot.Text = '●'
    $dot.FontSize = 11
    $dot.Foreground = Wpf-Brush $dotHex
    $dot.VerticalAlignment = 'Center'
    [System.Windows.Controls.Grid]::SetColumn($dot, 0)
    [void]$grid.Children.Add($dot)
    $texts = New-Object System.Windows.Controls.StackPanel
    $nm = New-Object System.Windows.Controls.TextBlock
    $nm.Text = $name
    $nm.FontSize = 13.5
    $nm.Foreground = Wpf-Brush '#EDF1F7'
    [void]$texts.Children.Add($nm)
    if ($stateText) {
        $st = New-Object System.Windows.Controls.TextBlock
        $st.Text = $stateText
        $st.FontSize = 11
        $st.Foreground = Wpf-Brush '#93A0B4'
        [void]$texts.Children.Add($st)
    }
    [System.Windows.Controls.Grid]::SetColumn($texts, 1)
    [void]$grid.Children.Add($texts)
    if ($null -ne $toggle) {
        $toggle.HorizontalAlignment = 'Right'
        $toggle.VerticalAlignment = 'Center'
        [System.Windows.Controls.Grid]::SetColumn($toggle, 2)
        [void]$grid.Children.Add($toggle)
    }
    $border.Child = $grid
    return $border
}

function Build-WpfBigWindow {
    $g = $script:Gui
    $win = [System.Windows.Markup.XamlReader]::Parse((Get-WpfBigXaml))
    $g.BigWin = $win
    foreach ($n in @('BigCanvas', 'GripTL', 'GripT', 'GripTR', 'GripL', 'GripR', 'GripBL', 'GripB', 'GripBR', 'Banner', 'BannerText', 'MicChip', 'MicChipText', 'MicSub', 'MicTitle', 'MicPull', 'MicPullText', 'MicArrow', 'MicBody', 'MicRows', 'CamChip', 'CamChipText', 'CamSub', 'CamTitle', 'CamPull', 'CamPullText', 'CamArrow', 'CamBody', 'CamRows', 'CamNoteText', 'ScrChip', 'ScrChipText', 'ScrTitle', 'ScrSub', 'ScrPull', 'ScrPullText', 'ScrArrow', 'ScrBody', 'ScrBodyText', 'CharImage', 'CharName', 'LinkBlog', 'LinkX', 'LinkBlogPre', 'LinkSnsPre', 'BtnDonate', 'DonateText', 'DonateImage', 'MicIcon', 'CamIcon', 'ScrIcon', 'BtnMin', 'BtnClose', 'BtnSettings', 'ObsNotice', 'ObsNoticeText', 'ObsNoticeClose', 'BtnSmall', 'BtnScan', 'OpacitySlider', 'OpacityPct', 'OpacityLabel', 'HintText', 'TitleBar')) {
        $g[$n] = $win.FindName($n)
    }
    Set-BigNeonTheme
    $g.SwitchStyle = $win.FindResource('Switch')
    $g.TitleBar.Add_MouseLeftButtonDown({ if ($_.ChangedButton -eq 'Left') { try { $script:Gui.BigWin.DragMove() } catch { } } })
    $g.BtnMin.Add_Click({ $script:Gui.BigWin.Hide(); Update-GuiNow })
    $g.ObsNoticeClose.Add_Click({ $script:Gui.ObsNotice.Visibility = [System.Windows.Visibility]::Collapsed })
    $g.BtnClose.Add_Click({ Save-GuiBigSize $script:Gui.BigWin.Width $script:Gui.BigWin.Height; $script:Gui.BigWin.Hide() })
    $win.Add_Closing({ if (-not $script:Gui.Exiting) { $_.Cancel = $true; Save-GuiBigSize $script:Gui.BigWin.Width $script:Gui.BigWin.Height; $script:Gui.BigWin.Hide() } })
    if ($null -eq ('PrivacyGuard.ResizeDrag' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace PrivacyGuard {
  public static class ResizeDrag {
    [DllImport("user32.dll")]
    public static extern bool ReleaseCapture();
    [DllImport("user32.dll")]
    public static extern IntPtr SendMessage(IntPtr hWnd, int msg, IntPtr wParam, IntPtr lParam);
    public static void Begin(IntPtr hWnd, int hit) {
      ReleaseCapture();
      SendMessage(hWnd, 0x00A1, (IntPtr)hit, IntPtr.Zero);
    }
  }
}
'@
    }
    $script:Gui.SizingHook = {
        param($hwnd, $msg, $wParam, $lParam, [ref]$handled)
        try {
            if ($msg -eq 0x0214) {
                $script:Gui.SizingCount = [int]$script:Gui.SizingCount + 1
                $win = $script:Gui.BigWin
                if ($null -ne $win) {
                    $canvasW = if ($script:Settings.Appearance -eq 'Shiro') { 880.0 } else { 565.0 }
                    $ratio = $canvasW / 640.0
                    $ds = [double]$script:Gui.DpiScale
                    if ($ds -le 0) { $ds = 1.0 }
                    $m = [System.Runtime.InteropServices.Marshal]
                    $L = $m::ReadInt32($lParam, 0); $Tp = $m::ReadInt32($lParam, 4)
                    $R = $m::ReadInt32($lParam, 8); $B = $m::ReadInt32($lParam, 12)
                    $wpx = [double]($R - $L); $hpx = [double]($B - $Tp)
                    if ($wpx -gt 0 -and $hpx -gt 0) {
                        $edge = $wParam.ToInt64()
                        $minW = $canvasW * 0.5 * $ds; $maxW = $canvasW * 1.5 * $ds
                        $minH = 320.0 * $ds; $maxH = 960.0 * $ds
                        if ($edge -eq 3 -or $edge -eq 6) {
                            $hpx = [math]::Max($minH, [math]::Min($maxH, $hpx))
                            $wpx = $hpx * $ratio
                            if ($wpx -gt $maxW) { $wpx = $maxW; $hpx = $wpx / $ratio }
                            if ($wpx -lt $minW) { $wpx = $minW; $hpx = $wpx / $ratio }
                            $R = $L + [int][math]::Round($wpx)
                            if ($edge -eq 3) { $Tp = $B - [int][math]::Round($hpx) } else { $B = $Tp + [int][math]::Round($hpx) }
                        } else {
                            $wpx = [math]::Max($minW, [math]::Min($maxW, $wpx))
                            $hpx = $wpx / $ratio
                            if ($hpx -gt $maxH) { $hpx = $maxH; $wpx = $hpx * $ratio }
                            if ($hpx -lt $minH) { $hpx = $minH; $wpx = $hpx * $ratio }
                            if ($edge -eq 1 -or $edge -eq 4 -or $edge -eq 7) { $L = $R - [int][math]::Round($wpx) } else { $R = $L + [int][math]::Round($wpx) }
                            if ($edge -eq 4 -or $edge -eq 5) { $Tp = $B - [int][math]::Round($hpx) } else { $B = $Tp + [int][math]::Round($hpx) }
                        }
                        $m::WriteInt32($lParam, 0, $L); $m::WriteInt32($lParam, 4, $Tp)
                        $m::WriteInt32($lParam, 8, $R); $m::WriteInt32($lParam, 12, $B)
                        $handled.Value = $true
                        return [IntPtr]1
                    }
                }
            } elseif ($msg -eq 0x0232) {
                Write-Log 'resize' ('WM_SIZING count=' + $script:Gui.SizingCount) 'ok'
            }
        } catch { }
        return [IntPtr]::Zero
    }
    $attachHook = {
        try {
            if ($script:Gui.HookAttached) { return }
            $helper = New-Object System.Windows.Interop.WindowInteropHelper($script:Gui.BigWin)
            $src = [System.Windows.Interop.HwndSource]::FromHwnd($helper.Handle)
            if ($null -ne $src) {
                $src.AddHook($script:Gui.SizingHook)
                try { $script:Gui.DpiScale = [double]$src.CompositionTarget.TransformToDevice.M11 } catch { }
                $script:Gui.HookAttached = $true
                Write-Log 'resize-probe' 'hook attached' 'ok'
            }
        } catch { }
    }
    $win.Add_SourceInitialized($attachHook)
    $win.Add_ContentRendered($attachHook)
    Wire-BigResizeGrip $g.GripT 12 'y'
    Wire-BigResizeGrip $g.GripB 15 'y'
    Wire-BigResizeGrip $g.GripL 10 'x'
    Wire-BigResizeGrip $g.GripR 11 'x'
    Wire-BigResizeGrip $g.GripTL 13 'x'
    Wire-BigResizeGrip $g.GripTR 14 'x'
    Wire-BigResizeGrip $g.GripBL 16 'x'
    Wire-BigResizeGrip $g.GripBR 17 'x'
    $win.Add_SizeChanged({
        if ($script:Gui.BigSizing) { return }
        if ($script:Gui.BigDragAxis) { return }
        $now = Get-Date
        if (($now - $script:Gui.LastBigSizeSave).TotalSeconds -ge 3) {
            $script:Gui.LastBigSizeSave = $now
            Save-GuiBigSize $script:Gui.BigWin.Width $script:Gui.BigWin.Height
        }
    })
    Wire-WpfPull $g.MicPull $g.MicBody $g.MicArrow
    Wire-WpfPull $g.CamPull $g.CamBody $g.CamArrow
    Wire-WpfPull $g.ScrPull $g.ScrBody $g.ScrArrow
    $g.BtnSettings.Add_Click({ Show-GuiSettings })
    $g.LinkBlog.Add_MouseLeftButtonDown({ try { Start-Process 'https://ai-partner-diary.sakura.ne.jp/' } catch { } })
    $g.LinkX.Add_MouseLeftButtonDown({ try { Start-Process 'https://x.com/baiyu_shiro' } catch { } })
    try {
        $donatePng = Join-Path $ScriptDir 'shiro-donate.png'
        if (Test-Path $donatePng) { $g.DonateImage.Source = New-WpfImage $donatePng }
        $fontP = Join-Path $ScriptDir 'MPLUSRounded1c-Bold.ttf'
        if (Test-Path $fontP) {
            $furi = 'file:///' + ($fontP -replace '\\', '/')
            $g.DonateText.FontFamily = [System.Windows.Media.FontFamily]::new($furi + '#M PLUS Rounded 1c')
        }
    } catch { }
    $g.BtnDonate.Add_Click({ try { Start-Process 'https://ofuse.me/b6983e65' } catch { } })
    $g.BtnSmall.Add_Click({ Show-GuiSmallWindow $true })
    $g.BtnScan.Add_Click({ Update-GuiNow })
    $g.OpacitySlider.Add_ValueChanged({
        $v = $script:Gui.OpacitySlider.Value
        $script:Gui.OpacityPct.Text = ("{0}%" -f [int][math]::Round($v))
        $op = $v / 100.0
        $script:Gui.BigWin.Opacity = $op
        if ($null -ne $script:Gui.SmallWin) { $script:Gui.SmallWin.Opacity = $op }
        $now = Get-Date
        if (($now - $script:Gui.LastOpacitySave).TotalSeconds -ge 3) {
            $script:Gui.LastOpacitySave = $now
            Save-GuiOpacity $op
        }
    })
    Set-WpfChip $g.ScrChip $g.ScrChipText 'warn' (T 'ChipUnconfirmed')
}

function Apply-GuiLanguage {
    $g = $script:Gui
    $script:GuiLang = $script:Settings.Language
    $g.MicTitle.Text = T 'Mic'
    $g.CamTitle.Text = T 'Cam'
    $g.ScrTitle.Text = T 'Scr'
    $g.ScrSub.Text = T 'ScrSub'
    $g.MicPullText.Text = T 'PullDevices'
    $g.CamPullText.Text = T 'PullCameras'
    $g.ScrPullText.Text = T 'PullSharing'
    $g.CamNoteText.Text = T 'CamNote'
    $g.ScrBodyText.Text = T 'ScrBody'
    $g.BtnSettings.Content = T 'BtnSettings'
    $g.BtnSmall.Content = T 'BtnSmall'
    $g.BtnScan.Content = T 'BtnScan'
    $g.OpacityLabel.Text = T 'Opacity'
    $g.LinkBlog.Text = T 'LinkBlog'
    $g.LinkBlogPre.Text = T 'LinkBlogPre'
    try { $g.ObsNoticeText.Text = T 'ObsNotice' } catch { }
    $g.LinkSnsPre.Text = T 'LinkSnsPre'
    if ($g.DonateText) { $g.DonateText.Text = T 'LinkDonate' }
    $g.HintText.Text = T 'Hint'
    if ($null -ne $g.SScrStatus) { $g.SScrStatus.Text = T 'SmallUnknown' }
    try {
        if ($null -ne $g.TrayBigItem) { $g.TrayBigItem.Text = T 'TrayBig' }
        if ($null -ne $g.TraySmallItem) { $g.TraySmallItem.Text = T 'TraySmall' }
        if ($null -ne $g.TrayExitItem) { $g.TrayExitItem.Text = T 'TrayExit' }
    } catch { }
    Invalidate-GuiRows
    if ($null -ne $g.SmallWin -and $g.SmallWin.IsVisible) { Position-WpfSmallWindow }
}

function Get-WpfSmallXaml {
    return @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="BaiYu_rSide" SizeToContent="WidthAndHeight" WindowStyle="None" AllowsTransparency="True" Background="Transparent" ResizeMode="NoResize" ShowInTaskbar="False" Topmost="True">
  <Window.Resources>
    <Style x:Key="Switch" TargetType="ToggleButton">
      <Setter Property="Width" Value="36"/>
      <Setter Property="Height" Value="20"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ToggleButton">
            <Border x:Name="Track" CornerRadius="10" Background="#465064">
              <Ellipse x:Name="Knob" Width="14" Height="14" Fill="#C8D0DE" HorizontalAlignment="Left" Margin="3,0,0,0"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="Track" Property="Background" Value="#22B573"/>
                <Setter TargetName="Knob" Property="HorizontalAlignment" Value="Right"/>
                <Setter TargetName="Knob" Property="Margin" Value="0,0,3,0"/>
                <Setter TargetName="Knob" Property="Fill" Value="#F5FAF8"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="Track" Property="Background" Value="#333B4A"/>
                <Setter TargetName="Knob" Property="Fill" Value="#69738A"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>
  <StackPanel Orientation="Horizontal" Margin="4">
    <Border x:Name="MicFrame" Width="124" Height="44" CornerRadius="11" Background="#1A2233" BorderBrush="#2E3B52" BorderThickness="1" Margin="0,0,3,0">
      <Grid Margin="6,0,4,0">
        <Grid.ColumnDefinitions>
          <ColumnDefinition Width="22"/>
          <ColumnDefinition Width="10"/>
          <ColumnDefinition Width="*"/>
          <ColumnDefinition Width="34"/>
        </Grid.ColumnDefinitions>
        <Image Grid.Column="0" x:Name="MicIcon" Width="22" Height="22" VerticalAlignment="Center"/>
        <TextBlock Grid.Column="1" x:Name="MicDot" Text="●" FontSize="9" Foreground="#FFD65A" VerticalAlignment="Center"/>
        <TextBlock Grid.Column="2" x:Name="MicStatus" Text="確認中" FontSize="11.5" FontWeight="Bold" Foreground="#C8D2E4" VerticalAlignment="Center"/>
        <ToggleButton Grid.Column="3" x:Name="MicToggle" Style="{StaticResource Switch}" VerticalAlignment="Center" HorizontalAlignment="Right"/>
      </Grid>
    </Border>
    <Border x:Name="CamFrame" Width="124" Height="44" CornerRadius="11" Background="#1A2233" BorderBrush="#2E3B52" BorderThickness="1" Margin="0,0,3,0">
      <Grid Margin="6,0,4,0">
        <Grid.ColumnDefinitions>
          <ColumnDefinition Width="22"/>
          <ColumnDefinition Width="10"/>
          <ColumnDefinition Width="*"/>
          <ColumnDefinition Width="34"/>
        </Grid.ColumnDefinitions>
        <Image Grid.Column="0" x:Name="CamIcon" Width="22" Height="22" VerticalAlignment="Center"/>
        <TextBlock Grid.Column="1" x:Name="CamDot" Text="●" FontSize="9" Foreground="#FFD65A" VerticalAlignment="Center"/>
        <TextBlock Grid.Column="2" x:Name="CamStatus" Text="確認中" FontSize="11.5" FontWeight="Bold" Foreground="#C8D2E4" VerticalAlignment="Center"/>
        <ToggleButton Grid.Column="3" x:Name="CamToggle" Style="{StaticResource Switch}" VerticalAlignment="Center" HorizontalAlignment="Right"/>
      </Grid>
    </Border>
    <Border x:Name="ScrFrame" Width="124" Height="44" CornerRadius="11" Background="#1A2233" BorderBrush="#2E3B52" BorderThickness="1" Visibility="Collapsed">
      <Grid Margin="6,0,4,0">
        <Grid.ColumnDefinitions>
          <ColumnDefinition Width="22"/>
          <ColumnDefinition Width="10"/>
          <ColumnDefinition Width="*"/>
        </Grid.ColumnDefinitions>
        <Image Grid.Column="0" x:Name="ScrIcon" Width="22" Height="22" VerticalAlignment="Center"/>
        <TextBlock Grid.Column="1" x:Name="ScrDot" Text="●" FontSize="9" Foreground="#FFD65A" VerticalAlignment="Center"/>
        <TextBlock Grid.Column="2" x:Name="ScrStatus" Text="不明" FontSize="11.5" FontWeight="Bold" Foreground="#C8D2E4" VerticalAlignment="Center"/>
      </Grid>
    </Border>
  </StackPanel>
</Window>
'@
}

function Test-IsToggleSource($src) {
    try {
        $e = $src
        while ($null -ne $e) {
            if ($e -is [System.Windows.Controls.Primitives.ToggleButton]) { return $true }
            $e = [System.Windows.Media.VisualTreeHelper]::GetParent($e)
        }
    } catch { }
    return $false
}

function Build-WpfSmallWindow {
    $g = $script:Gui
    if ($null -eq ('PrivacyGuard.WinAffinity' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace PrivacyGuard {
    public static class WinAffinity {
        [DllImport("user32.dll")]
        public static extern bool SetWindowDisplayAffinity(IntPtr hwnd, uint dwAffinity);
        public static bool ExcludeFromCapture(IntPtr hwnd) {
            return SetWindowDisplayAffinity(hwnd, 0x11);
        }
    }
}
'@
    }
    $win = [System.Windows.Markup.XamlReader]::Parse((Get-WpfSmallXaml))
    $g.SmallWin = $win
    foreach ($n in @('MicFrame', 'MicDot', 'MicStatus', 'MicToggle', 'MicIcon', 'CamFrame', 'CamDot', 'CamStatus', 'CamToggle', 'CamIcon', 'ScrFrame', 'ScrDot', 'ScrStatus', 'ScrIcon')) {
        $g['S' + $n] = $win.FindName($n)
    }
    $openBig = {
        if (Test-IsToggleSource $_.OriginalSource) { return }
        Show-GuiBigWindow
    }
    $g.SMicFrame.Add_MouseLeftButtonDown($openBig)
    $g.SCamFrame.Add_MouseLeftButtonDown($openBig)
    $g.SScrFrame.Add_MouseLeftButtonDown($openBig)
    $g.SMicToggle.Add_Click({ $sid = $script:Gui.SmallMicDeviceId; if ($sid) { Start-GuiMicDeviceMute $sid (-not $script:Gui.SMicToggle.IsChecked) } })
    $g.SCamToggle.Add_Click({
        $cid = [string]$script:Settings.SmallCamId
        if ($cid) {
            if ($script:Gui.SCamToggle.IsChecked) { Start-GuiChildProcess '-EnableCamera' '' $cid -direct }
            else { Start-GuiChildProcess '-DisableCamera' '' $cid -direct }
            Invalidate-GuiCamRows
        }
    })
    $win.Add_ContentRendered({ Position-WpfSmallWindow })
    $win.Add_SourceInitialized({
        try {
            $hwnd = (New-Object System.Windows.Interop.WindowInteropHelper($script:Gui.SmallWin)).Handle
            if ($hwnd -ne [IntPtr]::Zero) {
                $okAff = [PrivacyGuard.WinAffinity]::ExcludeFromCapture($hwnd)
                Write-Log 'gui' ('small window capture exclusion set: ' + $okAff) 'info'
            }
        } catch { }
    })
}

function Position-WpfSmallWindow {
    $g = $script:Gui
    $wa = [System.Windows.SystemParameters]::WorkArea
    $w = $g.SmallWin.ActualWidth
    if ($null -eq $w -or $w -le 0) { $w = 300 }
    $h = $g.SmallWin.ActualHeight
    if ($null -eq $h -or $h -le 0) { $h = 52 }
    $g.SmallWin.Left = $wa.Right - $w - 10
    $g.SmallWin.Top = $wa.Bottom - $h - 10
}

function Show-GuiBigWindow {
    $g = $script:Gui
    $g.ManualSmall = $false
    if ($g.SmallWin.IsVisible) { $g.SmallWin.Hide() }
    $g.BigWin.Show()
    $g.BigWin.Activate()
    Update-GuiNow
}


function Show-GuiSmallWindow([bool]$manual) {
    $g = $script:Gui
    if ($manual) { $g.ManualSmall = $true }
    $g.BigWin.Hide()
    $g.SmallWin.Show()
    Position-WpfSmallWindow
    Update-GuiNow
}

function Exit-Gui {
    $g = $script:Gui
    $g.Exiting = $true
    Stop-ObsWorker
    try { Save-GuiOpacity ($g.OpacitySlider.Value / 100.0) } catch { }
    try { $g.Tray.Visible = $false } catch { }
    try { [System.Windows.Application]::Current.Shutdown() } catch { }
}

function New-GuiOrbIcon($color) {
    $bmp = New-Object System.Drawing.Bitmap(28, 28)
    $gr = [System.Drawing.Graphics]::FromImage($bmp)
    $gr.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $b = New-Object System.Drawing.SolidBrush($color)
    $gr.FillEllipse($b, 3, 3, 22, 22)
    $b.Dispose()
    $gr.Dispose()
    return [System.Drawing.Icon]::FromHandle($bmp.GetHicon())
}

function Set-BigNeonTheme {
    $g = $script:Gui
    if ($null -eq $g.BigCanvas -or $null -eq $g.TitleBar) { return }
    try {
        $frame = $g.BigCanvas.Children[0]
        $titleText = $g.TitleBar.Child.Children[0].Children[1]
        if ($script:Settings.Appearance -eq 'Shiro') {
            if ($null -eq $g.FrameEffectOrig) { $g.FrameEffectOrig = $frame.Effect }
            $grad = New-Object System.Windows.Media.LinearGradientBrush
            $grad.StartPoint = [System.Windows.Point]::new(0, 0)
            $grad.EndPoint = [System.Windows.Point]::new(1, 1)
            $grad.GradientStops.Add([System.Windows.Media.GradientStop]::new([System.Windows.Media.ColorConverter]::ConvertFromString('#22D3EE'), 0))
            $grad.GradientStops.Add([System.Windows.Media.GradientStop]::new([System.Windows.Media.ColorConverter]::ConvertFromString('#A855F7'), 0.5))
            $grad.GradientStops.Add([System.Windows.Media.GradientStop]::new([System.Windows.Media.ColorConverter]::ConvertFromString('#EC4899'), 1))
            $frame.BorderBrush = $grad
            $frame.BorderThickness = [System.Windows.Thickness]::new(1.5)
            $glow = New-Object System.Windows.Media.Effects.DropShadowEffect
            $glow.Color = [System.Windows.Media.ColorConverter]::ConvertFromString('#7C3AED')
            $glow.BlurRadius = 22; $glow.ShadowDepth = 0; $glow.Opacity = 0.55
            $frame.Effect = $glow
            $tbGrad = New-Object System.Windows.Media.LinearGradientBrush
            $tbGrad.StartPoint = [System.Windows.Point]::new(0, 0)
            $tbGrad.EndPoint = [System.Windows.Point]::new(1, 0)
            $tbGrad.GradientStops.Add([System.Windows.Media.GradientStop]::new([System.Windows.Media.ColorConverter]::ConvertFromString('#0B2A3F'), 0))
            $tbGrad.GradientStops.Add([System.Windows.Media.GradientStop]::new([System.Windows.Media.ColorConverter]::ConvertFromString('#241A3F'), 0.55))
            $tbGrad.GradientStops.Add([System.Windows.Media.GradientStop]::new([System.Windows.Media.ColorConverter]::ConvertFromString('#2B1030'), 1))
            $g.TitleBar.Background = $tbGrad
            $titleText.Foreground = Wpf-Brush '#FFFFFF'
            $tGlow = New-Object System.Windows.Media.Effects.DropShadowEffect
            $tGlow.Color = [System.Windows.Media.ColorConverter]::ConvertFromString('#22D3EE')
            $tGlow.BlurRadius = 12; $tGlow.ShadowDepth = 0; $tGlow.Opacity = 0.9
            $titleText.Effect = $tGlow
            $neon = @{
                Mic = @{ Title = '#6FE3FF'; Chip = '#22D3EE'; Card = '#0E7490' }
                Cam = @{ Title = '#C4B5FD'; Chip = '#A855F7'; Card = '#6D28D9' }
                Scr = @{ Title = '#F9A8D4'; Chip = '#EC4899'; Card = '#BE185D' }
            }
            foreach ($dev in @('Mic', 'Cam', 'Scr')) {
                try {
                    $n = $neon[$dev]
                    $g[$dev + 'Title'].Foreground = Wpf-Brush $n.Title
                    $chip = $g[$dev + 'Chip']
                    $body = $g[$dev + 'Body']
                    if ($body -and $body.Parent -and $body.Parent.Parent) {
                        $card = $body.Parent.Parent
                        if ($card -is [System.Windows.Controls.Border]) {
                            $card.BorderBrush = Wpf-Brush $n.Card
                            $card.BorderThickness = [System.Windows.Thickness]::new(1.2)
                        }
                    }
                } catch { }
            }
            foreach ($b in @('BtnScan', 'BtnDonate')) {
                if ($g[$b]) { $g[$b].BorderBrush = Wpf-Brush '#7C3AED' }
            }
        } else {
            $frame.BorderBrush = Wpf-Brush '#2E3B52'
            $frame.BorderThickness = [System.Windows.Thickness]::new(1)
            if ($null -ne $g.FrameEffectOrig) { $frame.Effect = $g.FrameEffectOrig }
            $g.TitleBar.Background = Wpf-Brush '#1B1F27'
            $titleText.Foreground = Wpf-Brush '#EEF2FA'
            $titleText.Effect = $null
            foreach ($dev in @('Mic', 'Cam', 'Scr')) {
                try {
                    $g[$dev + 'Title'].Foreground = Wpf-Brush '#EDF1F7'
                    $chip = $g[$dev + 'Chip']
                    $chip.BorderThickness = [System.Windows.Thickness]::new(0)
                    $body = $g[$dev + 'Body']
                    if ($body -and $body.Parent -and $body.Parent.Parent) {
                        $card = $body.Parent.Parent
                        if ($card -is [System.Windows.Controls.Border]) {
                            $card.BorderBrush = Wpf-Brush '#2E3B52'
                            $card.BorderThickness = [System.Windows.Thickness]::new(1)
                        }
                    }
                } catch { }
            }
            foreach ($b in @('BtnScan', 'BtnDonate')) {
                if ($g[$b]) { $g[$b].ClearValue([System.Windows.Controls.Control]::BorderBrushProperty) }
            }
        }
    } catch { Write-Log 'neon' $_.Exception.Message 'warn' }
}
function Apply-GuiAppearance {
    $g = $script:Gui
    $g.Appearance = $script:Settings.Appearance
    $canvasW = 565
    if ($g.Appearance -eq 'Shiro') {
        $g.CharImage.Visibility = 'Visible'
        $g.CharName.Visibility = 'Visible'
        $canvasW = 880
    } else {
        $g.CharImage.Visibility = 'Collapsed'
        $g.CharName.Visibility = 'Collapsed'
    }
    if ($null -ne $g.BigCanvas) { $g.BigCanvas.Width = $canvasW; $g.BigCanvas.Height = 640 }
    $win = $g.BigWin
    if ($null -ne $win) {
        $win.MinWidth = $canvasW * 0.5; $win.MaxWidth = $canvasW * 1.5
        $win.MinHeight = 320; $win.MaxHeight = 960
        $h = [double]$win.Height
        if ($script:Gui.BigRestoring) { $h = [double]$script:Settings.BigWinHeight }
        if (-not ($h -ge 320 -and $h -le 960)) { $h = 640 }
        $script:Gui.BigSizing = $true
        try { $win.Height = $h; $win.Width = $h * $canvasW / 640.0 } finally { $script:Gui.BigSizing = $false }
    }
    Set-BigNeonTheme
}

function Get-WpfSettingsXaml {
    return @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="BaiYu_rSide 設定" Width="470" SizeToContent="Height" ResizeMode="NoResize" WindowStartupLocation="CenterOwner" Background="#131824">
  <Grid>
    <Grid.RowDefinitions>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>
    <ScrollViewer Grid.Row="0" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
  <StackPanel Margin="20,16,20,8">
    <TextBlock x:Name="LblAppearance" Text="外観" FontSize="14" FontWeight="Bold" Foreground="#EDF1F7"/>
    <StackPanel Orientation="Horizontal" Margin="2,8,0,0">
      <RadioButton x:Name="RbShiro" Content="Shiro Ver（イラストあり）" Foreground="#E8EEF8" FontFamily="Yu Gothic UI" FontSize="12.5"/>
      <RadioButton x:Name="RbPlain" Content="無印（イラストなし）" Foreground="#E8EEF8" FontFamily="Yu Gothic UI" FontSize="12.5" Margin="18,0,0,0"/>
    </StackPanel>
    <TextBlock x:Name="LblLang" Text="言語" FontSize="14" FontWeight="Bold" Foreground="#EDF1F7" Margin="0,16,0,0"/>
    <StackPanel Orientation="Horizontal" Margin="2,8,0,0">
      <RadioButton x:Name="RbJa" Content="日本語" Foreground="#E8EEF8" FontFamily="Yu Gothic UI" FontSize="12.5"/>
      <RadioButton x:Name="RbEn" Content="English" Foreground="#E8EEF8" FontFamily="Yu Gothic UI" FontSize="12.5" Margin="18,0,0,0"/>
    </StackPanel>
    <CheckBox x:Name="ChkPnp" Content="カメラの無効化を許可する（管理者権限が必要）" Foreground="#E8EEF8" FontFamily="Yu Gothic UI" FontSize="12.5" Margin="2,16,0,0"/>
    <TextBlock x:Name="LblObs" Text="OBS連携" FontSize="14" FontWeight="Bold" Foreground="#EDF1F7" Margin="0,18,0,0"/>
    <CheckBox x:Name="ChkObs" Content="OBS連携を有効にする" Foreground="#E8EEF8" FontFamily="Yu Gothic UI" FontSize="12.5" Margin="2,8,0,0"/>
    <StackPanel Orientation="Horizontal" Margin="2,8,0,0">
      <TextBlock x:Name="LblObsPort" Text="ポート番号" Foreground="#E8EEF8" FontFamily="Yu Gothic UI" FontSize="12.5" VerticalAlignment="Center"/>
      <TextBox x:Name="ObsPortBox" Width="70" Height="26" Margin="8,0,0,0" FontFamily="Yu Gothic UI" FontSize="12"/>
      <TextBlock x:Name="LblObsPwState" Text="● パスワード：未登録" Foreground="#FFD65A" FontFamily="Yu Gothic UI" FontSize="12" Margin="16,0,0,0" VerticalAlignment="Center"/>
    </StackPanel>
    <TextBlock x:Name="LblObsPw" Text="WebSocketパスワード" Foreground="#E8EEF8" FontFamily="Yu Gothic UI" FontSize="12.5" Margin="2,10,0,0"/>
    <PasswordBox x:Name="ObsPwBox" Height="28" Margin="0,6,0,0" FontFamily="Yu Gothic UI" FontSize="12"/>
    <StackPanel Orientation="Horizontal" Margin="0,8,0,0">
      <Button x:Name="BtnObsTest" Content="接続テスト" Width="110" Height="30" Background="Transparent" Foreground="#D2DAEB" BorderBrush="#2E3B52" FontFamily="Yu Gothic UI"/>
      <Button x:Name="BtnObsDel" Content="登録情報を削除" Width="130" Height="30" Margin="8,0,0,0" Background="Transparent" Foreground="#D2DAEB" BorderBrush="#2E3B52" FontFamily="Yu Gothic UI"/>
      <TextBlock x:Name="ObsTestResult" Text="" FontSize="11.5" Foreground="#93A0B4" Margin="10,0,0,0" VerticalAlignment="Center" TextWrapping="Wrap" Width="180"/>
    </StackPanel>
    <TextBlock x:Name="LblObsNotePw" Text="パスワードはこのPCの中だけで暗号化して保存されます。" FontSize="11" Foreground="#FFD65A" Margin="0,6,0,0" TextWrapping="Wrap"/>
    <TextBlock x:Name="LblObsNoteScope" Text="OBS以外のアプリによる画面共有は検出できません。" FontSize="11" Foreground="#93A0B4" Margin="0,2,0,0" TextWrapping="Wrap"/>
    <TextBlock x:Name="LblSmallMic" Text="小画面の対象マイク" FontSize="14" FontWeight="Bold" Foreground="#EDF1F7" Margin="0,18,0,0"/>
    <ComboBox x:Name="SmallMicCombo" Height="28" FontFamily="Yu Gothic UI" FontSize="12" Margin="0,8,0,0"/>
    <TextBlock x:Name="LblSmallCam" Text="小画面の対象カメラ" FontSize="14" FontWeight="Bold" Foreground="#EDF1F7" Margin="0,14,0,0"/>
    <ComboBox x:Name="SmallCamCombo" Height="28" FontFamily="Yu Gothic UI" FontSize="12" Margin="0,8,0,0"/>
    <TextBlock x:Name="LblAllow" Text="カメラの許可リスト（無効化できるのはこのリストだけ）" FontSize="14" FontWeight="Bold" Foreground="#EDF1F7" Margin="0,18,0,0"/>
    <ListBox x:Name="AllowList" Height="104" Background="#131B2A" Foreground="#E8EEF8" BorderBrush="#2E3B52" FontFamily="Yu Gothic UI" FontSize="12" Margin="0,8,0,0"/>
    <TextBlock x:Name="LblCams" Text="このPCのカメラ" FontSize="11.5" Foreground="#93A0B4" Margin="0,10,0,4"/>
    <Grid>
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="*"/>
        <ColumnDefinition Width="96"/>
      </Grid.ColumnDefinitions>
      <ComboBox Grid.Column="0" x:Name="CamCombo" Height="28" FontFamily="Yu Gothic UI" FontSize="12"/>
      <Button Grid.Column="1" x:Name="BtnAddCam" Content="追加" Height="28" Margin="8,0,0,0" Background="Transparent" Foreground="#D2DAEB" BorderBrush="#2E3B52" FontFamily="Yu Gothic UI"/>
    </Grid>
    <Button x:Name="BtnDelCam" Content="選択したカメラを削除" Width="180" Height="30" HorizontalAlignment="Left" Margin="0,8,0,0" Background="Transparent" Foreground="#D2DAEB" BorderBrush="#2E3B52" FontFamily="Yu Gothic UI"/>
    <StackPanel Orientation="Horizontal" Margin="0,16,0,0">
      <Button x:Name="BtnLog" Content="ログを開く" Width="110" Height="32" Background="Transparent" Foreground="#D2DAEB" BorderBrush="#2E3B52" FontFamily="Yu Gothic UI"/>
      <TextBlock x:Name="VerText" Text="BaiYu_rSide Version 0.29" FontSize="11" Foreground="#93A0B4" VerticalAlignment="Center" Margin="14,0,0,0"/>
    </StackPanel>
  </StackPanel>
    </ScrollViewer>
    <StackPanel Grid.Row="1" Orientation="Horizontal" HorizontalAlignment="Right" Margin="20,10,20,14">
      <Button x:Name="BtnSaveSettings" Content="保存して閉じる" Width="132" Height="36" Background="#1D9BF0" Foreground="#FFFFFF" BorderBrush="#1D9BF0" FontWeight="Bold" FontFamily="Yu Gothic UI"/>
      <Button x:Name="BtnCancelSettings" Content="キャンセル" Width="88" Height="36" Margin="8,0,0,0" Background="Transparent" Foreground="#D2DAEB" BorderBrush="#2E3B52" FontFamily="Yu Gothic UI"/>
    </StackPanel>
  </Grid>
</Window>
'@
}

function Show-GuiSettings {
    $g = $script:Gui
    $win = [System.Windows.Markup.XamlReader]::Parse((Get-WpfSettingsXaml))
    # Cap the dialog at the work area (v0.86): on a
    # small display the content scrolls and the save
    # row stays visible, instead of the window
    # running off the bottom of the screen.
    try { $win.MaxHeight = [System.Windows.SystemParameters]::WorkArea.Height - 8 } catch { }
    $win.Owner = $g.BigWin
    $win.Title = T 'DlgTitle'
    $win.FindName('LblAppearance').Text = T 'DlgAppearance'
    $win.FindName('LblLang').Text = T 'DlgLang'
    $win.FindName('LblAllow').Text = T 'DlgAllow'
    $win.FindName('LblCams').Text = T 'DlgCams'
    $win.FindName('LblSmallMic').Text = T 'DlgSmallMic'
    $win.FindName('LblSmallCam').Text = T 'DlgSmallCam'
    $win.FindName('VerText').Text = T 'DlgVersion'
    $rbShiro = $win.FindName('RbShiro')
    $rbPlain = $win.FindName('RbPlain')
    $rbJa = $win.FindName('RbJa')
    $rbEn = $win.FindName('RbEn')
    $chkPnp = $win.FindName('ChkPnp')
    $list = $win.FindName('AllowList')
    $camCombo = $win.FindName('CamCombo')
    $rbShiro.Content = T 'DlgShiro'
    $rbPlain.Content = T 'DlgPlain'
    $rbJa.Content = T 'DlgJa'
    $rbEn.Content = T 'DlgEn'
    $chkPnp.Content = T 'DlgPnp'
    $win.FindName('BtnAddCam').Content = T 'DlgAdd'
    $win.FindName('BtnDelCam').Content = T 'DlgDel'
    $win.FindName('BtnLog').Content = T 'DlgLog'
    $win.FindName('BtnSaveSettings').Content = T 'DlgSave'
    $win.FindName('BtnCancelSettings').Content = T 'DlgCancel'
    $rbShiro.IsChecked = ($script:Settings.Appearance -eq 'Shiro')
    $rbPlain.IsChecked = ($script:Settings.Appearance -ne 'Shiro')
    $rbJa.IsChecked = ($script:Settings.Language -ne 'en')
    $rbEn.IsChecked = ($script:Settings.Language -eq 'en')
    $chkPnp.IsChecked = [bool]$script:Settings.EnablePnpDeviceControl
    $win.FindName('LblObs').Text = T 'DlgObs'
    $win.FindName('LblObsPort').Text = T 'DlgObsPort'
    $win.FindName('LblObsPw').Text = T 'DlgObsPw'
    $win.FindName('LblObsNotePw').Text = T 'DlgObsNotePw'
    $win.FindName('LblObsNoteScope').Text = T 'DlgObsNoteScope'
    $chkObs = $win.FindName('ChkObs')
    $chkObs.Content = T 'DlgObsEnable'
    $obsPortBox = $win.FindName('ObsPortBox')
    $obsPwBox = $win.FindName('ObsPwBox')
    $obsPwState = $win.FindName('LblObsPwState')
    $obsTestResult = $win.FindName('ObsTestResult')
    $win.FindName('BtnObsTest').Content = T 'DlgObsTest'
    $win.FindName('BtnObsDel').Content = T 'DlgObsDel'
    $chkObs.IsChecked = [bool]$script:Settings.ObsEnabled
    $obsPortBox.Text = [string]$script:Settings.ObsPort
    if (Test-ObsCredentialExists) {
        $obsPwState.Text = T 'DlgObsPwSet'; $obsPwState.Foreground = Wpf-Brush '#4ADE80'
        $obsPwBox.Visibility = [System.Windows.Visibility]::Collapsed
        $win.FindName('LblObsPw').Visibility = [System.Windows.Visibility]::Collapsed
    } else {
        $obsPwState.Text = T 'DlgObsPwNone'; $obsPwState.Foreground = Wpf-Brush '#FFD65A'
        $win.FindName('BtnObsDel').Visibility = [System.Windows.Visibility]::Collapsed
    }
    $win.FindName('BtnObsTest').Add_Click({
        $portNum = 0
        if (-not [int]::TryParse($obsPortBox.Text, [ref]$portNum) -or $portNum -lt 1 -or $portNum -gt 65535) { $portNum = [int]$script:Settings.ObsPort }
        $sec = $null
        if ($obsPwBox.SecurePassword.Length -gt 0) { $sec = $obsPwBox.SecurePassword }
        else { $sec = Load-ObsCredentialSecure }
        if ($null -eq $sec) {
            $obsTestResult.Text = T 'ObsTestNoPw'
            $obsTestResult.Foreground = Wpf-Brush '#FFB35A'
            return
        }
        $obsTestResult.Text = '...'
        $res = Test-ObsConnection $portNum $sec
        switch ($res) {
            'ok' { $obsTestResult.Text = T 'ObsTestOk'; $obsTestResult.Foreground = Wpf-Brush '#4ADE80' }
            'authfail' { $obsTestResult.Text = T 'ObsTestAuth'; $obsTestResult.Foreground = Wpf-Brush '#FF8A7D' }
            default { $obsTestResult.Text = T 'ObsTestFail'; $obsTestResult.Foreground = Wpf-Brush '#FF8A7D' }
        }
    })
    $win.FindName('BtnObsDel').Add_Click({
        if (-not (Remove-ObsCredential)) {
            $obsTestResult.Text = T 'ObsDelFail'
            $obsTestResult.Foreground = Wpf-Brush '#FF8A7D'
            return
        }
        # The worker holds the password in memory:
        # stop it now, whatever the settings save
        # below does (review F04, v0.83).
        Stop-ObsWorker
        try { $script:ObsShared.Phase = 'stopped' } catch { }
        $obsPwState.Text = T 'DlgObsPwNone'; $obsPwState.Foreground = Wpf-Brush '#FFD65A'
        $obsPwBox.Visibility = [System.Windows.Visibility]::Visible
        $win.FindName('LblObsPw').Visibility = [System.Windows.Visibility]::Visible
        $win.FindName('BtnObsDel').Visibility = [System.Windows.Visibility]::Collapsed
        if ($script:Settings.ObsCredId -ne '') {
            $candDel = Copy-Settings $script:Settings
            $candDel.ObsCredId = ''
            if (Update-Settings $candDel) { Restart-ObsWorker }
            else {
                $obsTestResult.Text = T 'ObsDelSaveFail'
                $obsTestResult.Foreground = Wpf-Brush '#FFB35A'
            }
        }
    })
    $st = @{ Allow = @(); Cams = @(); SmallMics = @(); SmallCams = @() }
    foreach ($id in @($script:Settings.CameraAllowList)) {
        $nm = $id
        try {
            $dev = Get-PnpDeviceById $id
            if ($dev -and $dev.FriendlyName) { $nm = $dev.FriendlyName }
        } catch { }
        $st.Allow += [pscustomobject]@{ Label = $nm; Id = $id }
        [void]$list.Items.Add($nm)
    }
    try {
        $all = Get-AllPnpDevices
        $devs = @()
        $rc = Get-PnpDevicesByClass 'Camera' $all
        if ($rc.State -eq 'ok') { $devs += @($rc.Devices) }
        $ri = Get-PnpDevicesByClass 'Image' $all
        if ($ri.State -eq 'ok') { $devs += @($ri.Devices) }
        $seen = @{}
        foreach ($dv in $devs) {
            if ($seen.ContainsKey($dv.InstanceId)) { continue }
            $seen[$dv.InstanceId] = $true
            $st.Cams += $dv
            [void]$camCombo.Items.Add($dv.FriendlyName)
        }
    } catch { }
    if ($camCombo.Items.Count -gt 0) { $camCombo.SelectedIndex = 0 }
    $smallMicCombo = $win.FindName('SmallMicCombo')
    $smallCamCombo = $win.FindName('SmallCamCombo')
    $st.SmallMics += [pscustomobject]@{ Label = (T 'DlgNone'); Id = '' }
    [void]$smallMicCombo.Items.Add((T 'DlgNone'))
    try {
        foreach ($mid in @([PrivacyGuard.MicControl]::GetCaptureEndpointIds())) {
            $mlab = Get-EndpointLabel $mid
            $st.SmallMics += [pscustomobject]@{ Label = $mlab; Id = [string]$mid }
            [void]$smallMicCombo.Items.Add($mlab)
        }
    } catch { }
    $smallMicCombo.SelectedIndex = 0
    for ($si = 0; $si -lt $st.SmallMics.Count; $si++) {
        if ($st.SmallMics[$si].Id -eq [string]$script:Settings.SmallMicId) { $smallMicCombo.SelectedIndex = $si }
    }
    $st.SmallCams += [pscustomobject]@{ Label = (T 'DlgNone'); Id = ''; CamName = '' }
    [void]$smallCamCombo.Items.Add((T 'DlgNone'))
    foreach ($dv2 in @($st.Cams)) {
        $st.SmallCams += [pscustomobject]@{ Label = $dv2.FriendlyName; Id = [string]$dv2.InstanceId; CamName = [string]$dv2.FriendlyName }
        [void]$smallCamCombo.Items.Add($dv2.FriendlyName)
    }
    $smallCamCombo.SelectedIndex = 0
    for ($si = 0; $si -lt $st.SmallCams.Count; $si++) {
        if ($st.SmallCams[$si].Id -eq [string]$script:Settings.SmallCamId) { $smallCamCombo.SelectedIndex = $si }
    }
    $win.FindName('BtnAddCam').Add_Click({
        $idx = $camCombo.SelectedIndex
        if ($idx -lt 0 -or $idx -ge $st.Cams.Count) { return }
        $dv = $st.Cams[$idx]
        if (@($st.Allow | ForEach-Object { $_.Id }) -contains $dv.InstanceId) { return }
        $st.Allow += [pscustomobject]@{ Label = $dv.FriendlyName; Id = $dv.InstanceId }
        [void]$list.Items.Add($dv.FriendlyName)
    })
    $win.FindName('BtnDelCam').Add_Click({
        $idx = $list.SelectedIndex
        if ($idx -lt 0) { return }
        $list.Items.RemoveAt($idx)
        $st.Allow = @($st.Allow | Where-Object { $_ -ne $st.Allow[$idx] })
    })
    $win.FindName('BtnLog').Add_Click({
        try { Start-Process notepad.exe -ArgumentList ('"' + $LogPath + '"') | Out-Null } catch { }
    })
    $win.FindName('BtnSaveSettings').Add_Click({
        $cand = Copy-Settings $script:Settings
        $cand.Appearance = if ($rbShiro.IsChecked) { 'Shiro' } else { 'Plain' }
        $cand.Language = if ($rbEn.IsChecked) { 'en' } else { 'ja' }
        $cand.EnablePnpDeviceControl = [bool]$chkPnp.IsChecked
        $cand.ObsEnabled = [bool]$chkObs.IsChecked
        $portNum = 0
        if ([int]::TryParse($obsPortBox.Text, [ref]$portNum) -and $portNum -ge 1 -and $portNum -le 65535) { $cand.ObsPort = $portNum }
        $credTouched = $false; $credHad = $false; $credBak = $null
        if ($obsPwBox.SecurePassword.Length -gt 0) {
            # Rollback material for F06 (v0.83): if the
            # settings save fails after the credential
            # was replaced, the old credential goes back.
            $credBakFailed = $false
            try {
                $credPath0 = Get-ObsCredPath
                if (Test-Path -LiteralPath $credPath0 -PathType Leaf) { $credHad = $true; $credBak = [System.IO.File]::ReadAllBytes($credPath0) }
            } catch { $credBak = $null; $credBakFailed = $credHad }
            if ($credBakFailed) {
                # Without a readable backup there is no
                # rollback, so never overwrite (review
                # F06, v0.84): stop the save here.
                $obsTestResult.Text = T 'ObsSaveFail'
                $obsTestResult.Foreground = Wpf-Brush '#FF8A7D'
                return
            }
            $credTouched = $true
            # Credential first (review section 3): only
            # when the encrypted file is safely stored does
            # the settings save point at it. A credential
            # failure aborts the whole settings save.
            if (-not (Save-ObsCredential $obsPwBox.SecurePassword)) {
                $obsTestResult.Text = T 'ObsSaveFail'
                $obsTestResult.Foreground = Wpf-Brush '#FF8A7D'
                return
            }
            $cand.ObsCredId = 'obs'
        }
        $cand.CameraAllowList = @($st.Allow | ForEach-Object { $_.Id })
        $smi = $smallMicCombo.SelectedIndex
        if ($smi -ge 0 -and $smi -lt $st.SmallMics.Count) { $cand.SmallMicId = $st.SmallMics[$smi].Id }
        $sci = $smallCamCombo.SelectedIndex
        if ($sci -ge 0 -and $sci -lt $st.SmallCams.Count) { $cand.SmallCamId = $st.SmallCams[$sci].Id; $cand.SmallCamName = $st.SmallCams[$sci].CamName }
        if (Update-Settings $cand) {
            Apply-GuiAppearance
            Apply-GuiLanguage
            Restart-ObsWorker
            $win.Close()
        } elseif ($credTouched) {
            # The settings did not save, so the new
            # password must not stay behind alone
            # (review F06, v0.83): restore the old
            # credential file, or remove the new one.
            $rolledBack = $false
            try {
                if ($credHad -and $null -ne $credBak) { [System.IO.File]::WriteAllBytes((Get-ObsCredPath), $credBak); $rolledBack = $true }
                else { $rolledBack = [bool](Remove-ObsCredential) }
            } catch { $rolledBack = $false }
            if ($rolledBack) { $obsTestResult.Text = T 'ObsSetSaveFail' } else { $obsTestResult.Text = T 'ObsRollbackFail' }
            $obsTestResult.Foreground = Wpf-Brush '#FF8A7D'
        }
        # If the save failed, keep the dialog open (review G8)
        # so the previous settings are not silently replaced
        # on screen by values that were never stored.
    })
    $win.FindName('BtnCancelSettings').Add_Click({ $win.Close() })
    [void]$win.ShowDialog()
}


function Get-MicRecInfo {
    # Reads the mute record once per refresh and hands the
    # facts to the row builder and the overall judgement.
    # An unreadable record fails CLOSED (v0.30, review J2):
    # it blocks every mic toggle, never silently unblocks.
    # RecordId is the endpoint the record belongs to (''
    # when there is no usable record).
    try {
        $ms = Load-MuteState
        if ($ms.State -eq 'ok' -and $null -ne $ms.Record) {
            return [pscustomobject]@{ State = 'ok'; RecordId = [string]$ms.Record.EndpointId; Blocked = $false; Corrupt = $false }
        }
        if ($ms.State -eq 'corrupt' -or $ms.State -eq 'error') {
            return [pscustomobject]@{ State = $ms.State; RecordId = ''; Blocked = $true; Corrupt = $true }
        }
    } catch {
        return [pscustomobject]@{ State = 'error'; RecordId = ''; Blocked = $true; Corrupt = $true }
    }
    return [pscustomobject]@{ State = 'missing'; RecordId = ''; Blocked = $false; Corrupt = $false }
}

function Get-MicDevices($snap, [string]$keepId = '') {
    # The device-first mic model (v0.30): every enabled
    # capture endpoint, with its own mute state and the
    # sessions grouped under it. Devices in use come first.
    # A device whose mute cannot be read keeps Muted = $null
    # and its toggle stays disabled: unknown is never shown
    # as a state it is not. Sessions whose endpoint is not
    # in the enumerated list (it vanished in between) still
    # get a row, with Muted = $null.
    $devs = @()
    try {
        if (Ensure-MicControl) {
            $ids = @([PrivacyGuard.MicControl]::GetCaptureEndpointIds())
            foreach ($id in $ids) {
                $apps = @($snap.MicNow.Apps | Where-Object { $_.EndpointId -eq $id })
                $sys = @($snap.MicNow.System | Where-Object { $_.EndpointId -eq $id })
                $devs += [pscustomobject]@{
                    Id = $id
                    Label = (Get-EndpointLabel $id)
                    Muted = (Get-MicMuted $id)
                    Apps = $apps
                    System = $sys
                }
            }
            $known = @($devs | ForEach-Object { $_.Id })
            $leftApps = @($snap.MicNow.Apps | Where-Object { $known -notcontains $_.EndpointId })
            $leftSys = @($snap.MicNow.System | Where-Object { $known -notcontains $_.EndpointId })
            $leftIds = @(($leftApps + $leftSys) | ForEach-Object { $_.EndpointId } | Select-Object -Unique)
            foreach ($lid in $leftIds) {
                $la = @($leftApps | Where-Object { $_.EndpointId -eq $lid })
                $ls = @($leftSys | Where-Object { $_.EndpointId -eq $lid })
                $lbl = ''
                if ($la.Count -gt 0) { $lbl = $la[0].Device } elseif ($ls.Count -gt 0) { $lbl = $ls[0].Device }
                $devs += [pscustomobject]@{ Id = $lid; Label = $lbl; Muted = $null; Apps = $la; System = $ls }
            }
        }
    } catch { }
    $withApps = @($devs | Where-Object { $_.Apps.Count -gt 0 })
    $withSys = @($devs | Where-Object { $_.Apps.Count -eq 0 -and ($_.System.Count -gt 0 -or $_.Id -eq $keepId) })
    $idle = @($devs | Where-Object { $_.Apps.Count -eq 0 -and $_.System.Count -eq 0 -and $_.Id -ne $keepId })
    return @($withApps) + @($withSys) + @($idle)
}


function New-WpfMicNoteRow([string]$text, [bool]$withButton, [string]$deviceId) {
    # An orange note row inside the mic device list. With a
    # button, the button runs the record restore for the
    # recorded device. Built like New-WpfRow: every Add
    # voided, only the Border returned (review G2).
    $border = New-Object System.Windows.Controls.Border
    $border.BorderBrush = Wpf-Brush '#26314A'
    $border.BorderThickness = New-Object System.Windows.Thickness(0, 0, 0, 1)
    $border.Padding = New-Object System.Windows.Thickness(26, 4, 2, 7)
    $panel = New-Object System.Windows.Controls.StackPanel
    $tb = New-Object System.Windows.Controls.TextBlock
    $tb.Text = $text
    $tb.FontSize = 10.5
    $tb.Foreground = Wpf-Brush '#FFB35A'
    $tb.TextWrapping = 'Wrap'
    [void]$panel.Children.Add($tb)
    if ($withButton) {
        $btn = New-Object System.Windows.Controls.Button
        $btn.Content = T 'RecBtn'
        $btn.Height = 26
        $btn.Margin = New-Object System.Windows.Thickness(0, 6, 0, 0)
        $btn.FontSize = 11.5
        $btn.Background = Wpf-Brush '#22304A'
        $btn.Foreground = Wpf-Brush '#EDF1F7'
        $btn.BorderBrush = Wpf-Brush '#2E3B52'
        $rid = $deviceId
        $btn.Add_Click({ Start-GuiChildProcess '-UnmuteMic' $rid; Invalidate-GuiRows }.GetNewClosure())
        [void]$panel.Children.Add($btn)
    }
    $border.Child = $panel
    return $border
}

function New-WpfMicAppRow($a, [bool]$isSystem) {
    # One app (or system) line under its device row,
    # indented, with no toggle: the toggle lives on the
    # device row it belongs to (v0.30).
    $border = New-Object System.Windows.Controls.Border
    $border.BorderBrush = Wpf-Brush '#26314A'
    $border.BorderThickness = New-Object System.Windows.Thickness(0, 0, 0, 1)
    $border.Padding = New-Object System.Windows.Thickness(26, 5, 2, 5)
    $panel = New-Object System.Windows.Controls.StackPanel
    $nm = New-Object System.Windows.Controls.TextBlock
    $nm.Text = if ($a.Owner) { $a.Owner } else { T 'RowUnknownApp' }
    $nm.FontSize = 12.5
    $nm.Foreground = Wpf-Brush '#C7D0DE'
    [void]$panel.Children.Add($nm)
    $sub = ''
    if ($isSystem) { $sub = T 'RowSystem' }
    elseif ($a.Estimated) { $sub = (T 'RowEstimated').Trim() }
    if ($sub) {
        $st = New-Object System.Windows.Controls.TextBlock
        $st.Text = $sub
        $st.FontSize = 10.5
        $st.Foreground = Wpf-Brush '#93A0B4'
        [void]$panel.Children.Add($st)
    }
    $border.Child = $panel
    return $border
}

function Build-GuiMicRows($devices, $recInfo, $snap) {
    # Device-first rows (v0.30): one row per microphone with
    # its own mute toggle, its apps listed underneath. The
    # record's note and restore button sit on the recorded
    # device's row; a record whose device is not listed (or
    # an unreadable record) puts its note at the top. While
    # a record is open, only the recorded device's toggle
    # stays enabled: the engine would refuse the others.
    $g = $script:Gui
    $rows = @()
    if ($recInfo.Corrupt) {
        $rows += New-WpfMicNoteRow (T 'RecCorrupt') $false ''
    } elseif ($recInfo.State -eq 'ok') {
        $listed = @($devices | Where-Object { $_.Id -eq $recInfo.RecordId }).Count -gt 0
        if (-not $listed) {
            $label = ''
            try { $label = Get-EndpointLabel $recInfo.RecordId } catch { }
            if ([string]::IsNullOrWhiteSpace($label)) { $label = T 'RecMicUnknown' }
            $rows += New-WpfMicNoteRow ((T 'RecOther') -f $label) $true $recInfo.RecordId
        }
    }
    foreach ($d in $devices) {
        $isRec = ($recInfo.State -eq 'ok' -and $d.Id -eq $recInfo.RecordId)
        $ctl = ($null -ne $d.Muted) -and (-not $recInfo.Blocked) -and ($recInfo.State -ne 'ok' -or $isRec)
        $devId = $d.Id
        $handler = { param($on) Start-GuiMicDeviceMute $devId (-not $on) }.GetNewClosure()
        $tog = New-WpfToggle ($d.Muted -eq $false) $ctl $handler $g.SwitchStyle
        $dotHex = '#93A0B4'
        if ($d.Apps.Count -gt 0) { $dotHex = if ($d.Muted -eq $true) { '#FFC83C' } else { '#FF5246' } }
        $st = ''
        if ($d.Muted -eq $true) { $st = (T 'MutedSuffix').Trim() }
        $devRow = New-WpfRow $d.Label $st $dotHex $tog
        if ($d.Apps.Count -eq 0 -and $d.System.Count -eq 0 -and -not $isRec) { $devRow.Opacity = 0.45 }
        $rows += $devRow
        foreach ($a in $d.Apps) { $rows += New-WpfMicAppRow $a $false }
        foreach ($sy in $d.System) { $rows += New-WpfMicAppRow $sy $true }
        if ($isRec -and $d.Muted -eq $false) {
            $rows += New-WpfMicNoteRow (T 'RecMismatch') $true $d.Id
        }
    }
    if ($snap.MicNow.UnknownCount -gt 0) {
        $rows += New-WpfRow (T 'RowUnknownUse') ((T 'RowCount') -f $snap.MicNow.UnknownCount) '#FFC83C' $null
    }
    if ($rows.Count -eq 0) {
        $dotHex = if ($snap.MicNow.State -eq 'ok') { '#2EE678' } else { '#FFC83C' }
        $rows += New-WpfRow (GuiZeroText 'mic' $snap.MicNow.State) '' $dotHex $null
    }
    foreach ($r in $rows) {
        if ($r -isnot [System.Windows.Controls.Border]) { throw 'row build produced a non-Border element' }
    }
    return $rows
}


function Build-GuiCamRows($snap, $camState, $camDevs, $rec, [bool]$pnpOn) {
    # Device-first rows (v0.87, his design): one row
    # per camera with its own toggle, like the
    # microphone card. The toggle acts on that camera
    # only, through the -CameraId child path with
    # -NoConfirm, so no console pick list and no (y/N)
    # typing stands between the click and the
    # operation; the UAC prompt is the only gate left.
    # A camera this tool disabled can always be
    # restored from its toggle; disabling needs the
    # settings master switch plus the allow list,
    # exactly as before. $camDevs is $null when the
    # device enumeration failed: the rows then fall
    # back to the previous app-row form, so a failed
    # enumeration never fakes a device list.
    $g = $script:Gui
    $rows = @()
    if ($null -eq $camDevs) {
        $camRecCount = 0
        if ($rec.State -eq 'ok') { $camRecCount = @($rec.Entries | Where-Object { $_.Kind -eq 'camera' }).Count }
        $fOff = ($camRecCount -gt 0)
        $fUnknown = ($rec.State -eq 'corrupt' -or $rec.State -eq 'error')
        if ($fUnknown) { $fOff = $false }
        # While the device list itself is unknown,
        # these record-based rows are display only:
        # no GUI camera operation starts from here.
        $fCtl = $false
        foreach ($a in @($snap.CamNow.Apps)) {
            $nm = if ($a.Owner) { $a.Owner } else { T 'RowUnknownApp' }
            $st = ''
            if ($a.Device) { $st = $a.Device }
            $tog = if ($fUnknown) { $null } else { New-WpfToggle (-not $fOff) $fCtl { param($on) if ($on) { Start-GuiChildProcess '-EnableCamera' } else { Start-GuiChildProcess '-DisableCamera' }; Invalidate-GuiRows } $g.SwitchStyle }
            $rows += New-WpfRow $nm $st '#FF5246' $tog
        }
    } else {
        $recIds = @{}
        if ($rec.State -eq 'ok') {
            foreach ($e in @($rec.Entries | Where-Object { $_.Kind -eq 'camera' })) { $recIds[[string]$e.InstanceId] = $true }
        }
        $allow = @($script:Settings.CameraAllowList)
        foreach ($cd in @($camDevs)) {
            $apps = @($snap.CamNow.Apps | Where-Object { $_.Device -eq $cd.Name })
            $actuallyOff = ($cd.Prob -eq 22)
            $probUnknown = ($cd.Prob -ne 0 -and $cd.Prob -ne 22)
            $off = $actuallyOff -and $recIds.ContainsKey([string]$cd.Id)
            $otherOff = $actuallyOff -and (-not $off)
            $st = ''
            if ($off) { $st = (T 'CamOffSuffix').Trim() }
            elseif ($otherOff) { $st = (T 'CamOffOtherSuffix').Trim() }
            elseif ($probUnknown -and $cd.Prob -eq -1) { $st = (T 'CamUnknownSuffix').Trim() }
            elseif ($probUnknown) { $st = (T 'CamCheckSuffix').Trim() }
            if ($g.PnpPendingId -and ([string]$cd.Id -eq [string]$g.PnpPendingId)) { if ($g.PnpStuck) { $st = (T 'CamStuckSuffix').Trim() } else { $st = (T 'CamBusySuffix').Trim() } }
            $dotHex = if ($apps.Count -gt 0) { '#FF5246' } else { '#93A0B4' }
            $ctl = $false
            if ($rec.State -eq 'ok') {
                if ($off) { $ctl = $true }
                elseif ((-not $otherOff) -and (-not $probUnknown) -and $pnpOn -and ($allow -contains $cd.Id)) { $ctl = $true }
            }
            if ($g.PnpPendingId) { $ctl = $false }
            $cid = [string]$cd.Id
            $handler = { param($on) if ($on) { Start-GuiChildProcess '-EnableCamera' '' $cid -direct } else { Start-GuiChildProcess '-DisableCamera' '' $cid -direct }; Invalidate-GuiCamRows }.GetNewClosure()
            $tog = New-WpfToggle (-not $actuallyOff) $ctl $handler $g.SwitchStyle
            $devRow = New-WpfRow $cd.Name $st $dotHex $tog
            if ($apps.Count -eq 0) { $devRow.Opacity = 0.45 }
            $rows += $devRow
            foreach ($a in $apps) { $rows += New-WpfMicAppRow $a $false }
        }
    }
    if ($snap.CamNow.UnknownCount -gt 0) {
        $rows += New-WpfRow (T 'RowUnknownUse') ((T 'RowCount') -f $snap.CamNow.UnknownCount) '#FFC83C' $null
    }
    if ($rows.Count -eq 0) {
        $dotHex = if ($camState.Mode -eq 'safe') { '#2EE678' } else { '#FFC83C' }
        $camZero = GuiZeroText 'cam' $snap.CamNow.State
        if ($snap.CamNow.LastReportMs -gt 0) {
            try {
                $chk = [datetimeoffset]::FromUnixTimeMilliseconds([long]$snap.CamNow.LastReportMs).LocalDateTime.ToString('HH:mm')
                $camZero += ((T 'CamLastCheck') -f $chk)
            } catch { }
        }
        $rows += New-WpfRow $camZero '' $dotHex $null
    }
    foreach ($r in $rows) {
        if ($r -isnot [System.Windows.Controls.Border]) { throw 'row build produced a non-Border element' }
    }
    return $rows
}

function Set-WpfSmallFrame($dot, $status, $toggle, $state, [bool]$toggleOn, [bool]$toggleEnabled) {
    switch ($state.Mode) {
        'danger'     { $dot.Foreground = Wpf-Brush '#FF5246'; $status.Foreground = Wpf-Brush '#FF8A7D'; $status.Text = ((T 'SmallInUse') + " $($state.Count)") }
        'muteduse'   { $dot.Foreground = Wpf-Brush '#FFC83C'; $status.Foreground = Wpf-Brush '#FFD65A'; $status.Text = ((T 'SmallInUse') + " $($state.Count)") }
        'safe'       { $dot.Foreground = Wpf-Brush '#2EE678'; $status.Foreground = Wpf-Brush '#4ADE80'; $status.Text = T 'SmallSafe' }
        'unknownuse' { $dot.Foreground = Wpf-Brush '#FFC83C'; $status.Foreground = Wpf-Brush '#FFD65A'; $status.Text = T 'SmallInUse' }
        default      { $dot.Foreground = Wpf-Brush '#FFC83C'; $status.Foreground = Wpf-Brush '#FFD65A'; $status.Text = T 'SmallUnknown' }
    }
    if ($null -ne $toggle) {
        $toggle.IsChecked = $toggleOn
        $toggle.IsEnabled = $toggleEnabled
    }
}

function Write-GuiRefreshError([string]$stage, $err) {
    $g = $script:Gui
    $sig = $stage + ':' + $err.Exception.GetType().Name + ':' + $err.Exception.Message
    if ($sig -ne $g.LastErrorSig) {
        $g.LastErrorSig = $sig
        try { Write-Log 'gui-refresh' $sig 'error' } catch { }
    }
}

function Update-PnpPending {
    # Completion watch for a camera operation
    # started from the GUI (v0.91, reworked in
    # v0.94): called from the 2-second refresh and
    # from a dedicated 200ms timer that runs only
    # while an operation is pending, so the display
    # follows within a fraction of a second instead
    # of up to a full refresh cycle. Exit states
    # are kept apart: exited, still running, and
    # exit not confirmable. A timeout alone never
    # releases the lock (the elevated copy may
    # still be working); it only logs, once. When
    # the copy has exited, only that one camera is
    # re-read; if that re-read cannot place the
    # camera, a full enumeration is scheduled
    # instead of leaving a stale row behind.
    $g = $script:Gui
    if (-not $g) { return }
    if (-not $g.PnpPendingId) {
        if ($g.PendTimer) { try { $g.PendTimer.Stop() } catch { } }
        return
    }
    $exited = $null
    if ($null -eq $g.PnpPendingProc) { $exited = $true }
    else { try { $exited = [bool]$g.PnpPendingProc.HasExited } catch { $exited = $null } }
    if ($exited -eq $false) {
        if (-not $g.PnpTimeoutLogged -and (([DateTime]::UtcNow - $g.PnpPendingSince).TotalSeconds -gt 120)) {
            $g.PnpTimeoutLogged = $true
            Write-Log 'gui' 'camera operation still running after 120s; the lock stays until it exits' 'warn'
            $g.PnpStuck = $true
        }
        return
    }
    if ($null -eq $exited) {
        if (-not $g.PnpUnknownLogged) {
            $g.PnpUnknownLogged = $true
            Write-Log 'gui' 'camera operation exit state could not be confirmed; still treated as running' 'warn'
            $g.PnpStuck = $true
        }
        return
    }
    $pendingCameraId = [string]$g.PnpPendingId
    try { if ($g.PnpPendingProc -and $g.PnpPendingProc.ExitCode -ne 0) { Write-Log 'gui' ('camera operation exit code: ' + $g.PnpPendingProc.ExitCode) 'warn' } } catch { }
    try { if ($g.PnpPendingProc) { $g.PnpPendingProc.Dispose() } } catch { }
    $g.PnpPendingId = ''; $g.PnpPendingProc = $null
    $g.PnpTimeoutLogged = $false; $g.PnpUnknownLogged = $false; $g.PnpStuck = $false
    $foundPending = $false
    try {
        $oneD = Get-PnpDeviceById $pendingCameraId
        if ($oneD -and $g.CamDevKnown) {
            foreach ($cdx in @($g.CamDevCache)) {
                if ($cdx.Id -eq $pendingCameraId) { $cdx.Prob = (Get-DeviceProblemCode $oneD); $cdx.Status = [string]$oneD.Status; $foundPending = $true }
            }
        }
    } catch { }
    if ((-not $foundPending) -or ($oneProb -eq -1)) { $g.CamDevTick = 999 }
    $g.CamRowSig = $null
    if ($g.PendTimer) { try { $g.PendTimer.Stop() } catch { } }
    return $true
}

function Update-GuiNow {
    $g = $script:Gui
    if ($null -eq $g -or $g.Refreshing) { return }
    $g.Refreshing = $true
    try {
        $snap = Get-Snapshot
        $micState = Get-GuiCardState $snap.MicNow
        $camState = Get-GuiCardState $snap.CamNow
        $recInfo = Get-MicRecInfo
        $devices = Get-MicDevices $snap $recInfo.RecordId
        $micDanger = $false
        $micMutedChecked = 0
        foreach ($d in $devices) {
            if ($d.Apps.Count -gt 0) {
                if ($d.Muted -eq $true) { $micMutedChecked++ } else { $micDanger = $true }
            }
        }
        # Muted is claimed only when at least one in-use
        # device was actually checked and every in-use
        # device read as muted (review F01): an empty
        # device list means "could not check", never
        # "all muted".
        $micMutedUse = ($micState.Count -gt 0) -and (-not $micDanger) -and ($micMutedChecked -gt 0)
        $micChipMode = if ($micDanger) { 'danger' } elseif ($micMutedUse) { 'warn' } else { $micState.Mode }
        Set-WpfChip $g.MicChip $g.MicChipText $micChipMode $micState.Text
        Set-WpfChip $g.CamChip $g.CamChipText $camState.Mode $camState.Text
        $g.MicSub.Text = if ($micState.Mode -eq 'danger') { (T 'SubInUse') -f $micState.Count } elseif ($micState.Mode -eq 'safe') { T 'SubNone' } elseif ($micState.Mode -eq 'unknownuse') { T 'ChipUnknownUse' } else { T 'SubFailed' }
        $g.CamSub.Text = if ($camState.Mode -eq 'danger') { (T 'SubInUse') -f $camState.Count } elseif ($camState.Mode -eq 'safe') { T 'SubNone' } elseif ($camState.Mode -eq 'unknownuse') { T 'ChipUnknownUse' } else { T 'SubFailed' }

        # OBS output state (v0.41): read-only facts from
        # the background worker. The card, the small frame
        # and the overall judgement all read the same
        # combined mode, so they can never disagree.
        $obs = Get-ObsDisplayState
        $obsInUse = ($obs.Mode -eq 'inuse')
        $obsCaution = [bool]$script:Settings.ObsEnabled -and ($obs.Mode -ne 'safe' -and $obs.Mode -ne 'inuse')
        $obsSig = @($obs.Mode, $obs.Stream, $obs.Record, $obs.Vcam, $script:GuiLang, [bool]$script:Settings.ObsEnabled) -join '#'
        if ($obsSig -ne $g.ObsScrSig) {
            $g.ObsScrSig = $obsSig
            try {
                switch ($obs.Mode) {
                    'inuse' {
                        Set-WpfChip $g.ScrChip $g.ScrChipText 'danger' (T 'ObsChipInUse')
                        $g.ScrSub.Text = T 'ObsSubInUse'
                    }
                    'safe' {
                        Set-WpfChip $g.ScrChip $g.ScrChipText 'safe' (T 'ObsChipNone')
                        $g.ScrSub.Text = T 'ObsSubNone'
                    }
                    'partial' {
                        Set-WpfChip $g.ScrChip $g.ScrChipText 'warn' (T 'ObsChipPartial')
                        $g.ScrSub.Text = T 'ObsSubPartial'
                    }
                    'authfail' {
                        Set-WpfChip $g.ScrChip $g.ScrChipText 'warn' (T 'ObsChipAuth')
                        $g.ScrSub.Text = T 'ObsSubAuth'
                    }
                    'nocred' {
                        Set-WpfChip $g.ScrChip $g.ScrChipText 'warn' (T 'ObsChipNoCred')
                        $g.ScrSub.Text = T 'ObsSubNoCred'
                    }
                    'off' {
                        Set-WpfChip $g.ScrChip $g.ScrChipText 'warn' (T 'ObsChipOff')
                        $g.ScrSub.Text = T 'ScrSub'
                    }
                    default {
                        Set-WpfChip $g.ScrChip $g.ScrChipText 'warn' (T 'ChipUnconfirmed')
                        $g.ScrSub.Text = T 'ObsSubUnknown'
                    }
                }
                if ([bool]$script:Settings.ObsEnabled) {
                    $fmtState = { param($v) if ($v -eq $true) { T 'ObsOn' } elseif ($v -eq $false) { T 'ObsOff' } else { T 'ObsUnknown' } }
                    $g.ScrBodyText.Text = ((T 'ObsStream') + ': ' + (& $fmtState $obs.Stream) + "`n" +
                        (T 'ObsRecord') + ': ' + (& $fmtState $obs.Record) + "`n" +
                        (T 'ObsVcam') + ': ' + (& $fmtState $obs.Vcam) + "`n" +
                        (T 'ObsBodyNote'))
                } else {
                    $g.ScrBodyText.Text = T 'ScrBody'
                }
            } catch { Write-GuiRefreshError 'obs-card' $_ }
        }
        $g.SScrFrame.Visibility = if ($obs.Mode -eq 'safe' -or $obs.Mode -eq 'inuse') { 'Visible' } else { 'Collapsed' }
        if ($obs.Mode -eq 'safe' -or $obs.Mode -eq 'inuse') {
            $scrSmall = switch ($obs.Mode) {
                'inuse' { [pscustomobject]@{ Mode = 'danger'; Count = 1; Unknown = 0; Text = '' } }
                'safe' { [pscustomobject]@{ Mode = 'safe'; Count = 0; Unknown = 0; Text = '' } }
                default { [pscustomobject]@{ Mode = 'unknown'; Count = 0; Unknown = 0; Text = '' } }
            }
            Set-WpfSmallFrame $g.SScrDot $g.SScrStatus $null $scrSmall $false $false
        }

        # Overall (review G4): red is only for confirmed use.
        # Anything unconfirmed (unknown-owner use, a state that
        # is not ok) is yellow, never a green "safe". The scope
        # of the overall lamp is mic + camera + OBS output
        # (v0.41, only while the OBS link is enabled).
        # The session-confirmed card state counts too
        # (review F01, v0.83): the device list can fail
        # A use whose every device is confirmed muted
        # stays the yellow muted state, never red
        # (v0.84: the card state does not know mute).
        # while sessions still prove use, and that must
        # never reach a green tray.
        $confirmed = $micDanger -or (($micState.Mode -eq 'danger') -and (-not $micMutedUse)) -or ($camState.Count -gt 0) -or $obsInUse
        $caution = ($micState.Unknown -gt 0) -or ($camState.Unknown -gt 0) -or ($snap.MicNow.State -ne 'ok') -or ($snap.CamNow.State -ne 'ok') -or $micMutedUse -or $obsCaution
        if ($null -eq $g.BannerDangerBrush) { $g.BannerDangerBrush = $g.Banner.Background }
        if ($confirmed) {
            $g.Banner.Background = $g.BannerDangerBrush
            $g.BannerText.Text = T 'BannerRecording'
            $g.Banner.Visibility = 'Visible'
        } elseif ($micMutedUse) {
            $g.Banner.Background = Wpf-Brush '#4A3F14'
            $g.BannerText.Text = T 'BannerMuted'
            $g.Banner.Visibility = 'Visible'
        } else {
            $g.Banner.Visibility = 'Collapsed'
        }
        if ($g.Appearance -eq 'Shiro' -and $null -ne $g.ImgSafe) {
            $g.CharImage.Source = if (($confirmed -or $caution) -and $null -ne $g.ImgWarning) { $g.ImgWarning } else { $g.ImgSafe }
        }
        if ($confirmed) { $g.Tray.Icon = $g.IconRed }
        elseif ($caution) { $g.Tray.Icon = $g.IconYellow }
        else { $g.Tray.Icon = $g.IconGreen }

        $micSig = @(
            $snap.MicNow.State
            $snap.MicNow.UnknownCount
            (@($devices) | ForEach-Object { "$($_.Id)=$($_.Muted):$(($_.Apps | ForEach-Object { $_.Owner }) -join ','):$(($_.System | ForEach-Object { $_.Owner }) -join ',')" }) -join '|'
            $recInfo.State
            $recInfo.RecordId
            $script:GuiLang
        ) -join '#'
        if ($micSig -ne $g.MicRowSig) {
            try {
                $rows = Build-GuiMicRows $devices $recInfo $snap
                $g.MicRows.Children.Clear()
                foreach ($r in $rows) { [void]$g.MicRows.Children.Add($r) }
                $g.MicRowSig = $micSig
            } catch { Write-GuiRefreshError 'mic-rows' $_ }
        }

        $rec = Load-Recovery
        $camUnknown = ($rec.State -eq 'corrupt' -or $rec.State -eq 'error')
        # The camera-operation completion watch lives
        # in Update-PnpPending (v0.94): the refresh
        # calls it, and so does the fast pending timer.
        Update-PnpPending
        $pnpOn = [bool]$script:Settings.EnablePnpDeviceControl
        # The camera device list is enumerated at most
        # every 15 refreshes (about 30s): Get-PnpDevice
        # is far too slow for the 2-second loop. Since
        # v0.90 the cache also carries each device's
        # problem code, and the rows follow the device:
        # a camera changed on the Windows side shows
        # its real state within one enumeration cycle,
        # while the recovery record only says who
        # disabled it.
        if ($g.CamDevTick -ge 15) {
            $allC = Get-AllPnpDevices
            if ($allC.State -eq 'ok') {
                $listC = @()
                $seenC = @{}
                foreach ($d in @((Get-PnpDevicesByClass 'Camera' $allC).Devices) + @((Get-PnpDevicesByClass 'Image' $allC).Devices)) {
                    if ($seenC.ContainsKey($d.InstanceId)) { continue }
                    $seenC[$d.InstanceId] = $true
                    $listC += [pscustomobject]@{ Id = [string]$d.InstanceId; Name = [string]$d.FriendlyName; Status = [string]$d.Status; Prob = (Get-DeviceProblemCode $d) }
                }
                $g.CamDevCache = $listC
                $g.CamDevKnown = $true
            } else {
                $g.CamDevKnown = $false
            }
            $g.CamDevTick = 0
        } else { $g.CamDevTick++ }
        $camDevsArg = if ($g.CamDevKnown) { $g.CamDevCache } else { $null }
        $camSig = @(
            $snap.CamNow.State
            (@($snap.CamNow.Apps) | ForEach-Object { "$($_.Owner)@$($_.Device)@$($_.Estimated)" }) -join '|'
            $snap.CamNow.UnknownCount
            ([long]$snap.CamNow.LastReportMs - ([long]$snap.CamNow.LastReportMs % 60000))
            $g.CamDevKnown
            (@($g.CamDevCache) | ForEach-Object { "$($_.Id)=$($_.Status):$($_.Prob)" }) -join '|'
            (@($rec.Entries) | ForEach-Object { $_.InstanceId }) -join '|'
            $rec.State
            (@($script:Settings.CameraAllowList)) -join '|'
            $pnpOn
            $script:GuiLang
        ) -join '#'
        if ($camSig -ne $g.CamRowSig) {
            try {
                $rows = Build-GuiCamRows $snap $camState $camDevsArg $rec $pnpOn
                $g.CamRows.Children.Clear()
                foreach ($r in $rows) { [void]$g.CamRows.Children.Add($r) }
                $g.CamRowSig = $camSig
            } catch { Write-GuiRefreshError 'cam-rows' $_ }
        }

        $regMicId = [string]$script:Settings.SmallMicId
        $g.SmallMicDeviceId = $regMicId
        $smallState = $micState
        if ($micMutedUse) { $smallState = [pscustomobject]@{ Mode = 'muteduse'; Count = $micState.Count; Unknown = $micState.Unknown; Text = $micState.Text } }
        $smallOn = $false
        $smallCtl = $false
        $smallOp = 0.45
        if ($regMicId) {
            $sd = $devices | Where-Object { $_.Id -eq $regMicId } | Select-Object -First 1
            if ($null -ne $sd) {
                if ($null -ne $sd.Muted) {
                    $smallOn = ($sd.Muted -eq $false)
                    $smallCtl = (-not $recInfo.Blocked) -or ($recInfo.RecordId -eq $regMicId)
                }
                if ($sd.Apps.Count -gt 0) { $smallOp = 1.0 }
            }
        }
        Set-WpfSmallFrame $g.SMicDot $g.SMicStatus $g.SMicToggle $smallState $smallOn $smallCtl
        $g.SMicToggle.Opacity = $smallOp
        $regCamId = [string]$script:Settings.SmallCamId
        $regCamOff = $false
        $regCamProb = $null
        $regCamInRec = $false
        if ($regCamId -and $rec.State -eq 'ok') { $regCamInRec = (@($rec.Entries | Where-Object { $_.Kind -eq 'camera' -and $_.InstanceId -eq $regCamId }).Count -gt 0) }
        # v0.91: the small window follows the device
        # itself, like the big rows (v0.90); the
        # record is the fallback while the device
        # list is unknown, and the source of the
        # restore permission.
        $regCamKnown = $false
        if ($regCamId -and $g.CamDevKnown) {
            foreach ($cdx in @($g.CamDevCache)) {
                if ($cdx.Id -eq $regCamId) { $regCamOff = ($cdx.Prob -eq 22); $regCamProb = $cdx.Prob; $regCamKnown = $true }
            }
        }
        if (-not $regCamKnown) { $regCamOff = $regCamInRec }
        $regCamCtl = $false
        if ($regCamId -and -not $g.PnpPendingId) {
            if ($regCamKnown) {
                $regCamCtl = (-not $camUnknown) -and ((($regCamOff -and $regCamInRec)) -or ((-not $regCamOff) -and $pnpOn -and ($rec.State -eq 'ok') -and ((@($script:Settings.CameraAllowList)) -contains $regCamId)))
            } else {
                $regCamCtl = $false
            }
        }
        if ($regCamKnown -and $null -ne $regCamProb -and $regCamProb -ne 0 -and $regCamProb -ne 22) { $regCamCtl = $false }
        $regCamOp = 0.45
        if ($regCamOff) { $regCamOp = 1.0 }
        elseif ($regCamId -and [string]$script:Settings.SmallCamName -and (@($snap.CamNow.Apps) | Where-Object { $_.Device -eq [string]$script:Settings.SmallCamName }).Count -gt 0) { $regCamOp = 1.0 }
        Set-WpfSmallFrame $g.SCamDot $g.SCamStatus $g.SCamToggle $camState (-not $regCamOff) $regCamCtl
        $g.SCamToggle.Opacity = $regCamOp

        $g.LastErrorSig = ''
        # The OBS caution notice (v0.74): once per
        # launch, the first time the big window is up.
        if (-not $g.ObsNoticeDone -and $g.BigWin.IsVisible) {
            $g.ObsNoticeDone = $true
            try { $g.ObsNotice.Visibility = [System.Windows.Visibility]::Visible } catch { }
        }
        # The small window rule (v0.73, the owner's
        # words): never while the big window is out.
        # In the tray, it shows when something is on
        # (mic, camera, a companion app, an OBS
        # output) or when it was chosen on purpose,
        # and stays away when nothing is in use.
        $inUseNow = ($micState.Mode -eq 'danger' -or $micState.Mode -eq 'unknownuse' -or $micMutedUse -or
            $camState.Mode -eq 'danger' -or $camState.Mode -eq 'unknownuse' -or
            $obs.Mode -eq 'inuse' -or $g.ManualSmall -or
            ((@($snap.Apps) | Where-Object { $_.State -eq 'running' }).Count -gt 0))
        if ($g.BigWin.IsVisible) {
            if ($g.SmallWin.IsVisible) { $g.SmallWin.Hide() }
        } elseif ($inUseNow) {
            if (-not $g.SmallWin.IsVisible) { $g.SmallWin.Show(); Position-WpfSmallWindow }
        } else {
            if ($g.SmallWin.IsVisible) { $g.SmallWin.Hide() }
        }
    } catch {
        Write-GuiRefreshError 'update' $_
        try { $g.Tray.Icon = $g.IconYellow } catch { }
    } finally {
        $g.Refreshing = $false
    }
}

function New-WpfImage([string]$path) {
    $bmp = New-Object System.Windows.Media.Imaging.BitmapImage
    $bmp.BeginInit()
    $bmp.UriSource = New-Object System.Uri($path)
    $bmp.CacheOption = [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
    $bmp.EndInit()
    return $bmp
}

function Start-Gui {
    Add-Type -AssemblyName PresentationFramework
    Add-Type -AssemblyName PresentationCore
    Add-Type -AssemblyName WindowsBase
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    $script:Gui = @{
        Refreshing = $false; Exiting = $false; ManualSmall = $false; ObsNoticeDone = $false
        ComboBusy = $false; LastOpacitySave = [datetime]::MinValue; LastBigSizeSave = [datetime]::MinValue; BigSizing = $false; BigRestoring = $false; BigDragAxis = ''; SizingCount = 0; HookAttached = $false; DpiScale = 1.0; FrameEffectOrig = $null
        Appearance = $script:Settings.Appearance
        ImgSafe = $null; ImgWarning = $null; MicRowSig = $null; CamRowSig = $null; CamDevCache = $null; CamDevKnown = $false; CamDevTick = 999; PnpPendingId = ''; PnpPendingProc = $null; PnpPendingSince = [DateTime]::MinValue; PendTimer = $null; PnpTimeoutLogged = $false; PnpUnknownLogged = $false; PnpStuck = $false
        LastErrorSig = ''; BannerDangerBrush = $null; SmallMicDeviceId = ''; ObsScrSig = $null
    }
    $g = $script:Gui
    $script:GuiLang = $script:Settings.Language
    Build-WpfBigWindow
    Build-WpfSmallWindow
    $missing = @()
    foreach ($n in @('MicChip', 'MicRows', 'BannerText', 'CamChip', 'CamRows', 'CharImage', 'OpacitySlider')) {
        if ($null -eq $g[$n]) { $missing += $n }
    }
    if ($missing.Count -gt 0) {
        try { Write-Log 'gui' ('missing controls: ' + ($missing -join ',')) 'error' } catch { }
    }
    try {
        $p = Join-Path $ScriptDir 'shiro-safe.png'
        if (Test-Path $p) { $g.ImgSafe = New-WpfImage $p }
        $p = Join-Path $ScriptDir 'shiro-warning.png'
        if (Test-Path $p) { $g.ImgWarning = New-WpfImage $p }
    } catch { }
    if ($null -ne $g.ImgSafe) { $g.CharImage.Source = $g.ImgSafe }
    try {
        $im = Join-Path $ScriptDir 'icon-mic.png'
        if (Test-Path $im) { $ic = New-WpfImage $im; $g.MicIcon.Source = $ic; $g.SMicIcon.Source = $ic }
        $im = Join-Path $ScriptDir 'icon-cam.png'
        if (Test-Path $im) { $ic = New-WpfImage $im; $g.CamIcon.Source = $ic; $g.SCamIcon.Source = $ic }
        $im = Join-Path $ScriptDir 'icon-scr.png'
        if (Test-Path $im) { $ic = New-WpfImage $im; $g.ScrIcon.Source = $ic; if ($null -ne $g.SScrIcon) { $g.SScrIcon.Source = $ic } }
    } catch { }

    $g.IconGreen = New-GuiOrbIcon ([System.Drawing.Color]::FromArgb(46, 230, 120))
    $g.IconYellow = New-GuiOrbIcon ([System.Drawing.Color]::FromArgb(255, 200, 60))
    $g.IconRed = New-GuiOrbIcon ([System.Drawing.Color]::FromArgb(255, 82, 70))
    $tray = New-Object System.Windows.Forms.NotifyIcon
    $tray.Text = 'BaiYu_rSide'
    $tray.Icon = $g.IconYellow
    $menu = New-Object System.Windows.Forms.ContextMenuStrip
    $miBig = $menu.Items.Add('大きい画面を開く')
    $miBig.Add_Click({ Show-GuiBigWindow })
    $miSmall = $menu.Items.Add('小さい画面を表示')
    $miSmall.Add_Click({ Show-GuiSmallWindow $true })
    [void]$menu.Items.Add('-')
    $miExit = $menu.Items.Add('終了')
    $miExit.Add_Click({ Exit-Gui })
    $tray.ContextMenuStrip = $menu
    $tray.Add_DoubleClick({ Show-GuiBigWindow })
    $tray.Visible = $true
    $g.Tray = $tray
    $g.TrayBigItem = $miBig
    $g.TraySmallItem = $miSmall
    $g.TrayExitItem = $miExit

    Apply-GuiLanguage
    $g.OpacitySlider.Value = $script:Settings.WindowOpacity * 100
    $script:Gui.BigRestoring = $true
    Apply-GuiAppearance
    $script:Gui.BigRestoring = $false
    Update-GuiNow
    Start-ObsWorker

    $timer = New-Object System.Windows.Threading.DispatcherTimer
    $timer.Interval = [TimeSpan]::FromSeconds(2)
    $timer.Add_Tick({ Update-GuiNow })
    $timer.Start()
    $g.Timer = $timer

    # Fast completion watch for camera operations:
    # started when an operation begins, stopped
    # when it completes (v0.94). The normal refresh
    # above stays at 2 seconds.
    $pendTimer = New-Object System.Windows.Threading.DispatcherTimer
    $pendTimer.Interval = [TimeSpan]::FromMilliseconds(200)
    $pendTimer.Add_Tick({ if (Update-PnpPending) { Update-GuiNow } })
    $g.PendTimer = $pendTimer

    $app = [System.Windows.Application]::Current
    if ($null -eq $app) { $app = New-Object System.Windows.Application }
    $app.ShutdownMode = [System.Windows.ShutdownMode]::OnExplicitShutdown
    $app.Run($g.BigWin)
    try { $timer.Stop() } catch { }
    try { $tray.Visible = $false; $tray.Dispose() } catch { }
}

function Start-SplashScreenImage([string]$imagePath) {
    try {
        $sync = [hashtable]::Synchronized(@{ Close = $false })
        $sb = {
            param($sync, $imgPath)
            try {
                Add-Type -AssemblyName System.Windows.Forms
                Add-Type -AssemblyName System.Drawing
                $started = Get-Date
                $form = New-Object System.Windows.Forms.Form
                $form.FormBorderStyle = 'None'
                $form.StartPosition = 'CenterScreen'
                $form.Size = New-Object System.Drawing.Size(345, 500)
                $form.BackColor = [System.Drawing.Color]::FromArgb(10, 14, 24)
                $form.TopMost = $true
                $pic = New-Object System.Windows.Forms.PictureBox
                $pic.Dock = 'Fill'
                $pic.SizeMode = 'StretchImage'
                try { $pic.Image = [System.Drawing.Image]::FromFile($imgPath) } catch { }
                $form.Controls.Add($pic)
                $track = New-Object System.Windows.Forms.Panel
                $track.BackColor = [System.Drawing.Color]::FromArgb(24, 34, 56)
                $track.Location = New-Object System.Drawing.Point(28, 446)
                $track.Size = New-Object System.Drawing.Size(289, 14)
                $seg = New-Object System.Windows.Forms.Panel
                $seg.BackColor = [System.Drawing.Color]::FromArgb(55, 158, 235)
                $seg.Location = New-Object System.Drawing.Point(0, 0)
                $seg.Size = New-Object System.Drawing.Size(100, 14)
                $track.Controls.Add($seg)
                $form.Controls.Add($track)
                $track.BringToFront()
                $timer = New-Object System.Windows.Forms.Timer
                $timer.Interval = 100
                $onTick = {
                    $elapsed = ((Get-Date) - $started).TotalSeconds
                    if ($sync.Close -or $elapsed -gt 60) {
                        $timer.Stop()
                        $form.Close()
                    } else {
                        $seg.Left = [int](($elapsed * 90) % ($track.Width + $seg.Width)) - $seg.Width
                    }
                }.GetNewClosure()
                $timer.Add_Tick($onTick)
                $timer.Start()
                [void]$form.ShowDialog()
            } catch { }
        }
        $rs = [runspacefactory]::CreateRunspace()
        $rs.ApartmentState = 'STA'
        $rs.Open()
        $ps = [powershell]::Create()
        $ps.Runspace = $rs
        [void]$ps.AddScript($sb).AddArgument($sync).AddArgument($imagePath)
        $script:SplashSync = $sync
        $script:SplashRs = $rs
        $script:SplashPs = $ps
        $script:SplashHandle = $ps.BeginInvoke()
    } catch {
        $script:SplashSync = $null
        $script:SplashRs = $null
        $script:SplashPs = $null
        $script:SplashHandle = $null
    }
}

# ---------- main ----------
try {
    if ($ListDevices) { Show-Devices; if ($script:OpFailed) { exit 2 } else { exit 0 } }
    if ($DisableCamera) { Invoke-PnpDisable 'camera'; if ($script:OpFailed) { exit 2 } else { exit 0 } }
    if ($EnableCamera) { Invoke-PnpRestore; if ($script:OpFailed) { exit 2 } else { exit 0 } }
    if ($DisableMic) { Invoke-PnpDisable 'audio'; exit 2 }
    if ($EnableMic) { Invoke-PnpDisable 'audio'; exit 2 }
    if ($MuteMic) { Set-MicMuted $true; if ($script:OpFailed) { exit 2 } else { exit 0 } }
    if ($UnmuteMic) { Set-MicMuted $false; if ($script:OpFailed) { exit 2 } else { exit 0 } }
    if ($UnmuteMicDirect) { Invoke-UnmuteDirect; if ($script:OpFailed) { exit 2 } else { exit 0 } }
    if ($KillApp -ne '') {
        # ON HOLD (v0.13, U2): the name-specified kill is not
        # accepted either while current use cannot be confirmed.
        # Invoke-KillApp itself is unchanged for when it lifts.
        Write-Host 'この操作は現在、利用を保留しています。'
        Write-Host '使用記録だけでは現在の使用を確認できないため、アプリの終了は受け付けていません。'
        exit 2
    }
    if ($Companion) {
        if (-not $script:Settings.CompanionEnabled) {
            Write-Host '連動モードは設定でオフになっています（CompanionEnabled=false）。'
            Write-Host '自動でオンにはしません。メニュー 8 から有効にしてください。'
            exit 2
        }
        Invoke-Companion
        exit 0
    }
    if ($Watch) { Invoke-Watch; exit 0 }
    # v0.21: startup splash (plain design). While it is up,
    # the two in-use monitors start, so the first status is
    # ready sooner. Guarded end to end: a splash failure
    # changes nothing about the startup.
    # v0.29: the interactive launch opens the GUI. WinForms
    # needs STA, so the first process hands over to an STA
    # child and waits for it. -Console keeps the old menu.
    if (-not $Console -and -not $StaChild -and [System.Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') {
        $argLine = '-NoProfile -ExecutionPolicy Bypass -STA -File "' + $script:SelfPath + '" -StaChild -SettingsPath "' + $SettingsPath + '"'
        if ($NoElevate) { $argLine += ' -NoElevate' }
        if ($DryRun) { $argLine += ' -DryRun' }
        try {
            $child = Start-Process powershell.exe -ArgumentList $argLine -Wait -PassThru -ErrorAction Stop
            exit $child.ExitCode
        } catch {
            Write-Host '画面を開けなかったため、そのまま続行します。'
        }
    }
    if (-not $Console) {
        # Single instance (v0.82): checked here,
        # before the splash, so a second launch
        # shows nothing at all. The mutex is kept
        # in $script: scope and held for the whole
        # process lifetime. GUI path only - the
        # console menu and the one-shot children
        # (which exit before this point) are not
        # guarded.
        $createdNew = $false
        $mutexOk = $true
        try { $script:GuiMutex = New-Object System.Threading.Mutex($true, 'BaiYu_rSide_Gui', [ref]$createdNew) } catch { $mutexOk = $false }
        if (-not $mutexOk) {
            # Fail closed (review R02, v0.83): when the
            # single-instance check itself cannot be
            # done, do not risk a second resident copy.
            try { Write-Log 'startup' 'single-instance check failed' 'fatal' } catch { }
            # Code 3, not 0 (review R02, v0.84): a normal
            # second launch exits 0, so the launcher can
            # tell an abnormal stop from a quiet one.
            exit 3
        }
        if (-not $createdNew) { exit 0 }
    }
    $splashStart = Get-Date
    $splashImg = Join-Path $ScriptDir 'splash-shiro.png'
    $useSplashImg = $false
    if (-not $Console -and $script:Settings.Appearance -eq 'Shiro' -and (Test-Path -LiteralPath $splashImg -PathType Leaf)) {
        # Pre-validate the image here (review G6): if it cannot
        # be decoded, fall back to the plain splash instead of
        # showing a dark empty form, and log the choice.
        try {
            Add-Type -AssemblyName System.Drawing
            $tmpImg = [System.Drawing.Image]::FromFile($splashImg)
            $tmpImg.Dispose()
            $useSplashImg = $true
        } catch { }
    }
    try { Write-Log 'splash' ("appearance=$($script:Settings.Appearance) image=$useSplashImg") 'ok' } catch { }
    if ($useSplashImg -and $script:Settings.Appearance -ne 'Plain') {
        Start-SplashScreenImage $splashImg
    } else {
        Start-SplashScreen
    }
    try { Ensure-MicControl } catch { }
    try { Ensure-CamControl } catch { }
    $splashElapsed = ((Get-Date) - $splashStart).TotalMilliseconds
    if ($splashElapsed -lt 1200) { Start-Sleep -Milliseconds (1200 - [int]$splashElapsed) }
    Close-SplashScreen
    if ($Console) { Invoke-Menu } else { Start-Gui }
} catch [System.Management.Automation.PipelineStoppedException] {
    # Ctrl+C: a normal way to stop watching.
    exit 0
} catch {
    # Also record the failure in the log file
    # (v0.76): with a windowless start there is
    # no console to read this from.
    # One record only (review R03, v0.83): the direct
    # append is the fallback for when Write-Log itself
    # failed, and it stays off under DryRun like the
    # rest of the logging.
    $fatalLogged = $false
    $script:LastLogOk = $false
    try { Write-Log 'startup' $_.Exception.Message 'fatal'; $fatalLogged = [bool]$script:LastLogOk } catch { $fatalLogged = $false }
    if ((-not $fatalLogged) -and (-not $DryRun)) { try { Add-Content -LiteralPath (Join-Path $ScriptDir 'privacy-guard-log.txt') -Value ("{0} [startup-fatal] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $_.Exception.Message) -Encoding UTF8 } catch { } }
    Write-Host "エラーが発生しました: $($_.Exception.Message)"
    exit 2
}
