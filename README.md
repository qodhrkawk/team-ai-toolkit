# Team AI Toolkit

팀 공유 AI 에이전트, 스킬, 지식 베이스를 Git repo 하나로 관리한다.

Claude Code와 Codex에서 동일한 에이전트/스킬을 사용할 수 있고, symlink 기반이라 `git pull` 한 번이면 최신 상태로 동기화된다.

## 개요

```
team-ai-toolkit/
├── agents/          # 에이전트 (.md) → ~/.claude/commands/ 에 symlink
├── skills/          # 스킬 (.md)    → ~/.claude/skills/team/ 에 symlink
├── knowledge/       # 팀 지식       → ~/team-knowledge/ 에 symlink
├── scripts/         # setup / sync / uninstall
└── config/          # launchd plist (자동 동기화)
```

**원리**: 에이전트/스킬 파일을 각 AI 도구의 네이티브 디렉토리에 symlink로 연결한다. 팀원 모두가 동일한 에이전트와 지식 베이스를 사용하게 되어, 리뷰 품질이 일관되고 온보딩이 간소화된다.

## 빠른 시작

```bash
# 1. clone
git clone https://github.com/qodhrkawk/team-ai-toolkit.git ~/team-ai-toolkit

# 2. 설치 (symlink 생성 + launchd 등록)
~/team-ai-toolkit/scripts/setup.sh

# 3. 바로 사용
claude
> /user:code-reviewer 123
> /user:jira-agent PROJ-456
```

`setup.sh`가 하는 일:
- `agents/*.md` → `~/.claude/commands/`, `~/.codex/commands/` (파일 단위 symlink)
- `skills/` → `~/.claude/skills/team/` (디렉토리 symlink)
- `knowledge/` → `~/team-knowledge/` (디렉토리 symlink)
- `~/.claude/CLAUDE.md`에 팀 지식 경로 추가
- `launchd` 등록 (매일 10:30 자동 동기화)

개인 커맨드/스킬과 충돌 시 기존 파일을 `.bak`으로 백업한다.

## 에이전트

| 커맨드 | 설명 | MCP 의존 |
|--------|------|----------|
| `/user:code-reviewer <PR#>` | PR을 팀 컨벤션 기준으로 리뷰 | github |
| `/user:jira-agent <TICKET>` | Jira 티켓 분석 + 서브태스크 분해 | jira |

## 스킬

| 스킬 | 설명 | MCP 의존 |
|------|------|----------|
| `daily-standup` | 어제 커밋 + 오늘 Jira 티켓 기반 스탠드업 | jira, github |

## 팀 지식

`~/team-knowledge/`로 접근. 에이전트가 리뷰/분석 시 자동 참조한다.

| 경로 | 내용 | 참조하는 에이전트 |
|------|------|-------------------|
| `dev/coding-conventions.md` | 코딩 컨벤션 | code-reviewer |
| `dev/pr-review-checklist.md` | PR 리뷰 체크리스트 | code-reviewer |
| `infra/deploy-guide.md` | 배포 절차 | jira-agent |
| `til/` | 트러블슈팅 메모 | - |
| `references/` | 외부 참고 자료 | - |

## 동기화

| 방식 | 타이밍 | 방법 |
|------|--------|------|
| 자동 | 매일 10:30 + 로그인 시 | `launchd` (macOS) |
| 수동 | 언제든 | `~/team-ai-toolkit/scripts/sync.sh` |

자동 동기화는 `git pull --ff-only` 후 새 에이전트 파일의 symlink을 추가하고, 삭제된 파일의 dangling symlink를 정리한다. 로그: `/tmp/team-ai-toolkit-sync.log`

## 기여 방법

### 새 에이전트/스킬 추가

1. 브랜치 생성: `feature/add-xxx-agent`
2. 파일 작성 (아래 템플릿 참고)
3. 로컬에서 테스트: `~/.claude/commands/`에 직접 넣고 실행
4. PR 생성 → 팀원 1명 이상 리뷰
5. main 머지 → 다음 동기화에서 전원 반영

### 파일 템플릿

```markdown
---
name: agent-name
description: 한 줄 설명 (커맨드 목록에 표시됨)
tools: [Bash, Read, Grep]
mcp: [jira, github]
---

# 역할 정의
You are a [역할]. When given [입력]:

# 작업 절차
1. ...

# 참조할 팀 지식
- ~/team-knowledge/dev/coding-conventions.md

# 출력 포맷
- Summary: ...
```

### 네이밍 규칙

| 구분 | 패턴 | 예시 |
|------|------|------|
| 에이전트 | `{도메인}-agent.md` | `jira-agent.md` |
| 스킬 | `{동작}-{대상}.md` | `test-writer.md` |
| 지식 | `{주제}.md` (폴더로 분류) | `dev/coding-conventions.md` |

### frontmatter

- `name`, `description`: 필수
- `tools`: 선택. 에이전트가 사용하는 도구 목록
- `mcp`: 선택. 필요한 MCP 서버 (설치 안 된 팀원이 사전 파악 가능)

## 제거

```bash
~/team-ai-toolkit/scripts/uninstall.sh
```

개인 커맨드/스킬은 건드리지 않는다. `.bak` 백업이 있으면 자동 복원한다. repo 자체는 삭제하지 않는다.

## 요구사항

- macOS (launchd 사용)
- Git
- Claude Code 또는 Codex 설치
- MCP 서버: `github`, `jira` (에이전트별 선택적)
