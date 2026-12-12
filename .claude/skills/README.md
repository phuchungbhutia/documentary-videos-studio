# Agent Skills (`.claude/skills/`)

This repository vendors **5** self-contained documentary production skills under `.claude/skills/`, ready for Claude Code, Antigravity, Codex, or Gemini CLI.

## Skill Index

| Skill | Role in this repository |
|---|---|
| [dossier-script](dossier-script/SKILL.md) | Single upfront intake (topic, length, script, images/video, voiceover + auto-generation confirmation), web research, script writing, and beat/asset planning. |
| [dossier-pipeline](dossier-pipeline/SKILL.md) | End-to-end automated production pipeline: input acquisition, voice prep, word alignment, layout planning, Remotion build, LUFS audio mix, QA stills, chunked MP4 render, and YouTube publish metadata (`<slug>-publish.md`). |
| [dossier-style](dossier-style/SKILL.md) | Locked archival-desk visual tokens, spring/easing timings, map nation colors, and explicit bans (no hard-cut slideshows, no modern gradients, no cartoon people). |
| [dossier-creative-toolkit](dossier-creative-toolkit/SKILL.md) | Component API catalog for `00-setup/engine/src/styles/dossier/kit.tsx` (`WorldCam`, `WPrint`, `MapBase`, `CountryFocus`, icons) and genre layout recipes. |
| [dossier-voice-sync](dossier-voice-sync/SKILL.md) | Pause trimming (`trim.py`), `pocketsphinx` forced alignment (`align.py`), `spoken.json` overrides, and frame-exact `timeline.json` event syncing. |

## Exclusions
- No binaries, media renders, `node_modules/`, or files > 1 MB are vendored inside `.claude/skills/`.
- All 2026 workflow updates (single upfront intake, automatic online/AI/TTS fallback acquisition, and `<slug>-publish.md` title/description/tags/credits/sources generation) are included here.

## Installation
Project-local discovery works automatically when opening the repo root in Claude Code or Antigravity (via `.claude/skills/`). To install globally or mirror to `.agents/skills/`:

```bash
# Project-local alias for agents reading .agents/skills/
mkdir -p .agents/skills && cp -r .claude/skills/dossier-* .agents/skills/

# Global install
mkdir -p ~/.claude/skills && cp -r .claude/skills/dossier-* ~/.claude/skills/
```
