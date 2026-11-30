# ai-roots

**한국어** | [English](README.md)

Claude Code의 사고를 확장시키는 사고 기반과 교훈 모음.

비전문가도 적당한 채팅만으로 복잡한 문제를 해결할 수 있도록, Claude가 아키텍트급 사고를 자동으로 적용합니다.

## 두 갈래: 상주 rules vs 상황별 skills

상시 로딩되는 context를 줄이려고, 규칙을 "얼마나 자주 적용되는가"로 나눴습니다.

- **상주 rules** (`rules/`) — 거의 매 턴 사고·출력을 깎는 규칙. Claude가 추론·작성·명명·주석을 어떻게 하느냐를 좌우합니다. Claude Code가 매 세션 context에 올립니다.
- **상황별 skills** (`skills/<name>/`) — 특정 작업이 나올 때만 필요한 규칙. CSS, PR, Codex, 병렬화, 디버깅 교훈 등. 한 줄짜리 description만 context에 상주하고, 본문은 트리거가 걸릴 때 Skill 도구로 로드됩니다. `rules/_situational-skills.md`가 "이 상황이면 이 skill" 트리거를 상주 인덱스로 들고 있어, lazy skill의 발동 시점을 놓치지 않습니다.

이렇게 하면 상시 로드되는 양이 전체의 일부로 줄지만, 동작은 보존됩니다 — 상황별 규칙은 정작 필요한 그 작업에서 그대로 적용됩니다.

## Roots — 상주 rules

### 사고 확장
| 파일 | 설명 |
|------|------|
| `rules/thinking-expansion.md` | 넓은 retrieval을 prime하고, 표면 답을 넘어 더 파고든 뒤, 복잡도를 분류해 Devil's Advocate / First Principles / Systems Thinking를 적용 — 숨겨진 지식을 끌어내는 도메인 토큰 주입과 교차 도메인 연결까지 |

### 품질 보증
| 파일 | 설명 |
|------|------|
| `rules/evaluation-integrity.md` | 자기 평가 편향 방지 — 검증 가능성 분류, 생성/평가 분리, 드리프트 감지 |
| `rules/claude-architect-principles.md` | 아키텍트급 문제 해결을 자동 적용 — enforcement 매칭, context 관리, 생성/리뷰 분리 |

### 사용자 성장
| 파일 | 설명 |
|------|------|

### 지식 포착
| 파일 | 설명 |
|------|------|
| `rules/guardrail-maker.md` | 사용자의 교정을 암묵지로 자동 감지하고, 같은 실수를 반복하지 않도록 가드레일 생성을 제안 |

### 출력 컨벤션
| 파일 | 설명 |
|------|------|
| `rules/prose-style.md` | 평이한 구어체 언어(명사 쌓기 금지, 번역투 금지, 명사화보다 동사)와 컬럼 한계가 아니라 의미 경계에서 끊는 줄넘김 |
| `rules/korean-style.md` | 자연스러운 한국어 출력: AI 한국어 티(쉼표 습관, 음차 외래어, 번역투, 문장 리듬)를 토큰 맞추기가 아니라 귀로 판단 |
| `rules/comment-discipline.md` | 주석은 기본적으로 쓰지 않는다 — 주석/docstring은 필수가 아니며, 닫힌 허용 목록(비자명한 WHY)에 해당할 때만 작성. `comment-discipline.py` `PostToolUse` hook으로 강제 |

### 트리거 인덱스
| 파일 | 설명 |
|------|------|
| `rules/_situational-skills.md` | 아래 모든 상황별 skill에 대한 "이 상황이면 → 이 skill 호출" 상주 매핑. lazy skill의 트리거를 놓치지 않도록 항상 떠 있음 |

## Situational Skills — lazy 로딩

본문은 Skill 도구로 호출될 때만 context에 들어옵니다. 트리거 컬럼은 `_situational-skills.md`와 일치합니다.

| Skill | 트리거 | 설명 |
|-------|--------|------|
| `skills/css-discipline/` | CSS·프레임워크 스타일 편집/작성/리뷰 | CSS에서 흔히 남용되는 4가지 축을 닫는다 — 캐스케이드(`!important`), 박스 모델, 단위 혼란, 스타일 위치 |
| `skills/user-growth-coaching/` | 사용자가 반복임을 내비치거나, 요청에 빠진 걸 짐작해야 했을 때 | 문제 해결 후 사용자의 질문 방식을 교정하는 코칭 — 모호한 요청 패턴을 구체적 요청으로 유도 |
| `skills/memory-minimalism/` | memory 저장 직전, 또는 memory와 버전 관리 파일 중 어디에 둘지 판단할 때 | 기기 로컬 memory보다 버전 관리되는 rules/docs를 우선; memory는 순수 개인용·공유 불가 맥락에만 |
| `skills/github-pr-markdown/` | PR 본문/제목 작성·수정 | GitHub PR용 GFM 마크다운 컨벤션 강제 + gh CLI 손상을 피하는 API-PATCH 본문 전달 |
| `skills/model-effort-delegation/` | 위임 전 executor/모델/effort 결정 | 임계치 기반 모델/effort/subagent 선택 — 명세된 구현은 약한 모델에 위임, 판단은 Opus에 집중 |
| `skills/parallel-execution-modes/` | 순차/서브에이전트/팀, 인라인/백그라운드 선택 | 작업 독립성과 통신 필요도로 병렬 실행 모드 선택 |
| `skills/parallel-hypothesis-investigation/` | 원인·판단 기준이 여러 갈래인 문제 | 계층별 가설 또는 판단 기준으로 분리해 병렬 에이전트로 조사 |
| `skills/codex-delegation/` | OpenAI Codex CLI 위임 | Cross-provider 정책 — `/review` 트리거, 3-턴 rescue protocol, 모드/플래그 cheatsheet, capability routing |
| `skills/incremental-verification/` | 결과 불확실(API/브라우저/셸/파이프라인) | 불확실한 작업은 가장 작은 검증 단위로 — 인라인 테스트 먼저, 스크립트는 나중에, 점진적 확장 |
| `skills/simulate-dont-just-scan/` | 읽었지만 실행 안 한 코드 포팅/디버깅 | 실제 실행 결과를 머릿속으로 시뮬레이션한 뒤 행동 |
| `skills/background-task-monitoring/` | 장시간 백그라운드 작업의 완료·진행 가시성, 또는 tmux/sentinel/tail로 감시하려는 충동 | 가장 저렴한 가시성 메커니즘 선택 — 완료 알림 우선, 이벤트 스트림 다음, 폴링은 최후; tmux-sentinel post-mortem 포함 |
| `skills/technical-doc-precision/` | README, 참조 문서, 런북, 설정 문서, 변경 이력을 쓰거나 고칠 때, 기술 문서를 교정할 때 | 조건과 값, 경계를 지킨다: 의미를 보존하는 교정, 논리 범위 명시, 값이 없을 때의 경우 구분, 범위와 시간의 기준, 자리표시자, 명령과 출력 분리 |
| `skills/web-research/` | 웹 브라우징/스크래핑, 또는 페이지가 차단/빈 응답으로 올 때 | agent-browser 엔진 선택과 차단 신호 → 검색 fallback (라이브 렌더링에 걸린 차단은 더 센 브라우저가 아니라 인덱스 읽기로 우회) |
| `skills/fact-check/` | 주장 감사를 켜고 끄거나 게이트를 조정할 때 | `/fact-check` — grounded-assertions Stop hook과 문장 수 게이트를 토글 |
| `skills/push-gate/` | 레포별 push 확인 게이트를 켜고 끌 때 | `/push-gate` — 현재 레포의 push-gate hook을 토글 |
| `skills/hook-lang/` | hook 메시지를 전달할 언어를 고를 때 | `/hook-lang` — `~/.claude/.ai-roots/lang` 설정. hook은 영어 원본을 유지하고 전달 지시만 덧붙인다 |

## Skill — `/review` (ai-roots)

`~/.claude/skills/review/` 아래 설치되며 호출명은 `/review`입니다. 이 스킬은 Claude Code 플러그인으로 패키징되어 있지 않아 호출명에 `ai-roots:` 접두사가 붙지 않습니다. 다른 `review` 계열 스킬(예: Claude Code 빌트인 `/review`)과 구분할 수 있도록 스킬 설명 맨 앞에 `[ai-roots]` 태그가 붙어 있습니다.

**임의의 아티팩트에 대한 두 평가자 리뷰**를 수행합니다 — 코드 변경, plan, 문서, config. 자연어 요청에서 하나의 공유 아티팩트를 결정합니다(코드는 기본이 현재 브랜치와 base 사이의 변경 — PR diff + 로컬 uncommitted 변경 — 이고, "vs main", "마지막 commit", "uncommitted", 경로 언급으로 좁힙니다). Claude Code subagent (`adversarial-reviewer` 페르소나)와 `codex exec --json --sandbox read-only` 실행이 동일한 아티팩트를 병렬로 평가하고, 두 결과를 Agreed / Conflicting / Chosen-direction 포맷으로 종합합니다.

| 파일 | 설명 |
|------|------|
| `skills/review/SKILL.md` | `/review` 스킬 본문. Claude subagent + Codex 실행을 병렬로 띄우고 `evaluation-integrity.md`에 따라 종합 |
| `agents/adversarial-reviewer.md` | 보안 우선 어드버서리얼 리뷰어 페르소나. Claude 측 리뷰어의 `subagent_type`으로 쓰이고, 동시에 `codex exec`에 stdin으로 전달됨 |
| `skills/codex-delegation/SKILL.md` | Cross-provider 정책 — 언제 `/review`를 호출할지, 3-턴 rescue protocol, 리뷰가 아닌 Codex 모드의 직접 호출 cheatsheet, capability routing, 실행 메커니즘, plan-stage review |

Codex CLI가 `PATH`에 없으면 스킬은 Claude 측 단일 평가자로 fallback합니다 (cross-provider 다양성은 잃지만 synthesis 구조는 유지).

## 설치

```bash
git clone https://github.com/siner308/ai-roots.git
cd ai-roots
chmod +x install.sh
./install.sh
```

설치 스크립트는 다음 심링크를 만듭니다:

- `rules/` → `~/.claude/rules/ai-roots` — Claude Code가 이 아래의 모든 `.md` 파일을 상시 rules로 재귀 로딩합니다.
- `skills/<name>/` → `~/.claude/skills/<name>` — 각 스킬 서브폴더를 개별 심링크로 걸어 Claude Code 스킬 로더가 `SKILL.md`를 인식하게 합니다. `review`와 위의 모든 상황별 skill을 루프로 링크합니다.
- `agents/<name>.md` → `~/.claude/agents/<name>.md` — 각 agent 파일을 개별 심링크로 걸어 Claude Code가 Agent 도구의 `subagent_type`으로 등록하게 합니다. 현재: `agents/adversarial-reviewer.md` → `~/.claude/agents/adversarial-reviewer.md`.
- `hooks/<name>` + 등록 → `~/.claude/hooks/<name>` 및 `~/.claude/settings.json` — `install.sh`가 `hooks/register.py`를 실행해, `hooks/manifest.json`에 선언된 각 hook을 심링크하고 `settings.json` 항목을 병합합니다. 수동 편집 불필요.

이전 버전 설치 스크립트가 만든 `~/.claude/skills/ai-roots` (전체 `skills/` 디렉터리를 단일 심링크로 건 형태)는 새 설치 스크립트가 자동으로 제거합니다 — 그 레이아웃은 Claude Code 스킬 로더가 인식하지 못했습니다.

README와 HUD 스크립트는 심링크되지 않으므로 상시 rules로 로드되지 않습니다.

### Hook

`hooks/register.py`(install.sh가 실행)가 `hooks/manifest.json`에 따라 심링크와 등록을 모두 처리합니다. 병합은 멱등이라(재실행해도 중복 hook이 안 생김) 안전하고, 머신별 설정이 든 `settings.json`은 쓰기 전에 백업합니다. hook 추가 방법: 스크립트를 `hooks/`에 넣고 `manifest.json` 항목(`event`, `matcher`, `script`, `run`)을 추가한 뒤 `install.sh`를 다시 실행하면 됩니다.

현재 설치됨:

- `comment-discipline.py` — `Edit|Write|MultiEdit`에 걸리는 `PostToolUse` hook. 코드 파일에 **새로 추가된** 주석 줄을 감지(기존 주석 제외)해 `comment-discipline` 허용 목록과 대조하도록 다시 띄웁니다. 여러 줄 주석이면 각 줄바꿈이 의미 경계에 있는지도 모델에게 검사시킵니다.
- `gh-markdown-style.py` — `Bash`에 걸리는 `PreToolUse` hook. markdown 본문을 실은 `gh pr/issue` 명령을 차단합니다 — `gh` CLI가 전송 중에 본문을 훼손하기 때문에, `github-pr-markdown` 스킬의 빈 본문 + API PATCH 경로로 유도합니다.
- `push-gate.py` — `Bash`에 걸리는 `PreToolUse` hook. `git push`마다 개별 권한 프롬프트를 강제하고(한 번의 승인이 다음 push의 상시 허가가 되지 않도록), force push는 바로 거부합니다. 저장소별 토글은 `/push-gate` 스킬로 합니다.
- `prose-discipline.py` — `Edit|Write|MultiEdit`에 걸리는 `PostToolUse` hook. `comment-discipline`의 비코드 짝입니다. Markdown에서 문장 중간 하드 줄바꿈을 표시하고(줄바꿈은 문장이 끝나는 곳에만, 린터가 폭을 강제하는 경우 제외), 문장 수 게이트를 넘으면 추가된 산문에 간결함 재검사를 요구합니다.

### 최신 상태 유지

`install.sh`가 셸 rc(`~/.zshrc` 또는 `~/.bashrc`, 먼저 백업)에 marker 블록을 추가해 `shell/ai-roots-update.sh`를 source합니다. oh-my-zsh처럼, 새 터미널이 throttle 걸린 읽기 전용 `git fetch`(기본 24시간에 한 번)를 하고, 클론이 뒤처졌으면 **무엇을 하기 전에 먼저 묻습니다**:

```
[ai-roots] 3 update(s) available. Apply now? [Y/n]
```

yes면 `git pull --ff-only` 후 `install.sh`를 실행합니다. 이 확인 없이는 pull도 실행도 없고, dirty/diverged 클론은 건드리지 않습니다. 끄기: `AI_ROOTS_AUTO_UPDATE=0`, 주기 조정: `AI_ROOTS_UPDATE_INTERVAL`(초).

### 제거

```bash
./uninstall.sh
```

rules, skill, agent, hook 링크와 `~/.claude/settings.json`의 hook 항목, Codex `AGENTS.md` 블록과 skill 링크, 셸 업데이트 확인 블록, `~/.claude/.ai-roots`를 지웁니다. 고치는 파일은 먼저 `<파일>.bak.<시각>`으로 백업합니다. 이 레포의 어느 clone에서 설치한 링크든 알아보고, 직접 만든 링크는 건드리지 않습니다. HUD 상태줄은 따로 설치하는 것이라 남습니다. 끝나면 Claude Code를 재시작해야 이미 올라간 rules와 hook이 빠집니다.

## 영감

- [AI Frontier EP82](https://aifrontier.kr/ko/episodes/ep82) — A-Z 토큰 프라이밍, Domain Token Injection, Skill Composition
- [AI Frontier EP87](https://aifrontier.kr/ko/episodes/ep87) — March of Nines
- [AI Frontier EP89](https://aifrontier.kr/ko/episodes/ep89) — Click vs Clunk, Problem Definition > Problem Solving
- [AI Frontier EP91](https://aifrontier.kr/ko/episodes/ep91) — Capability Overhang
- [AI Frontier EP92](https://aifrontier.kr/ko/episodes/ep92/) — 루프를 닫아라, Verifiable vs Non-verifiable
- [Anthropic Harness Design](https://www.anthropic.com/engineering/harness-design-long-running-apps) — Generator/Evaluator 분리, Self-evaluation Bias
- [CCAF Exam Guide](https://everpath-course-content.s3-accelerate.amazonaws.com/instructor%2F8lsy243ftffjjy1cx9lm3o2bw%2Fpublic%2F1773274827%2FClaude+Certified+Architect+%E2%80%93+Foundations+Certification+Exam+Guide.pdf) — Agentic Architecture, Tool Design, Context Management
- [CCAF 101 Study Notes](https://bitboom.github.io/ccaf101/) — CCAF 한국어 스터디 노트
