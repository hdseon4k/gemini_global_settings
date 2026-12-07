---
name: session-archiving
description: 세션 아티팩트와 작업 내역을 .agents/knowledge/로 아카이빙하고 Git 커밋합니다. "오늘은 여기까지", "세션 종료", "세션 정리" 트리거 시 실행.
---

# Session Archiving Skill

## 실행 절차
1. **아티팩트 및 내역 취합**: 활성 세션 산출물(Plan, Walkthrough 등) 및 변경 파일 목록 확인.
2. **지식 문서 작성 및 STATUS 갱신**: `.agents/knowledge/`에 저장
   - 일반 요약: `Session_Summary_[YYYYMMDD].md` (중복 시 `_[순번].md`)
   - 중요 결정: `ADR_[번호]_[주제].md`
   - `STATUS.md` 존재 시 최신 진행 상태 반영
   - 필수 메타데이터: `[[GOAL]]`, `[[STATUS]]`, `[[README]]` 중 1개 이상 링크 + 태그(`#Session`, `#Knowledge`, `#ADR`, `#Status`)
3. **도구 및 실행 레시피 자산화 (Tool & Recipe Harvesting)**:
   - 세션 중 해결한 런타임·빌드·플래그 레시피를 `.agents/knowledge/TOOLS.md`에 기록·갱신 (미존재 시 `[[README]]` 연결 및 `#Knowledge`, `#Tools` 태그 포함 생성)
   - `scratch/` 또는 작업 중 작성한 재사용 가능 스크립트를 선별하여 프로젝트 도구 폴더 또는 `.agents/skills/<도구명>/SKILL.md`(하위 `scripts/` 포함)로 승격
4. **Git 기록 및 작업 트리 정리**:
   - `git status`로 잔여 변경 파일 확인 및 사용자 사전 승인 후 반영
   - `git add .agents/knowledge/` 및 승격된 로컬 스킬·승인된 변경사항 커밋 (`docs: 세션 아티팩트 및 지식 베이스 백업 [YYYYMMDD]`)
5. **세션 임시 파일 정리**:
   - 자산화 완료 후 **활성 세션 아티팩트 디렉터리(`<appDataDir>/brain/<conversation-id>/scratch/`) 내 일회성 임시 파일만 정리** (과거 세션 브레인·트랜스크립트 디렉터리 임의 삭제 금지)
6. **결과 보고**: 3줄 이하 개조식(`✅`) 출력 후 세션 종료.
