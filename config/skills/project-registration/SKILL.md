---
name: project-registration
description: 신규 프로젝트 표준 구조(.agents/) 생성 및 지식 저장소를 초기화합니다. "새로운 프로젝트로 등록해줘" 트리거 시 실행.
---

# New Project Registration Skill

## 실행 절차
1. **목표 확인**: 요구사항 미입력 시 단답형 질의 (`목표/요구사항 입력 요망:`).
2. **표준 디렉터리 구성 (CWD)**:
   - `.agents/rules/`, `.agents/skills/`, `.agents/workflows/`, `.agents/knowledge/`
3. **표준 문서 생성**:
   - `.agents/knowledge/GOAL.md` (프로젝트 헌장, 태그 `#Charter`, `#GOAL`, 링크 `[[README]]`)
   - `.agents/knowledge/README.md` (ADR 템플릿, 태그 `#Knowledge`, `#README`, 링크 `[[GOAL]]`, `[[TOOLS]]`)
   - `.agents/knowledge/TOOLS.md` (런타임 환경·검증된 CLI 레시피·Python/Node/Rust 재사용 스크립트 레지스트리 템플릿, 태그 `#Knowledge`, `#Tools`, 링크 `[[README]]`)
   - `.agents/config.json` (`{ "userSettings": {} }`)
4. **Git 초기화**:
   - `.git/` 미존재 시 `git init`
   - `.gitignore` 생성 (node_modules, venv, .env, *.log, .agents/config.json 등 추가)
5. **전역 레지스트리 갱신**: `C:/Users/hdseon/.gemini/projects.json`에 `{"projects": {"경로": "프로젝트명"}}` 반영.
6. **결과 보고**: 3줄 이하 개조식(✅) 완료 출력.
