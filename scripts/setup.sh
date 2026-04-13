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

echo "=== Team AI Toolkit Setup ==="
echo ""

# 1. 사전 검사
if ! command -v git &>/dev/null; then
    echo "ERROR: git is not installed."
    exit 1
fi

if [ ! -d "$HOME/.claude" ]; then
    echo "ERROR: ~/.claude/ not found. Install Claude Code first."
    exit 1
fi

# 2. repo 존재 확인
if [ ! -d "$REPO_DIR/.git" ]; then
    echo "ERROR: Repo not found at $REPO_DIR"
    echo "Clone it first: git clone <REPO_URL> ~/team-ai-toolkit"
    exit 1
fi

# 3. 디렉토리 생성
mkdir -p "$CLAUDE_COMMANDS"
mkdir -p "$CLAUDE_SKILLS/team"
if [ -d "$HOME/.codex" ]; then
    mkdir -p "$CODEX_COMMANDS"
    mkdir -p "$CODEX_SKILLS/team"
fi

# 4. Symlink 생성 — agents (파일 단위)
link_agents() {
    local dst_dir="$1"
    [ -d "$dst_dir" ] || return

    for src_file in "$REPO_DIR/agents"/*.md; do
        [ -f "$src_file" ] || continue
        local filename
        filename=$(basename "$src_file")
        local dst_file="$dst_dir/$filename"

        if [ -L "$dst_file" ]; then
            echo "  SKIP (already linked): $filename"
        elif [ -e "$dst_file" ]; then
            mv "$dst_file" "${dst_file}.bak"
            ln -s "$src_file" "$dst_file"
            echo "  BACKUP + LINK: $filename (기존 파일 → ${filename}.bak)"
        else
            ln -s "$src_file" "$dst_file"
            echo "  LINK: $filename"
        fi
    done
}

echo ""
echo "[Agents → Claude Code commands]"
link_agents "$CLAUDE_COMMANDS"

if [ -d "$HOME/.codex" ]; then
    echo ""
    echo "[Agents → Codex commands]"
    link_agents "$CODEX_COMMANDS"
fi

# 5. Symlink 생성 — skills (디렉토리 symlink)
echo ""
echo "[Skills]"
if [ -L "$CLAUDE_SKILLS/team" ] || [ -d "$CLAUDE_SKILLS/team" ]; then
    if [ -L "$CLAUDE_SKILLS/team" ]; then
        echo "  SKIP (already linked): ~/.claude/skills/team/"
    else
        echo "  WARNING: ~/.claude/skills/team/ exists but is not a symlink. Skipping."
    fi
else
    ln -s "$REPO_DIR/skills" "$CLAUDE_SKILLS/team"
    echo "  LINK: ~/.claude/skills/team/ -> $REPO_DIR/skills/"
fi

if [ -d "$HOME/.codex" ]; then
    if [ -L "$CODEX_SKILLS/team" ]; then
        echo "  SKIP (already linked): ~/.codex/skills/team/"
    elif [ ! -e "$CODEX_SKILLS/team" ]; then
        ln -s "$REPO_DIR/skills" "$CODEX_SKILLS/team"
        echo "  LINK: ~/.codex/skills/team/ -> $REPO_DIR/skills/"
    fi
fi

# 6. Symlink 생성 — knowledge
echo ""
echo "[Knowledge]"
if [ -L "$TEAM_KNOWLEDGE" ]; then
    echo "  SKIP (already linked): ~/team-knowledge/"
elif [ -e "$TEAM_KNOWLEDGE" ]; then
    echo "  WARNING: ~/team-knowledge/ exists but is not a symlink. Skipping."
else
    ln -s "$REPO_DIR/knowledge" "$TEAM_KNOWLEDGE"
    echo "  LINK: ~/team-knowledge/ -> $REPO_DIR/knowledge/"
fi

# 7. CLAUDE.md 업데이트
echo ""
echo "[CLAUDE.md]"
TEAM_KNOWLEDGE_LINE="- 팀 지식 저장소: ~/team-knowledge/"
if [ -f "$CLAUDE_MD" ]; then
    if grep -qF "$TEAM_KNOWLEDGE_LINE" "$CLAUDE_MD"; then
        echo "  SKIP (already present)"
    else
        echo "" >> "$CLAUDE_MD"
        echo "$TEAM_KNOWLEDGE_LINE" >> "$CLAUDE_MD"
        echo "  ADDED: 팀 지식 저장소 경로"
    fi
else
    echo "$TEAM_KNOWLEDGE_LINE" > "$CLAUDE_MD"
    echo "  CREATED: ~/.claude/CLAUDE.md with 팀 지식 경로"
fi

# 8. launchd 등록
echo ""
echo "[launchd]"
mkdir -p "$LAUNCH_AGENTS"
PLIST_SRC="$REPO_DIR/config/$PLIST_NAME.plist"
PLIST_DST="$LAUNCH_AGENTS/$PLIST_NAME.plist"

# 기존 등록 해제
if launchctl list | grep -q "$PLIST_NAME" 2>/dev/null; then
    launchctl unload "$PLIST_DST" 2>/dev/null || true
fi

# USER 경로 치환 후 복사
sed "s|/Users/USER|$HOME|g" "$PLIST_SRC" > "$PLIST_DST"
launchctl load "$PLIST_DST"
echo "  REGISTERED: $PLIST_NAME (매일 10:30 + 로그인 시)"

# 9. 완료 리포트
echo ""
echo "=== Setup Complete ==="
echo ""
echo "설치된 에이전트:"
for f in "$REPO_DIR/agents"/*.md; do
    [ -f "$f" ] && echo "  /user:$(basename "$f" .md)"
done
echo ""
echo "설치된 스킬:"
for f in "$REPO_DIR/skills"/*.md; do
    [ -f "$f" ] && echo "  $(basename "$f" .md)"
done
echo ""
echo "팀 지식: ~/team-knowledge/"
echo "동기화: 매일 10:30 + 로그인 시 자동 실행"
echo "수동 동기화: ~/team-ai-toolkit/scripts/sync.sh"
