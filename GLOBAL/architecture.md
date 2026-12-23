# DiamondEye Architecture — Ground Truth
# Last verified: 2026-10-20 (Execution Layer Repair I — forensic child of 4006d271-f21c-8160)
# Fleet Reference DB (live-verified 2026-07-25): f80b61810eca46a08466bf3174926d99
# Active workflow doctrine update: 2026-07-20
# Agent Zero is abandoned for active workflows. Legacy Agent Zero containers/ports may still
# exist in inventory, but no new workflow should depend on them.
# Cline CLI is EXCLUDED from Hermes Desk as of 2026-07-20 (Branden's explicit decision).
# Active authority chain: Hermes Desk decomposes work → writes finished plans to Notion task DB
# → Atlas v2 executes independently → Claude Code escalation only.

## Proxmox Host
- pve-studio: 192.168.1.4 — Tailscale 100.99.40.111 (enrolled but OFFLINE 83+ days as of 2026-07-25; LAN only in practice)

## Virtual Machines
| VM  | Hostname            | LAN IP          | Tailscale       | Key Services |
|-----|---------------------|-----------------|-----------------|--------------|
| 100 | ha-control          | 192.168.1.100 (static via ha network update 2026-08-10; pfSense DHCP reservation PENDING — Branden) | — | Home Assistant OS :8123 |
| 101 | pop-ollama          | 192.168.1.136   | 100.91.173.40   | Ollama :11434, Postiz :4007, A0 :7070, Cline API :8766, Vulcan :9110, **Paperclip :3105 (loopback)**, **Honcho :8000**, **honcho-postgres :5433**, **credit-monitor :8770** (bundle migrated 2026-10-03) |
| 102 | de-pubmachine-01    | 192.168.1.48    | —               | A0 Publishing :7071, inspections-web :8081, shlink :8080 |
| 103 | de-edge-01          | 192.168.1.36    | 100.99.172.65   | Dashboard :8888/:8889, NPM :80/:81/:443 |
| 104 | orchestrator        | 192.168.1.19    | 100.108.23.97   | Atlas n8n :5679, atlas-v2 :8080, Grist :8484 |
| 105 | affiliate-engine-01 | 192.168.1.55    | —               | A0 Affiliate :7072, n8n :5679, resume-tool :3000 |
| 106 | de-truenas-01       | 192.168.1.106   | —               | TrueNAS SCALE, 12TB (SSH key missing — web UI only) |
| 107 | de-librarian-01     | 192.168.1.107   | 100.74.175.56   | AnythingLLM :3001, paperless-ngx :8010, AXIOM :7073, nextcloud :8080, stirling-pdf :8020, excalidraw :8030 — n8n-librarian :5680 DECOMMISSIONED 2026-11-09; all 5 Hermes containers EXITED (confirmed 2026-08-06) |
| 108 | serberus-hermes     | 192.168.1.108 (guest-level static Netplan — CONFIRMED; IP conflict with VM100 RESOLVED 2026-08-10; pfSense reservation PENDING — Branden) | 100.67.35.31 | Hermes v0.19.0 bare-metal :9124, domain: serberus.diamondeye.net — ADDED 2026-08-01 |

## Physical Machines
| Host      | LAN IP        | Tailscale       | Role |
|-----------|---------------|-----------------|------|
| Unraid    | 192.168.1.2   | 100.120.180.114 | Ollama :11434, openwebui :3010, gateway stack (openclaw-gateway :7075, uptime-kuma :3002, n8n-gateway :5680), ARR suite, Plex, HELFINANCE :3210 |
| MGMT-XPS  | 192.168.1.221 | 100.76.233.89   | hermes-desk :8642 (Docker, gpt-5.5/openai-codex), anythingllm-desk :3002, honcho :8000, Claude Code, Odin (Hermes v0.21.0 bare-metal, gateway:@diamondeye_gateway_bot, anthropic/claude-sonnet-4-6), legacy agent-zero-desk :50080 |
| Laptop    | Tailscale TBD | TBD             | WSL — Claude Code, Codex (inactive/unverified) |

## Fleet Inventory
| Stack | Host | Location | Services |
|-------|------|----------|----------|
| de-gateway | Unraid | `/mnt/user/appdata/de-gateway/` | openclaw-gateway :7075, agent-zero-master-router :7072, uptime-kuma :3002, openwebui :3010, n8n-gateway :5680, SearXNG :8081 |
| serberus-hermes | VM108 | bare-metal /home/tunedr/ | Hermes v0.19.0 dashboard :9124 (systemd user service), domain serberus.diamondeye.net, NPM proxy host 16 on de-edge-01 |

## Ollama Instances
| Host       | IP                  | Purpose |
|------------|---------------------|---------|
| pop-ollama | 192.168.1.136:11434 | CODING model (qwen2.5-coder:7b) for fleet agents |
| Unraid     | 192.168.1.2:11434   | CHAT (llama3.2) + EMBED (nomic-embed) for fleet agents; ALL tiers for MediaMind |

## Fleet Model Routing — Hermes baseline (historical Agent Zero artifacts may still match these models)
  CHAT:    llama3.2:latest         @ http://192.168.1.2:11434
  UTILITY: qwen2.5-coder:7b       @ http://192.168.1.136:11434
  EMBED:   nomic-embed-text:latest @ http://192.168.1.2:11434

## Hermes Profile Routing — VM 107
  ⚠️ ALL 5 HERMES CONTAINERS EXITED — confirmed 2026-07-25 and 2026-08-06 (Agent Registry session).
  hermes-librarian, hermes-librarian-guru, hermes-apollo, hermes-coder, hermes-truthlens: NOT RUNNING.
  Tunnel services librarian-tunnel.service and librarian-guru-tunnel.service on MGMT-XPS: DISABLED.
  Branden needs to confirm: intentionally removed or need rebuild? (flagged in Agent Registry session 3b46d271)

  Historical (pre-EXITED) profile config — preserved for rebuild reference:
  librarian:       llama3.2:latest   @ http://192.168.1.2:11434/v1    (port 8642)
  librarian-guru:  gpt-5.4           @ openai-codex OAuth              (port 8646) — escalation tier only; compose: /home/tunedr/hermes-guru/docker-compose.yml
  apollo:          llama3.2:latest   @ http://192.168.1.2:11434/v1    (port 8643)
  truth-lens:      llama3.2:latest   @ http://192.168.1.2:11434/v1    (port 8644)
  coder:           qwen2.5-coder:7b  @ http://192.168.1.136:11434/v1  (port 8645, context_length: 65536, ollama_num_ctx: 65536)

## Model Change Log
  2026-09-20: MGMT-XPS Odin primary migrated from anthropic/claude-sonnet-4-6 to openai-codex/gpt-5.5.
  Mission: Odin OpenAI Control Plane (packet 3e26d271-f21c-81a6-8b57-cd9281878ef3, gate PASS).
  Source: Phase B proof — hermes chat default inference PASS, 2x uncoached behavioral probes PASS.
  Rollback: /home/tunedr/.hermes/odin-phase-c-backup-20260921T003520Z/config.yaml.pre-phase-c.
  Forensic: 3e26d271-f21c-81b2-8b95-c325760f20b6 (Phase A+B+C+D, terminal verdict PROVEN).

  2026-09-11: Power outage recovery (forensic 3d86d271-f21c-81e5-86d9-de9354d28c3f).
  MGMT-XPS Odin (bare-metal gateway): anthropic/claude-sonnet-4-6 — no fallback. Current state confirmed.
  MGMT-XPS hermes-desk (Docker): gpt-5.5 via openai-codex. Current state confirmed.

  2026-09-08: MGMT-XPS Hermes pilot (now Odin) model updated from llama3.2:latest (custom/Ollama) to openrouter/google/gemini-2.5-flash.
  Primary: google/gemini-2.5-flash via OpenRouter (OPENROUTER_API_KEY from hermes-desk, reuse noted).
  Fallback: gemini-2.5-flash via direct Gemini API (GEMINI_API_KEY from hermes-desk, free-tier, 5 req/min limit).
  All 3 acceptance tests (chat, tool-use, reasoning) PASS for both primary and fallback.
  config.yaml backup: ~/.hermes/config.yaml.pre-phase3-20260907T202225Z.
  Telegram gateway live (tmux hermes-pilot, @diamondeye_gateway_bot, polling mode, HERMES_HOME=~/.hermes/).
  python-telegram-bot 22.8 installed. Desktop (Electron) killed; headless gateway running.
  Step 6 (roundtrip proof) PARTIAL — awaiting Branden's Telegram reply.
  Forensic: 3d56d271-f21c-81c1-8a6a-ec90adc86ab7.

  2026-09-07: MGMT-XPS OpenClaw gateway RETIRED. Replaced by Hermes Agent v0.21.0 pilot.
  Model: llama3.2:latest @ pop-ollama (192.168.1.136:11434/v1). Provider type: custom (Ollama-compatible).
  OpenClaw rollback archive: /home/tunedr/archives/openclaw-retired-20260907-032255/.
  Forensic: 3d46d271-f21c-81ad-b2ff-c93473a7959b.

  2026-09-04: Gateway primary + compaction model migrated from Kimi/gpt-oss → Claude Sonnet 4.6 via claude-cli OAuth.
  Root cause fixed: gpt-oss:20b (65K window) compacting Kimi (131K) sessions at ~111K tokens → truncated artifacts
  (Class K compaction mismatch). Fix: anthropic/claude-sonnet-4-6 (200K) for both primary and compaction.
  Auth: claude-cli backend uses Claude Code OAuth session (claude auth status --json → loggedIn=true,
  authMethod=claude.ai, subscriptionType=pro). CLAUDE_CLI_CLEAR_ENV strips all Anthropic API key env vars.
  No API key. No metered fallback. Proven: openclaw agent exec returned provider=claude-cli, model=claude-sonnet-4-6
  in 12.3s. Telegram round-trip pending Branden physical action.
  Config: ~/.openclaw/openclaw.json | Backup: .../openclaw.json.pre-claude-migration-20260904T063802Z
  Forensic: 3d16d271-f21c-8137-b26b-dc3e1dbcccc9.

  2026-09-03: OpenClaw gateway upgraded 2026.7.2-beta.7 → 2026.8.2 (0965053) on MGMT-XPS.
  Root cause: memory leak (1.7GB peak) → SQLite contention → event loop blocking (32–39s) → frozen
  Telegram offset (90586475). 2026.8.2 includes durable spool-based Telegram ingress + SQLite safety.
  Migrations applied: retired 6 shared-state tables, removed gateway.tailscale.resetOnExit config.
  Repairs: Tailscale route ownership conflict (stale 443 route cleared), skill YAML frontmatter added
  (name/description now required in 2026.8.2). Queue watcher idempotency fix deployed.
  Post-upgrade: Telegram routing restored, Kimi routing confirmed, browser relay confirmed, VM101
  artifact access confirmed. Forensic: 3d06d271-f21c-81fb-8dc4-e846a12b2f61.

  2026-08-15: OpenClaw gateway upgraded 2026.7.1-2 → 2026.7.2-beta.7 (dabe191) on MGMT-XPS.
  Locking race (EmbeddedAttemptSessionTakeoverError) fixed upstream — createEmbeddedAttemptSessionLockController
  rewritten with noOpLock + serializeLifecycle; file fingerprint check removed. Prior A1 workaround
  (tools.experimental.planTool: false) corrected and removed. update_plan enabled by default.
  Publisher schema expanded from 4 to 17 required fields. LC-01–LC-04 commissioning PASS.
  Correction runbook: 3bd6d271-f21c-8192-af9a-d10bc36a6b57.

  2026-08-01: VM108 serberus-hermes stood up (new Hermes instance, bare-metal, Hermes v0.19.0,
  port 9124 dashboard, domain serberus.diamondeye.net, Tailscale 100.67.35.31).
  openai-codex OAuth not yet configured on this host (open item per standup record 3af6d271).

  2026-07-20: Cline CLI EXCLUDED from Hermes Desk path (Branden's explicit decision).
  Desk no longer routes execution to cline-api.py. Desk writes finished plans to Notion task DB;
  Atlas v2 executes independently. Prior SOUL.md Cline Direct Invocation Protocol superseded.

  2026-07-17: xps_pa ABANDONED for active PA/orchestration work. hermes-desk (Docker) is now
  Branden's primary PA. xps_pa crash-looping (exit-code=1) as of 2026-07-16 — data preserved at
  /home/tunedr/hermes/profiles/xps_pa/, no active service running it. Deliberately not decommissioned.

  2026-06-18: Added hermes-librarian-guru profile on VM107 port 8646 (gpt-5.4 via Codex OAuth).
  Reason: Librarian mandate includes claim auditing and judgment calls that llama3.2 cannot reliably resolve. Guru is escalation-only; routine scanning stays on llama3.2.
  Escalation triggers documented in /mnt/truenas-canonical/hermes-librarian/SOUL.md v1.1.0.
  Authorized by Branden via runbook 3836d271-f21c-81ff-aeb1-e48880d3049f.

  2026-06-05: Changed from deepseek-r1/qwen2.5 to llama3.2/qwen2.5-coder.
  Reason: deepseek-r1 does not support tools API (required by Hermes Agent).
  qwen2.5:7b context window (32K) below Hermes minimum (64K).
  llama3.2:latest (131K ctx, tools supported) and qwen2.5-coder:7b (32K ctx, tools supported)
  are the new fleet standard. Authorized by Branden on 2026-06-05.

## OpenClaw Model Routing — HISTORICAL (MGMT-XPS instance RETIRED 2026-09-07)
  MGMT-XPS openclaw-gateway.service retired. Replaced by Hermes Agent v0.21.0 pilot.
  de-gateway (Unraid :7075) still active — this section applies to that instance only.
  Chat:     Codex OAuth (ChatGPT Plus, gpt-4o)
  Executor: Codex CLI
  Embed:    nomic-embed-text @ http://192.168.1.2:11434

## MGMT-XPS Iris (Board-EA) — LIVE; v2 Implementation 2026-10-03
  Hermes Agent (Hermes v0.21.x). HERMES_HOME=/home/tunedr/.hermes-iris/.
  Role: Branden's Personal Assistant and Board Executive Assistant. NOT an employee reporting to Odin. Represents Board perspective.
  Model: gpt-5.6-sol (openai-codex OAuth). Fallback: gemini/gemini-2.5-flash. Cerebras removed from active fallback (DEGRADED/402 since 2026-09-30). gpt-5.5 remains manually selectable via /model.
  Routing: IRIS-MODEL-ROUTING-2 implemented 2026-10-04. Task-aware routing decision matrix in AGENTS.md; execution via /home/tunedr/.hermes-iris/scripts/iris-route-model.py (LIGHTWEIGHT→gemini-2.5-flash, STANDARD→gpt-5.6-sol, ESCALATION→gpt-5.5). Iris calls the script as first terminal action each turn; effect is session-level (takes effect on next session restart — Hermes v0.21.5 hot-swap requires idle session, enforced by ACP). Routing log: ~/.hermes-iris/logs/routing.log.
  persist_switch_by_default=false: manual /model selections are session-scoped by default and are never overridden by the router.
  CORRECTION (2026-10-04): Prior forensic 3ef6d271-f21c-81af-9ad9-eb13976f8095 Phase E1 incorrectly labeled "Automatic Routing: PROVEN" — actual proof was "Default model set to gpt-5.6-sol on API/oneshot path: PROVEN." This has been corrected in the forensic record.
  NOTE: gemini-2.5-flash was NEVER the live primary — this was a doc discrepancy (see IRIS-V2-A forensic 3ee6d271-f21c-8165). gpt-5.5/openai-codex was primary at commissioning. Upgraded to gpt-5.6-sol 2026-10-04 (IRIS-MODEL-ROUTING-2, forensic 3ef6d271-f21c-81af-9ad9-eb13976f8095).
  Services: hermes-iris-serve.service (port 9129, systemd user), dashboard: mgmt-xps.turtle-sunfish.ts.net:9130.
  Auth gate: basic auth, username iris.
  Notion MCP: OAuth configured.
  Version: 2.0.0 (IRIS-V2-B 2026-10-03). SOUL.md + AGENTS.md at /home/tunedr/.hermes-iris/.
  Skills: capability-gap, capability-completion-intake, board-directive (all new in v2).
  Authority chain position: Board (Branden) → Iris → Chief Executive (5655e8f8, sole company CEO) → Managers → Workers. Odin = personal/execution assistant, OUTSIDE corporate authority chain.
  Board Directive intake: Notion Tasks DB (30d6d271-f21c-81b0-9e67-db1bb90e026d). Direct Paperclip path NOT YET COMMISSIONED.
  Commissioning forensic: 3e96d271-f21c-81f6-ba1d-f683c0581ca7.
  v2 implementation forensic: 3ee6d271-f21c-813c-8929-c5fb0d5e796a.

## MGMT-XPS Odin (Hermes Personal/Execution Assistant) — LIVE; Level 2 Commissioned 2026-09-19
  Hermes Agent v0.21.3 (2026.9.14) bce20d0b. HERMES_HOME=~/.hermes/.
  Model: openai-codex/gpt-5.6-sol (primary as of 2026-10-20; prior gemini-2.5-flash 2026-09-28 through 2026-10-20 per surgery at 14:07 MDT; forensic 4006d271-f21c-81bf). Fallback: none (fallback_providers: [] as of 2026-10-20).
  Prior model: openai-codex/gpt-5.5 (2026-09-20 through 2026-09-28). Rollback anchor: restore /home/tunedr/.hermes/odin-phase-c-backup-20260921T003520Z/config.yaml.pre-phase-c + restart gateway.
  Services: hermes-gateway.service (Telegram @diamondeye_gateway_bot, PID 3955957, restarted 2026-09-20),
            hermes-serve.service (port 9119, PID 3962906, restarted 2026-09-20),
            hermes-dashboard.service (port 9120, PID 3962909, restarted 2026-09-20; public_url mgmt-xps.turtle-sunfish.ts.net:9120),
            hermes-webui.service (port 9121, PID 1802003, Hermex/iPhone frontend; tailnet-only; server proven; HUMAN IPHONE GATE pending).
  Notion MCP: OAuth proven read+write (2026-09-12, forensic 3d96d271-f21c-817e). ntn v0.18.1 installed.
  cua-driver 0.23.2: AT-SPI/X11 PASS. post_turn_capture hook active since 2026-09-12.
  Level 2 (Odin): CONTINUITY READY — all 8 criteria PASS (forensic 3dc6d271-f21c-8145-8ac9-f90869350891).
  Remote Desktop (hermes-dashboard): MGMT-XPS 8/8 PASS (forensic 3e06d271-f21c-8136-b746-ea9d8ff0ed10).
  Odin rollback snapshot: /home/tunedr/.hermes/odin-rollback-20260919/ (pre-update 693641aa, tag hermes-odin-baseline-pre-update-20260919).
  OpenAI control plane migration forensic: 3e26d271-f21c-81b2-8b95-c325760f20b6 (Phase A+B+C+D, verdict PROVEN 2026-09-20).
  Initial pilot forensic: 3d46d271-f21c-81ad-b2ff-c93473a7959b.

## Vulcan Execution Plane — LIVE; v2.0.0 Commissioned 2026-10-02
**Host:** pop-ollama (VM101, Tailscale 100.91.173.40)
**Endpoint:** http://100.91.173.40:9110 — POST /task, GET /health, GET /status
**Git:** /home/tunedr/vulcan/.git, HEAD=09ab310 (auth-fix)
**Role:** Economical engineering execution lane. NOT an independent classifier — Stage 2 is the sole classification authority.

**Architecture contract:**
```
Paperclip / Corporate Operations
  → Stage 2 (MGMT-XPS /home/tunedr/kif-stage2/decision_engine.py) — canonical classifier
  → capability:["engineering"] + free_tier → PATH_VULCAN (vulcan_http)
  → Stage 2 calls http://100.91.173.40:9110/task with stage2_decision envelope
  → Vulcan honors envelope, routes to ollama_local/qwen2.5-coder:7b (zero cost)
  → artifact + telemetry + independent verification
```

**Provider mapping:**
- free_tier (engineering capability) → ollama_local / qwen2.5-coder:7b (zero cost)
- free_tier (other) → ollama_local / llama3.2 (standalone mode only)
- paid_tier → Claude Code Pro OAuth / claude-sonnet-4-6 (session-monitored)
- deterministic → subprocess (zero cost)

**Stage 2 wiring on MGMT-XPS:** PATH_VULCAN, VULCAN_URL, _call_vulcan_lane() in decision_engine.py
**Corporate Operations adapter:** /home/tunedr/paperclip-data/corporate-ops-adapter.sh
  — keywords: write a, python function, implement, refactor, engineering, function called, etc.
  → adds capability:["engineering"] to task_payload → Stage 2 selects Vulcan lane

**Rollback contract:** /home/tunedr/vulcan-bridge/vulcan_rollback.sh --dry-run (8/8 PASS)
  — reverts pop-ollama to v1.0.0 (e13dca4); Stage 2 PATH_VULCAN remains (revert separately if needed)

**Commissioned:** 2026-10-02 — forensic 3ed6d271-f21c-8117-a91c-ce4b92481c5a
**Repair (R1–R5):** 2026-10-02 — forensic 3ee6d271-f21c-8167-8f94-ccb378390ec5
**Auth fix:** 2026-10-03 — ANTHROPIC_API_KEY stripped from claude_code env; paid_tier verify hardened. forensic 3ee6d271-f21c-818b-a148-f135825c7971 commit 09ab310
**ecc_tier REMOVED in v2.0.0:** Legacy type=ecc_tier silently maps to free_tier. Engineering tasks route via Stage 2 capability metadata, not a competing classification fork.

## Historical Agent Zero Inventory — Abandoned for Active Workflows
| Instance             | IP            | Port  | Role |
|----------------------|---------------|-------|------|
| agent-zero-gateway   | 192.168.1.2 | 7072  | Historical A2A controller |
| agent-zero (general) | 192.168.1.136 | 7070  | Historical executor |
| agent-zero-librarian | 192.168.1.107 | 7071  | Historical Librarian lane |
| agent-zero-publishing| 192.168.1.48  | 7071  | Historical publishing lane |
| agent-zero-affiliate | 192.168.1.55  | 7072  | Historical affiliate lane |
| agent-zero-desk      | 192.168.1.221 | 50080 | Legacy Desk container — not active authority |
| agent-zero-laptop    | Tailscale TBD | 50080 | Historical laptop lane |
| agent-zero (MM)      | 192.168.1.2   | 50080 | Historical MediaMind lane |

## Autonomous Pipeline Flow Map
- Intake: Notion tasks, projects, and session records enter the queue through scanner-visible databases and manual intake pages.
- Scanner: n8n pollers and trigger workflows pull ready work from Notion and adjacent sources.
- Router: Atlas v2 (orchestrator VM104 :8080) / Notion Bridge / classification logic assigns work to the correct executor path.
- Executor: Hermes Desk decomposes bounded work and writes finished plans to Notion task DB. Atlas v2 executes tasks independently. Claude Code is escalation-only. Cline CLI is NOT in Desk's execution path (excluded 2026-07-20).
- Validator: a separate worker confirms outcomes when the task touches pipeline state or infra state.
- Reporter: results are written back to Notion, the worklog, and any configured Telegram reporting path.
- Escalation: desk-escalation-watcher.service on MGMT-XPS picks up escalate_*.sh files written by Desk → opens tmux session with claude CLI. Agent Zero NOT in escalation path.
- Guardrail: any task that diagnoses, modifies, or validates the pipeline itself must be routed out of band from the affected path.

## Credentials
  Location: /home/tunedr/CREDENTIALS.env on pop-ollama (192.168.1.136)
  Read: ssh tunedr@192.168.1.136 cat /home/tunedr/CREDENTIALS.env

## Hard Rules
  - Never touch pfSense: 100.102.75.124
  - Never run docker system prune autonomously
  - Never delete data on any machine
  - Never modify Atlas n8n without pausing pipeline first
  - Always write task results to Notion before session ends
