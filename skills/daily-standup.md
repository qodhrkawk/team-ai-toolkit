---
name: daily-standup
description: 어제 작업과 오늘 할 일을 정리합니다.
tools: [Bash, Read]
mcp: [jira, github]
---

# Daily Standup

어제 커밋 이력과 오늘의 Jira 티켓을 기반으로 스탠드업 보고를 생성한다.

## 작업 절차

1. **어제 커밋 수집**: 현재 디렉토리의 git repo에서 어제 날짜의 커밋을 가져온다.

```bash
git log --oneline --after="$(date -v-1d '+%Y-%m-%d 00:00')" --before="$(date '+%Y-%m-%d 00:00')" --author="$(git config user.name)"
```

2. **오늘 Jira 티켓 조회**: Jira MCP로 현재 사용자에게 할당된 In Progress / To Do 상태의 티켓을 조회한다.

3. **블로커 확인**: 티켓 중 blocked 상태이거나 코멘트에 질문이 달린 것을 식별한다.

4. **보고 생성**: 아래 포맷으로 출력한다.

## 출력 포맷

### 📋 Daily Standup — {오늘 날짜}

**어제 한 일:**
- (커밋 기반으로 작업 요약, 티켓 번호 포함)

**오늘 할 일:**
- (Jira 티켓 기반, 우선순위 순)

**블로커:**
- (있으면 나열, 없으면 "없음")
