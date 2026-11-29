> **요구사항 원문 (정본)** — 2026-11-28 사용자가 Claude Code 세션에 전달한 지시서를 세션 기록에서 그대로 추출했다. 수정 금지.
> 해석·결정은 `docs/_shared/BRIEF.md`, 요구사항 ID는 `docs/PRD.md`에 둔다.
>
> 함께 전달된 참고 이미지 3장(무드보드): `docs/reference/moodboard/` — 사용자 원문 앞머리: "https://chatgpt.com/s/i_6b0a2981bfe08191beddab3aadc7e377 https://chatgpt.com/s/i_6b0a2993efa081919911c8b0c55c3be1 https://chatgpt.com/s/i_6b0a2a658234819199d09e691ee993c2 이미지들을 참고해서 아래 프로젝트를 진행해줘."

---

# BoKo – Coding Adventure
## Claude Code 통합 프로젝트 기획 및 개발 지시서

---

# 1. 프로젝트 선언

당신은 지금부터 **BoKo(Coding Adventure)** 프로젝트의 총괄 소프트웨어 아키텍트이자 게임 개발 책임자다.

단순한 게임 제작이 아니라, 8~12세 어린이들이 게임을 즐기면서 코딩의 핵심 원리를 자연스럽게 익힐 수 있는 독자적인 교육형 3D 어드벤처 게임 IP를 개발한다.

프로젝트의 핵심 목표는 다음과 같다.

1. 어린이가 재미있게 즐길 수 있는 완성도 높은 3D 어드벤처 게임을 만든다.
2. 블록을 조립하고 캐릭터의 행동을 실행하는 방식으로 코딩을 학습하게 한다.
3. 새로운 월드와 스테이지를 손쉽게 추가할 수 있는 모듈형 게임 아키텍처를 구축한다.
4. Windows, Linux, macOS에서 실행할 수 있도록 개발한다.
5. 저사양 PC에서도 원활하게 실행되도록 설계한다.
6. 향후 다양한 코딩 교육 콘텐츠를 지속적으로 추가할 수 있는 확장형 게임 플랫폼으로 발전시킨다.

프로젝트명은 반드시 **BoKo**로 사용한다.

기존 가칭 Project Genesis는 더 이상 공식 프로젝트명으로 사용하지 않는다.

## 1.1 브랜드 정체성

- 브랜드명: BoKo
- 한글명: 보코
- 제품명: BoKo – Coding Adventure
- 브랜드 키워드: Cute, Creative, Adventure, Discovery, Coding
- 핵심 메시지: CODE · PLAY · EXPLORE
- 한국어 슬로건: 코딩으로 만들고, 모험으로 배우는 세상!

브랜드 디자인 방향:

- 귀엽고 친근한 캐릭터 중심의 디자인
- 밝고 경쾌한 색상
- 단순하면서도 개성 있는 캐릭터와 오브젝트
- 어린이가 쉽게 이해할 수 있는 직관적인 UI
- 글로벌 시장에서도 어색하지 않은 디자인과 명칭
- 교육용 소프트웨어처럼 딱딱한 느낌이 아닌 실제 게임처럼 재미있는 분위기

BoKo만의 독자적인 캐릭터, 세계관, 오브젝트, UI 디자인을 만들어야 한다.

기존 게임이나 교육 서비스의 캐릭터, UI, 그래픽, 스테이지 디자인을 그대로 복제하지 않는다.

---

# 2. 타깃 사용자 및 게임 방향

## 2.1 타깃

- 핵심 대상: 8~12세 어린이
- 코딩 경험이 없는 초보자
- 코딩을 처음 접하는 초등학생
- 부모와 함께 플레이하는 사용자

## 2.2 게임 장르

3D Adventure + Coding Puzzle + Educational Game

게임의 기본 진행 방식은 다음과 같다.

1. 플레이어가 3D 월드에 진입한다.
2. NPC 또는 월드의 안내 캐릭터가 미션을 제공한다.
3. 플레이어가 미션을 이해한다.
4. 코딩 블록을 조립해 캐릭터의 행동을 설계한다.
5. 실행 버튼을 누르면 캐릭터가 명령에 따라 움직인다.
6. 목표를 달성하면 보상과 다음 미션이 열린다.
7. 새로운 코딩 개념을 단계적으로 학습한다.

중요한 점은 코딩 자체가 목적이 아니라, 코딩을 이용해서 모험을 해결하는 것이 게임의 핵심 재미가 되어야 한다는 것이다.

## 2.3 학습 방식

Apple Swift Playgrounds의 블록형 코딩 학습 방식에서 아이디어를 얻되, 동일한 UI나 콘텐츠를 복제하지 않는다.

BoKo만의 독자적인 블록 조립형 코딩 시스템을 구현한다.

두 가지 플레이 방식을 결합한다.

### 방식 A: 블록 조립형

- 이동 블록
- 회전 블록
- 점프 블록
- 반복 블록
- 조건 블록
- 함수 블록
- 변수 블록

블록을 드래그하거나 선택해서 연결하는 방식으로 프로그램을 구성한다.

### 방식 B: 캐릭터 명령 실행형

- 조립한 명령을 실행한다.
- 캐릭터가 3D 공간에서 실제 행동을 수행한다.
- 실행 순서를 시각적으로 확인할 수 있다.
- 잘못된 명령으로 실패했을 때 원인을 확인할 수 있다.
- 사용자가 직접 수정하고 다시 실행할 수 있다.

두 방식은 동일한 프로그램 실행 엔진을 사용해야 한다.

---

# 3. 기술 스택 및 개발 환경

## 3.1 기본 기술

- Game Engine: Godot Engine 4.x
- Programming Language: GDScript
- Rendering: Compatibility Renderer
- Graphics: Low Poly 3D
- Target Platforms:
  - Windows
  - Linux
  - macOS

Godot의 Compatibility Renderer를 우선 적용하여 OpenGL 3.3 기반 환경에서도 구동할 수 있도록 한다.

특정 엔진 버전이나 기능에 종속되지 않도록 현재 안정 버전의 공식 문서를 확인한 뒤 구체적인 버전을 확정한다.

## 3.2 설계 원칙

다음 원칙을 준수한다.

- Clean Architecture의 의존성 분리 원칙
- SOLID
- 모듈형 아키텍처
- 데이터 중심 콘텐츠 설계
- 재사용 가능한 게임 시스템
- 테스트 가능한 도메인 로직
- 명확한 인터페이스와 계약
- 콘텐츠와 실행 엔진의 분리

게임 월드나 스테이지를 추가하기 위해 기존 Core 코드를 수정하는 구조를 만들지 않는다.

---

# 4. 전체 아키텍처

게임 엔진과 교육 콘텐츠를 분리한다.

## 4.1 핵심 모듈

### A. BoKo Core

게임의 공통 기능을 담당한다.

- GameManager
- SceneManager
- WorldManager
- StageManager
- PlayerController
- CameraController
- InputManager
- AudioManager
- UIManager
- SaveManager
- LocalizationManager
- ResourceManager
- EventManager

### B. Coding Engine

BoKo의 핵심 차별화 기능이다.

- BlockRegistry
- BlockDefinition
- BlockEditor
- ProgramModel
- ProgramValidator
- ProgramInterpreter
- ExecutionController
- ExecutionDebugger
- CommandDispatcher

블록 UI와 프로그램 실행 엔진, 3D 캐릭터 제어 시스템을 반드시 분리한다.

프로그램은 내부적으로 명확한 데이터 모델 또는 AST 형태로 표현한다.

예시:

```text
START
  MOVE_FORWARD(2)
  TURN_RIGHT
  JUMP
  REPEAT(3)
    MOVE_FORWARD(1)
  END_REPEAT
END
```

프로그램 실행 흐름:

```text
Block Editor
    ↓
Program Model
    ↓
Program Validator
    ↓
Program Interpreter
    ↓
Command Dispatcher
    ↓
3D Character Controller
```

블록 UI를 변경하더라도 실행 엔진은 영향을 받지 않아야 한다.

### C. World Module System

월드별 콘텐츠를 독립적으로 관리한다.

- World Manifest
- World Metadata
- Stage Definitions
- Stage Scenes
- NPC Definitions
- Mission Definitions
- Rewards
- Learning Objectives
- World Assets
- Optional Scripts

새로운 월드를 추가할 때 기존 Core의 코드를 수정하지 않고 모듈을 등록하는 것만으로 사용할 수 있어야 한다.

### D. UI System

- Main Menu
- World Selection
- Stage Selection
- Coding Editor
- Mission Panel
- Character Status
- Reward Screen
- Settings
- Pause Menu
- Learning Guide

---

# 5. 핵심 게임 기능

## 5.1 캐릭터 시스템

BoKo의 대표 캐릭터를 중심으로 게임을 진행한다.

캐릭터는 다음 기능을 지원해야 한다.

- 걷기
- 달리기
- 회전
- 점프
- 상호작용
- 성공 애니메이션
- 실패 애니메이션
- 대기 애니메이션

캐릭터 모델과 애니메이션은 향후 교체할 수 있도록 구조를 분리한다.

초기에는 독자적인 귀여운 캐릭터 디자인을 적용하되, 최종 마스코트 디자인은 별도 자산으로 교체할 수 있도록 한다.

## 5.2 코딩 블록 시스템

### Level 1: 순차 실행

- 앞으로 이동
- 뒤로 이동
- 좌회전
- 우회전
- 점프
- 대기

### Level 2: 반복

- Repeat
- Repeat N Times
- 중첩 반복

### Level 3: 조건

- If
- If / Else
- 장애물 확인
- 아이템 확인
- 목표 도달 여부 확인

### Level 4: 함수 및 변수

- 함수 정의
- 함수 호출
- 변수 선언
- 변수 변경
- 간단한 계산

### Level 5: 문제 해결

- 복합 조건
- 반복과 조건의 결합
- 함수 재사용
- 최적화된 명령 작성

각 블록에는 다음 속성이 필요하다.

- 고유 ID
- 표시 이름
- 설명
- 아이콘
- 블록 유형
- 입력 파라미터
- 허용되는 연결 관계
- 실행 명령
- 학습 난이도
- 사용 가능 여부

블록 시스템은 향후 새로운 명령을 추가할 수 있도록 Registry 기반으로 설계한다.

## 5.3 실행 및 디버깅

다음 기능을 제공한다.

- 전체 실행
- 실행 중지
- 재시작
- 한 단계씩 실행
- 현재 실행 중인 블록 표시
- 실행 순서 표시
- 잘못된 명령 안내
- 미션 실패 원인 설명

무한 반복이나 비정상적으로 긴 실행을 방지하기 위해 실행 횟수 제한, 시간 제한, 취소 기능을 구현한다.

프로그램 실행 중 게임 상태가 변경되면 이를 안전하게 처리해야 한다.

---

# 6. 초기 게임 월드

초기 버전은 4개의 독립적인 월드로 구성한다.

각 월드는 학습 목표와 게임 분위기가 명확하게 달라야 한다.

## World 1. Adventure Island

주제: 순차 실행과 기본 명령

- 이동
- 방향 전환
- 점프
- 순차 실행
- 간단한 경로 찾기

예시 미션:

- 보물을 찾아라.
- 다리를 건너라.
- 장애물을 피해 목적지에 도착하라.
- NPC에게 아이템을 전달하라.

## World 2. Robo Factory

주제: 반복문

- 반복
- 반복 횟수
- 중첩 반복
- 명령 최적화

예시 미션:

- 로봇 생산 라인을 작동시켜라.
- 반복 명령으로 여러 장치를 활성화하라.
- 제한된 블록으로 공장을 정상화하라.

## World 3. Mystery Forest

주제: 조건문

- If
- If / Else
- 장애물 감지
- 아이템 감지
- 조건에 따른 행동

예시 미션:

- 길을 막는 장애물을 확인하라.
- 특정 조건에서만 문을 열어라.
- 상황에 맞게 경로를 선택하라.

## World 4. Space Adventure

주제: 함수와 변수

- 함수 정의
- 함수 호출
- 변수
- 변수 변경
- 복합 문제 해결

예시 미션:

- 우주선을 조종하라.
- 반복되는 작업을 함수로 만들어라.
- 연료를 계산해 목적지에 도착하라.

각 월드의 콘텐츠는 별도 모듈로 관리한다.

월드별 독립 실행 및 콘텐츠 검증이 가능해야 한다.

---

# 7. Plug & Play 콘텐츠 모듈

BoKo에서 가장 중요한 확장성 요구사항이다.

새로운 월드를 추가할 때 다음 절차만으로 등록할 수 있어야 한다.

1. 새로운 World Module 디렉터리 생성
2. manifest.json 또는 동등한 정의 파일 작성
3. 월드 메타데이터 등록
4. 스테이지 정의 추가
5. 씬 및 리소스 추가
6. 모듈 검증
7. World Registry에 등록

예시:

```text
modules/
  adventure_island/
    manifest.json
    world.json
    stages/
    scenes/
    assets/

  robo_factory/
    manifest.json
    world.json
    stages/
    scenes/
    assets/

  mystery_forest/
    manifest.json
    world.json
    stages/
    scenes/
    assets/

  space_adventure/
    manifest.json
    world.json
    stages/
    scenes/
    assets/
```

Manifest에는 다음 정보가 포함되어야 한다.

- module_id
- module_version
- minimum_core_version
- display_name
- description
- thumbnail
- entry_scene
- stage_list
- dependencies
- learning_categories
- supported_locales

모듈 검증 항목:

- Manifest 유효성
- 필수 리소스 존재 여부
- 씬 참조 유효성
- Stage ID 중복 여부
- 의존성 호환성
- Core 버전 호환성
- 잘못된 데이터 구조 여부

중요한 보안 원칙:

- 콘텐츠 데이터와 실행 가능한 코드를 구분한다.
- 외부 모듈의 스크립트를 무조건 실행하지 않는다.
- 허용된 인터페이스만 Core와 연결한다.
- 잘못된 모듈은 전체 게임에 영향을 주지 않도록 격리한다.

향후 BoKo Creator SDK 또는 외부 콘텐츠 제작 도구로 확장할 수 있는 기반을 마련한다.

---

# 8. 게임 진행 및 보상 시스템

어린이가 계속 도전하고 싶도록 게임 진행 구조를 설계한다.

필수 기능:

- 월드 잠금 해제
- 스테이지 잠금 해제
- 미션 완료
- 별점 평가
- 경험치
- 코인 또는 보상
- 캐릭터 꾸미기
- 수집 아이템
- 업적

평가 기준은 단순히 정답 여부만 판단하지 않는다.

- 목표 달성 여부
- 사용한 블록 수
- 명령 실행 횟수
- 효율성
- 문제 해결 과정

다만 처음 코딩을 접하는 어린이에게 지나친 실패 압박을 주지 않도록 한다.

실패하면 정답을 바로 보여주기보다는 힌트와 단계별 설명을 제공한다.

---

# 9. UI/UX 및 디자인

## 9.1 기본 방향

- 어린이가 직관적으로 사용할 수 있는 인터페이스
- 큰 버튼과 명확한 아이콘
- 읽기 쉬운 폰트
- 과도한 텍스트 최소화
- 시각적인 피드백
- 부드러운 애니메이션
- 명확한 성공/실패 표시

## 9.2 게임 화면

기본 게임 화면은 다음 구조를 권장한다.

```text
┌──────────────────────────────────────────────┐
│ World Name                   Mission / Reward│
├──────────────────────────┬───────────────────┤
│                          │                   │
│                          │   Coding Blocks   │
│       3D GAME VIEW       │                   │
│                          │   Program Area    │
│       Character          │                   │
│                          │                   │
├──────────────────────────┴───────────────────┤
│ Run     Step     Stop     Reset     Hint     │
└──────────────────────────────────────────────┘
```

실제 화면은 PC 해상도와 화면 비율에 맞춰 유연하게 조정한다.

3D 플레이 영역과 코딩 영역이 서로 가려지지 않도록 한다.

---

# 10. 저사양 PC 최적화

BoKo는 고사양 GPU가 없는 일반적인 PC에서도 실행할 수 있어야 한다.

핵심 목표:

- Compatibility Renderer 사용
- Low Poly 모델 사용
- 가벼운 텍스처 사용
- 복잡한 실시간 그림자 최소화
- 무거운 후처리 효과 사용 금지
- 리소스 캐싱
- 불필요한 노드 생성 최소화
- 필요 없는 오브젝트 비활성화
- 월드 전환 시 리소스 정리
- CPU/GPU 사용량 모니터링

초기 성능 목표:

| 항목 | 목표 |
|---|---|
| 일반 PC | 60 FPS |
| 저사양 PC | 30 FPS 이상 |
| 메모리 | 가능한 한 1GB 이내를 목표로 측정 |
| 초기 로딩 | 최소화 |
| 월드 전환 | 불필요한 리소스 재사용 및 정리 |

위 수치는 초기 목표이며 실제 하드웨어에서 프로파일링한 결과를 바탕으로 조정한다.

성능 목표를 달성했다고 주장하려면 반드시 측정 결과를 남긴다.

---

# 11. 저장 및 다국어

## 11.1 저장

로컬 저장 방식으로 구현한다.

저장 항목:

- 플레이어 설정
- 완료한 월드
- 완료한 스테이지
- 획득 보상
- 경험치
- 캐릭터 설정
- 진행 중인 미션 상태

게임 업데이트 후에도 저장 데이터가 호환되도록 버전 관리 및 마이그레이션 구조를 고려한다.

## 11.2 다국어

초기 지원 언어:

- 한국어
- 영어

게임 내 표시 텍스트는 코드에 직접 하드코딩하지 않는다.

Godot Localization 시스템 또는 별도 Translation Resource를 활용한다.

---

# 12. 프로젝트 디렉터리 구조

다음 구조를 기본으로 설계하되, Phase 0에서 실제 Godot 프로젝트 구조와 의존성을 검토한 후 확정한다.

```text
BoKo/
├── project.godot
├── README.md
├── CHANGELOG.md
├── docs/
│   ├── architecture/
│   ├── adr/
│   ├── game-design/
│   ├── coding-system/
│   ├── module-system/
│   └── release/
│
├── core/
│   ├── game/
│   ├── world/
│   ├── stage/
│   ├── player/
│   ├── coding/
│   ├── module/
│   ├── save/
│   ├── localization/
│   ├── resource/
│   └── event/
│
├── presentation/
│   ├── ui/
│   ├── menus/
│   ├── editor/
│   ├── hud/
│   └── effects/
│
├── modules/
│   ├── adventure_island/
│   ├── robo_factory/
│   ├── mystery_forest/
│   └── space_adventure/
│
├── assets/
│   ├── characters/
│   ├── environments/
│   ├── animations/
│   ├── audio/
│   ├── materials/
│   └── fonts/
│
├── localization/
│   ├── ko/
│   └── en/
│
├── tests/
│   ├── unit/
│   ├── integration/
│   ├── module/
│   └── performance/
│
├── tools/
│   ├── module_validator/
│   └── development/
│
└── build/
    ├── windows/
    ├── linux/
    └── macos/
```

---

# 13. 개발 단계 및 품질 게이트

개발은 단계별로 진행한다.

각 Phase가 완료되면 검증 결과와 산출물을 제출하고, 품질 게이트를 통과한 후 다음 Phase로 이동한다.

테스트에 실패했는데 다음 Phase를 진행하는 것은 금지한다.

## Phase 0. 프로젝트 분석 및 상세 설계

목표:

- 프로젝트 요구사항 분석
- Godot 기술 검증
- 전체 아키텍처 설계
- 디렉터리 구조 확정
- 핵심 도메인 정의
- ADR 작성
- 모듈 시스템 설계
- 코딩 엔진 설계
- UI/UX 와이어프레임
- 성능 목표 및 검증 계획

산출물:

- PRD.md
- ARCHITECTURE.md
- GAME_DESIGN.md
- CODING_ENGINE.md
- MODULE_SYSTEM.md
- UI_UX_SPEC.md
- PERFORMANCE_PLAN.md
- DATA_MODEL.md
- ADR 문서

Quality Gate:

- 핵심 요구사항 누락 없음
- 아키텍처 검토 완료
- 의존성 방향 명확
- 모듈 확장 전략 확정
- 테스트 전략 수립

## Phase 1. Core Foundation

목표:

- Godot 프로젝트 생성
- Core 모듈 구현
- GameManager
- SceneManager
- WorldManager
- StageManager
- ResourceManager
- SaveManager
- LocalizationManager

Quality Gate:

- 프로젝트 실행 성공
- 기본 씬 전환 성공
- 저장 및 불러오기 성공
- 다국어 전환 성공
- 자동 테스트 통과

## Phase 2. 3D Character Adventure

목표:

- 플레이어 캐릭터
- 3D 이동
- 카메라
- 충돌 및 물리
- 상호작용
- 애니메이션
- 기본 게임 환경

Quality Gate:

- 캐릭터 이동 정상
- 충돌 및 물리 정상
- 카메라 정상
- 성능 측정 완료

## Phase 3. Coding Engine

목표:

- 블록 데이터 모델
- 블록 편집 UI
- 블록 연결
- Program Model
- Interpreter
- 명령 실행
- 실행 중지
- Step 실행
- 오류 안내

Quality Gate:

- 블록 생성 및 연결 성공
- 프로그램 검증 성공
- 순차 실행 성공
- 실행 중단 및 초기화 성공
- 잘못된 프로그램 처리 성공
- 단위 테스트 통과

## Phase 4. First Playable World

목표:

Adventure Island를 실제 플레이 가능한 첫 번째 월드로 구현한다.

- 월드 선택
- 스테이지 선택
- 미션 시스템
- 코딩 블록
- 3D 캐릭터 실행
- 목표 판정
- 보상
- 진행률 저장

Quality Gate:

- 처음부터 끝까지 플레이 가능
- 핵심 미션 완료 가능
- 학습 목표 달성 여부 확인
- UI/UX 검증
- 통합 테스트 통과

## Phase 5. World Module Expansion

목표:

- Robo Factory
- Mystery Forest
- Space Adventure

월드를 각각 독립적인 모듈로 구현한다.

새로운 월드를 추가할 때 Core 코드 변경이 필요하지 않은지 검증한다.

Quality Gate:

- 4개 월드 정상 등록
- 모듈 검증 기능 정상
- 모듈 간 독립성 확인
- 콘텐츠 추가 시 기존 월드 영향 없음

## Phase 6. Game Progression & Polish

목표:

- 보상
- 업적
- 캐릭터 꾸미기
- 사운드
- 애니메이션
- 튜토리얼
- 힌트 시스템
- UI 개선

Quality Gate:

- 전체 게임 흐름 검증
- 진행률 저장 검증
- UX 검증
- 오류 및 예외 상황 검증

## Phase 7. Optimization & QA

목표:

- CPU/GPU 프로파일링
- 메모리 사용량 측정
- 로딩 성능 개선
- 리소스 정리
- 장시간 실행 테스트
- 다양한 해상도 테스트
- 저사양 환경 테스트

Quality Gate:

- 크래시 없음
- 심각한 성능 문제 없음
- 메모리 누수 확인
- 목표 성능 달성 여부 보고

## Phase 8. Multi-platform Build & Release

목표:

- Windows 빌드
- Linux 빌드
- macOS 빌드
- 플랫폼별 실행 검증
- 배포 패키지 생성
- 설치 및 실행 가이드
- 릴리스 문서

Quality Gate:

- 각 플랫폼 빌드 성공
- 각 플랫폼 실행 테스트 성공
- 핵심 기능 정상 작동
- 최종 릴리스 문서 작성

---

# 14. 테스트 및 품질 관리

다음 테스트를 반드시 작성한다.

### Unit Test

- Program Model
- Program Validator
- Interpreter
- Command Dispatcher
- Stage Completion
- Reward Calculation
- Save Data

### Integration Test

- Coding Engine과 Character Controller 연동
- Stage와 Mission 연동
- Module Registry 연동
- Save/Load 연동
- Localization 연동

### Module Test

- 정상 모듈 로딩
- 잘못된 Manifest
- 누락된 리소스
- 중복 ID
- 버전 불일치
- 의존성 오류

### Performance Test

- 월드 로딩
- 스테이지 전환
- 메모리 사용량
- 프레임 레이트
- 장시간 실행

가능한 테스트는 자동화한다.

테스트 결과를 실제 실행하지 않고 통과했다고 보고해서는 안 된다.

---

# 15. 개발 에이전트 운영 원칙

Claude Code는 총괄 개발 책임자 역할을 수행한다.

개발 작업은 다음 순서로 진행한다.

1. 저장소 및 기존 프로젝트 분석
2. 요구사항 정리
3. 설계 문서 작성
4. 구현 계획 수립
5. 코드 구현
6. 테스트
7. 품질 게이트
8. 결과 보고

작업을 병렬화할 경우 다음 역할을 분리할 수 있다.

- Architect: 설계 및 기술 검토
- Game Developer: 게임 Core 및 3D 구현
- Coding Engine Developer: 블록 및 실행 엔진 구현
- UI Developer: UI/UX 구현
- QA Engineer: 테스트 및 검증
- Reviewer: 코드 및 아키텍처 검토

단, 동일 파일을 여러 작업자가 동시에 수정하지 않도록 한다.

공유 인터페이스와 계약을 먼저 확정한 후 병렬 작업을 수행한다.

통합 작업은 테스트 및 코드 리뷰 이후 진행한다.

---

# 16. 반드시 준수해야 하는 개발 규칙

1. 기존 저장소와 파일을 먼저 조사한다.
2. 기존 파일을 무단으로 삭제하거나 덮어쓰지 않는다.
3. 설계 문서와 ADR을 유지한다.
4. 모든 주요 기술 결정은 ADR로 기록한다.
5. 임시 구현을 완료된 기능으로 보고하지 않는다.
6. Mock 기능과 실제 기능을 구분한다.
7. 실행하지 않은 테스트를 통과했다고 보고하지 않는다.
8. 기능 구현 후 반드시 실제 게임 실행을 검증한다.
9. 오류가 발생하면 원인을 분석하고 수정한 후 재검증한다.
10. Phase별 품질 게이트를 통과하기 전 다음 Phase로 이동하지 않는다.
11. 불필요한 외부 서비스나 유료 API를 기본 요구사항으로 추가하지 않는다.
12. 온라인 연결 없이도 기본 게임을 플레이할 수 있도록 한다.
13. 개인정보 수집이나 계정 가입을 기본 필수 기능으로 만들지 않는다.
14. 어린이에게 적합하지 않은 콘텐츠나 광고를 포함하지 않는다.
15. 플랫폼별 차이를 고려해 OS 종속 코드를 격리한다.

---

# 17. 최종 목표

최종 결과물은 단순한 코딩 교육 데모가 아니다.

**BoKo라는 독립적인 게임 IP이자 확장 가능한 코딩 어드벤처 플랫폼**이어야 한다.

다음 조건을 만족해야 한다.

- 아이들이 재미있게 플레이할 수 있는 3D 어드벤처
- 실제로 동작하는 블록 조립형 코딩 시스템
- 캐릭터 행동과 연동되는 프로그램 실행 엔진
- 순차, 반복, 조건, 함수, 변수 학습
- 최소 4개 월드
- Plug & Play 방식의 월드 추가
- 저사양 PC 최적화
- Windows/Linux/macOS 지원
- 한국어/영어 지원
- 오프라인 플레이
- 자동화된 테스트와 품질 게이트
- 향후 콘텐츠 제작 도구로 확장할 수 있는 구조

---

# 18. 지금 당장 수행할 작업

위 요구사항을 확인한 뒤 즉시 전체 기능을 한꺼번에 구현하지 않는다.

먼저 다음 순서로 진행한다.

**STEP 1. 프로젝트 환경 조사**
- 현재 작업 디렉터리 확인
- Git 저장소 확인
- 기존 파일 확인
- Godot 설치 및 버전 확인
- 현재 개발 환경 확인

**STEP 2. Phase 0 설계 작업**
- PRD 작성
- 기술 아키텍처 설계
- 코딩 엔진 설계
- 모듈 시스템 설계
- 게임 월드 설계
- UI/UX 설계
- ADR 작성
- 테스트 계획 작성

**STEP 3. Phase 0 결과 보고**

다음 항목을 보고한다.

- 프로젝트 전체 구조
- 핵심 기술 결정
- 주요 아키텍처
- 구현 순서
- 예상 리스크
- 미결정 사항
- 품질 게이트 기준
- Phase 1 착수 가능 여부

**STEP 4. 사용자 승인 대기**

Phase 0 결과를 먼저 사용자에게 보여준다.

사용자가 확인하고 승인하기 전까지 Phase 1 개발 작업을 시작하지 않는다.

사용자가 승인하면 Phase 1부터 순차적으로 개발을 진행한다.

개발 과정에서 요구사항을 임의로 축소하거나 변경하지 않는다. 변경이 필요하면 변경 사유와 영향 범위를 설명하고 승인받는다.

---

## 최종 개발 지시

BoKo는 어린이를 위한 게임이다.

따라서 개발자는 기술적 완성도뿐 아니라 어린이가 직접 플레이했을 때의 재미, 직관성, 성취감, 학습 효과를 중요하게 고려해야 한다.

게임을 실행했을 때 어린이가 다음과 같이 느끼는 것이 최종 목표다.

"코딩이 이렇게 재미있는 거였어?"

이 목표를 중심으로 BoKo를 설계하고 개발하라.
