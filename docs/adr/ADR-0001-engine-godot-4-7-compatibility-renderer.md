# ADR-0001: 엔진 Godot 4.7.2-stable + GDScript + Compatibility 렌더러, macOS GL 드라이버는 `opengl3`

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-28
- **작성**: A1 기술 스파이크
- **근거 자료**: `docs/architecture/TECH_SPIKE_REPORT.md` §3·§4·§6·§10, `docs/architecture/spike/render/`

## 맥락

- 원문 §3.1: Godot 4.x, GDScript, Compatibility Renderer, 대상 Windows·Linux·macOS, "OpenGL 3.3 기반 환경에서도 구동". "현재 안정 버전의 공식 문서를 확인한 뒤 구체적인 버전을 확정한다".
- 원문 §10: 일반 PC 60 FPS, 저사양 30 FPS 이상, 메모리 1 GB 이내 목표, 측정 결과를 남길 것.
- BRIEF D-001이 엔진·언어·렌더러를 정했고, 이 ADR은 그 결정을 스파이크 실측으로 뒷받침하고 **macOS에서 어떤 GL 드라이버를 쓸지**를 정한다.
- 확인된 사실(스파이크):
  - 설치된 엔진 `4.7.2.stable.official.ed1daf0bf`, 같은 버전 내보내기 템플릿 있음. 4.8은 베타(BRIEF §1).
  - macOS에서 Compatibility 렌더러는 두 드라이버로 모두 실행됨: `opengl3` → `OpenGL API 4.1 Metal - 91.7`(Apple의 GL→Metal 계층), `opengl3_angle` → `OpenGL ES 3.0 (ANGLE 2.1.1) … ANGLE Metal Renderer`.
  - 로우폴리 테스트 씬(타일 576 + MultiMesh 나무 1,500 + 그림자 + UI), 1280×720, vsync 끔, 설정당 3회 중앙값(M4, **저사양 기준 아님**):
    - opengl3: 그림자 끔 219 FPS / 켬 167 FPS / 켬+타일 MultiMesh 287 FPS
    - ANGLE: 그림자 끔 182 FPS / 켬 151 FPS / 켬+타일 MultiMesh 265 FPS
    - 실행 간 편차 최대 ±30 % (동시 부하). 정적 메모리 약 90 MB, 비디오 메모리 약 14 MB, RSS 190~280 MB.
  - Compatibility는 같은 메시를 자동으로 묶지 않는다: 노드 타일 draw call 597(그림자 켜면 1,176) → 재질별 MultiMesh 32.
  - `--doctool` 로 확인한 4.7.2 기본값: `rendering/gl_compatibility/driver.macos="opengl3"`, `fallback_to_angle=true`, `fallback_to_native=true`, `fallback_to_gles=true`.
  - macOS 유니버설/arm64 내보내기는 `rendering/textures/vram_compression/import_etc2_astc=true` 가 없으면 실패한다(실측). Linux x86_64·Windows x86_64 내보내기는 macOS에서 성공(실행은 미확인).

## 결정

1. **엔진 버전을 `4.7.2-stable`(official, `ed1daf0bf`)로 고정**한다. 내보내기 템플릿도 같은 버전. 패치 버전(4.7.x) 올리기·4.8 이전은 별도 ADR로 평가한다(BRIEF D-001).
2. **언어는 GDScript, 정적 타입 필수.** 인터페이스(포트)는 `@abstract class_name … extends RefCounted` + `@abstract func` 로 쓴다(4.7.2에서 동작 확인, `trait`/`interface` 키워드는 없음).
3. **렌더러는 모든 데스크톱 플랫폼에서 `gl_compatibility`**:
   ```ini
   [rendering]
   renderer/rendering_method="gl_compatibility"
   renderer/rendering_method.mobile="gl_compatibility"
   textures/vram_compression/import_etc2_astc=true
   ```
4. **macOS GL 드라이버는 엔진 기본값 `opengl3` 을 유지**하고 `fallback_to_angle=true`(기본값)도 그대로 둔다. ANGLE은 문제 해결용 대안으로 문서화한다: 사용자는 `--rendering-driver opengl3_angle` 로 실행할 수 있고, 게임 설정 화면에 "호환 그래픽 모드(ANGLE)" 항목을 둘지는 UI_UX_SPEC(B3)·PERFORMANCE_PLAN(B4)에서 정한다.
5. Windows·Linux 드라이버도 기본값(`opengl3`, Windows는 `fallback_to_angle=true`)을 유지한다.
6. **렌더링 규칙**(아키텍트·성능 계획에 넘김): 같은 메시가 반복되는 지형 타일·소품은 MultiMesh 또는 메시 병합으로 그린다. DirectionalLight 그림자는 품질 설정으로 끌 수 있게 한다. 아트·조명 값은 Compatibility에서 직접 맞춘다(같은 값이 Forward+와 다르게 보임).

## 근거

- 원문이 Compatibility를 명시했고, OpenGL 3.3 / GLES 3급 GPU를 지원하는 유일한 Godot 4 렌더러다.
- 측정에서 macOS `opengl3` 이 ANGLE보다 중앙값 기준 약간 빨랐다(편차 범위 안이라 "확실히 빠르다"고는 하지 않는다). 엔진 기본값이라 가장 많이 쓰이고, 설정을 바꾸지 않아도 된다.
- ANGLE(Metal 기반)도 정상 동작함을 확인했으므로, Apple이 OpenGL을 제거하거나 특정 Mac에서 문제가 생기면 설정 한 줄로 옮길 수 있다 → 지금 기본값을 바꿀 이유가 없다.
- 4.7.2는 현재 최신 안정판이고, 테스트 프레임워크(GUT 9.7.1·GdUnit4 6.2.x)와 gdtoolkit 4.5.0이 4.7 문법을 처리함을 확인했다.

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| Forward+ / Mobile 렌더러 | Vulkan·Metal·D3D12 필요 → 원문 "OpenGL 3.3 환경 구동" 위반. (참고 측정: 이 M4에서 Forward+ 381 FPS, 비디오 메모리 136 MB) |
| macOS 기본 드라이버를 `opengl3_angle` 로 | 이 머신에서 이득 없음(약간 느림), 엔진 기본값에서 벗어남. 저사양·구형 Mac 실측 없이 바꿀 근거 부족 → Phase 7 재평가 |
| Godot 4.8 | 2026-11 현재 베타. D-001: stable + 패치 1회 후 별도 ADR |
| Godot 4.6.x 이하 | 최신 안정판이 아님. 4.7 전용 도구(GUT `godot_4_7` 브랜치) 사용 불가 |
| C# | 원문이 GDScript 지정. .NET 빌드·런타임 추가 부담 |

## 결과

**좋은 점**
- OpenGL 3.3/GLES3급 저사양 PC까지 대상에 넣을 수 있다.
- 3개 데스크톱 플랫폼 내보내기를 macOS 한 대에서 만들 수 있다(Linux·Windows 실행 확인은 별도).
- 메모리 여유가 크다(테스트 씬 RSS 190~280 MB).

**나쁜 점·위험**
- Compatibility는 자동 인스턴싱이 없어 draw call 관리가 설계 책임이 된다.
- Apple의 OpenGL은 지원 중단(deprecated) 상태 → 장기적으로 ANGLE 전환 가능성.
- **이번 측정은 고사양 M4에서만 했다.** 저사양 목표(30 FPS)는 아직 검증되지 않았다.
- 기본 폰트에 한글이 없다(macOS는 시스템 fallback으로 보임) → 한글 폰트 동봉 필수(D-013).

**후속 작업**
- Phase 1: `project.godot` 에 위 렌더 설정·`import_etc2_astc=true` 반영, 엔진 버전 확인 스크립트(CI에서 `godot --version` 이 `4.7.2.stable` 로 시작하는지 검사).
- Phase 7(B4 PERFORMANCE_PLAN): 저사양 기준 기기(내장 GPU Windows/Linux, 구형 Intel Mac)에서 같은 벤치(`spike/render/render_bench.gd`)로 `opengl3` vs ANGLE 재측정 → 필요하면 macOS 기본 드라이버 ADR 갱신.
- Phase 8: Linux·Windows 실행 파일을 각 OS에서 실제 실행 확인. macOS 서명·공증 정책 결정.

## 관련 REQ·문서

- 원문 §3.1, §10, §13 Phase 0 · Phase 7 · Phase 8
- BRIEF D-001, D-013, D-014, D-017
- `docs/architecture/TECH_SPIKE_REPORT.md` §4(렌더 측정), §6(내보내기 전제), §8(언어), §10(Linux·Windows 내보내기)
- REQ ID: PRD 확정 후 성능·플랫폼 영역 ID를 연결(미정)
