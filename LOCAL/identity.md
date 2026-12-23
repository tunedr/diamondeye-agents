# MGMT-XPS — Local Machine Identity

## Machine Facts
- Hostname: MGMT-XPS
- OS: PopOS (Ubuntu-based)
- Primary user: tunedr
- Home directory: /home/tunedr
- Tailscale IP: 100.76.233.89
- Role: Dedicated interactive AI execution node

## Role in DiamondEye Stack
- This is the ONLY machine where Claude Code and Codex run interactively
- This machine is the Atlas escalation target for hard tasks
- Atlas sends task payloads here when local Ollama cannot handle the job
- This machine has SSH reach to all other DiamondEye machines via Tailscale

## Constitutional Authority Chain
Board (Branden) → Iris (Board-EA / Personal Representative) → Chief Executive (company CEO, `5655e8f8`) → Paperclip (company execution) → Managers → Workers
Note: Odin = Branden's personal/execution assistant with desktop/computer execution capability. Odin is NOT in the corporate authority chain.
Source: COMPANY_HANDBOOK.md v3.0 at /home/tunedr/paperclip-data/COMPANY_HANDBOOK.md
Note: This describes reporting/authority relationships. It is NOT the normal project operational flow.

## Normal Project Operating Hierarchy (Runbook 3e96d271-f21c-815b-aa3f-dcf4915290fa, 2026-09-28)
Branden + design partner (ChatGPT / Claude.ai / Iris) → approved design in Notion → Desk → JEV as needed → Paperclip project → appropriate department/execution resources → Guardian verification → Librarian canonical reconciliation → Desk completion reconciliation/closure → Odin completion visibility
CRITICAL: Odin is executive oversight and exception handling ONLY — not a routine project router. Odin enters for unresolved exceptions, authority/resource conflicts, repeated failure, or material executive decisions. Do NOT route normal projects through Odin.

## Agents Running Here
- Claude Code (interactive, Claude Pro/Max auth) + ECC Toolkit v2.2.1 minimal installed 2026-09-28 (rules/skills at ~/.claude/rules/ecc/ and ~/.claude/skills/)
- **Iris** — Hermes v0.21.x bare-metal Board-EA; HERMES_HOME=/home/tunedr/.hermes-iris; model: openai-codex/gpt-5.6-sol (primary; corrected 2026-10-20 per forensic 4006d271-f21c-81bf A2); hermes-iris-serve.service (:9129), dashboard: mgmt-xps.turtle-sunfish.ts.net:9130; Notion MCP OAuth; version 1.0.0-commissioning (2026-09-28); SOUL.md: Personal Assistant and Board Executive Assistant; separate from Odin (different HERMES_HOME, no shared writable state). Forensic: 3e96d271-f21c-81f6-ba1d-f683c0581ca7
- **Odin** — Hermes v0.21.3 bare-metal Personal/Execution Assistant; HERMES_HOME=~/.hermes/; model: gemini-2.5-flash (migrated 2026-09-28 from nemotron, forensic 3e96d271-f21c-81ff); fallback: openai-codex, cerebras; hermes-gateway.service (Telegram @diamondeye_gateway_bot), hermes-serve :9119, hermes-dashboard :9120, hermes-webui :9121; Level 2 CONTINUITY READY (2026-09-19, forensic 3dc6d271)
- hermes-desk Docker — model: gpt-5.5/openai-codex; port 8642/:9125; Paperclip bridge wired
- Paperclip ECC Employee — Docker process adapter (ecc-executor.sh + ecc_agent.py); model: ollama-cloud/glm-5.3 (proven); local qwen2.5-coder:7b DISQUALIFIED; forensic 3e96d271-f21c-81f6-ba1d-f683c0581ca7
- Atlas-CC — Paperclip process adapter (executor.sh); zero-inference executor; proven via DIA-44→DIA-58 routing doctrine chain
- Codex CLI — NOTE: ChatGPT Plus subscription lapsed 2026-09-05; repair needs Branden renewal + gpt-4o swap. Interactive escalation path status: unverified. hermes-desk uses Codex OAuth (gpt-5.5) via Docker env independently.
- Agent Zero (legacy container on port 50080 — abandoned for active workflows)

## Context Root
- All agent context lives at: /home/tunedr/AGENTS/
- Skills: /home/tunedr/AGENTS/LOCAL/skills/
- SSH configs: /home/tunedr/AGENTS/LOCAL/ssh/
