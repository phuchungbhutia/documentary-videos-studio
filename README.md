# START HERE: Documentary Videos studio by RANAsVFX
Dark archival desk, typewriter labels, red pen and strings, living maps with glowing countries and cartoon war icons,
and a camera that glides through one continuous space. True-story niche: crime, incidents, British Raj, 70s-90s, how wars started.

## How to use (automatic once inputs are given)
1. Open a **new chat** and attach this zip (or open the studio folder).
2. Write: **"MASTER-PROMPT.md padho aur kaam shuru karo."** (or the same in English)
3. The agent installs everything automatically (`00-setup/setup.sh`), shows **Ready**, and asks **once** at the start for your inputs:
   - **Topic** (or pick from 10 ideas)
   - **Length** (`2` to `20` minutes)
   - **Script** (attach/paste, or auto-research & write)
   - **Images / Video clips** (attach `.zip`, or auto-gather online / generate atmospheric AI images)
   - **Voiceover** (attach `.mp3`/`.wav`, or auto-generate via TTS)
4. Confirm once what you supplied and whether missing items should be gathered/generated automatically — the agent runs the entire pipeline straight through to the final MP4 without pausing for `"next"` or `"start"`.
5. Add your music in any editor using the trimmed voiceover (`99-exports/<slug>-voiceover-trimmed.mp3`) if desired, or ask for time-stamped revisions (`mm:ss`).

## Good to know
- Render time depends on CPU speed (shown in `ENV-REPORT.md`, typically ~5–7 × video length).
- If running in a temporary cloud container, **download the MP4 as soon as you get it.**
- Real historical photos are sourced from public-domain archives (Wikimedia Commons, Library of Congress, national archives); AI images are used only for atmospheric scenes.
- The agent cannot hear audio: listen to the SFX levels yourself and ask for louder/softer if needed.
- A new topic? Start a new chat with the updated pack (`02-videos/_ledger.md` prevents duplicate layouts and topics).
