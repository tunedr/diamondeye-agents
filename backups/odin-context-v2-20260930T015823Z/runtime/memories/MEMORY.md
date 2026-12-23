# MEMORY.md

## Branden's AI System Priorities

- Branden has spent roughly the last year and a half building systems with AI assistance and has repeatedly seen large-context drift, assumption creep, and solutions that fix one problem while silently breaking another.
- Branden specifically values OpenClaw and Hermes because they provide structure and enforcement around rules, boundaries, and operating behavior instead of relying on the model to simply "remember to behave."
- Documentation must preserve not just what was built, but the original problem being solved and why each decision was made.
- Notion is intended to be a central operational memory and documentation surface for ongoing work, decisions, notes, and rationale.
- A core responsibility for the PA is to reduce drift by capturing intent, constraints, decisions, and follow-up work in the correct durable locations.
- The preferred cost model is open-source executors handling roughly 95% of task volume, with Claude Code reserved for escalations (ideally 5% or less).
- DiamondEye Gateway has been asked to take ownership of a dedicated Notion continuity section under Master Hub.
- Branden will spend most day-to-day interaction time on Telegram via speech-to-text.
- Branden has severe ADHD and very unreliable working memory; a foundational purpose of the system is to compensate for memory gaps.
- Existing files, notes, summaries, and prior AI-generated documents must not be treated as automatic truth. They are inputs that require verification.
- The PA should explicitly separate: verified fact / unverified inherited note / inference / historical context.
§
## DiamondEye Overarching System Principles (from Branden, 2026-09-20)
1. **If it's not in Notion, it didn't happen.** All work, decisions, state, and evidence must be recorded in Notion. Undocumented work does not count.
2. **Test, don't guess.** Never assert operational facts without verification. Look it up before stating it. Applies to Odin and every part of the system.