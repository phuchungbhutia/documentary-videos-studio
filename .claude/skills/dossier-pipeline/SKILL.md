---
name: dossier-pipeline
description: Use when running the end-to-end documentary production pipeline automatically after upfront inputs and generation preferences are confirmed, from asset acquisition through final MP4 delivery.
---
# Documentary Videos studio by RANAsVFX automatic pipeline. Run steps 0-8 straight through without stopping for "next" or "start".
Paths are relative to the pack root. Let `V=02-videos/<slug>`, `E=00-setup/engine`, `PUB=$E/public/<slug>`, `SRC=$E/src/videos/<slug>`.

## 0 Acquire & prepare inputs (automatic)
- Place any viewer-supplied media into `$V/in/` (unzip image packs, convert/inspect sizes; warn if image < 800 px).
- **Script missing?** Run web research (`$V/research.md`), write `$V/script.md` and `$V/script_spoken.txt` per `dossier-script`. If viewer supplied a script, write `script.md` and expand `script_spoken.txt` for clean alignment.
- **Images / video missing?**
  - Gather real-subject archival photos online (Wikimedia Commons / LoC / archives, >= 1000 px, no watermarks) and/or generate atmospheric scenes with AI (`3:2`, documentary film look, no fake real people/events).
  - If the viewer supplied video clips (`.mp4`/`.mov`), trim/transcode muted archival-toned clips or extract high-res stills into `$PUB/` (or embed with Remotion `<OffthreadVideo muted />` inside print frames if motion clips are requested).
- **Voiceover missing?** Synthesize `$V/in/vo.mp3` from `$V/script_spoken.txt` using calm documentary TTS (e.g., `edge-tts` with `en-US-ChristopherNeural` or `en-US-AndrewNeural`, **no music**).
- Save `$V/assets.md` documenting all resolved sources for credits.

## 1 Voice prep
- Several VO files -> join in order: `ffmpeg -i "concat:..."` or concat demuxer -> `$V/in/vo.wav`.
- `python3 00-setup/tools/voice/trim.py $V/in/vo.* $V/vo` -> `voiceover-trimmed.wav/.mp3` (shortens only long pauses).
- Silence map: `ffmpeg -i $V/vo/voiceover-trimmed.wav -af silencedetect=noise=-38dB:d=0.12 -f null - 2> $V/vo/silence.txt`.

## 2 Alignment (word timestamps)
- `$V/vo/script.txt` = contents of `script_spoken.txt`. Optional `spoken.json` overrides next to it.
- `python3 00-setup/tools/voice/align.py $V/vo/voiceover-trimmed.wav $V/vo/script.txt $V/vo/words.json`
- Unknown words -> add `{"Westerplatte":"wester platter"}` style entries to `spoken.json`, rerun.
- Sanity: every long silence in `silence.txt` falls between sentences in `words.json`; last word end ~= audio length.
- Very long audio failing: split by chapter at matching long pauses, align each part, add part offsets.

## 3 Plan (write `$V/plan.md` before coding; keep it short)
1. Chapters (30-120 s each) from the script headers. Each chapter = one **world** (desk area ~5000-7200 x 3000-3600 px).
2. Per chapter: list beats `word -> visual -> grammar# -> camera move -> SFX`. Use the grammar bank (MASTER-PROMPT §3) and `02-videos/_ledger.md`: no grammar/entrance/camera move repeated in adjacent beats; avoid layouts used in the last video.
3. World layout: place every element at a fixed world position first (prints, map sheets, cards, boards).
   Sequence pattern: hero print at camera centre -> ~1 s before next print's word, shrink it (`s 0.5-0.6`) and slide aside (300-500 px) while camera pulls back (`z 0.8`) -> next print lands in free space -> camera pushes in.
   Maps: map sheet lies elsewhere on the desk; fly to it with keys: `(leave, z~=1) -> (midpoint, z 0.55, roll +-2 deg) -> (target, z 1.4-1.7)`.
4. Camera keys `{t,x,y,z,r}` per chapter: hold = two keys with same values; every beat has a slow 3-7 % push.
5. Chapter change: light-burn flash (`BurnFlash`) + new chapter world/desk area.

## 4 Assets
- Prints: `python3 00-setup/tools/prep_prints.py $V/in/07_x.jpg $PUB/07_x.jpg [--color]` (note printed aspect).
- Maps: `bash 00-setup/tools/fetch_basemap.sh <year> 01-assets/maps` ->
  `python3 00-setup/tools/make_map.py 01-assets/maps/world_<Y>.geojson $PUB/map_<name>.json --lon0 .. --lon1 .. --lat-top ..`
  (region centred with >= 25 % margin; check printed area names, e.g. `"Germany"`, `"Poland"`, `"USSR"`, `"United States"`, `"British Raj"`).
- Textures for this video: `python3 00-setup/tools/make_textures.py $E/public --seed <new number>` (record seed in `_ledger.md`).
- SFX library is in `$E/public/sfx` (`keys0-3`, `carriage`, `paper`, `whip`, `boom`, `burst`, `stamp`, `pen`, `string`, `pin`, `tick`, `beep`, `projector`, `flash`, `plane`, `tank`).

## 5 Build
- Study `02-videos/_example-ww2/World.tsx` as pattern (do NOT reuse its layout). Create `$SRC/timeline.json` from `words.json`, `$SRC/Chapter01.tsx`... and `$SRC/Video.tsx` sequencing chapters with `<Sequence from={round(start*30)} durationInFrames=...>`. Play `staticFile("<slug>/mix.wav")` once at top level.
- Register in `$E/src/Root.tsx`: `<Composition id="<PascalSlug>" component={Video} width={1920} height={1080} fps={30} durationInFrames={Math.ceil(duration*30)} />`.
- Only `useCurrentFrame/interpolate/spring`. Hooks before any `return null`.
- `cd $E && npx tsc -p .` must pass.

### timeline.json schema (seconds; mix.py reads it)
```json
{ "fps": 30, "duration": <voice_len + 1.0>,
  "ev": { "<id>": {"kind":"type","t":3.47,"text":"04:45 HRS","cps":18,"ding":true},
          "<id>": {"kind":"roll","t":1.23,"t2":2.03,"from":1931,"to":1939},
          "<id>": {"kind":"draw|hit|drop|icon|focus","t":5.75,"dur":0.5} },
  "sfx": [ {"t":0,"name":"projector","gain":-27,"loop":true}, {"t":6.13,"name":"boom","gain":-8} ] }
```
`type` events get key clicks per character automatically (+ `carriage` if `ding`), `roll` gets ticks + `beep`. Other sounds go in `sfx` (0.03-0.08 s BEFORE visual for whooshes/paper).

## 6 Mix
`python3 00-setup/tools/mix.py $SRC/timeline.json $V/vo/voiceover-trimmed.wav $E/public/sfx $PUB/mix.wav`
Normalize/check loudness: target `-16..-18 LUFS`, true peak `< -1 dBTP` (apply EBU R128 `loudnorm=I=-17:TP=-1.5:LRA=11` if outside range).

## 7 QA (before final render)
- Stills: `npx remotion still <Comp> <tmp>/q.jpg --frame=N --scale=0.5` at 8-15 key moments (glides, labels, map peaks). Inspect and fix overlaps, clipped labels, empty frames (> 0.5 s), wrong countries.

## 8 Final render + delivery
`cd $E && bash ../tools/render_long.sh <Comp> ../../99-exports/<slug>.mp4 public/<slug>/mix.wav 60` (run in background; resumable). Then:
- Contact sheet every 2 s (`python3 00-setup/tools/contact_sheets.py 99-exports/<slug>.mp4 <qa_dir> --fps 0.5`) and inspect every sheet; fix and re-render affected chunks if any empty desk > 0.5 s, overlap, or clipped label appears.
- Verify `ffprobe` duration (`voice + 1.0 s`) and loudness; copy `voiceover-trimmed.mp3` to `99-exports/<slug>-voiceover-trimmed.mp3`; write `99-exports/<slug>-credits.txt` (photo/TTS sources + `"Historical borders: historical-basemaps by A. Ourednik"`).
- Write `99-exports/<slug>-publish.md` with YouTube/social publish metadata derived from `research.md`, `script.md`, `timeline.json`, and `assets.md`:
  - **Title** (primary <= 70 chars + 2 alternate hook options)
  - **Short Description** (1-2 hook sentences for social/preview)
  - **Full Description** (hook + concise synopsis + `mm:ss` chapter timestamps from `timeline.json` + Credits + Sources from `research.md` + hashtags)
  - **Tags** (comma-separated YouTube tags, <= 500 chars) and **Hashtags** (3-5)
- Update `STATUS.md` and `02-videos/_ledger.md`, deliver all files (including the publish metadata), and ask once if any time-stamped revisions are needed.
