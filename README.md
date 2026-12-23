# Gemini Global Settings

로컬 환경의 Gemini(Antigravity) 전역 규칙, 가드레일 훅, 정형 스킬을 **SSOT(Single Source of Truth)**로 관리하고, 자동 백업·배포·SHA-256 무결성 검증을 수행하는 형상 관리 저장소입니다.

## Repository Structure

```text
.
├── config/
│   ├── AGENTS.md                               # 경량 전역 에이전트 규칙 (핵심 안전·출력·PDCA·승인 게이트)
│   ├── hooks.json                              # PreToolUse / PreInvocation 가드레일·라우터 훅 설정
│   ├── hooks/
│   │   ├── block-browser.ps1                   # AI 브라우저 자동 조작 차단 훅 스크립트
│   │   ├── guard-workspace.ps1                 # C:\Workspace 루트 직하 오염 차단 훅 스크립트
│   │   └── model-router.ps1                    # PreInvocation 동적 PDCA 모델 라우팅 안내 훅
│   └── skills/
│       ├── pdca-routing/SKILL.md               # 2축 모델 라우팅 매트릭스·Execution Manifest 규격 스킬
│       ├── project-registration/SKILL.md       # 신규 프로젝트 .agents/ 구조 초기화 스킬
│       ├── session-archiving/SKILL.md          # 세션 작업 내역 아카이빙 및 Git 커밋 스킬
│       └── workspace-governance/SKILL.md       # 7대 폴더 거버넌스·Obsidian·TOOLS.md 규격 스킬
├── sync.ps1                                    # ~/.gemini/config/ 자동 백업·배포·SHA-256 검증 스크립트
├── package.ps1                                 # 오프라인 배포용 Portable ZIP 패키지 생성 스크립트 (dist/ 출력)
├── portable-overrides.json                     # 배포 패키지용 Portable 프로파일 오버라이드 (7대 폴더·고정 경로 제외)
├── .gitignore
├── LICENSE
└── README.md
```

## Quick Start (Windows PowerShell)

### 1. 저장소 복제
```powershell
git clone https://github.com/hdseon4k/gemini_global_settings.git C:\Workspace\_meta\global-prompts
cd C:\Workspace\_meta\global-prompts
```

### 2. 전역 설정 동기화 실행
```powershell
powershell -ExecutionPolicy Bypass -File .\sync.ps1
```

실행 시 다음 작업이 자동으로 수행됩니다.
1. 기존 `~/.gemini/config/` 관리 대상 파일(및 레거시 `~/.gemini/GEMINI.md`)을 `~/.gemini/backups/prompt_yyyyMMdd_HHmmss/`에 자동 백업
2. `config/` 하위 9개 SSOT 파일을 `~/.gemini/config/`에 배포
3. 원본과 배포본의 SHA-256 해시 일치 여부 검증 후 `SYNC_OK` 출력

### 3. 다른 PC 오프라인 배포 패키지 생성
```powershell
powershell -ExecutionPolicy Bypass -File .\package.ps1
```

- `dist/gemini-global-prompts_yyyyMMdd_HHmmss.zip` 및 `.zip.sha256` 생성 (`dist/`는 `.gitignore` 제외)
- 원본 `config/`는 유지하고, 배포본에만 [portable-overrides.json](portable-overrides.json)을 적용(8개 파일, `guard-workspace.ps1`·7대 폴더·`C:\Workspace` 고정 경로 미포함)
- 대상 PC에서 압축 해제 후 `install.bat` 더블클릭 또는 `powershell -ExecutionPolicy Bypass -File .\install.ps1` (`-DryRun` 지원) 실행
- 원하는 위치에 프로젝트 폴더 생성 → Antigravity로 열기 → `"새로운 프로젝트로 등록해줘"` 입력으로 즉시 사용 가능

## Core Policies

- **SSOT 일원화**: `~/.gemini/config/`를 직접 수정하지 않고 본 저장소의 `config/`에서 개정·검증한 뒤 `sync.ps1`로 반영합니다.
- **Progressive Disclosure 슬림화**: `AGENTS.md`는 매 턴 필수 불변 원칙만 경량 유지하고, 상세 매트릭스(`pdca-routing`)와 폴더·Obsidian 규격(`workspace-governance`)은 필요 시 로딩되는 전역 스킬로 분리합니다.
- **PDCA 동적 모델 라우팅**: 진입 시점 모델 가이드는 `model-router.ps1` 훅에 위임하고, `AGENTS.md`는 `Execution Manifest`·`/new` 핸드오프·캐시 보호 위임만 유지해 경량 모델 마찰을 최소화합니다.
- **물리 가드레일 훅**: `hooks.json`과 `block-browser.ps1` / `guard-workspace.ps1`을 통해 AI 브라우저 자동 조작과 `C:\Workspace` 루트 직하 오염을 시스템 레벨에서 차단합니다.
- **로컬 컨텍스트 격리**: 세션 아티팩트 및 개별 프로젝트 지식 베이스(`.agents/knowledge/`)는 각 프로젝트 로컬 환경에 격리 보관합니다.
- **Workspace 7대 폴더 거버넌스**: Workspace 루트(`C:\Workspace`) 직하 오염을 차단하고 `roles/`, `projects/`, `lab/`, `tools/`, `knowledge/`, `_meta/`, `_archive/` 7대 표준 디렉터리로 역할·수명주기를 격리하며, 산하 역할·프로젝트 폴더명은 영문 대문자로 통일합니다.

## Legacy Archive

기존 직접 클론 방식(v1/v2) 및 레거시 플러그인·설정 히스토리는 [`archive/legacy-v1-v2`](../../tree/archive/legacy-v1-v2) 브랜치에 보존되어 있습니다.
