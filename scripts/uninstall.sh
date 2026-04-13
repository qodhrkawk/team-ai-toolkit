#!/bin/bash
set -euo pipefail

REPO_DIR="$HOME/team-ai-toolkit"
CLAUDE_COMMANDS="$HOME/.claude/commands"
CLAUDE_SKILLS="$HOME/.claude/skills"
CODEX_COMMANDS="$HOME/.codex/commands"
CODEX_SKILLS="$HOME/.codex/skills"
TEAM_KNOWLEDGE="$HOME/team-knowledge"
CLAUDE_MD="$HOME/.claude/CLAUDE.md"
PLIST_NAME="com.team.ai-toolkit-sync"
LAUNCH_AGENTS="$HOME/Library/LaunchAgents"
PLIST_DST="$LAUNCH_AGENTS/$PLIST_NAME.plist"

echo "=== Team AI Toolkit Uninstall ==="
echo ""

# 1. launchd 해제
echo "[launchd]"
if [ -f "$PLIST_DST" ]; then
    launchctl unload "$PLIST_DST" 2>/dev/null || true
    rm "$PLIST_DST"
    echo "  REMOVED: $PLIST_NAME"
else
    echo "  SKIP: not registered"
fi

# 2. Symlink 제거 — agents (team-ai-toolkit을 가리키는 것만)
remove_agent_links() {
    local dst_dir="$1"
    [ -d "$dst_dir" ] || return

    for dst_file in "$dst_dir"/*.md; do
        [ -L "$dst_file" ] || continue
        local target
        target=$(readlink "$dst_file")
        if [[ "$target" == "$REPO_DIR/agents/"* ]]; then
            rm "$dst_file"
            echo "  UNLINK: $(basename "$dst_file")"

            # .bak 복원
            if [ -f "${dst_file}.bak" ]; then
                mv "${dst_file}.bak" "$dst_file"
                echo "  RESTORE: $(basename "$dst_file") (from backup)"
            fi
        fi
    done
}

echo ""
echo "[Agent symlinks — Claude Code]"
remove_agent_links "$CLAUDE_COMMANDS"

echo ""
echo "[Agent symlinks — Codex]"
remove_agent_links "$CODEX_COMMANDS"

# 3. Symlink 제거 — skills
echo ""
echo "[Skill symlinks]"
if [ -L "$CLAUDE_SKILLS/team" ]; then
    rm "$CLAUDE_SKILLS/team"
    echo "  UNLINK: ~/.claude/skills/team/"
fi
if [ -L "$CODEX_SKILLS/team" ] 2>/dev/null; then
    rm "$CODEX_SKILLS/team"
    echo "  UNLINK: ~/.codex/skills/team/"
fi

# 4. Symlink 제거 — knowledge
echo ""
echo "[Knowledge symlink]"
if [ -L "$TEAM_KNOWLEDGE" ]; then
    rm "$TEAM_KNOWLEDGE"
    echo "  UNLINK: ~/team-knowledge/"
fi

# 5. CLAUDE.md 정리
echo ""
echo "[CLAUDE.md]"
TEAM_KNOWLEDGE_LINE="- 팀 지식 저장소: ~/team-knowledge/"
if [ -f "$CLAUDE_MD" ] && grep -qF -- "$TEAM_KNOWLEDGE_LINE" "$CLAUDE_MD"; then
    grep -vF -- "$TEAM_KNOWLEDGE_LINE" "$CLAUDE_MD" > "${CLAUDE_MD}.tmp"
    mv "${CLAUDE_MD}.tmp" "$CLAUDE_MD"
    echo "  REMOVED: 팀 지식 저장소 경로"
else
    echo "  SKIP: not found"
fi

echo ""
echo "=== Uninstall Complete ==="
echo ""
echo "~/team-ai-toolkit/ 은 삭제하지 않았습니다."
echo "필요 없으면 수동으로 삭제하세요: rm -rf ~/team-ai-toolkit"
