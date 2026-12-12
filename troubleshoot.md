# Troubleshooting — Documentary Videos studio by RANAsVFX

Every problem hit while setting up or producing videos with this pack, with cause and the fix that shipped.
Read this before debugging — most traps are environment-specific and repeat. Entries from the 2026-12-12 fresh-clone hardening pass quote the exact errors seen on a clean Windows clone; pipeline rules (hooks, loudness) come from `MASTER-PROMPT.md` / the dossier skills.

---

## 1. Setup & environment

### 1.1 CRLF line endings break every shell script
- **Problem:** `bash -n 00-setup/setup.sh` (and all `00-setup/tools/*.sh`) fails: `syntax error near unexpected token $'\r'` / `line N: syntax error: unexpected end of file`. `bash 00-setup/setup.sh` dies the same way, so a fresh clone cannot set up at all.
- **Cause:** Scripts were authored/committed with CRLF endings (Windows). Bash treats `\r` as a token character: quotes never close, lines fuse, parsers run off EOF.
- **Fix:** Converted all `.sh` files to LF and pinned them in `.gitattributes` (`*.sh text eol=lf`) so commit/checkout can never reintroduce CRLF. Verify with `bash -n` per file (CI Lint does this). If you edit scripts on Windows, confirm your editor/tool writes LF.

### 1.2 `setup.sh` is Bash on Linux/macOS/cloud — Windows needs Git Bash + a spaceless path
- **Problem:** `setup.sh` uses `apt-get`/`brew`, `nproc`, `sed`, `tee`; PowerShell cannot run it, and clones under paths with spaces break tools that tokenize paths naively.
- **Cause:** The pack targets agent cloud containers and Linux/macOS boxes (`setup.sh` header); Windows is a secondary dev host.
- **Fix:** Run setup from Git Bash (`bash 00-setup/setup.sh`), clone to a spaceless path (e.g. `$env:TEMP\documentary-videos-studio`), and chain PowerShell commands with `;` (PowerShell 5.1 has no `&&`). For still-render proof on Windows hosts where local launch is blocked, use the Render smoke workflow (§4.1).

### 1.3 First render downloads a browser — needs internet and disk
- **Problem:** First `remotion still/render` hangs or fails offline: Remotion downloads Chrome Headless Shell (~85 MB zip, ~160 MB extracted) into `00-setup/engine/node_modules/.remotion/`.
- **Cause:** No browser is vendored; `remotion.config.ts` only auto-detects a pre-installed one under `/opt/pw-browsers` (cloud containers usually have it).
- **Fix:** Allow network on first render and keep the `.remotion` cache (deleting it forces a re-download). If a previous download was interrupted, see §4.1 before re-running.

## 2. Dependencies

### 2.1 Python dependencies were undeclared
- **Problem:** Fresh-clone tools fail with `ModuleNotFoundError: No module named 'numpy'` / `'PIL'` / `'pocketsphinx'`; imports exist in `make_textures.py`, `make_sfx_dossier.py`, `mix.py`, `prep_prints.py`, `contact_sheets.py`, `voice/align.py` but no manifest listed them.
- **Cause:** `setup.sh` installed them ad-hoc (`pip install numpy pillow`, pocketsphinx best-effort) with versions unpinned and undiscoverable outside the script.
- **Fix:** [`requirements.txt`](requirements.txt) (`numpy>=1.26`, `Pillow>=10.0`, `pocketsphinx>=5.0`); `setup.sh` now installs from it first, keeping the inline `numpy pillow` fallback. Manual setup: `pip install -r requirements.txt`.

### 2.2 Lockfile was git-ignored — installs not reproducible
- **Problem:** `00-setup/engine/package-lock.json` was in `.gitignore`, so every fresh clone resolved dependency versions from scratch (`setup.sh` runs `npm install`); CI-style `npm ci` was impossible.
- **Cause:** Lockfile treated as generated noise instead of the reproducibility contract for pinned Remotion/React versions.
- **Fix:** Removed the ignore line and committed the lockfile (regenerated via `npm install`). Setup still runs `npm install` (respects the lock); CI uses `npm ci`. Never hand-edit the lockfile.

### 2.3 pocketsphinx is optional — alignment degrades, it must not hard-fail
- **Problem:** `voice/align.py` imports `pocketsphinx` at module top; without it, alignment crashes.
- **Cause:** pocketsphinx installs are platform-sensitive (wheels vs source build).
- **Fix:** By design: `setup.sh` warns (`aligner fallback (silence-map)`) and continues; `trim.py` + the ffmpeg silence map still produce usable chapter timing. Install pocketsphinx only where word-level alignment is needed.

### 2.4 `edge-tts` fails with `SSL: CERTIFICATE_VERIFY_FAILED` behind a proxy
- **Problem:** `edge-tts` raises `aiohttp.client_exceptions.ClientConnectorCertificateError: Cannot connect to host speech.platform.bing.com:443 ssl:True [SSLCertVerificationError: ... unable to get local issuer certificate]`.
- **Cause:** `edge_tts.network.SSL_CTX` initializes `ssl.create_default_context(cafile=certifi.where())` and ignores `SSL_CERT_FILE`.
- **Fix:** Load `os.environ["SSL_CERT_FILE"]` into `edge_tts.network.SSL_CTX` before calling `Communicate`:
  ```python
  import os, edge_tts.network, edge_tts.communicate
  if os.environ.get("SSL_CERT_FILE"):
      edge_tts.network.SSL_CTX.load_verify_locations(cafile=os.environ["SSL_CERT_FILE"])
      edge_tts.communicate.SSL_CTX = edge_tts.network.SSL_CTX
  ```

## 3. Build & typecheck

### 3.1 The WW2 example does not build in place — by design, but undocumented
- **Problem:** Copying `02-videos/_example-ww2/World.tsx` into the engine as-is fails: its imports (`../../styles/dossier/kit`, `../../../public/map1938.json`) only resolve from `engine/src/videos/<slug>/`, `map1938.json` is a generated basemap product (absent from a fresh clone), and the photos it references are viewer-owned and excluded. It is also outside the engine tsconfig (`include: ["src"]`), so `npm run check` never typechecks it.
- **Cause:** The sample is a reference implementation authored for the per-video source folder, stored beside the ledger; required runtime assets are generated/supplied per video.
- **Fix:** Study it in place ("don't copy its layout" — its README); to build from it, place the file under `00-setup/engine/src/videos/<slug>/`, generate the map (`fetch_basemap.sh` + `make_map.py` → `public/map<name>.json`), add your prints, register the composition in `Root.tsx`, and typecheck. New videos should use `MapBase` rather than its hardcoded `deg()` projection.

### 3.2 Remotion hooks rule
- **Problem:** Runtime crashes when a component returns early before calling hooks (`useCurrentFrame`, `spring`, …).
- **Cause:** Hook order/count changes between renders violate React's rules — the pipeline skill calls this out explicitly.
- **Fix:** Always call hooks before any `return null` (dossier-pipeline §5). `tsc` will not catch this; QA stills will.

## 4. Runtime

### 4.1 Windows: still/render fails with `spawn EFTYPE` launching the headless browser (2026-12-12)
- **Problem:** `npx remotion still SelfTest selftest.jpg --frame=90` throws:
  `Error: spawn EFTYPE at ChildProcess.spawn … at makeBrowserRunner (…/@remotion/renderer/dist/browser/BrowserRunner.js:64)` (errno -4028). No output file is written.
- **Cause:** Remotion's first-run zip extractor on Windows left `00-setup/engine/node_modules/.remotion/chrome-headless-shell/win64/chrome-headless-shell-win64/` partially extracted (`ABOUT` and a truncated `chrome-headless-shell.exe` without the required `.dll` / `.pak` / `icudtl.dat` sibling files), even though `chrome-headless-shell-win64.zip` downloaded intact. (If a host policy blocks execution in user-writable folders even after clean extraction, use Linux/macOS or the `Render smoke` CI workflow.)
- **Fix:** Extract `chrome-headless-shell-win64.zip` cleanly with 7-Zip and re-run `remotion still` (verified end-to-end on Windows 11 with a full 126.86 s 1080p render):
  ```powershell
  7z x -y -o"00-setup\engine\node_modules\.remotion\chrome-headless-shell\win64" "00-setup\engine\node_modules\.remotion\chrome-headless-shell\chrome-headless-shell-win64.zip"
  ```

### 4.2 PowerShell masks native exit codes and has no `&&`
- **Problem:** `npx remotion …; Write-Output $LASTEXITCODE` printed `0` for a failed still once (npm shim socialized the failure), and Bash one-liners die with `The token '&&' is not a valid statement separator`.
- **Cause:** PowerShell 5.1 lacks `&&`; `npx.cmd`/npm shims and `$LASTEXITCODE` after pipelines are unreliable witnesses (same trap class as `gh`/`git` stderr surfacing as `NativeCommandError`).
- **Fix:** Judge renders by the output file's existence/size (and `ffprobe`), chain with `;`, and prefer `cmd /c "npx …"` or direct `node …/remotion-cli.js` when you need a trustworthy exit code.

### 4.3 `render_long.sh` parses CLI output positionally
- **Problem:** Total frames come from `npx remotion compositions | awk '$1==c{print $4}'` — if Remotion changes column order, the chunk loop renders the wrong range or exits `composition not found`.
- **Cause:** No stable machine-readable duration API is used; parsing is positional.
- **Fix:** Current pinned Remotion (4.0.250) output is verified working. On upgrade, re-check `remotion compositions` column order first; the composition duration also lives in `Root.tsx` (`durationInFrames`) as a manual cross-check.

## 5. Media / data pipeline

### 5.1 Sample peak ≠ true peak — loudness targets are the contract
- **Problem:** A mix that passes sample-peak inspection overshoots after encoding; narration/music balance drifts between chunks if mixes are rendered per-chunk.
- **Cause:** Inter-sample (true) peaks are invisible to sample metering, and loudness must be judged on the fully mixed programme.
- **Fix:** Pipeline contract: voice + SFX mixed once (`mix.py` → single `mix.wav`), target −16…−18 LUFS integrated, true peak < −1 dBTP; normalize with `loudnorm=I=-17:TP=-1.5:LRA=11` when outside range. `render_long.sh` renders muted and muxes the one mix at the end precisely to avoid join artefacts.

### 5.2 Basemap host unreachable during setup
- **Problem:** Setup step 6 warns instead of completing (`basemap host unreachable`), or Windows Git Bash `curl` prints `schannel: SEC_E_UNTRUSTED_ROOT`.
- **Cause:** Optional historical-basemap download (1700–2010 borders) needs network access to the source host, and Git Bash's Schannel `curl` ignores `SSL_CERT_FILE`.
- **Fix:** `fetch_basemap.sh` now falls back to Python `urllib.request.urlretrieve` with `cygpath -m` path conversion. If the host is genuinely offline, maps are drawn schematically or from viewer-supplied map images.

### 5.3 `pocketsphinx` exits 1 with `UNKNOWN WORDS`
- **Problem:** `align.py` fails with `UNKNOWN WORDS (add to spoken.json): ['oko', 'serpukhov', 'kosmos']`.
- **Cause:** Proper nouns and acronyms missing from `cmudict-en-us.dict`.
- **Fix:** Add phonetic English approximations in `02-videos/<slug>/vo/spoken.json` (e.g. `{"Oko": "oh co", "Serpukhov": "sir poo cough", "Kosmos": "cosmos"}`) and re-run `align.py`.

## 6. QA & finishing

### 6.1 The agent cannot hear audio
- **Problem:** SFX levels that look right in `timeline.json` gains can still bury or lose narration in the final MP4.
- **Cause:** Agents have no audio perception in this workflow (also stated to viewers in `START-HERE.md`).
- **Fix:** Check loudness objectively (`mix.py` targets + `ffprobe`/loudness pass), ship the trimmed voiceover (`99-exports/<slug>-voiceover-trimmed.mp3`) so viewers can re-balance music/SFX themselves, and accept `mm:ss` revision notes for gain fixes.

### 6.2 Visual QA is frame-based, not vibes-based
- **Problem:** Overlaps, clipped labels, empty desk > 0.5 s during transitions, leftover labels on revisited prints, or wrong-country glows slip into a render.
- **Cause:** Continuous-camera worlds fail locally (bad `t0` drop timing, `TypeLabel` colliding with top-center `Pin`, `Stamp` over dark photo edges, or tight zooms clipping edge labels).
- **Fix:** Drop incoming cards right as the camera arrives, place top `TypeLabel`s above card pins (`top: -40` / `-76`), keep stamps on cream paper regions, hide earlier beat labels when revisiting a print, and inspect both `--scale=0.5` QA stills and 2 s contact sheets (`contact_sheets.py --fps 0.5`). Re-render only affected chunks (`render_long.sh` keeps finished chunks).

## 7. Publishing & repo

### 7.1 No LICENSE file existed
- **Problem:** Fresh clone had no license — reuse terms undefined despite the pack being public.
- **Fix:** Added standard MIT [`LICENSE`](LICENSE) (© 2026 phuchungbhutia / RANAsVFX). Deliverables made with the pack still require public-domain/licensed assets and credits (see README License section).

### 7.2 README duplicated START-HERE verbatim
- **Problem:** `README.md` and `START-HERE.md` were byte-identical 22-line intake guides titled "START HERE" — no project overview, tech stack, scripts reference, or contributor guidance, and guaranteed drift.
- **Cause:** Pack-first authorship (zip for a chat agent), GitHub presentation added later without rewriting.
- **Fix:** README is now the comprehensive meta-prompt document; `START-HERE.md` remains the short viewer intake guide it always was. Keep procedures in `MASTER-PROMPT.md`/skills and *reference* them from both, don't copy between them.

### 7.3 Engine `package.json` placeholder metadata; `private: true` is deliberate
- **Problem:** Engine manifest had no description/license/repository (`"private": true`, bare author).
- **Fix:** Added real description, MIT license, and repository URL. `private: true` stays: this is a Remotion application, not an npm-published library — `private` prevents accidental `npm publish` and matches the pinned-app model. Root has no `package.json` by design (the engine is the only npm project; CI Lint therefore runs in `00-setup/engine`).

### 7.4 Multi-account `gh` and Windows `git push` Schannel errors
- **Problem:** `gh repo create` targets the wrong user when multiple accounts are signed in, or `git push` fails with `schannel: SEC_E_UNTRUSTED_ROOT (0x80090325)` behind a proxy.
- **Cause:** Wrong active account in `gh auth status`, and Git's `schannel` TLS backend ignoring `GIT_SSL_CAINFO`.
- **Fix:** Switch accounts and use Git's `openssl` backend (which honors `GIT_SSL_CAINFO`):
  ```console
  gh auth status
  gh auth switch -u phuchungbhutia
  git -c http.sslBackend=openssl push -u origin main
  ```

---
*Last updated 2026-12-12 alongside the fresh-clone hardening pass (LF shell scripts, requirements.txt, committed lockfile, LICENSE, comprehensive README, CI lint + render smoke). Add an entry whenever a problem costs more than 15 minutes to diagnose.*
