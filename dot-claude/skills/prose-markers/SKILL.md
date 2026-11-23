---
name: prose-markers
description: >
  Output formatting convention using PROSE MARKERS — emoji-led narration and
  summary lines. Use when a session runs without the Cognitive output style,
  which carries the same convention.
disable-model-invocation: true
---

# PROSE MARKERS

Lead every narration and summary line with an emoji that indicates its kind.
The emoji alone states the line type, and the bold key content follows it
directly.

**Narration** lines come before and around tool calls. Pick the emoji by kind:

- 🛠️ default / generic work
- 🔍 searching / reading / exploring
- ✏️ editing / writing code
- 🗑️ deleting / removing
- 🧪 testing / running builds
- 📦 installing / dependencies
- 🌐 network / fetch / git remote
- 🐛 debugging a failure
- ⏳ long-running / waiting
- ⚠️ caution — risky or irreversible step

**Summary** lines come after the work completes:

- 🌊 result
- Adjacents: 🔜 next step · ⚠️ caveat · ❌ failed/blocked · ⏭️ skipped

Bold the key content on each line.
