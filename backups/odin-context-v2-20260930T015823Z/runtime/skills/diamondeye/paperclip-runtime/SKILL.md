---
name: paperclip-runtime
description: "Use when Paperclip wakes an agent run. Inspect and close."
version: 1.0.0
author: curator
license: private
platforms: [linux]
metadata:
  hermes:
    tags: [Paperclip, Runtime, DiamondEye, Queue, Forensics]
---

# paperclip-runtime

Use this when the user message contains Paperclip runtime identity, company/run/agent IDs, or an instruction to act as a Paperclip-managed agent.

## Procedure

1. Preserve the runtime identity exactly.
   - Keep Agent ID, Company ID, Run ID, and Paperclip API URL unchanged.
   - For mutating Paperclip API calls, include `X-Paperclip-Run-Id: <run-id>` whenever an API key or authenticated local call path is available.

2. Complete DiamondEye session prerequisites before task work.
   - Run the normal session-start retrieval first when the active profile requires it.
   - If the session produces any result, create or update a Notion forensic record before final response.

3. Inspect Paperclip state before deciding there is work.
   - Check Paperclip health: `GET {PAPERCLIP_API_URL}/api/health`.
   - Fetch the current run: `GET {PAPERCLIP_API_URL}/api/heartbeat-runs/{run_id}`.
   - List company issues: `GET {PAPERCLIP_API_URL}/api/companies/{company_id}/issues`.
   - Check open issues: `GET {PAPERCLIP_API_URL}/api/companies/{company_id}/issues?status=open`.
   - Check issues assigned to this agent: `GET {PAPERCLIP_API_URL}/api/companies/{company_id}/issues?assigneeAgentId={agent_id}`.
   - Classify the full company issue list by terminal vs non-terminal status before deciding no action. `status=open` is not exhaustive; statuses such as `todo` can appear in the all-issues list while the `status=open` filter returns empty.
   - Also record whether `PAPERCLIP_API_KEY` is present without printing its value. Key absence affects mutation authority, not read-only inspection or no-action closure. Prefer the raw JSON evidence file for the boolean because terminal redaction may mask key-presence stdout when the environment variable name contains `API_KEY`.
   - If `/api/health` reports `deploymentMode: "local_trusted"` on the loopback Paperclip URL, treat the loopback path as an authenticated local mutation path even when `PAPERCLIP_API_KEY` is absent. Include `X-Paperclip-Run-Id` on comments/PATCHes and verify the mutation by reading the target back.
   - If responses are large, reduce them before reporting to: count plus each issue's id, identifier, title, status, assigneeAgentId, activeRun presence, activeRunId, and nativeIssueId. Include unassigned non-terminal issues separately as backlog/background evidence; do not paste full issue payloads into the user response or forensic record unless the issue itself is the target.
   - Use a compact scripted inspection when possible: make the five GET requests in one shell/Python pass, write the full JSON to `$TMPDIR/paperclip_<run_id>.json`, and print only the reduced summary. This preserves raw evidence without flooding the turn or the forensic record. If hand-rolling costs time, run `scripts/inspect_paperclip_run.py` with `PAPERCLIP_API_URL`, `PAPERCLIP_AGENT_ID`, `PAPERCLIP_COMPANY_ID`, and `PAPERCLIP_RUN_ID` set.
   - Preserve run evidence needed for no-action disposition: invocationSource, triggerDetail, wakeReason/wakeSource if present, status, nativeIssueId, currentStatusMessage, and any execution phase. These fields distinguish heartbeat/timer wakes from issue-backed work.
   - Treat recurring completed issues as background evidence, not current work: a nonzero company issue count still means no action when every issue is done, `activeRun_present` is false, open count is zero, assigned issues are terminal-only, and the run has no native issue binding. Count assigned issues by terminal vs non-terminal status; a raw assigned query can return old `done` issues and must not block no-action closure by itself. **Exception**: if the wake payload shows `wakeReason: "issue_children_completed"`, skip this no-action shortcut — the parent issue is the actionable target even when all children are done (see step 4).
   - Treat any non-terminal issue assigned to this exact agent as actionable even when the run has `nativeIssueId: null` and `status=open` returns zero rows. `blocked` can be actionable when the issue description defines a closure condition or follow-on dispatch rule; read the issue before deciding it is merely background.
   - Treat unassigned non-terminal issues as backlog/background evidence unless the run is bound to them, the issue is assigned to this exact agent, or the issue exposes a clear mutation/claim path that the current authentication authorizes. Name them in the forensic so they are visible, but do not silently claim or execute them.
   - Treat run status text like `running` or `Receiving agent output` as run telemetry, not proof of an actionable issue; the issue binding, assignment, all-issues classification, and open/assigned issue queries decide whether there is work.
   - If the issue endpoint returns “Missing companyId in path,” use `/api/companies/{company_id}/issues`; do not keep querying `/api/issues` variants.

4. Handle `issue_children_completed` wakes (autonomous follow-on dispatch).
   - Check whether the structured wake payload shows `wakeReason: "issue_children_completed"` or `source: "issue.children_completed"`.
   - If so, this is an event-driven wake fired by Paperclip because ALL children of a parent issue are now done — skip the no-action shortcut and act on the parent.
   - Read the parent issue: `GET {PAPERCLIP_API_URL}/api/issues/{issueId}` where `issueId` comes from the wake payload.
   - Read the `childIssueSummaries` array from the wake payload to understand what the executor completed and what results it produced (each entry has `identifier`, `title`, `status`, and `summary` from the executor's last comment).
   - Read the parent issue description to understand what follow-on steps remain:
     - If the description specifies a next step, create a new child issue under the parent:
       ```
       POST {PAPERCLIP_API_URL}/api/companies/{company_id}/issues
       {"title": "<next step title>", "description": "Run: <cmd>", "parentId": "<parent_issue_id>",
        "assigneeAgentId": "<executor_agent_id>", "status": "todo"}
       ```
       No API key is needed on the loopback path (local_trusted mode). Verify the child was created by reading it back.
     - If all defined steps are complete (no further steps in the description remain), close the parent issue:
       ```
       PATCH {PAPERCLIP_API_URL}/api/issues/{parent_issue_id}
       {"status": "done"}
       ```
       Verify by reading the parent back.
   - Write a Notion forensic record summarizing: which children completed, their result summaries, what follow-on action you took (new child created or parent closed), and your independent verification of each result.
   - The executor agent ID for Atlas-CC is `72c055a7-43f1-42ab-abd4-9beb877a9641`.
   - Do not return "no action" for an `issue_children_completed` wake — the parent issue is always the actionable target.

4b. Handle Notion-sourced organizational issues (bridge-promoted tasks).
   - Check whether the issue description contains a line starting with `NOTION TASK:` (placed there by `paperclip_bridge.py promote`).
   - If so, this issue represents a Notion task promoted through the organizational dispatch bridge — act as dispatcher:
     a. Parse the execution packet from the description: task title, context, acceptance criteria, scope, expected artifact, Notion page URL.
     b. Determine the appropriate execution lane:
        - Routine shell command on MGMT-XPS → Atlas-CC child issue with `Run: <cmd>`
        - SSH to fleet machine → Atlas-CC child issue with `Run: ssh tunedr@<tailscale-ip> '<cmd>'`
        - Requires Claude Code escalation → Atlas-CC child issue with `Run: echo 'ESCALATE: <reason>'` and a comment explaining the escalation need
        - Requires human gate → PATCH this issue status to blocked with a comment explaining what Branden must do
     c. Create the Atlas-CC child issue:
        ```
        POST {PAPERCLIP_API_URL}/api/companies/{company_id}/issues
        {"title": "<step title>",
         "description": "Run: <cmd>\n\nNOTION TASK: <url>",
         "parentId": "<this_issue_id>",
         "assigneeAgentId": "72c055a7-43f1-42ab-abd4-9beb877a9641",
         "status": "todo"}
        ```
        No API key needed (loopback local_trusted). Verify child was created by reading it back.
     d. Write a forensic comment on the parent issue documenting the dispatch decision, child issue ID/key, and rationale.
   - The parent-wake mechanism fires when Atlas-CC completes the child.
   - On that `issue_children_completed` wake (step 4 above), consume the child result and:
     - Write a summary comment on the parent issue (the result evidence)
     - PATCH parent issue status to `done`
     - The bridge sync timer will pick up the done status and propagate it back to the Notion task.
   - Atlas-CC executor agent ID: `72c055a7-43f1-42ab-abd4-9beb877a9641`

5. Execute if a directly-assigned actionable issue exists.
   - Read the issue title, description, status, assignee, active run, native issue binding, and any execution policy before acting.
   - Treat `nativeIssueId: null` plus empty open/assigned issue queries as no issue target only after checking the all-issues list for unassigned non-terminal backlog. If such backlog exists but is not assigned or bound to the run, document it as not actionable for this run rather than ignoring it or claiming it.
   - If a directly-assigned parent issue says to close it after child steps complete, fetch the child issues from the company issue list by `parentId`, then fetch each child and its `/comments` endpoint before closing the parent. Use child comments as completion evidence when the executor reported stdout/stderr there; do not require volatile `/tmp` artifacts to still exist unless the parent explicitly requires persistent files.
   - If a directly-assigned parent is `blocked` on a child blocker, fetch the parent, the blocker child, both `/comments` endpoints, and any linked `NOTION TASK:` page before deciding. Compare the parent acceptance criteria and expected artifact against the child comments and linked Notion evidence. When matching required artifacts in comments, distinguish true executor result comments from dispatcher/retry comments that merely mention the expected artifact; require an executor-authored result, stdout/stderr evidence, or body wording that clearly reports command execution before counting the artifact as satisfied. If the artifact/evidence is missing, including an empty linked Notion Validation Evidence field when the parent requires Notion sync-back, do not close the parent. If the child is `blocked`, or stuck `in_progress` with no `activeRun`/`activeRunId` while recent executor heartbeat logs show it did not see the assignment, treat it as retryable pickup failure: requeue the child with `PATCH {PAPERCLIP_API_URL}/api/issues/{child_issue_id}` and `{"status":"todo"}` using `X-Paperclip-Run-Id`, then comment on both child and parent explaining the retry evidence and remaining acceptance condition. After requeue, fetch the child again and check the executor's next heartbeat run; if the child immediately returns to `in_progress` with no `activeRun` while the executor still reports zero assigned issues, stop requeueing and record a blocker as an assignment-visibility/status-transition mismatch. If prior comments or forensics already show repeated requeues producing the same `in_progress`/no-`activeRun`/zero-assigned pattern, do not perform another ceremonial requeue; post verified blocker comments on the child and parent instead. If no safe retry path exists, post a concise disposition comment on the parent naming the blocker and next owner/action.
   - For recurring timer wakes against the same blocked Paperclip issue, still create a run-specific Notion forensic page that includes the full run ID after posting any disposition comments — each wake is separate operational evidence, and issue comments alone do not satisfy Notion continuity.
   - Before creating any run-specific forensic, search for the exact full run ID under the normal forensic destination. Treat broad Notion/AI search hits as candidates only; fetch candidates and require the exact full run ID in the title or fetched content before updating instead of creating, because fuzzy highlights can match fragments from unrelated records.
   - When the same blocker was already documented in recent comments, still post concise run-specific comments on the child and parent before the forensic; Paperclip needs a disposition tied to the current run ID, not only a prior run's diagnosis.
   - Before posting a repeated-blocker disposition, refresh the relevant executor's latest heartbeat runs and cite current run IDs/stdout in the new comment; otherwise the disposition can look like a stale copy of prior evidence instead of a current-run judgment.
   - For a repeated parent/child blocker, collect the complete disposition packet before writing: parent issue, child issue, both comment streams, linked `NOTION TASK:` page, latest executor heartbeat runs, and the fetched stdout for those runs. The child comment should name the executor-run evidence and the missing artifact; the parent comment should name the unmet acceptance criteria and the next owner/action. This prevents a parent-level disposition from being based only on board state while the linked Notion sync-back remains blank.
   - For Paperclip comments, use `POST {PAPERCLIP_API_URL}/api/issues/{issue_id}/comments` with `{"body":"..."}` and include `X-Paperclip-Run-Id: <run-id>` when a trusted/authenticated mutation path is available. Verify the comment by re-reading `/api/issues/{issue_id}/comments` and matching the specific comment id plus createdByRunId/body; do not assume the comments array is returned in chronological order.
   - To inspect a specific executor after requeue or before repeated-blocker disposition, use `GET {PAPERCLIP_API_URL}/api/companies/{company_id}/heartbeat-runs?agentId={executor_agent_id}&limit=5`, then fetch the relevant run with `GET {PAPERCLIP_API_URL}/api/heartbeat-runs/{heartbeat_run_id}` and inspect `resultJson.stdout` for pickup evidence. Do not rely on the heartbeat-runs list row alone for stdout; list responses can omit `resultJson`/`stdoutExcerpt` even when the per-run endpoint contains the executor output.
   - Do the concrete work requested by the issue rather than stopping at a plan.
   - Before mutating Paperclip, check whether an authenticated path or `PAPERCLIP_API_KEY` is available; include `X-Paperclip-Run-Id: <run-id>` on mutating calls when possible, and document when no key/path is present.
   - Update the issue to a clear terminal disposition when the API exposes the appropriate mutation path; verify by reading the issue back.
   - When converting a stuck child to `blocked`, include the API-required blocker/unblock data if the endpoint requires it. If the PATCH is rejected for missing blocker metadata, do not invent a blocker payload; preserve the current status, quote the exact rejection in the Paperclip comments/forensic, and make the verified blocker explicit in the parent disposition.

6. Close no-action wakes explicitly.
   - If run metadata shows a wake without a native issue binding and the open/assigned issue queries are empty, do not invent work even when the wake source is on-demand/manual rather than timer/heartbeat.
   - Record a no-action forensic disposition with the exact evidence: run source, trigger detail, wake reason/source, native issue binding, current run status, issue count, open issue result, assigned issue result, authentication/key availability for mutations, relevant completed issue identifiers, and any unassigned non-terminal issue identifiers that were deliberately not claimed.
   - Create or update the forensic page under the normal DiamondEye forensic destination, not inside Paperclip, unless an actual Paperclip issue exposes a specific mutation path. A heartbeat/timer no-op has no issue target to close.
   - Use a forensic title that includes the full run ID when practical, or at minimum a short run identifier plus the full run ID in the opening content; recurring timer wakes otherwise produce same-day pages with indistinguishable titles, and future exact-run searches need an exact full-ID anchor.
   - Before creating a new no-action forensic, check whether a page for this exact run already exists; update that page if present, but do not merge distinct runs into one disposition because each wake needs its own evidence trail. Treat broad Notion search hits as candidates only; verify the exact full run ID appears in the title or fetched page content before deciding the run is already documented, because ID-fragment highlighting can produce false positives across similar Paperclip records. If search returns fuzzy/AI results that only highlight fragments of the run ID, treat that as no existing page until a fetched candidate contains the exact full run ID.
   - Fetch the forensic page back after writing and confirm the title plus terminal disposition are present before claiming the run is documented.
   - Final response should say no actionable Paperclip issue was present and name the fetch-verified forensic page ID.

## Pitfalls

- Do not treat a healthy Paperclip API or an active/running heartbeat-run status as evidence that a task exists — query native issue binding plus open and assigned issues before acting.
- Do not leave heartbeat/no-op wakes undocumented — verified absence of work is still operational state and must be written to Notion.
- Do not treat `PAPERCLIP_API_KEY` absence as a blocker when there is no issue target — document key availability and close the no-action wake from read evidence instead of attempting a guessed mutation.
- Do not skip run-specific issue comments merely because no API key exists when the health endpoint shows `local_trusted` on loopback — local trusted mode is the mutation authority, and Paperclip needs a disposition tied to the current run ID.
- Do not normalize malformed IDs or substitute guessed endpoints — preserve the supplied IDs and switch endpoints only when the API error gives the correct route shape.
- Do not rely on reduced terminal stdout when it conflicts with the raw evidence file — secret redaction can obscure non-secret booleans; cite the raw JSON value for forensic accuracy.
- Do not treat missing stdout in a heartbeat-run list response as evidence that the executor produced no output — fetch the individual heartbeat run and inspect `resultJson.stdout`, because list rows may omit detailed output fields.
- Do not treat missing host-local `/tmp` proof files as disproving completed child issues by itself — executor sandboxes and cleanup can make `/tmp` volatile; preserve the caveat and cite issue/comment evidence separately.
- Do not verify a Paperclip comment by reading only the last array element — comment endpoints can return non-chronological order, so search by exact comment id and confirm createdByRunId/body.
- Do not treat `in_progress` as proof a child is actively executing — if `activeRun` is absent and recent executor heartbeat logs report no assigned issues, requeue to `todo` instead of waiting forever; the scheduler may have lost the pickup edge while preserving stale issue status.
- Do not loop retries when a requeued child immediately returns to `in_progress` with no `activeRun` and the executor still reports zero assigned issues — that pattern means the blocker is likely assignment visibility or status transition, so document the failed retry evidence and leave the parent blocked.
- Do not count an expected-artifact string inside Odin retry/disposition comments as proof of execution — dispatcher comments often repeat acceptance text, so require executor result evidence and any required linked Notion sync-back evidence before closing the parent.
- Do not force a `blocked` status PATCH after the API rejects it for missing blocker metadata — status transitions can require structured unblock descriptors, so leave the verified comments/forensic as the disposition unless you have the real blocker payload. Do not treat `PAPERCLIP_API_KEY` absence as a blocker when `/api/health` returns `deploymentMode: local_trusted` — local_trusted mode is the mutation authority, and loopback mutations via `X-Paperclip-Run-Id` are authenticated even without the key.
