# Gemini Global Settings

로컬 환경의 Gemini(Antigravity) 전역 규칙, 가드레일 훅, 정형 스킬을 **SSOT(Single Source of Truth)**로 관리하고, 자동 백업·배포·SHA-256 무결성 검증을 수행하는 형상 관리 저장소입니다.

## Repository Structure

```text
.
├── config/
│   ├── AGENTS.md                               # 전역 에이전트 규칙 (토큰 최적화, PDCA 모델 라우팅, 안전·지식베이스·Workspace 폴더 규격)
│   ├── hooks.json                              # PreToolUse 가드레일 훅 설정
│   ├── hooks/
│   │   └── block-browser.ps1                   # AI 브라우저 자동 조작 차단 훅 스크립트
│   └── skills/
│       ├── project-registration/SKILL.md       # 신규 프로젝트 .agents/ 구조 초기화 스킬 (Workspace 루트 보호 가드 포함)
│       └── session-archiving/SKILL.md          # 세션 작업 내역 아카이빙 및 Git 커밋 스킬
├── sync.ps1                                    # ~/.gemini/config/ 자동 백업·배포·SHA-256 검증 스크립트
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
2. `config/` 하위 5개 SSOT 파일을 `~/.gemini/config/`에 배포
3. 원본과 배포본의 SHA-256 해시 일치 여부 검증 후 `SYNC_OK` 출력

## Core Policies

- **SSOT 일원화**: `~/.gemini/config/`를 직접 수정하지 않고 본 저장소의 `config/`에서 개정·검증한 뒤 `sync.ps1`로 반영합니다.
- **PDCA 적응형 모델 라우팅**: 작업 단계(`Plan` / `Do` / `Check` / `Action` / `Lookup`)와 모델 체급을 매핑하여 토큰 낭비와 저스펙 재작업을 방지합니다.
- **브라우저 자동 검증 차단**: `hooks.json`과 `block-browser.ps1`을 통해 AI의 브라우저 자동 실행·조작을 전역 차단합니다.
- **로컬 컨텍스트 격리**: 세션 아티팩트 및 개별 프로젝트 지식 베이스(`.agents/knowledge/`)는 각 프로젝트 로컬 환경에 격리 보관합니다.
- **Workspace 7대 폴더 거버넌스**: Workspace 루트(`C:\Workspace`) 직하 오염을 차단하고 `roles/`, `projects/`, `lab/`, `tools/`, `knowledge/`, `_meta/`, `_archive/` 7대 표준 디렉터리로 역할·수명주기를 격리하며, 산하 역할·프로젝트 폴더명은 영문 대문자로 통일합니다.

## Legacy Archive

기존 직접 클론 방식(v1/v2) 및 레거시 플러그인·설정 히스토리는 [`archive/legacy-v1-v2`](../../tree/archive/legacy-v1-v2) 브랜치에 보존되어 있습니다.
