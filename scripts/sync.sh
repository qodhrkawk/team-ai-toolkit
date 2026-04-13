#!/bin/bash
set -euo pipefail

REPO_DIR="$HOME/team-ai-toolkit"
LOG_FILE="/tmp/team-ai-toolkit-sync.log"
CLAUDE_COMMANDS="$HOME/.claude/commands"
CODEX_COMMANDS="$HOME/.codex/commands"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S'): $1" >> "$LOG_FILE"
}

# repo가 없으면 종료
if [ ! -d "$REPO_DIR/.git" ]; then
    log "ERROR: repo not found at $REPO_DIR"
    exit 1
fi

# fetch & 변경 감지
git -C "$REPO_DIR" fetch origin main 2>>"$LOG_FILE"
LOCAL=$(git -C "$REPO_DIR" rev-parse HEAD)
REMOTE=$(git -C "$REPO_DIR" rev-parse origin/main)

if [ "$LOCAL" = "$REMOTE" ]; then
    log "No changes"
    exit 0
fi

# pull (fast-forward only)
if ! git -C "$REPO_DIR" pull --ff-only origin main >>"$LOG_FILE" 2>&1; then
    log "ERROR: fast-forward failed. Local repo may have diverged. Run 'git -C $REPO_DIR status' to check."
    exit 1
fi

# sync_symlinks: 소스 디렉토리의 .md 파일을 대상 디렉토리에 symlink
# $1 = 소스 디렉토리 (절대 경로)
# $2 = 대상 디렉토리 (절대 경로)
sync_symlinks() {
    local src_dir="$1"
    local dst_dir="$2"

    # 대상 디렉토리가 없으면 skip
    if [ ! -d "$dst_dir" ]; then
        return
    fi

    # 새 파일에 대해 symlink 추가
    for src_file in "$src_dir"/*.md; do
        [ -f "$src_file" ] || continue
        local filename
        filename=$(basename "$src_file")
        local dst_file="$dst_dir/$filename"

        if [ ! -e "$dst_file" ] && [ ! -L "$dst_file" ]; then
            ln -s "$src_file" "$dst_file"
            log "LINK: $dst_file -> $src_file"
        fi
    done

    # 삭제된 소스를 가리키는 dangling symlink 제거
    for dst_file in "$dst_dir"/*.md; do
        [ -L "$dst_file" ] || continue
        local target
        target=$(readlink "$dst_file")
        # 이 repo의 파일을 가리키는 symlink만 대상
        if [[ "$target" == "$src_dir"/* ]] && [ ! -e "$target" ]; then
            rm "$dst_file"
            log "UNLINK: $dst_file (source deleted)"
        fi
    done
}

# agents → commands (파일 단위)
sync_symlinks "$REPO_DIR/agents" "$CLAUDE_COMMANDS"
sync_symlinks "$REPO_DIR/agents" "$CODEX_COMMANDS"

log "Synced to $(git -C "$REPO_DIR" rev-parse --short HEAD)"
