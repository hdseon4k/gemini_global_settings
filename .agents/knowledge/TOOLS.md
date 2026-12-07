# Tools & Verified Recipes

## 1. 런타임 및 기본 환경
- **OS / Shell**: Windows / Windows PowerShell 5.1
- **VCS**: Git (`.git` 초기화 완료)
- **Target Global Path**: `~/.gemini/config/` (백업 경로: `~/.gemini/backups/prompt_yyyyMMdd_HHmmss/`)

## 2. 검증된 CLI 레시피 (Verified Recipes)
- **전역 프롬프트·설정 동기화 및 해시 검증**:
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\sync.ps1
  ```
  - 기존 `~/.gemini/config/` 관리 대상 파일 백업(레거시 `~/.gemini/GEMINI.md` 존재 시 백업 후 제거) → 워크스페이스 `config/` 파일 배포 → SHA-256 해시 일치 여부 검증(`SYNC_OK` 출력 확인).

## 3. 재사용 스크립트 & 스킬 레지스트리
| 구분 | 경로 | 용도 | 실행 / 트리거 |
| :--- | :--- | :--- | :--- |
| 배포 스크립트 | `sync.ps1` | 로컬 SSOT(`config/`) → `~/.gemini/config/` 백업·배포·SHA-256 검증 | `.\sync.ps1` |
| 가드레일 훅 | `config/hooks/block-browser.ps1` | 브라우저 서브에이전트 자동 호출 차단 | `config/hooks.json` 연동 |
| 전역 스킬 SSOT | `config/skills/project-registration/SKILL.md` | 신규 프로젝트 `.agents/` 구조 및 지식 베이스 초기화 | `"새로운 프로젝트로 등록해줘"` |
| 전역 스킬 SSOT | `config/skills/session-archiving/SKILL.md` | 세션 작업 내역 `.agents/knowledge/` 아카이빙 및 Git 커밋 | `"오늘은 여기까지"`, `"세션 종료"` |

---
관련 문서: [[README]]

#Knowledge #Tools
