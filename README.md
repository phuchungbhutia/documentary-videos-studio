# Documentary Videos studio by RANAsVFX

**Automated archival documentary video production studio & skills (Remotion + word-aligned voiceover + historical maps).**

Dark archival desk, typewriter labels, red pen and strings, living maps with glowing countries and cartoon war icons, and a camera that glides through one continuous space. The viewer gives inputs once (topic, length, script, images/clips, voiceover — anything missing is researched, gathered, or generated), and the agent runs the whole pipeline automatically to a final MP4: no "next" or "start" pauses, no edits on the viewer's machine. Built for true-story channels (crime, incidents, British Raj, 70s–90s, how wars started) where a consistent locked look and word-accurate sync matter more than generic templates. The short intake walkthrough lives in [`START-HERE.md`](START-HERE.md); the full production contract is [`MASTER-PROMPT.md`](MASTER-PROMPT.md).

[![Lint](https://github.com/phuchungbhutia/documentary-videos-studio/actions/workflows/lint.yml/badge.svg)](https://github.com/phuchungbhutia/documentary-videos-studio/actions/workflows/lint.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Node](https://img.shields.io/badge/Node-%3E%3D18-green)](https://nodejs.org/)
[![Remotion](https://img.shields.io/badge/Remotion-4.0.250-blue)](https://www.remotion.dev/)
[![Stars](https://img.shields.io/github/stars/phuchungbhutia/documentary-videos-studio?style=social)](https://github.com/phuchungbhutia/documentary-videos-studio/stargazers)

> No hosted demo or GitHub Pages site — the studio runs inside an agent environment (Claude/cloud container or your own Linux/macOS box); the viewer needs only a browser. Clone it and run `bash 00-setup/setup.sh` (see [Quick Start](#quick-start)).
> Repository: <https://github.com/phuchungbhutia/documentary-videos-studio>

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Project File Structure](#project-file-structure)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Deployment Workflow](#deployment-workflow)
- [Scripts Reference](#scripts-reference)
- [Git Commit Commands](#git-commit-commands)
- [Tutorials & Use Cases](#tutorials--use-cases)
- [Resources](#resources)
- [GitHub Stats](#github-stats)
- [Agent Skills](#agent-skills)
- [Contributing](#contributing)
- [License](#license)
- [Contact & Support](#contact--support)
- [Acknowledgments](#acknowledgments)

## Overview

Long-form documentary videos are slow to assemble by hand: scripting, sourcing archival photos, aligning narration word-by-word, animating maps, mixing SFX, and rendering chapter-by-chunk — with every layout temptation to repeat the last video's grammar. This pack automates that pipeline behind a single upfront intake. The agent installs the environment (`00-setup/setup.sh`, idempotent), confirms inputs once, then runs straight through to delivery. Anti-template discipline comes from `02-videos/_ledger.md`: no grammar, entrance, or camera move repeats in adjacent beats, and layouts from previous videos are tracked. Deliverables in this repo:

| Deliverable | What it is |
|---|---|
| `00-setup/engine/` | Pinned Remotion engine (React + TypeScript): `SelfTest` composition plus the dossier kit (`kit.tsx`, `tokens.ts`) every video is built from |
| `00-setup/tools/` | CPU-only pipeline tools: voice trim/alignment, print prep, maps, procedural textures/SFX, mixing, contact-sheet QA, chunked resumable rendering |
| `.claude/skills/` | Five dossier skills: pipeline, script/intake, voice-sync, locked style, creative toolkit (see [Agent Skills](#agent-skills)) |
| `02-videos/_example-ww2/` | Approved 16.5 s calibration sample ("How WW2 began") — study its grammar, don't copy its layout |
| `MASTER-PROMPT.md` / `CLAUDE.md` / `START-HERE.md` | Production contract, agent rules, and the viewer's quick intake guide |

## Features

- **One-command environment setup** — `00-setup/setup.sh`: system tools (ffmpeg), Python deps from [`requirements.txt`](requirements.txt), pinned engine install, procedural textures/SFX, environment report, optional basemap smoke test, and a self-test (typecheck + still + 2-second render + speed estimate). Idempotent; safe to re-run every chat.
- **Automatic end-to-end pipeline** — `.claude/skills/dossier-pipeline/SKILL.md` steps 0–8: acquire inputs → voice prep → forced alignment → plan (ledger-checked) → Remotion build → mix → QA stills → chunked final render → delivery, with no mid-build pauses.
- **Word-accurate voice sync** — `00-setup/tools/voice/trim.py` (pause trimming) and `voice/align.py` (pocketsphinx forced alignment with `spoken.json` overrides), turning word times into `timeline.json` events (`.claude/skills/dossier-voice-sync/SKILL.md`).
- **Locked archival look** — `00-setup/engine/src/styles/dossier/kit.tsx` + `tokens.ts` (Courier Prime / Libre Baskerville via Fontsource): desk world, typewriter labels, red-pen annotations, map sheets, camera glides; rules in `.claude/skills/dossier-style/SKILL.md`.
- **Historical maps** — `fetch_basemap.sh` + `make_map.py` (borders 1700–2010 → MapBase JSON); unreachable host degrades to schematic/user-supplied maps instead of failing setup.
- **Procedural textures & SFX** — `make_textures.py` (desk/paper/map plate/grain, per-video `--seed`) and `make_sfx_dossier.py` (typewriter, paper, stamp, boom…), mixed by `tools/mix.py` to −16…−18 LUFS / true-peak < −1 dBTP.
- **Chunked, resumable rendering** — `render_long.sh` renders muted 60 s chunks (finished chunks kept), then muxes the full mix once — no audio gaps at joins; `contact_sheets.py` produces QA sheets every 2 s.
- **CI proof** — Lint workflow (engine `npm ci` + `tsc`, Python compile, shell syntax) on every push, plus an on-demand Render smoke workflow that renders a `SelfTest` still on Linux and uploads it as an artifact.

## Tech Stack

| Layer | Technology |
|---|---|
| Video engine | Remotion 4.0.250 + `@remotion/cli` 4.0.250 (`00-setup/engine/package.json`, lockfile committed) |
| UI runtime | React 18.3.1, react-dom 18.3.1 |
| Language / typecheck | TypeScript 5.5.4 (`npm run check` → `tsc -p .`, strict, `src/` only) |
| Fonts | @fontsource/courier-prime 5.3.0, @fontsource/libre-baskerville 5.3.0 |
| Runtime | Node.js >= 18 (setup.sh enforces), npm |
| Media tools | Python 3 + numpy >= 1.26, Pillow >= 10, pocketsphinx >= 5 — see [`requirements.txt`](requirements.txt); ffmpeg / ffprobe |
| Orchestration | Bash (`setup.sh`, `render_long.sh`); agent skills in `.claude/skills/` |

## Project File Structure

```text
documentary-videos-studio/
├── .claude/skills/                 # 5 dossier agent skills (see Agent Skills)
│   ├── dossier-creative-toolkit/   # component catalogue + layout/camera recipes
│   ├── dossier-pipeline/           # automatic end-to-end build (steps 0-8)
│   ├── dossier-script/             # upfront intake, research, script, assets
│   ├── dossier-style/              # locked look/motion/sound rules
│   └── dossier-voice-sync/         # trim, forced alignment, timeline events
├── .github/workflows/
│   ├── lint.yml                    # CI: npm ci + tsc + py_compile + bash -n
│   └── render-smoke.yml            # on-demand: SelfTest still on Linux + artifact
├── 00-setup/
│   ├── engine/                     # Remotion engine (pinned)
│   │   ├── package-lock.json       # committed lockfile (npm ci)
│   │   ├── package.json            # remotion 4.0.250, react 18.3.1, check script
│   │   ├── remotion.config.ts      # entry point; auto-detects /opt/pw-browsers
│   │   ├── tsconfig.json           # strict, include: ["src"]
│   │   └── src/
│   │       ├── index.ts            # registerRoot(Root)
│   │       ├── Root.tsx            # VIDEO-REGISTRY: SelfTest + per-video compositions
│   │       ├── selftest/SelfTest.tsx
│   │       ├── styles/dossier/     # kit.tsx (components), tokens.ts (fonts/theme)
│   │       └── videos/             # per-video compositions live here (<slug>/)
│   ├── tools/
│   │   ├── voice/                  # trim.py, align.py (pocketsphinx)
│   │   ├── bench_render.sh         # render-speed benchmark
│   │   ├── contact_sheets.py       # QA frame sheets every 2 s
│   │   ├── env_report.sh           # writes ENV-REPORT.md (git-ignored)
│   │   ├── fetch_basemap.sh        # historical basemaps 1700-2010 (optional download)
│   │   ├── make_map.py             # geojson -> MapBase JSON
│   │   ├── make_sfx_dossier.py     # synthesized SFX library -> engine/public/sfx
│   │   ├── make_textures.py        # desk/paper/map/grain textures (--seed per video)
│   │   ├── mix.py                  # voice + SFX mix from timeline.json
│   │   ├── prep_prints.py          # archival print treatment
│   │   ├── render_long.sh          # chunked resumable render + final mux
│   │   └── README.md
│   └── setup.sh                    # one-command idempotent setup (bash)
├── 01-assets/                      # viewer-supplied media + maps go here (mostly git-ignored)
├── 02-videos/
│   ├── _example-ww2/               # calibration sample: World.tsx, timeline.json, words.json
│   └── _ledger.md                  # anti-template ledger (grammar/camera/topic history)
├── 99-exports/                     # final MP4s, trimmed voiceover, credits, publish metadata (git-ignored)
├── .gitattributes                  # *.sh pinned to LF (CRLF breaks bash)
├── .gitignore
├── CLAUDE.md                       # agent operating rules for this pack
├── LICENSE                         # MIT
├── MASTER-PROMPT.md                # production contract (read first, every chat)
├── README.md                       # this file
├── START-HERE.md                   # viewer's 2-minute intake guide
├── requirements.txt                # numpy, Pillow, pocketsphinx, edge-tts
└── troubleshoot.md                 # problems & fixes log (read before debugging)
```

Generated at runtime and git-ignored: `00-setup/engine/node_modules/`, `00-setup/engine/public/*` (textures/SFX/maps), `ENV-REPORT.md`, `00-setup/SETUP-OK`, per-video folders under `02-videos/` (except the example + ledger), and `99-exports/*` deliveries.

## Prerequisites

- **Linux/macOS shell or an agent cloud container** — `setup.sh`, `render_long.sh`, and the tools are Bash; setup auto-installs ffmpeg via apt/brew where available. On Windows use Git Bash, clone to a spaceless path, and read [`troubleshoot.md`](troubleshoot.md) §4.1 first (still-rendering on Windows is host-dependent; Linux/macOS/cloud is the supported path).
- **Node.js >= 18 + npm** — enforced by `setup.sh`; engine deps are pinned in `00-setup/engine/package.json` with a committed lockfile.
- **Python 3 + pip** — `pip install -r requirements.txt` (or let `setup.sh` do it): numpy, Pillow, and pocketsphinx (alignment only; setup degrades gracefully without it).
- **ffmpeg + ffprobe** — for trim/alignment silence maps, mixing, chunk muxing, and QA probes.
- **Internet (first run)** — npm packages and Remotion's headless Chromium download; historical basemaps download optionally in setup step 6 (failure only warns).
- CPU rendering only; expect roughly 5–7× video length render time (setup's self-test prints your measured speed into `ENV-REPORT.md`). If you run in a temporary cloud container, download the MP4 as soon as it's delivered.

Stuck? Read [`troubleshoot.md`](troubleshoot.md) before debugging — CRLF shell scripts, the Windows browser-launch failure, and the example's import layout are all logged there with exact errors.

## Quick Start

```console
git clone https://github.com/phuchungbhutia/documentary-videos-studio.git
cd documentary-videos-studio
bash 00-setup/setup.sh
```

Setup installs everything, prints `SETUP OK`, and renders a self-test still to `99-exports/selftest.jpg`. Cheapest smoke check without the full setup (engine only):

```console
cd 00-setup/engine
npm ci
npm run check
```

Then open a new agent chat in the pack root and say *"MASTER-PROMPT.md padho aur kaam shuru karo"* (or the English equivalent) — the agent runs the single upfront intake (topic, length 2–20 min, script, images/clips, voiceover, plus gather/generate confirmation) and then produces the video automatically. See [`START-HERE.md`](START-HERE.md) for the viewer's guide.

## Deployment Workflow

Producing one documentary video, in execution order (full contract: [`MASTER-PROMPT.md`](MASTER-PROMPT.md) §1 and `.claude/skills/dossier-pipeline/SKILL.md`):

1. **Startup:** read `MASTER-PROMPT.md`, `CLAUDE.md`, all `.claude/skills/*/SKILL.md`, and `02-videos/_ledger.md`; run `bash 00-setup/setup.sh` and eyeball `99-exports/selftest.jpg`.
2. **Intake (once):** topic, length, script (or auto-research), images/clips (or gather/generate), voiceover (or TTS) — plus one confirmation to proceed automatically.
3. **Voice prep + alignment:** `python3 00-setup/tools/voice/trim.py`, silence map via ffmpeg, then `voice/align.py` → `words.json` (add `spoken.json` overrides for misaligned names).
4. **Plan:** write `02-videos/<slug>/plan.md` — chapters as worlds (~5000–7200 × 3000–3600 px), beats with grammar # + camera keys, ledger-checked against previous layouts.
5. **Assets:** `prep_prints.py` for photos, `fetch_basemap.sh` + `make_map.py` for maps, fresh `make_textures.py --seed` per video; keep photos viewer-owned/public-domain only.
6. **Build:** create `00-setup/engine/src/videos/<slug>/` (`Chapter*.tsx`, `Video.tsx`, `timeline.json` from `words.json`), register the composition in `src/Root.tsx`, then `cd 00-setup/engine && npx tsc -p .` must pass.
7. **Mix:** `python3 00-setup/tools/mix.py …` → `-16…-18 LUFS`, true peak < −1 dBTP (re-normalize with `loudnorm=I=-17:TP=-1.5:LRA=11` if outside).
8. **QA + render:** stills at 8–15 key moments, fix overlaps/clips; final `bash ../tools/render_long.sh <Comp> ../../99-exports/<slug>.mp4 public/<slug>/mix.wav 60` (chunked/resumable), contact sheets every 2 s, `ffprobe` duration ≈ voice + 1.0 s.
9. **Deliver:** `99-exports/<slug>.mp4`, `<slug>-voiceover-trimmed.mp3`, `<slug>-credits.txt`, and `<slug>-publish.md` (titles, short description, full YouTube description with `mm:ss` chapters/credits/sources, tags, hashtags); update the video's `STATUS.md` and `02-videos/_ledger.md`.

No environment variables are required. `remotion.config.ts` auto-detects a pre-installed headless Chromium under `/opt/pw-browsers` in cloud containers; otherwise Remotion downloads its own on first render.

### Render on demand — GitHub Actions

`.github/workflows/render-smoke.yml` is `workflow_dispatch`-only: Actions → *Render smoke* → *Run workflow*. On `ubuntu-latest` it installs the locked engine, generates textures/SFX, renders the `SelfTest` still at frame 90, asserts 1920×1080, and uploads `selftest-still` (retention 14 days, uploaded even on failure). Use it to prove the engine renders from a fresh clone without a local setup — especially on Windows hosts where local headless launch can be blocked (see [`troubleshoot.md`](troubleshoot.md) §4.1).

## Scripts Reference

| Script | What it does |
|---|---|
| `00-setup/setup.sh` | One-command idempotent setup: tools → Python deps (`requirements.txt`) → engine `npm install` → textures/SFX → `ENV-REPORT.md` → optional basemap → self-test (tsc + still + 2 s render + speed). Inputs: repo tree → outputs: `SETUP-OK`, `ENV-REPORT.md`, `99-exports/selftest.jpg/.mp4`. |
| `00-setup/engine` · `npm run check` | Typecheck: `tsc -p .` over `src/` (strict). Inputs: engine sources → exit 0/1. |
| `00-setup/tools/env_report.sh` | Environment capability report → `ENV-REPORT.md` (tools, Chromium, render speed). |
| `00-setup/tools/bench_render.sh` | Render-speed benchmark helper used during setup/QA. |
| `00-setup/tools/fetch_basemap.sh <year> <dir>` | Downloads historical borders (1700–2010) for a year → `01-assets/maps/` GeoJSON. Optional; warns instead of failing. |
| `00-setup/tools/make_map.py` | Converts basemap GeoJSON to MapBase JSON (`--lon0/--lon1/--lat-top`). |
| `00-setup/tools/make_textures.py <public> --seed N` | Procedural desk/paper/map-plate/grain textures → `engine/public/`. |
| `00-setup/tools/make_sfx_dossier.py <dir>` | Synthesized SFX library (typewriter, paper, stamp, boom…) → `engine/public/sfx/`. |
| `00-setup/tools/prep_prints.py <in> <out> [--color]` | Archival print treatment + aspect handling for photos. |
| `00-setup/tools/voice/trim.py` | Shortens only long pauses in voiceover → trimmed wav/mp3. |
| `00-setup/tools/voice/align.py` | Forced word alignment (pocketsphinx) → `words.json` (+ optional `spoken.json` overrides). |
| `00-setup/tools/mix.py` | Mixes voice + SFX from `timeline.json` → `mix.wav` (loudness targets in pipeline skill). |
| `00-setup/tools/contact_sheets.py <mp4> <dir> --fps 0.5` | QA contact sheets every 2 s for visual inspection. |
| `00-setup/tools/render_long.sh <Comp> <out.mp4> <mix.wav> [chunk=60] [scale=1]` | Chunked resumable muted render + single final mux with `mix.wav`. Run from `00-setup/engine`. |

## Git Commit Commands

```console
git status
git add -A
git commit -m "feat: add chapter world layout for <slug>"
git log --oneline -10
git push
```

Convention: Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`), imperative subject ≤72 chars, one logical change per commit. On PowerShell, chain with `;` instead of `&&`. Never commit generated outputs (`public/` textures/SFX, `ENV-REPORT.md`, `99-exports/`, `node_modules/`) — they are git-ignored by design; `package-lock.json` *is* committed (regenerate with `npm install`, never hand-edit).

## Tutorials & Use Cases

1. **Make your first video from the calibration sample** — open the pack, run `bash 00-setup/setup.sh`, then study `02-videos/_example-ww2/World.tsx` + its `timeline.json`/`words.json` (date card → ship print → map arc → WAR DECLARED stamp) to learn the grammar, check `02-videos/_ledger.md` so your layout differs, and start a chat with the intake answers. The sample lives outside the engine's typecheck scope and needs a generated `map1938.json` — copy its pattern into `engine/src/videos/<slug>/`, don't build it in place (see [`troubleshoot.md`](troubleshoot.md) §3.1).
2. **Add a new composition to the engine** — create `00-setup/engine/src/videos/<slug>/Chapter01.tsx…Video.tsx` sequencing chapters with Remotion `<Sequence>`, play `staticFile("<slug>/mix.wav")` once at top level, register `<Composition id="<PascalSlug>" … />` in `src/Root.tsx` (hooks before any `return null`), then `npx tsc -p .` and QA stills at `--scale=0.5` before the long render.
3. **Regenerate the look/sound bed for a new video** — pick a fresh seed, run `make_textures.py 00-setup/engine/public --seed <n>` (record it in `_ledger.md`), re-run `make_sfx_dossier.py`, prep prints with `prep_prints.py`, align narration with `trim.py` + `align.py`, mix with `mix.py`, and verify loudness/duration with `ffprobe` + contact sheets before delivering revisions at `mm:ss` timestamps.

## Resources

- Pack contract & guides: [`MASTER-PROMPT.md`](MASTER-PROMPT.md) · [`CLAUDE.md`](CLAUDE.md) · [`START-HERE.md`](START-HERE.md) · [`00-setup/tools/README.md`](00-setup/tools/README.md) · [`02-videos/_example-ww2/README.md`](02-videos/_example-ww2/README.md)
- Agent skills: `.claude/skills/dossier-*/SKILL.md` (see [Agent Skills](#agent-skills))
- Problems & fixes: [`troubleshoot.md`](troubleshoot.md) — CRLF bash failures, Windows headless-launch `spawn EFTYPE`, optional basemap/pocketsphinx fallbacks
- [Remotion documentation](https://www.remotion.dev/docs) — compositions, `<Sequence>`, stills/renders, browser download
- [Fontsource](https://fontsource.org/) — Courier Prime / Libre Baskerville packages used by `tokens.ts`
- Historical basemaps: “historical-basemaps by A. Ourednik” (credit line required in deliveries, per pipeline skill)
- Photo sourcing policy: public-domain archives only (Wikimedia Commons, Library of Congress, national archives); AI images for atmospheric scenes only, never fake real people/events

## GitHub Stats

[![Stars](https://img.shields.io/github/stars/phuchungbhutia/documentary-videos-studio?style=social)](https://github.com/phuchungbhutia/documentary-videos-studio/stargazers)
[![Forks](https://img.shields.io/github/forks/phuchungbhutia/documentary-videos-studio?style=social)](https://github.com/phuchungbhutia/documentary-videos-studio/network/members)
[![Issues](https://img.shields.io/github/issues/phuchungbhutia/documentary-videos-studio)](https://github.com/phuchungbhutia/documentary-videos-studio/issues)

Live charts: [commit activity](https://github.com/phuchungbhutia/documentary-videos-studio/graphs/commit-activity) · [contributors](https://github.com/phuchungbhutia/documentary-videos-studio/graphs/contributors) · [pulse](https://github.com/phuchungbhutia/documentary-videos-studio/pulse)

## Agent Skills

Five Claude skills ship in [`.claude/skills/`](.claude/skills/README.md) (already vendored with the pack — no install step; keep the folder at the pack root so `CLAUDE.md` references resolve):

| Skill | Role in this repo |
|---|---|
| `dossier-pipeline` | Automatic end-to-end build, steps 0–8 (acquire → align → plan → build → mix → QA → render → publish metadata) |
| `dossier-script` | Upfront intake, research, script writing, asset planning |
| `dossier-voice-sync` | Trim/alignment workflow and `timeline.json` event generation |
| `dossier-style` | Locked look, motion, camera, and sound rules (tokens, timings, bans) |
| `dossier-creative-toolkit` | `kit.tsx` component catalogue and layout/camera grammar recipes |

## Contributing

1. Fork and branch (`feat/...`, `fix/...`, `docs/...`); keep diffs small and single-purpose.
2. Style: code/comments in English; shell scripts **LF-only** (`.gitattributes` pins `*.sh` — CRLF breaks bash, see [`troubleshoot.md`](troubleshoot.md) §1.1); Remotion components must call hooks before any `return null`; respect the locked style in `dossier-style` unless the change updates it everywhere (skill + `MASTER-PROMPT.md` + kit).
3. Quality gates that must pass: `cd 00-setup/engine && npm ci && npm run check`, `python3 -m py_compile 00-setup/tools/*.py 00-setup/tools/voice/*.py`, `bash -n` on every `.sh` — the Lint workflow runs exactly these. Eyeball a rendered still/contact sheet for any visual change.
4. Generated-file rules: never commit `node_modules/`, `engine/public/` textures/SFX/maps, `ENV-REPORT.md`, `SETUP-OK`, per-video build folders, or `99-exports/` outputs. Do commit `package-lock.json` changes (via `npm install`, never hand-edited) and ledger updates after finished videos.
5. Issues: check [`troubleshoot.md`](troubleshoot.md) first; include exact error text, OS/shell, Node/Python versions, and whether `setup.sh` step numbers point at the failing stage.
6. PR rules: CI Lint green, self-test still inspected for render-affecting changes, `troubleshoot.md` updated when you fix a >15-minute trap.

## License

MIT — see [`LICENSE`](LICENSE). Deliverables produced with this pack keep their own rights: use only public-domain archival photos and properly licensed music/footage (never copyrighted third-party material), and credit sources in `<slug>-credits.txt`.

## Contact & Support

- Maintainer: [@phuchungbhutia](https://github.com/phuchungbhutia) (RANAsVFX pack)
- Bugs & feature requests: [Issues](https://github.com/phuchungbhutia/documentary-videos-studio/issues)
- Discussions are not enabled on this repo — please use Issues.

## Acknowledgments

- Historical borders: [historical-basemaps by A. Ourednik](https://github.com/aourednik/historical-basemaps) (via `fetch_basemap.sh`; required credit in every delivery)
- Public-domain photo archives whose sourcing policy the pipeline follows: Wikimedia Commons, Library of Congress, national archives
- Remotion, Fontsource (Courier Prime / Libre Baskerville), pocketsphinx, NumPy, Pillow, and FFmpeg — upstream tools this pack orchestrates

---
<details>
<summary>README self-assessment (meta-prompt QA)</summary>

- [x] All 21 meta-prompt sections present, in order (title/tagline → badges → repo URL → TOC → overview → features → tech stack → tree → prerequisites → quick start → deployment → scripts → commits → tutorials → resources → stats → agent skills → contributing → license → contact → acknowledgments → this note).
- [x] Commands copied from real sources: `bash 00-setup/setup.sh` (CLAUDE.md/setup.sh), `npm ci` + `npm run check` (engine `package.json`, lockfile committed), tool invocations from `dossier-pipeline` and `00-setup/tools/README.md`.
- [x] Badges resolve: Lint badge backed by `.github/workflows/lint.yml`; Remotion version from `00-setup/engine/package.json`; stars/forks/issues target this existing repo.
- [x] File tree matches the committed tree (generated/ignored dirs marked; lockfile, LICENSE, requirements.txt, workflows included).
- [x] Assumptions/defaults made explicit: MIT + public, no Pages/hosted demo, Discussions disabled, Linux/macOS/cloud as supported render platform with the Windows headless-launch failure documented in `troubleshoot.md` §4.1, engine `private: true` kept (Remotion app, not an npm library), example sample is reference-only (outside tsconfig scope).
</details>
