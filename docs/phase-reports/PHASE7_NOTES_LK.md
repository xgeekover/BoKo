# Phase 7 단계 1 — P7-LK 메모 (누수 원인 가르기 — BUG-0094) (작업자 메모, 정본 아님)

> 기준 커밋 `2a0b00c`(조상 확인) · 결함 `docs/quality/defects/BUG-0094.md` · 앞 기록 `PHASE7_NOTES_L.md` 6절 · Queen D-131 · D-135.
> 다른 작업자가 동시에 시험을 돌린다(load 3 ~ 8 · 스왑 2.4 GB) — **시간 값은 모두 부하 중 · 참고**, 메모리 추세만 본다.

## 0. 결론 (먼저)

- **원인**: 장면(허브 · 퍼즐 · 월드맵)에 들어올 때마다 **같은 재질 셰이더를 새로 만들어 GL 프로그램을 다시 컴파일**하고, macOS 호환 렌더러(OpenGL → Metal 변환 층 `AppleMetalOpenGLRenderer` · AGX)가 다시 컴파일한 프로그램마다 Metal 함수 · 파이프라인 상태를 프로세스 malloc 영역에 **남긴다**.
  - Godot 4.7의 BaseMaterial3D · ParticleProcessMaterial(· CanvasItemMaterial)은 "같은 설정(셰이더 키)의 재질이 하나라도 살아 있는 동안"만 셰이더를 둔다. 허브 · 퍼즐은 들어올 때마다 재질을 새로 만들고 떠날 때 모두 푼다(노드 트리 캐시 안 함 — ADR-0024 결정 5) → 그 키의 마지막 재질이 풀릴 때 셰이더 삭제 → 다음 방문에 새 셰이더 = 다시 컴파일.
  - Godot 쪽 할당이 아니라 **정적 메모리 · 노드 · 객체 · 자원 수는 평탄**하다(`OBJECT_RESOURCE_COUNT`는 경로 있는 캐시 자원만 센다 — 코드로 만든 재질은 안 보인다).
  - 몫: 일반 재질(BaseMaterial3D — 허브 · 퍼즐 · 리그) ≈ 9 MB/바퀴 + 허브 효과 파티클 처리 재질(ParticleProcessMaterial) ≈ 5 MB/바퀴.
- **근거(숫자)**:
  - 디버그 창 실행 footprint **+14.06 MB/바퀴**인데 정적 메모리 **+0.007 MB/바퀴**(2절). headless(더미 렌더러 · 더미 오디오)는 평탄(+0.98 — 5 ~ 14바퀴 315 ~ 316 MB).
  - 늘어나는 범주 = `Malloc Small`(+12.8 MB/바퀴).
  - malloc 스택 기록 memgraph(3 → 9바퀴)의 새 블록 37.6 MB가 거의 모두 GL → Metal 셰이더 · 파이프라인이다(3절).
  - **첫 두 바퀴의 재질을 쥐기만 하면(keepmat) −0.12 MB/바퀴로 평탄**(2절).
  - BoKo 코드 없는 최소 재현: 재질을 만들고 지우기를 되풀이하면 늘고, 사본을 쥐면 평탄(3절).
- **고침**: `presentation/app/shader_keeper.gd`(새 `ShaderKeeper`) + `scene_manager.gd` S2. 떠나는 콘텐츠 · UIRoot의 재질마다 셰이더 키 서명을 만들고, **키마다 재질 하나**를 앱 수명 동안 쥔다(4절).
  - BaseMaterial3D = 텍스처 없는 사본.
  - ParticleProcessMaterial · CanvasItemMaterial = 원본. 사본은 원본 셰이더를 잇지 못한다(5절 실측).
  - 쥔 것 9개.
  - 회귀 = headless `## @test-id BUG-0094`(고치기 전 실패 두 번 확인).
- **고친 뒤**: 같은 조건 디버그 창 soak **3 ~ 10바퀴 615 ~ 620 MB(+0.6 MB/바퀴 — 앞 +14.06)**. 11바퀴에 570 MB로 떨어진 뒤 평탄(5절).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | `2a0b00c` 조상 · 브리프 · L 메모 · PERFORMANCE_PLAN 1.2 · PT-05 · D-131 · D-135 · ADR-0024 읽음 |
| 1. 엔진 쪽인가 드라이버 쪽인가 | 완료 | 2절 — 정적 메모리 평탄 · headless 평탄 · 창(GL)만 늘어남 · `--verbose` 종료 누수 줄 0 → 드라이버(GL → Metal) 쪽 |
| 2. 후보 끈 변형 비교 | 완료 | 2절 표 — 음악 · 언어 · RSR 무관, 허브 · 퍼즐 진입 수에 비례, 리그는 일부(같은 원인) |
| 3. 원인 확정 · 최소 재현 · 고침 | 완료 | 3 · 4절 — memgraph 스택 + keepmat 변형 + 셰이더 RID 시험 + BoKo 밖 최소 재현, 고침 `ShaderKeeper` |
| 4. 고친 뒤 다시 잼 | 완료 | 5절 — 1차(사본만) +4.90 남음 → 파티클 몫 찾음 → 2차(파티클 원본) 평탄 |
| 5. 끝 CI · R1 · R2 · 추출 | 완료 | 8절 — 예상한 FAIL 2(PR1 · R3 창 9) · required failed 0 · BUG-0094 R5 통과 |

## 2. 측정 방법과 변형별 기울기 (원자료 `build/scratch/LK/runs/<이름>/` — 커밋 안 함)

- **실행**:
  - 엔진 = **디버그 엔진**(에디터 바이너리 Godot 4.7.2 · `--path` · 격리 HOME) + 벤치 실행기 + `bench_soak.tscn`.
  - 인수 = K 연결 전 꼴 `--bench=BENCH-02 --scene=…bench_soak.tscn --soak-laps=N` · 품질 `low`.
  - 화면 = 창 `--windowed --resolution 1920x1080`(렌더러 = 프로젝트 설정 `gl_compatibility` · macOS `opengl3`) 또는 `--headless`.
- **바퀴 끝 검사점에서 프로세스 안에서 잰다**(임시 계측 — 커밋 안 함, 6절):
  - `footprint -p <자기 pid> -f bytes` 전체 표(범주별 dirty — 파일 `lk_fp_lapNNN.txt`).
  - `OS.get_static_memory_usage()`(= `Performance.MEMORY_STATIC`).
  - 렌더 정보와 `frames_drawn`/`frames`.
  - 바깥에서도 10 s 간격으로 `footprint`를 표본했다(`fp.csv` · `fp_cats.jsonl` — 15 s 이하 조건).
- **기울기** = 바퀴 끝 값의 최소제곱. **워밍업 2바퀴 뺌**(3바퀴부터) · MB = 10^6 바이트.
- 화면 세션 값은 "잠김"으로 나오지만, 창 실행은 모든 검사점에서 `frames_drawn = frames`였다(그림을 그렸다).
- **`--verbose` 종료 줄**(창 · 고치기 전 · 3바퀴 `w_verbose_pre`): "RID allocations leaked" · "resources still in use" · leak 줄이 **0**이다. 종료 때 엔진이 세는 RID · 자원은 다 풀린다(드라이버가 쥔 것은 엔진 셈 밖).

| 변형(실행 이름) | 무엇을 껐나 | 바퀴(씀) | 바퀴 s(참고) | **footprint MB/바퀴** | 정적 MB/바퀴 | Malloc Small MB/바퀴 | 객체 · 노드 · 자원 · orphan |
|---|---|---|---|---|---|---|---|
| headless 전체(`h_full`) | GPU · 오디오 출력(더미) | 14(12) | 26.8 | **+0.98**(5 ~ 14바퀴 315 → 316 MB 평탄) | +0.159 | +1.78 | 평탄 |
| 창 전체(`w_full`) — 기준 | 없음 | 14(12) | 37.8 | **+14.06**(646 → 805) | **+0.007** | +12.79(영역 103 → 137) | 평탄(객체 3132 ~ 3136) |
| ① 음악 · 효과음 끔(`w_noaudio` — 출력 끔 + 효과음 재생 막음) | 곡 바꿈 · 재생 전부 | 14(12) | 37.8 | **+14.18** | +0.007 | +12.89 | 평탄 |
| ② 언어 전환 끔(`w_nolocale`) | ko → en → ko | 14(12) | 38.3 | **+11.36**(645 → 763) | +0.006 | +9.48 | 평탄 |
| ④ Run/Stop/Reset 50회 끔(`w_norsr`) | RSR 묶음 | 14(12) | 32.9 | **+12.58** | +0.007 | +9.29 | 평탄 |
| ⑤ 월드 전환만(`w_worldonly` — 월드맵 ↔ 허브 4곳, 퍼즐 · 일시정지 없음) | 퍼즐 · RSR · 일시정지 | 14(12) | 14.8 | **+8.43** | +0.005 | +7.93 | 평탄 |
| ③ ⑤ + 허브 리그 안 만듦(`w_norig_world` — 리그 팩토리 null → 자리 표시 몸) | 보코 · NPC 리그 · 꾸미기 | 14(12) | 14.5 | **+5.38** | +0.005 | +5.01 | 평탄 |
| ⑤ + malloc 스택 기록(`w_msl_world` — 3절) | — | 9(7) | 15.5 | +6.24 · **heap 살아 있는 바이트 +5.10 MB/바퀴** | +0.005 | +5.48 | 평탄 |
| ⑤ + 첫 두 바퀴 재질 쥠(`w_keepmat_world`) | 셰이더 다시 만들기 | 14(12) | 13.7 | **−0.09**(593 → 595 평탄) | +0.005 | +0.10 | 객체 +608(쥔 재질) 평탄 |
| 전체 + 첫 두 바퀴 재질 쥠(`w_keepmat` — 808개) | 셰이더 다시 만들기 | 14(12) | 34.9 | **−0.12**(642 → 641 평탄) | +0.006 | +0.13 | 객체 +1130 평탄 |

- **읽기**:
  - 오디오 · 언어 · RSR을 꺼도 거의 그대로다(−0 ~ −2.7 MB — 끈 묶음이 만드는 재질 · 효과 몫과 부하 흔들림 안). 후보 ① ② ④는 원인이 아니다.
  - 늘어나는 양은 **장면 진입 수**에 비례한다. 월드맵 ↔ 허브만 4번 = +8.4, 퍼즐 4번을 더하면 +14.
  - 리그를 안 만들면 허브 몫이 −3 MB 준다. 리그 · 꾸미기 재질도 장면마다 새로 만드는 재질이라, 같은 원인의 한 몫이지 따로 된 원인이 아니다.
  - **재질을 쥐면 모든 변형에서 0**이다.
- 리그 "재사용"(브리프 ③)은 따로 만들지 않았다. 리그 끔(③)과 재질 쥠(keepmat)이 같은 질문(리그 재질 다시 만들기 몫)에 답해서다.

## 3. 원인 확정 — 스택 · 최소 재현

- **memgraph**(`MallocStackLogging=lite` · `leaks --outputGraph`, 3 · 9바퀴, 월드 전환만 — `w_msl_world`) → `heap --diffFrom=lap003 lap009`:
  - 6바퀴(허브 진입 24번) 동안 새로 남은 블록 **28,760개 · 37.6 MB**.
  - 큰 것부터:
    - `dispatch_data_create` 372개 15.7 MB(`newFunctionWithGLIR`)
    - `std::string` 396개 7.7 MB(AGX `ComputeProgramVariant`)
    - `glpSerializeAST` 1.9 MB · `glShaderSourceARB_Exec` 1.5 MB
    - AGX `VertexProgramVariant` 210 · `FragmentProgramVariant` 144 · `RenderPipeline` 210
    - `MTLLibraryDataWithGLIR` 372 · `_MTLFunctionInternal` 372 · `GLRRenderPipelineState` 210
  - "Godot에서 온 비객체"는 1.5 MB뿐이다.
- **스택**(예: `dispatch_data_create` 블록): `glDrawArrays_GL3Exec → gleDoDrawDispatchCoreGL3 → gldUpdateDispatch → GLDContextRec::loadCurrentPipelinePrograms → GLDPipelineProgramRec::updateMetalFunctionBase → newFunctionWithGLIR`(Metal).
  - **새 GL 프로그램을 처음 그릴 때** Metal 함수를 만들고 남긴다.
  - 같은 구간 살아 있는 `glCreateProgram` 블록은 +10뿐이다. Godot는 프로그램을 지우고, Metal 쪽 산출물만 남는다.
- **Godot 쪽 재현(headless에서도 보임)**: `StandardMaterial3D` 하나의 셰이더 RID를 읽는다(`inspect_native_shader_code` → 그룹 `_native_shader_source_visualizer`).
  - 그 재질을 풀고 같은 설정으로 새로 만들면 **다른 RID**가 나온다(셰이더를 다시 만든다).
  - 사본을 하나 쥐면 같은 RID다(`duplicate()` 뒤 `get_rid()` — 원본과 같은 틀에 풀어도).
  - BaseMaterial3D는 텍스처 있음/없음이 셰이더 키에 들지 않는다(같은 RID). ParticleProcessMaterial은 든다(다른 RID).
- **BoKo 코드 없는 최소 재현**(`build/scratch/LK/repro_proj/repro.gd` — 빈 프로젝트 · `gl_compatibility` · 창 1280×720 · 300바퀴, 한 바퀴 = 만들기 → 6틀 그리기 → 지우기):

| mode | 한 바퀴에 만드는 것 | footprint 처음 → 끝(MB) | MB/바퀴 |
|---|---|---|---|
| `none` | 없음 | 197 → 173 | 평탄 |
| `mat` | MeshInstance3D 12개 · 서로 다른 키의 StandardMaterial3D 12개 | **195 → 715** | **+1.73** |
| `matkeep` | 같음 + 첫 바퀴 재질 사본 12개를 쥠 | 197 → 214(25바퀴 뒤 끝까지 214) | 0 |
| `gpu` | GPUParticles3D 6개(새 ParticleProcessMaterial + 그리기 재질) | **197 → 365** | **+0.56** |
| `gpukeep` | 같음 + 첫 바퀴 두 재질 사본을 쥠 | 197 → 237(231 → 237) | +0.02 |
| `cpu` | CPUParticles3D 6개(그리기 재질만 새로 — 키 1개) | 181 → 220 | +0.13(키 1개 몫) |

- **엔진 버그인가**: 셰이더 사용자가 0이 되면 해제하는 것은 Godot 설계대로다. 지운 GL 프로그램의 Metal 산출물을 남기는 것은 macOS OpenGL 구현(드라이버) 몫이라 GDScript로는 고칠 수 없다.
  - **피하는 길 = 같은 셰이더를 다시 만들지 않는다**(4절).
  - 엔진 · 드라이버에 보고할 재현은 위 `repro.gd`의 `mat` · `gpu`다.

## 4. 고침 — `ShaderKeeper` (BUG-0094 수정됨)

- **새** `presentation/app/shader_keeper.gd`(+ `.uid`).
  - `retain_from(root)`가 아래 모든 재질을 훑는다: GeometryInstance3D override · overlay · MeshInstance3D 메시 표면 · 표면 override · MultiMesh 메시 · GPU/CPU 파티클 처리 · 그리기 재질 · CanvasItem material · next_pass 사슬.
  - 서명 = 클래스 + bool · int 속성 값 + (BaseMaterial3D가 아니면) 객체 있음/없음. Godot 셰이더 키와 같거나 더 잘다. 처음 보는 서명이면 그 키의 재질 하나를 쥔다.
    - BaseMaterial3D → **얕은 사본**(next_pass 끊음 · 텍스처 비움 — 장면 텍스처를 붙잡지 않는다) → `get_rid()`로 지금 그 키의 사용자가 된다.
    - ParticleProcessMaterial · CanvasItemMaterial → **원본 그대로**(바꾸지 않고 쥐기만). 사본은 원본 셰이더를 잇지 못한다(5절). ParticleProcessMaterial은 텍스처 있음/없음이 키라 사본도 같은 텍스처를 쥐므로 원본을 쥐어도 더 붙잡는 것이 없고(파티클 곡선 · 램프 — 32px 절차 텍스처), CanvasItemMaterial은 텍스처가 없다.
    - ShaderMaterial → 파일 셰이더(`resource_path` 있음)만 그 Shader를 쥔다. 코드로 만든 Shader는 인스턴스마다 다른 셰이더라 소용없다(`board_fog.gd`는 이미 static 공유).
  - 상한 512. 넘으면 더 쥐지 않고 SceneManager가 WARN을 한 번 낸다. soak 네 월드 + 메뉴 실측은 **9개**(바퀴 1부터 그대로).
  - 본 재질 id는 한 번 훑는 동안만 기억한다(전환마다 쌓이지 않는다). 쥔 재질은 어디에도 붙이지 않는다 — 그림 · 접근성 설정과 무관하다.
- `presentation/app/scene_manager.gd` S2(`_leave_current`) 맨 앞에 `_keep_shaders(content)`를 둔다.
  - 대상 = 떠나는 콘텐츠 + UIRoot(퍼즐 보드는 화면 안 SubViewport). teardown · queue_free 앞에 부른다.
  - `get_shader_keeper()`를 더했다(시험 · 진단).
  - 노드 인스턴스는 그대로 캐시하지 않는다(SC-2 · ADR-0024 결정 5 — 쥐는 것은 키당 재질 하나 · 파일 Shader뿐).
- **회귀 시험** `tests/integration/scene/test_shader_keeper.gd`(+ 견본 `tests/fixtures/shaders/bug_0094_keep.gdshader`):
  - `## @test-id BUG-0094` `test_scene_reentry_reuses_material_shaders`
    - 흐름 = P4 흐름 셸 실제 W1 허브 ↔ s01 퍼즐 두 바퀴.
    - 판정 = 두 번째 방문의 허브 · 퍼즐 보드 BaseMaterial3D · ShaderMaterial · ParticleProcessMaterial 셰이더 RID ⊆ 첫 방문 RID.
    - **고치기 전 실패 두 번 확인**:
      - S2 줄을 막으면 `new on re-entry 14`(허브 StandardMaterial3D 13 · 퍼즐 1).
      - 파티클 처리 재질도 사본으로 쥐던 1차 수정은 `new on re-entry 9`(허브 효과 ParticleProcessMaterial 9 — 이 몫을 보도록 시험의 훑기에 파티클을 더한 뒤).
    - 고친 뒤 **통과**: `new on re-entry 0` · 허브 재질 35 · 퍼즐 5 · keeper 8 서명.
  - `test_keeper_holds_one_copy_per_shader_key`(태그 없음): 서명 · 사본 하나 · 텍스처 안 붙잡음 · 쥔 키 RID 유지 / 안 쥔 키 새 RID(판별력 대조) · 파일 Shader만 · retain_from 훑기 · 파티클 원본 쥠 · 곡선 파티클 키 RID 유지 / 대조.
- **함께 돈 시험**(고친 트리 headless):
  - `tests/integration/scene` + `tests/integration/app` + `tests/unit/presentation/procedural` + `tests/unit/presentation/explore_props`: **143/143 통과**. `LK_T02 objects=[4437 × 10]`(같은 실행 안 정확 일치) · LK-T11 prep 83.5 s.
  - 1차 수정 트리에서 `tests/integration/ui` + `tests/integration/module` + `tests/unit/presentation` **661/661 통과**.
  - 끝날 때 나오는 "7 resources still in use at exit"는 고치기 전 실행(S2 줄 막음)에도 같은 수로 나온다. 시험 실행기 몫이다.

## 5. 고친 뒤 다시 잼 (같은 조건 — 디버그 창 · 품질 low · 부하 중)

| 실행 | 트리 | 바퀴(씀) | 바퀴 s(참고) | **footprint MB/바퀴** | 정적 | 비고 |
|---|---|---|---|---|---|---|
| `w_full`(다시 적음) | 고치기 전 | 14(12) | 37.8 | **+14.06** | +0.007 | 646 → 805 |
| `w_fix` | 1차(모든 재질 사본) | 15(13) | 34.9 | **+4.90** | +0.007 | 598 → 653 — 남음 |
| `w_fix_world` | 1차 · 월드 전환만 | 12(10) | 13.7 | +1.08 | +0.005 | 586 → 576(앞 +8.43) |
| `w_fix_nofx` | 1차 + GPUParticles3D를 붙자마자 지움(임시) | 10(8) | 34.0 | **−0.17** | +0.008 | 608 → 611 평탄 — 남은 몫 = 파티클 |
| `w_fix2` | **2차(파티클 처리 재질 원본)** — 커밋한 꼴 | 12(10) | 34.1 | **+0.6**(3 ~ 10바퀴 616 · 615 · 616 · 620 · 620 · 620 · 617 · 620) | +0.007 | 11 · 12바퀴 570(압박 회수 — Malloc Small −48 MB) · 10점 전체 −4.38 |

- **남은 몫 가르기**:
  - 1차 트리 memgraph(`w_fix_msl` 3 → 8바퀴)의 새 블록은 23.8 MB였다.
    - `dispatch_data_create` 140 · `std::string` 140 · AGX `VertexProgramVariant` 70 · `ComputeProgramVariant` 70 · `RenderPipeline` 70.
    - **`FragmentProgramVariant` 0** — 래스터 없는 파이프라인, 곧 파티클 처리(변환 피드백)다. 스택은 2절과 같은 `glDrawArrays → loadCurrentPipelinePrograms → newFunctionWithGLIR`.
  - 바퀴마다 GPUParticles3D가 80개 붙는다. 붙자마자 지우면 평탄했다(`w_fix_nofx`).
  - headless 파티클 셰이더 RID 조사(임시 `fxrid`): 1차 트리에서 3바퀴 뒤에도 **바퀴마다 ParticleProcessMaterial 16개가 새 셰이더 RID**였다. keeper는 그 서명을 쥐고 있었다(`held_sig=true`).
  - 원인: `ParticleProcessMaterial.duplicate()` 사본이 원본과 다른 셰이더를 받는다.
    - 빈 프로젝트 headless 실측: 곡선 텍스처가 있는 효과 꼴은 사본 RID ≠ 원본 RID → 원본이 풀리면 다음 재질이 새 셰이더를 받는다.
    - 원본을 쥐면 같은 RID다.
    - 엔진 안 까닭은 미확인(사본의 셰이더 키 · 사용자 셈이 원본을 잇지 못한다).
  - 2차 고침 = 파티클 · 캔버스 재질은 원본을 쥔다. 그 뒤 `fxrid` 3 ~ 5바퀴 새 RID 0(모두 SAME) → `w_fix2` 평탄.
- PT-05 L-4(≤ 10 MiB/시간)로 옮기면: 고치기 전 ≈ +1.3 GB/시간(디버그 · 39 s 바퀴 ≈ 92바퀴/시간), 고친 뒤 3 ~ 10바퀴 기울기 ≈ +55 MB/시간(흔들림 ±3 MB 안) · 끝은 시작보다 낮다. **판정은 릴리스 벤치 빌드 2 h(조용한 기계 — P7-M)로 한다**. 이 표는 디버그 엔진 · 부하 중 참고 값이다.

## 6. 임시 스위치 (커밋 안 함 — diff 전체 `build/scratch/LK/temp_switches.diff`, 끝나고 `git checkout --`으로 되돌림)

- `tests/performance/bench/bench_soak.gd`(+307줄)
  - 환경 변수 `LK_VAR` 스위치:
    - 대본 = `worldonly` · `maponly` · `localeonly` · `norsr` · `nolocale` · `nopause` · `noref`
    - 오디오 = `nomusic`/`samemusic`(AudioManager 게임 신호 끊음) · `noaudio`(`set_output_enabled_for_test(false)`)
    - 재질 · 파티클 = `keepmat`(첫 두 바퀴 트리 재질 전부 쥠) · `ridscan`(전환마다 재질 셰이더 RID 새것 찍기) · `fxscan` · `fxrid`(파티클 재질 서명 · 셰이더 RID) · `nofx`(GPUParticles3D 붙자마자 지움)
  - 검사점 계측 `_lk_probe`: `footprint -p` 표 저장 · 정적 메모리 · 렌더 정보 · `LK_HEAP` heap · `LK_MEMGRAPH_LAPS` memgraph · keeper 수 · 파티클 수.
- `presentation/audio/audio_manager.gd`(+2): `nosfx`면 `_play`가 바로 돌아간다.
- `presentation/explore/world_hub_controller.gd`(+2): `norig`면 `_make_rig_factory`가 null.
- 도구(`build/scratch/LK/tools/`): `run_var.sh`(실행 + 10 s 표본) · `fp_sampler.py` · `analyze.py`(바퀴 끝 기울기 · 범주 차이). 최소 재현 = `build/scratch/LK/repro_proj/`.

## 7. 제안 · 변경 요청 (남의 파일 — 고치지 않음)

1. **ADR-0024 덧붙임(Queen · 아키텍처 담당)**: 결정 5 "노드 인스턴스 캐시 안 함" 옆에 "**재질 셰이더 키 살려 두기**(SceneManager S2 → `ShaderKeeper` · 앱 수명 · 키당 재질 하나 · 상한 512)"를 Core 범위의 정해진 캐시로 적는다.
   - 메모리 예산(ARCHITECTURE 메모리 절 · PT-05)에 "쥔 재질 9개 · 곡선 텍스처 몇 개 — 1 MB 아래"를 더한다.
2. **결함 대장 `docs/quality/defects/INDEX.md`(Queen · 통합)**: BUG-0094 `열림 → 수정됨`. 셈(열린 것 −1)도 고친다.
3. **버전 · CHANGELOG(통합)**: Core 0.3.3 PATCH 몫 "BUG-0094 장면 재진입 셰이더 다시 컴파일 막음".
4. **P7-M(측정)**: 릴리스 벤치 빌드 M4 PT-05 2 h를 조용한 기계에서 다시 잰다. 이 메모 값은 디버그 엔진 · 부하 중이다.
   - RD-LOW 2차 세션 `soak`에서 Windows GL 구현도 같은 크기였는지(고치기 전 · 뒤) 본다.
   - D-135대로 PT-02 기준은 두 번째 방문이다. 이 고침으로 첫 방문 뒤 다시 컴파일이 사라져 **두 번째 방문 이후 장면 진입 시간이 줄 수 있다**(측정 몫).
5. **O3(효과)** 참고 — 고칠 것 없음: 파티클은 GPUParticles3D 그대로 두어도 된다. 처리 재질은 keeper가 원본을 쥔다. 다만 효과마다 설정이 늘어 서명이 크게 늘면 상한 WARN을 본다.
6. **엔진 · 드라이버 쪽(보고 후보)**:
   - macOS OpenGL(Metal 변환)이 지운 프로그램의 Metal 함수 · 파이프라인을 놓지 않는다 — 재현 `repro.gd mat`.
   - Godot `ParticleProcessMaterial.duplicate()` 사본이 원본 셰이더를 잇지 못한다(headless 재현 가능).
   - 둘 다 이 저장소 밖 일이다. 네트워크 금지라 보고는 하지 않았다.

## 8. 끝 CI · R1 · R2 · 추출 (고친 커밋 `bbc18f0` · 깨끗한 트리)

| 항목 | 결과 |
|---|---|
| `tools/ci/run_ci.sh --phase 7` | run_id `20261219T144349Z-bbc18f0-mo49` · `CI_VERDICT RESULT: FAIL failed_checks=2` = 예상한 둘(**PR1** `PR:not_run` · **R3** `not_executed=9 failed=0` — 창 모드 ID 9개) · G1 `dirty=False phase=7` |
| 요구 시험 | required **664** · found 664 · executed_passed 655 · failed 0 · missing_in_source 0 · R4 planned_total 665 · **R5 `BUG-0094` ok** |
| 이 작업의 시험 | `test_scene_reentry_reuses_material_shaders` 통과(`new on re-entry 0` · keeper 8) · `test_keeper_holds_one_copy_per_shader_key` 통과 · LK-T11 `test_long_transition_cycles_return_to_baseline` 통과(86.9 s — 부하 중, load 25) |
| GdUnit4 | testcase 1,899 · `<failure>`+`<error>` 0 · V1 ~ V12 pass |
| R1 · R2 · 추출 | R1 종료 0(`R1 ALL PASS` · checks 192 · findings 0) · R2 종료 0(출력 폴더는 `git checkout`으로 되돌림) · `extract_planned_tests.py` → `PLANNED_TESTS RESULT: PASS total=665 r4=pass` |
