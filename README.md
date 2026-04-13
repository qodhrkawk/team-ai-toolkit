# Team AI Toolkit

팀 공유 AI 에이전트, 스킬, 지식 베이스.
Claude Code와 Codex에서 동일한 에이전트/스킬을 사용할 수 있다.

## 빠른 시작

```bash
# 1. repo clone
git clone <REPO_URL> ~/team-ai-toolkit

# 2. 설치
~/team-ai-toolkit/scripts/setup.sh

# 3. 사용
claude
> /user:code-reviewer 123
> /user:jira-agent PROJ-456
```

## 에이전트 목록

| 커맨드 | 설명 |
|--------|------|
| `/user:code-reviewer` | PR을 팀 컨벤션 기준으로 리뷰 |
| `/user:jira-agent` | Jira 티켓 분석 + 서브태스크 분해 |

## 스킬 목록

| 스킬 | 설명 |
|------|------|
| `daily-standup` | 어제 작업 + 오늘 할 일 정리 |

## 팀 지식

`~/team-knowledge/` 에서 접근 가능.

| 경로 | 내용 |
|------|------|
| `dev/coding-conventions.md` | 코딩 컨벤션 |
| `dev/pr-review-checklist.md` | PR 리뷰 체크리스트 |
| `infra/deploy-guide.md` | 배포 절차 |
| `til/` | 트러블슈팅 메모 |
| `references/` | 외부 참고 자료 |

## 동기화

- 자동: 매일 10:30 + 로그인 시 (`launchd`)
- 수동: `~/team-ai-toolkit/scripts/sync.sh`

## 기여 방법

1. 브랜치 생성: `feature/add-xxx-agent`
2. 에이전트/스킬 작성 (frontmatter 포함)
3. 로컬에서 테스트
4. PR 생성 → 팀원 1명 이상 리뷰
5. main 머지 → 다음 동기화에서 전원 반영

### 에이전트 파일 구조

```markdown
---
name: agent-name
description: 한 줄 설명
tools: [Bash, Read, Grep]
mcp: [jira, github]
---

(프롬프트 내용)
```

### 네이밍 규칙

- 에이전트: `{도메인}-agent.md` (예: `jira-agent.md`)
- 스킬: `{동작}-{대상}.md` (예: `test-writer.md`)
- 지식: `{주제}.md`, 폴더로 분류 (예: `dev/coding-conventions.md`)

## 제거

```bash
~/team-ai-toolkit/scripts/uninstall.sh
```

개인 커맨드/스킬은 건드리지 않는다.
