---
name: session-start
description: "DiamondEye PA session-open retrieval: START HERE → dynamic recent forensics + controlling project → active priority → specified runbook."
version: 1.2.0
author: diamondeye
license: private
platforms: [linux]
metadata:
  hermes:
    tags: [DiamondEye, PA, Session, Notion, Governance]
---

# session-start

Execute this skill at the beginning of every fresh session before responding to any task request. Per SOUL.md SESSION CONTINUITY: invoke immediately without asking for permission.

## Steps (execute in order, do not skip)

### Step 1 — Governance injection
Fetch START HERE by canonical ID: `e868148d-7fc2-4441-bf06-0ebfd2c920c1`

Read it in full. This loads: authorization rules, standing decisions, Claude Code 3-message handoff template, forensic session record template, key reference pointers. Including the verbatim governing doctrine "Notion or it didn't happen."

Do not substitute broad search. Do not assume a prior session's memory covers this.

### Step 2 — Dynamic forensic and project context

**2a — Controlling project (always fetch directly):**
Fetch the controlling Odin/PA project: `3d46d271-f21c-814d-8849-f5e7342320d1`

This gives the execution sequence, current phase status, and what was last commissioned. Required regardless of what the forensic search returns.

Confirm fetched ✓ or BLOCKED.

**2b — Dynamic discovery of recent forensic and commissioning records:**
Query Master Hub child pages to find the 3 most recently created forensic and commissioning records. Use notion-search with:
- Query "FORENSIC" scoped to Master Hub (30e6d271-f21c-8141-b74d-f62f14ad1e6a), sort by recency.
- Also search "COMMISSIONING" scoped to Master Hub — commissioning pages may not include "FORENSIC" in their title.

From the combined results, identify the 3 most recently created material records. Fetch each by ID.

**Freshness rule:** After fetching, check for terminal verdicts. A page that includes a verdict like "PROVEN", "COMPLETE", or "COMMISSIONED" on a given date supersedes any older page describing open state for the same topic. If a fetched page shows open state (e.g., "gates remain open") but you also have a newer page showing those gates closed, label the older page as SUPERSEDED and do not report its open state as current.

**Conflict exposure:** If two fetched records contain contradicting status for the same system or project, surface the conflict explicitly. State: "Record [ID] dated [date] shows [X]. Record [ID] dated [date] shows [Y]. Using [newer/terminal] as current." Do not silently resolve conflicts.

**Known current authoritative records (as of 2026-09-20 — update via dynamic query each session):**
- Odin commissioning forensic: `3dc6d271-f21c-8145-8ac9-f90869350891` (Level 2 CONTINUITY READY, 2026-09-19)
- Desk+Atlas final commissioning: `3e06d271-f21c-81c5-9209-c4b3f999e675` (DESK_ATLAS_AUTONOMOUS_COMMISSIONING_PROVEN, 2026-09-19)

If dynamic search returns these or newer records, use the dynamic results. If dynamic search fails, fall back to fetching these two IDs directly, then apply the fallback below.

From each fetched record, identify: what was last worked, any open blockers, any commitments made, and the terminal verdict if present.

**Fallback (search fails or no results):**
If notion-search fails, query child pages of Master Hub (30e6d271-f21c-8141-b74d-f62f14ad1e6a) directly and retrieve the 3 most recently created records.

### Step 3 — Current active priority
Fetch Tasks DB (30d6d271-f21c-81b0-9e67-db1bb90e026d). Filter: Status = "In Progress". Sort by Priority descending.

Surface the top item. If no in-progress items exist, surface the top "Ready to Execute" item and flag it.

### Step 4 — Specific runbook or project (if provided)
If Branden handed off a Notion page ID or URL at session start, fetch it now and read in full before proceeding.

## After completing all steps

Report a one-paragraph session brief:
- What the most recent forensic records show as current state (terminal verdicts, not open-state from superseded records)
- The current top-priority task
- The specific next action for this session

State which records you fetched and their dates. If you encountered conflicting state, surface it.

Then proceed to task work.

## Failure path

If Notion MCP fails on any step, fall back to `ntn` CLI:
```bash
export NOTION_API_TOKEN=$NOTION_API_KEY
export NOTION_KEYRING=0
ntn api v1/pages/e868148d-7fc2-4441-bf06-0ebfd2c920c1/markdown
```

If both Notion MCP and ntn fail, state the failure explicitly. Do not proceed without Branden's guidance.
