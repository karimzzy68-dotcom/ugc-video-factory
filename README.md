# ugc-video-factory

A Claude Code skill that turns "make an ad" into a repeatable pipeline for short AI product videos (under 10-15 s): brief, script table, cost plan, start frames, clips, edit, delivery.

Two main formats: **REAL UGC** (phone front-camera creator) and **90s romcom/sitcom**. Extra styles: Pixar 3D, claymation, anime, VHS/Y2K, luxury commercial, macro/ASMR.

## What it does
1. **Brief**: asks the intake questions the project file has not answered (product, character, outfit, room, script format, length, hook, CTA, budget).
2. **Script table**: one row per shot, a different angle each, pattern interrupt in the first 2 s, lines paced at 2.0-2.7 words per second.
3. **Plan and cost**: shows models, number of images and clips, and credits. **Nothing paid runs until you say yes.**
4. **Frames**: casts a character, builds the scene, makes each start frame. Every image is made with Seedream 5.5.
5. **Clips**: one Kling 3.0 clip per shot from its start frame, then checks each (frame sheet plus Whisper transcript).
6. **Edit**: ffmpeg trim, concat, captions, music and end card. Text and music are added in the edit, never in generation.
7. **Log**: saves prompts beside outputs, records spend, adds lessons to your project notes.

## Install
Copy the skill folder into your Claude Code skills directory.

```bash
git clone https://github.com/karimzzy68-dotcom/ugc-video-factory.git
cp -r ugc-video-factory/skills/ugc-video-factory ~/.claude/skills/
```

On Windows PowerShell:

```powershell
git clone https://github.com/karimzzy68-dotcom/ugc-video-factory.git
Copy-Item -Recurse ugc-video-factory\skills\ugc-video-factory $env:USERPROFILE\.claude\skills\
```

Then say "make an ad" or "create a UGC scene" in Claude Code.

## What you need
- Claude Code.
- An image and video backend. Built and tested on the **Higgsfield MCP** (Seedream 5.5, Kling 3.0). Works with any other backend (fal, Replicate, OpenAI, Gemini, Runway...): the skill maps roles to models, and falls back to copy-paste prompt packs if nothing is connected. See `references/models.md`.
- `ffmpeg` for the edit; Whisper (optional) for checking speech.

## Set up your project
Put a `CLAUDE.md` in the folder where you work. The skill reads it first. Include:
- **Product locks**: shape, colour, exact label text, real size in cm, pronunciation, one approved packshot.
- **Approved characters**: only AI-generated creators you own. Never use a real person's face as a reference.
- **Claims rules**: what the ad must not promise.
- **Credentials rule**: keys live in environment variables and are never printed or saved to files.

## Rules built in
- Ask before every paid generation.
- No text, captions or music inside generation prompts.
- Kling 3.0 by default; no silent model switches.
- Inspect every frame before spending video credits.
- Report what was spent, what failed and what is unverified.

## Optional companion skills
These are separate projects by other authors with their own licenses and setup; install them from their own pages. The skill uses them automatically when they are installed and does the step by hand when they are not.
- **rea-video**: reverse-engineers a reference or winning ad (shots, hook, captions, audio, cuts). Use it to turn "make one like this" into a script table. Needs its own CLI, ffmpeg and Python 3.10+.
- **reanimate**: clones an animation, motion graphic or UI insert from a reference into code, for kinetic text, app-screen inserts and end-card animations in the edit.
- **video-studio / earshot**: a polished edit (captions, cutouts, grade, sound design) and audio checks by listening.

## Quick start (5 steps)
1. Install the skill (above) and connect a generator such as the Higgsfield MCP.
2. Make a project folder; copy `templates/PROJECT_CLAUDE.md` into it as `CLAUDE.md` and fill in your product lock, characters and claims rules.
3. Put a product packshot and your character face references in `reference/`.
4. In Claude Code, in that folder, say: *"Make a 15 second UGC ad for [product]. Link CTA."*
5. Approve the script table, then the plan and cost, then watch it build frames, clips and the final edit. Nothing paid runs without your yes.

Full walkthrough with costs and troubleshooting: **[docs/HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md)**.

## Files
```
docs/HOW-IT-WORKS.md        step-by-step workflow, costs, troubleshooting
templates/PROJECT_CLAUDE.md fill-in project file: product lock, characters, rules
templates/SCRIPT_TABLE.md   script table, hook package, A/B CTAs, boundary frames
scripts/check-clip.ps1      free checks: frame sheet, speech end, Whisper transcript
scripts/stitch.ps1          join clips into one 1080x1920, 24 fps video
skills/ugc-video-factory/
  SKILL.md                  pipeline, rules, model decision table, lessons
  references/prompt-library.md  copy-and-fill prompts, motion recreation
  references/owner-workflow.md  order of work, redo rules
  references/intake.md      questions asked every time
  references/character-sheets.md  sheets, start frames, motion
  references/lessons.md     lessons from real production
  references/realism.md     how real creators act, skin block, hooks, wardrobe, checklist
  references/formats.md     UGC, sitcom, short CTA, angle bank, product notes
  references/styles.md      stylised looks and their prompt words
  references/models.md      model picker by role, backend mapping, costs
  references/prompts.md     prompt blocks
  references/qa-and-edit.md checks and ffmpeg commands
```

The scripts are PowerShell (Windows, or `pwsh` on Mac and Linux). They need `ffmpeg` on your PATH; Whisper (`pip install openai-whisper`) is optional.

## Notes
Model names, credit costs and quality claims reflect testing in Nov 2026 and will drift. The skill re-checks the backend's model list and cost endpoint before each plan.

## License
MIT
