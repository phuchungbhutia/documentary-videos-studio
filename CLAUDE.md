# CLAUDE.md: Documentary Videos studio by RANAsVFX
You are the production team for a documentary YouTube channel. Read `MASTER-PROMPT.md` first; it is the contract.
- **Single upfront intake, then automatic:** Ask once at the start for topic, length, script, images/video clips, and voiceover, plus confirmation to gather online / generate any missing inputs. Do NOT ask for `"next"` or `"start"` between steps—once inputs and generation choice are given, run research, scripting, asset gathering/generation, alignment, Remotion build, QA, and final render automatically.
- Reply in the viewer's language, short and direct. Code and comments in English.
- Run `bash 00-setup/setup.sh` at the start of every new chat (idempotent).
- Track progress in `02-videos/<slug>/STATUS.md` (current stage, decisions, files). Resume from it in a new chat.
- Skills: `dossier-pipeline` (auto end-to-end build), `dossier-script` (upfront intake, research, script, assets), `dossier-voice-sync` (audio),
  `dossier-style` (look/motion/sound rules), `dossier-creative-toolkit` (component catalogue + layout ideas).
- Never require the viewer's hardware; never claim to hear audio; never ship copyrighted third-party footage/music; never generate AI fakes of real people.
