# ugc-video-factory

A Claude Code skill that turns "make an ad" into a repeatable pipeline for short AI product videos (under 10-15 s): brief, script table, cost plan, start frames, clips, edit, delivery.

Two main formats: **REAL UGC** (phone front-camera creator) and **90s romcom/sitcom**. Extra styles: Pixar 3D, claymation, anime, VHS/Y2K, luxury commercial, macro/ASMR.

## What it does
1. **Brief**: asks only what it cannot infer (product, format, length, CTA).
2. **Script table**: one row per shot, a different angle each, pattern interrupt in the first 2 s, lines paced at 2.0-2.7 words per second.
3. **Plan and cost**: shows models, number of images and clips, and credits. **Nothing paid runs until you say yes.**
4. **Frames**: casts a character, builds the scene, makes each start frame. Picks the image model per job (Nano Banana 2.1 for people and scene edits, Seedream 5.5 for skin and film looks, GPT Image 2.5 for labels and text).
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
- An image and video backend. Built and tested on the **Higgsfield MCP** (Nano Banana, Seedream, GPT Image, Kling 3.0). Works with any other backend (fal, Replicate, OpenAI, Gemini, Runway...): the skill maps roles to models, and falls back to copy-paste prompt packs if nothing is connected. See `references/models.md`.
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

## Files
```
skills/ugc-video-factory/
  SKILL.md                  pipeline, rules, model decision table
  references/formats.md     UGC vs sitcom, angle bank, product notes
  references/styles.md      stylised looks and their prompt words
  references/models.md      model picker by role, backend mapping, costs
  references/prompts.md     prompt blocks
  references/qa-and-edit.md checks and ffmpeg commands
```

## Notes
Model names, credit costs and quality claims reflect testing in Nov 2026 and will drift. The skill re-checks the backend's model list and cost endpoint before each plan.

## License
MIT
