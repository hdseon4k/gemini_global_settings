---
name: project-registration
description: 신규 프로젝트 표준 구조(.agents/) 생성 및 지식 저장소를 초기화합니다. "새로운 프로젝트로 등록해줘" 트리거 시 실행.
---

# New Project Registration Skill

## 실행 절차
1. **목표 확인**: 요구사항 미입력 시 단답형 질의 (`목표/요구사항 입력 요망:`).
2. **표준 디렉터리 구성 (CWD)**:
   - `.agents/rules/`, `.agents/skills/`, `.agents/knowledge/`
3. **표준 문서 생성**:
   - `.agents/knowledge/GOAL.md` (프로젝트 헌장, 태그 `#Charter`, `#GOAL`, 링크 `[[README]]`, `[[STATUS]]`)
   - `.agents/knowledge/STATUS.md` (진행 현황·다음 작업·핵심 결정 요약, 태그 `#Knowledge`, `#Status`, 링크 `[[GOAL]]`, `[[README]]`)
   - `.agents/knowledge/README.md` (지식 베이스 인덱스 및 ADR 가이드, 태그 `#Knowledge`, `#README`, 링크 `[[GOAL]]`, `[[STATUS]]`, `[[TOOLS]]`)
   - `.agents/knowledge/TOOLS.md` (런타임 환경·검증된 CLI 레시피·재사용 스크립트 레지스트리 템플릿, 태그 `#Knowledge`, `#Tools`, 링크 `[[README]]`)
4. **Git 초기화**:
   - `.git/` 미존재 시 `git init`
   - `.gitignore` 생성 또는 보강 (`node_modules/`, `.venv/`, `venv/`, `.env`, `*.log`, `dist/`, `target/` 등)
5. **결과 보고**: 3줄 이하 개조식(`✅`) 완료 출력.
