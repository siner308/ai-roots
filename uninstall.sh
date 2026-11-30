#!/bin/bash
# ai-roots uninstaller: reverses install.sh.
# Removes the rules, skill, agent, and hook links, the hook registrations in ~/.claude/settings.json, the Codex AGENTS.md block and skill links, the shell update-check block, and ~/.claude/.ai-roots.
# The HUD (hud/install-hud.sh) is installed separately and stays.

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_HOME="$HOME/.claude"
CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"
STAMP="$(date +%Y%m%d%H%M%S)"

# A link counts as ours when it points at <root>/<subdir>/<its own name> and <root> is an ai-roots clone, so links installed from another clone of this repo are removed too while a user's own links are left alone.
owned_by_ai_roots() {
  link="$1"
  subdir="$2"
  target="$(readlink "$link")"
  case "$target" in
    */"$subdir"/"$(basename "$link")") ;;
    */"$subdir") [ "$subdir" = rules ] || return 1 ;;
    *) return 1 ;;
  esac
  if [ "$subdir" = rules ]; then
    root="${target%/rules}"
  else
    root="${target%/"$subdir"/*}"
  fi
  [ "$root" = "$SCRIPT_DIR" ] || { [ -f "$root/hooks/register.py" ] && [ -f "$root/codex/sync-agents-md.py" ]; }
}

remove_links() {
  dir="$1"
  subdir="$2"
  [ -d "$dir" ] || return 0
  for link in "$dir"/*; do
    [ -L "$link" ] || continue
    owned_by_ai_roots "$link" "$subdir" || continue
    rm "$link"
    echo "removed: $link"
    [ "$subdir" = hooks ] && REMOVED_HOOKS="$REMOVED_HOOKS $(basename "$link")"
  done
  return 0
}

if [ -L "$CLAUDE_HOME/rules/ai-roots" ] && owned_by_ai_roots "$CLAUDE_HOME/rules/ai-roots" rules; then
  rm "$CLAUDE_HOME/rules/ai-roots"
  echo "removed: $CLAUDE_HOME/rules/ai-roots"
fi

remove_links "$CLAUDE_HOME/skills" skills
remove_links "$CLAUDE_HOME/agents" agents
REMOVED_HOOKS=""
remove_links "$CLAUDE_HOME/hooks" hooks

SETTINGS="$CLAUDE_HOME/settings.json"
if [ -n "$REMOVED_HOOKS" ] && [ -f "$SETTINGS" ]; then
  python3 - "$SETTINGS" "$CLAUDE_HOME/hooks" "$STAMP" $REMOVED_HOOKS <<'PY'
import json, os, shutil, sys

settings_path, hooks_dst, stamp, names = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
settings = json.load(open(settings_path))
hooks_cfg = settings.get("hooks", {})
changed = False
for event in list(hooks_cfg):
    groups = hooks_cfg[event]
    for g in groups:
        kept = []
        for h in g.get("hooks", []):
            if any(os.path.join(hooks_dst, n) in h.get("command", "") for n in names):
                print(f"unregistered: {event} {g.get('matcher')!r} -> {h['command']}")
                changed = True
            else:
                kept.append(h)
        g["hooks"] = kept
    hooks_cfg[event] = [g for g in groups if g.get("hooks")]
    if not hooks_cfg[event]:
        del hooks_cfg[event]
if "hooks" in settings and not settings["hooks"]:
    del settings["hooks"]
if changed:
    shutil.copy2(settings_path, f"{settings_path}.bak.{stamp}")
    tmp = f"{settings_path}.tmp.{os.getpid()}"
    with open(tmp, "w") as f:
        json.dump(settings, f, indent=2, ensure_ascii=False)
        f.write("\n")
    os.replace(tmp, settings_path)
PY
fi

AGENTS_MD="$CODEX_HOME/AGENTS.md"
if [ -f "$AGENTS_MD" ] && grep -qF "<!-- >>> ai-roots rules >>> -->" "$AGENTS_MD"; then
  cp "$AGENTS_MD" "$AGENTS_MD.bak.$STAMP"
  sed '/^<!-- >>> ai-roots rules >>> -->$/,/^<!-- <<< ai-roots rules <<< -->$/d' "$AGENTS_MD.bak.$STAMP" >"$AGENTS_MD"
  echo "removed ai-roots block from $AGENTS_MD"
fi
remove_links "$CODEX_HOME/skills" skills

for rc in "$HOME/.zshrc" "$HOME/.bashrc"; do
  [ -f "$rc" ] && grep -qF "# >>> ai-roots update check >>>" "$rc" || continue
  cp "$rc" "$rc.bak.$STAMP"
  sed '/^# >>> ai-roots update check >>>$/,/^# <<< ai-roots update check <<<$/d' "$rc.bak.$STAMP" >"$rc"
  echo "removed update check from $rc"
done

if [ -d "$CLAUDE_HOME/.ai-roots" ]; then
  rm -rf "$CLAUDE_HOME/.ai-roots"
  echo "removed: $CLAUDE_HOME/.ai-roots"
fi

echo "done. restart Claude Code (and open a new shell) to drop what is already loaded."
