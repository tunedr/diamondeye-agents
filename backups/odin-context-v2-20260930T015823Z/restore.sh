#!/bin/sh
set -eu

backup=/home/tunedr/AGENTS/backups/odin-context-v2-20260930T015823Z

install -m 0644 "$backup/runtime/SOUL.md" /home/tunedr/.hermes/SOUL.md
install -m 0644 "$backup/runtime/AGENTS.md" /home/tunedr/.hermes/AGENTS.md
install -m 0644 "$backup/runtime/memories/USER.md" /home/tunedr/.hermes/memories/USER.md
install -m 0644 "$backup/runtime/memories/MEMORY.md" /home/tunedr/.hermes/memories/MEMORY.md
install -m 0644 "$backup/runtime/skills/diamondeye/session-start/SKILL.md" /home/tunedr/.hermes/skills/diamondeye/session-start/SKILL.md
install -m 0644 "$backup/runtime/skills/diamondeye/paperclip-runtime/SKILL.md" /home/tunedr/.hermes/skills/diamondeye/paperclip-runtime/SKILL.md
rm -f /home/tunedr/.hermes/context/ODIN_CONTEXT_DIRECTORY.md

install -m 0644 "$backup/git/odin/SOUL.md" /home/tunedr/diamondeye-profiles/odin/SOUL.md
install -m 0644 "$backup/git/odin/AGENTS.md" /home/tunedr/diamondeye-profiles/odin/AGENTS.md
install -m 0644 "$backup/git/MANIFEST.sha256" /home/tunedr/diamondeye-profiles/MANIFEST.sha256
