---
name: dossier-script
description: Use when starting a new documentary video, collecting upfront topic/script/length/media/voice inputs, or automatically researching, scripting, and planning shots and assets.
---
# Writing & Upfront Intake for Documentary Videos studio by RANAsVFX

## Upfront Intake (ask ONCE at the start, then run automatically)
When starting a new video, check what the viewer has already provided and ask **once** (never step-by-step) for all 5 inputs and generation permission:
1. **Topic**: their topic (or offer 10 fresh niche ideas from `_ledger.md`-checked history/crime/war/Raj/70s-90s if they have not chosen one).
2. **Length**: target duration (`2, 3, 5, 8, 10, 12, 15, or 20 min`, default `2 min` if unspecified; share render estimate from `ENV-REPORT.md`).
3. **Script**: supplied script text/file, **or** auto-research & write from scratch.
4. **Images / Video clips**: supplied archive photos/clips (`.zip` or folder), **or** auto-gather public-domain images online + generate atmospheric AI scenes.
5. **Voiceover**: supplied `.mp3`/`.wav`, **or** auto-generate narration with TTS (e.g., `edge-tts`).

Confirm once: *"Are these all the inputs you want to supply, and should I gather/generate anything missing automatically?"*
Once the viewer replies with their inputs and confirmation, **do not ask for `next` or `start` between stages** — run Research → Script → Asset Acquisition → Build → Render straight through to final delivery.

## Topics (if viewer asks for ideas)
Strong topics have: a date, a place you can show on a map, named people, a turning point, and a question the viewer wants answered. Title formulas: `"The [Day/Hour] That [Consequence]"`, `"How [Small Event] Started [Big War]"`, `"The [Crime] Nobody Solved"`, `"Why [Empire] Really [Fell/Left]"`. South-Asia angles (British Raj, Partition, 1971, Karachi/Lahore/Bombay incidents, 80s-90s cases) perform well. Check `02-videos/_ledger.md` to avoid repeats.

## Research (auto-run if script not supplied, or to fact-check)
Search pattern: `<topic> timeline`, `<topic> causes`, `<key person> biography`, `<topic> casualties`, `<topic> map`, `<topic> controversy`. Prefer britannica.com, history.com, bbc.co.uk, ushmm.org, nationalarchives.gov.uk, loc.gov, dawn.com, thehindu.com, university sites, Wikipedia (cross-check). Record lon/lat for places. Flag disagreements in `02-videos/<slug>/research.md`.

## Script (auto-run unless viewer supplied a complete script)
- 150 words/min. Cold open (<= 10 s): drop into the most dramatic moment, then `"But to understand why, we have to go back..."`.
- Sentences of 6-16 words. One idea per sentence. Concrete nouns: dates, places, names, numbers.
- Every 20-30 s give the eye a visual hook: a date (date card), a place (map), a person (print/dossier), a number (big number card), a document (telegram print), a verdict (stamp).
- Chapter headers (`## Chapter 2 - The Spark`) every 60-120 s. Do not read headers aloud.
- Neutral, factual tone; show both sides on disputed facts; no graphic gore; respectful with victims.
- Ending: answer the opening question + one memorable line.
- Always produce `script.md` and `script_spoken.txt` (numbers/symbols/abbreviations spelled out as spoken). If the viewer supplied a script, preserve their wording in `script.md` and derive `script_spoken.txt` + chapter headers if missing.

## Shot & asset list (`assets.md`, auto-resolved)
Break the script into beats (2-5 s each): `mm:ss (est) | words | visual | source`.
- Use any viewer-supplied images or video clips first (verify >= 800 px).
- For missing **real-person / real-event** visuals: gather high-res public-domain/archive photos online (Wikimedia Commons, Library of Congress, National Archives) when online gathering is enabled; otherwise design those beats with archival dossier cards, maps, telegrams, and icons.
- For missing **atmospheric** visuals (interiors, objects, landscapes, empty streets, documents): generate archival documentary images with AI (`Authentic 1980s/1930s ... documentary realism, no readable text, no watermark, 3:2`). Never generate fake photos of real identifiable people or fake specific historical events.
- Target ~1 image/clip per 15-25 s of video; everything else (maps, highlights, icons, cards, labels, SFX) is generated procedurally.
