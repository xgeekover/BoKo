# Phase 0 진행 기록 (Queen)

| 시각(2026-11-28) | 단계 | 내용 |
|---|---|---|
| 10:01 | STEP 1 | 환경 조사: 빈 디렉터리, git 없음, Godot 앱 누락(cask 기록만) |
| 10:14 | STEP 1 | 참고 이미지 3장 내려받음(ChatGPT 공유 og:image) → `docs/reference/moodboard/` |
| 10:16 | STEP 1 | `brew reinstall --cask godot` → 4.7.2.stable. 내보내기 템플릿 4.7.2 있음. Blender 없음 |
| 10:18 | 준비 | `git init`(커밋 없음), `docs/` 골격, `ORIGINAL_SPEC.md`(세션 기록에서 원문 그대로 추출), `BRIEF.md`(D-001~D-025, 용어집, 담당) |
| 10:20 | Stage A | 병렬 작업자 3명 시작: A1 기술 스파이크 / A2 아키텍처·데이터 모델·ADR-0003~0011 / A3 PRD·REQ ID |

## 단계 계획
- Stage A (병렬): A1 스파이크, A2 아키텍트, A3 PRD
- Stage B (A2·A3 완료 후 병렬): B1 CODING_ENGINE, B2 MODULE_SYSTEM, B3 GAME_DESIGN + UI_UX_SPEC, B4 TEST_PLAN + PERFORMANCE_PLAN(A1 완료 필요)
- Stage C: 반증 검토 2축 — R1 계약·데이터 일관성(스크립트 대조), R2 원문 요구 반영·품질 게이트·ADR
- Stage D: 원 작성자에게 묶음 수정 → 검토 스크립트 재실행 → Phase 0 결과 보고서 → 사용자 승인 대기

## 사건
| 시각 | 내용 |
|---|---|
| ~10:5x | 사용량 한도(5시간)로 A1·A2·A3 동시 중단. 산출물 파일은 아직 없음(A1은 스크래치에 실험 결과, A2는 문법 확인 로그, A3는 원문 읽기까지) |
| 재개 | 사용자 "이어서 재개" → SendMessage로 세 작업자 재개. 재중단 대비 "결과를 파일에 먼저 부분 기록" 지시 |
| 12:3x | A1 완료: TECH_SPIKE_REPORT(468줄)·spike/(1.8MB, .gdignore)·ADR-0001(4.7.2·gl_compatibility·macOS opengl3)·ADR-0002(GdUnit4 6.2.3 + V1~V7 엔진 밖 판정). Queen 확인: 파일 존재, 스크린샷 렌더 정상 |

## A1 핵심 함정 (Stage B 작업자에게 전달할 것)
- headless 실패가 exit 0 / 무한 대기 → 모든 Godot 호출에 외부 타임아웃 + Logger(`OS.add_logger`) + XML `<failure>/<error>` 수 대조
- `--import` 전 class_name 미해석 → CI는 항상 `--import` 먼저, class_name 추가 후 재import
- 내보낸 빌드의 DirAccess는 `.import`/`.remap` 이름 → `ResourceLoader.list_directory()`·`exists()` 사용
- Godot JSON: 끝 쉼표·중복 키 허용, 정수를 float로 → 모듈 검증기가 따로 검사
- `load(path).new()`는 추상 클래스도 생성 → 동적 생성 전 `is_abstract()` 검사; 깨진 스크립트 load도 non-null
- Compatibility는 자동 배칭 없음 → 반복 타일·소품은 MultiMesh(draw call 1,176→32)
- Compatibility 색감이 Forward+보다 밝고 채도 낮음 → 아트 값은 Compatibility에서 조정
- 기본 폰트에 한글 없음 → 한글 OFL 폰트 동봉 필수
| 12:4x | A3 완료: PRD.md 1,871줄, REQ 474(원문 374·게이트 41·제안 14·결정 45). Queen 재검: 정의 474 = 고유 474, 중복 0, 미정의 참조 0 (스크립트) |
| 12:4x | BRIEF 개정: PRD BP-1~8 전부 반영 — D-008 개정(Optional Scripts 유지, builtin+선언+경로+Script Hook 상속+파사드 조건부 실행), D-026 실패 압박 완화, D-027 repeat_forever, D-028 기기 리스크, 용어 4개, §8 스파이크 함정. 실행 중인 A2에 SendMessage로 통지 |
| 13:1x | A2 완료: DATA_MODEL 1,723줄(스키마 정본: blocks/program/mechanics/stage/world/manifest+scripts/save/settings/locale/module_report/런타임 메시지), ARCHITECTURE 1,560줄, ADR-0003~0011. 유일 Autoload `App`, 계층 검사 `layer_check.gd` R-1~R-13 |
| 13:1x | BRIEF: A2 제안 반영 D-029·D-030, 키 예시 `.s01`, 용어 6개 |
| 13:2x | Stage B 1차 병렬 시작: B1 CODING_ENGINE(+blocks.catalog.json, ADR-0012~14) / B2 MODULE_SYSTEM(+examples, ADR-0015~17) / B3 GAME_DESIGN(+worlds/, W1 완전 명세·Python 임시 검증, ADR-0018~19) / B4 UI_UX_SPEC(+wireframes, ADR-0020). B5 TEST_PLAN·PERFORMANCE_PLAN은 B1·B2 완료 후. BRIEF 담당표 갱신 |
| 14:0x | B1 완료: CODING_ENGINE 1,886줄, blocks.catalog.json(30블록), VM 시제품 16/16(headless 실측), ADR-0012~14, 단위 테스트 계획 216개(미구현). DMP-1~10·AMP-1~9 제안. BRIEF D-031(tick+timed_platform), D-032(경고/실패 구분). 실행 중 B2·B3·B4에 계약 통지 |
| 14:1x | B5 TEST_PLAN·PERFORMANCE_PLAN 시작(B2 완료 전 — 모듈 테스트 절은 B2 완성본 확인 후 마지막에 쓰도록 지시) |
| 14:3x | B2 완료: MODULE_SYSTEM 1,770줄, 검증 코드 150, 모듈 테스트 147(원문 6항목=A~F 72), examples(sky_garden + invalid 01~03, 기대 코드 전부 포착), ADR-0015~17. 실측: load()만으로 _static_init 실행, JSON 중복 키 조용히 덮어씀. BRIEF D-033·D-034·§8 함정 2개. PRD REQ-MOD-012·901 수용 기준이 개정 전 D-008 문구 → 통합 수정 목록에 |
| 14:4x | B4 완료: UI_UX_SPEC 12절, wireframes WF-01~14, ADR-0020. 원문 §9.2 대비 변경: 오른쪽 영역 팔레트/코드 상하→좌우(코드 10줄 vs 7줄, 사유 기록) → 사용자 승인 목록. BRIEF D-035~D-037 |
| ~17:0x | 사용량 한도로 B3·B5 중단(B3: 본문·월드 파일 작성됨, ADR 미작성 / B5: PERFORMANCE_PLAN 완료, TEST_PLAN §0·1·4만). 사용자 "이어서 재개" → SendMessage로 재개. B5에 UI_UX_SPEC UX-A/H 연결·3D 방식 A/B 측정 추가 지시 |
| | 통합 반영 계획 작성(`INTEGRATION_PLAN.md`) — Stage C 전에 DATA_MODEL·ARCHITECTURE·PRD에 제안 일괄 반영 |
| 17:2x | B3 완료: GAME_DESIGN 1,066줄 + worlds 4개(W1 12스테이지 완전 명세), ADR-0018·0019. W1 기준 해답 29개 Python 임시 검증 174 검사 0 실패, par = 탐색으로 증명한 최소. BRIEF D-031 보충(구름 사라지면 낙하), D-038 |
| 17:3x | Queen 재검: B3 검증기 재실행 174/0 ALL OK. 스크래치 소실 대비 `docs/game-design/worlds/sim/`으로 보존(시행 스크립트 t*.py 제외), 새 위치에서도 ALL OK |
| 17:4x | B5 완료: TEST_PLAN 932줄(계획 ID 560, 새 케이스 186, 원문 §14 23항목 누락 0, 게이트 41개 판정표), PERFORMANCE_PLAN 650줄(RD-LOW/RD-NORMAL 정의안, 예산), ADR-0021~23. 실측: GdUnit4 fail-fast. BRIEF §8 함정 2개, D-028 보충. **Stage B 전원 완료** |
| 17:5x | Stage B.5 통합 병렬 시작: I1 DATA_MODEL·ARCHITECTURE·ADR-0002~0011 정합(+INTEGRATION_LOG_DM_AR) / I2 PRD v0.2 + OPEN_DECISIONS.md(사용자 결정 통합) |
| 18:2x | I2 완료: PRD v0.2(REQ 498, 낡은 문구 17 수정, CHG-01~14 원문 대비 변경 표), OPEN_DECISIONS 31개(Phase 1 전 필요 2: OD-01 디렉터리, OD-02 git 커밋). 모순 4건 처리 — D-031 감지 tick+1, D-012 키 정정, D-036 64px 통일, CODING_ENGINE의 D-031·D-035 미반영은 Stage D 수정 목록 |
| 18:4x | I1 완료: 제안 80건 — 수용 77·기각 0·보류 3(DMP-8 즉시 실행 기록, DM-GD-03 바람방울, DM-GD-08 보드 변형 — 모두 선택 필드, 사용자 결정 연동). DATA_MODEL·ARCHITECTURE v0.3, ADR-0002~0011 개정 줄. 자기 점검 집합 일치(블록 30·메커닉 18·실패 16·이벤트 16·상태 10). HeadlessRunner domain→application 계층 위반 수정. 역방향 정합 목록 = INTEGRATION_LOG_DM_AR §5 |
| 18:5x | Stage C 반증 검토 병렬 시작: R1 계약·데이터 일관성(스크립트, docs/_shared/review/r1/run_all.py) / R2 원문 반영·Phase 0 게이트·어린이 관점. 알려진 문제는 review/KNOWN_ISSUES.md로 제외 |
| 19:2x | R2 완료: Phase 0 게이트 불통과 — CRIT 5(R2-001 CPU/GPU 모니터링 조용한 축소, R2-007 OD-23 기본안이 원문 축소, R2-010 ADR 누락 3+PRD 규칙 완화, R2-011 Must REQ 85개 담당 문서 미인용, R2-016 아키텍처 검토 정의·기록 없음) · MAJOR 8 · MINOR 10. 스크립트 review/r2/run_all.py |
| 19:4x | R1 완료: 192 검사, 발견 10(CRIT 1: ADR-0013 무한 반복 열쇠 tick 제외 → 오판정 재현 / MAJOR 2: W1 x_input_limits 무시로 par 비최적, ADR-0020·WF-11 배율 0.85) · KNOWN 23곳 제외. ID 집합·W1 해답 29·invalid 예제·레이아웃 14행·참조 전부 버팀. 스크립트 review/r1/run_all.py (현재 R1 FAIL 14). 수정 라운드 1 배정표 FIX_ROUND_1.md(QD-1~10) |
| 19:5x | 수정 라운드 1 병렬 시작: F1 CODING_ENGINE+ADR-0012~14 / F2 GAME_DESIGN+worlds+sim+ADR-0018~19 / F3 UI_UX+wireframes+ADR-0020 / F4 TEST·PERF+ADR-0021~23 / F5 MODULE_SYSTEM+examples+ADR-0015~17 / F6 ARCH·DATA_MODEL+ADR-0003~11+새 ADR-0024~ / F7 PRD+OPEN_DECISIONS. 다음: R3 독립 아키텍처 검토(QD-6) → r1·r2 회귀 → 보고서 |
| ~22:2x | 사용량 한도로 F1~F7 전원 중단(각자 중간까지 반영). 사용자 '이어서 재개'(11-29) → SendMessage로 7명 재개(멈춘 지점 명시, 디스크 상태 먼저 확인) |
| 11-29 | F7 완료: PRD v0.3·OPEN_DECISIONS v0.2 — 침묵=축소 기본값 0(OD-23·29 수정), REQ-PROC-013 원문 복원, PERF-009 CPU/GPU, PROC-102 독립 검토 정의, CHG-15~17. Phase 1 전 필요 결정 OD-01·OD-02(+ARCH_REVIEW 미수정 MAJOR 수용 시). BRIEF §7.5 QD 편입. 후속: F2 결과에 따라 PRD WORLD-904·I-04·OD-18·R-12·CHG-07 재정합 |
| 11-29 | F3 완료: UI_UX_SPEC v0.3·ADR-0020·WF 8개 — R1-003·008, KNOWN #3, QD-8·9, R2-014·015·018·019·020, 오프닝 컷신 흐름(재생 조건·건너뛰기·다시 보기), REQ 추적표 67행, r1 담당 파일 0. QD-9 세분 확정(종료 실패 주황 / 비종료 경고 노랑). 교차 항목을 F1·F2·F6에 통지 |
| 11-29 | F5 완료: ModuleProbePort를 AR §5.13과 동일하게, HeadlessRunner application, timed_platform 확정 범위, presets.json, 낡은 문장 삭제, R2-017(QD-10)·R2-021(§13.2.1 external manifest 예), 제안 줄 전부 상태 표시, ADR-0015~17 개정 줄, REQ 추적표 66행, r1 담당 파일 0. 모듈 테스트 147 유지. DMP-14 → F6, W1 8×8 콘텐츠 테스트 → F4 통지 |
| 11-29 | F1 완료: CODING_ENGINE D-031 전면 반영(SIM-TK·SIM-P3·SIM-S1, sense tick+1, vanish), R1-001 해소(§5.9·ADR-0013 열쇠 tick mod L, 재현 VM-T43), ADR-0012~14 개정, D-035 반말, 단위 테스트 216→231, REQ 추적표 86행, r1 CRITICAL 0. Queen: r1 check_refs.py의 216 하드코딩 제거(합계 대조식으로), BRIEF 용어 4개·D-035 보충. 남음: UI_UX_SPEC에 감지 변형 키 core.debug.sense.*.cloud 문장 |
| 11-29 | F6 완료: ARCHITECTURE §5.14·5.15 매니저 API(7+EventManager·SettingsService+5), 새 ADR-0024~0028, 계층 규칙 R-16·R-17, ADR-0008 하드코딩 검사 범위 정본, R1-004~007·010, DMP-14 수용, REQ 추적표 AR 83·DM 39. Queen: README ADR 목록 0024~0028, r1 check_lockeys 예약 영역 갱신, MS DMP-14 반영됨 표시. 카메라 키 충돌 → F2, R-16·R-17·브랜드·PS-T·로그 PII 검사 → F4 통지 |
| 11-29 | F4 완료: TEST_PLAN·PERF — QD-1·2·3·6, R1-009·010, R2-022, LC-T16~19, CT-T01~08, PS-T12~14, LG-T01·02, CPU/GPU 지표(실측: Compatibility GPU 타이머 0 on M4), 계획 ID 595, REQ 추적표 91+37. Queen 정리: r2 req_coverage 개별 인용 우선 버그 수정, PRD PERF-017 문구·CHG-18(GPU 대체 지표), OD-32 추가, UI_UX_SPEC §11.5 P4·P6 QD-3 문구, 감지 구름 변형 키 |
| 11-29 | F2 완료: GAME_DESIGN·worlds·sim·ADR-0018~19 — R1-002(input_limits, par 최적 재확인), R2-004(W2 해금 = W1 s10, s11 선택 종합), R2-005(max_blocks ≥ par+2, 새 블록 1개 원칙, W4 재배치), R2-012(s01·02 on_goals_met), R2-008(opening 컷신 데이터), R2-013~015·023, 카메라 Q/R, 스테이지 44 유지, verify.py 30 해답·237 검사 ALL OK, REQ 추적표 96행. Queen: DM-GD-14 수용(DATA_MODEL §3.2 cutscene 영역 + HookHost 그림 카드 대체), r1 검사기 하드코딩 2곳 제거(script_ids·해답 수), 키 영역 형식 추가. PRD에 s11 해금 문구 없음 — 재정합 불필요. **수정 라운드 1 전원 완료** |
| 11-29 | 회귀: verify.py 237/0 ALL OK · R1 192 검사 중 발견 1(MINOR REF-PATH: ARCH_REVIEW.md 미생성 — R3가 만듦; WF-06 SettingsService.set → set_value Queen 수정) · R2 Must 457 중 owner-exact 456(PROC-005는 PRD 자기 담당), 문구 길이 위반 0, ADR 28 필수 절 누락 0. R3 독립 아키텍처 검토 시작(QD-6, 9항목 체크리스트 → review/ARCH_REVIEW.md) |
| 11-29 | R3 완료: ARCH_REVIEW — CRIT 0 · MAJOR 6 · MINOR 15, 게이트 불통과(MAJOR 미처리). 실측: 스크립트 없는 씬의 method 트랙·advance_expression 코드 실행, 상대 경로·uid:// 계층 검사 우회. 수정 라운드 2 결정 QD-11~15(FIX_ROUND_2.md), BRIEF D-030 개정·§8 함정. AR3-006(Core 무수정 경계)은 사용자 결정 OD-33 |
| 11-29 | Queen: AR3-006 → PRD REQ-ARCH-001 수용 기준 실현 가능하게(②는 OD-33 대기), CHG-19, OD-33(Phase 0 승인 때 — 무응답 = 게이트 ② 보류). 수정 라운드 2 시작: G1 아키텍처·모듈 정본(AR3-001·002·003·004·005·006 명시·MINOR), G2 실행 엔진·품질(AR3-003·004·008·009·017·020·021 + 회귀 테스트) |
| 11-29 | G2 완료: CE §13 241, run_concluded로 ENDING 즉시 저장(AR3-004), 감시 타이머 일시정지 제외·resume 무시 버그 수정(AR3-003), AR3-008·009·017·020·021·010·012, 회귀 테스트 TEST_PLAN §3.17, 계획 ID 643. Queen: r1 MSCOUNT 하드코딩 제거 → **R1 ALL PASS 192/192**. AMP-12(VirtualClock 16ms)·ENDING 중 run_finished 모달 → G1 통지 |
| 11-29 | G1 완료: AR3-001~005 수정(씬 허용 목록 §3.6.2a·검증 코드 156·MT 158, 계층 검사 허용 목록·경로 풀기·R-18·R-19, 일시정지 GameManager 소유·process_mode 표, run_concluded·attempt_id 멱등, 단일 인스턴스 잠금 LK-1~7·지문 대조·충돌 사본), AR3-006 경계 명시(OD-33), MINOR 12건, AMP-12·EC-END2. 실측: OS.is_process_running 자기 PID false → 하트비트 잠금, make_dir_absolute 배타 생성. Queen: ADR-0009 개정 줄(AR3-007·014·015). 다음: R3 재검증 |
| 11-29 | 회귀(수정 라운드 2 후): verify 237/0 ALL OK · R1 192/192 ALL PASS · R2 Must 456/457(PRD 자기 1) · 문구 위반 0 · ADR 28 절 누락 0. PHASE0_REPORT 초안 작성, R3 재검증 대기 |
| 11-29 | R3 재검증: AR3-001·003·004·005 해소, 002 부분(.gd 해소, .tscn/.tres uid 우선 → AR3-101 새 MAJOR, 실측 R3-E4·E5), 006 = OD-33 유지 타당, MINOR 대부분 해소, 새 MINOR AR3-102~105. 상호작용 새 결함 없음. Queen: AR3-105 PRD REQ-ARCH-001 ② 문구 정정. G3 시작(AR3-101~104) |
| 11-29 | G3 완료: AR3-101(uid 먼저 풀기·불일치 오류 SECURITY_SCENE_UID_MISMATCH·재귀 검사·external uid 금지·복사 뒤 uid 끊기, MT-191~194·LC-T28·29), 102(.glb·중첩은 FULL·진입 재확인 재귀, Skeleton3D 등 허용), 103(빈 지문 = 없을 때만 생성, SM-10 is_loaded), 104(엔진 파일 로그 끔 — .pc 키 포함, PS-T15). 합계 코드 157·MT 162·TP 237·계획 ID 651. Queen: ADR-0021 합계 개정 줄, 보고서 수치, BRIEF §8. V1 좁은 재검증 시작 |
| 11-29 | V1 좁은 재검증: AR3-101 해소(변형 12종 Godot 실측 거부), 102·103·104 해소, U-MS-18은 게이트 결함 아님(PCK에 uid 표 포함 실측). 새 MINOR AR3-201(계층 검사 알고리즘 4 글자 판정)·202(마이그레이션 쓰기 뒤 지문 누락 → 저장이 PRIMARY에 안 감)·203(MT-194 기대값)·204(get_setting vs with_override)·205(class_name Logger가 네이티브와 충돌). **게이트: CRITICAL 0, 남은 MAJOR = AR3-006(OD-33)뿐**. G4 시작(201~205) |
| 11-29 | G4 완료: AR3-201~205 처리(BokoLog 51곳·네이티브 22곳 유지, SM-7 모든 쓰기 뒤 지문, 알고리즘 4 get_dependencies 판정, MT-194, get_setting_with_override), 계획 ID 656. 보고서 수치 갱신. **Phase 0 작업 완료 — 사용자 승인 대기(STEP 4)** |
| 11-29 | Queen: 루트 README.md·CHANGELOG.md 작성(남은 정리 완료). BRIEF 옛 합계 없음 확인. 사용자 승인 대기 |
| 11-29 | **사용자 승인(STEP 4)**: Phase 0 승인·Phase 1 시작, OD-01 확정안, OD-02 GitHub 원격까지, OD-33 승인 → Phase 0 게이트 5/5 통과. ADR 28건 Accepted, BRIEF D-039, OD·PRD·보고서 기록 |
| 11-29 | Phase 1 착수: 저장소 공개(github.com/xgeekover/BoKo, 첫 커밋 60d5bd0, noreply 작성자). PHASE1_PLAN 작성, P1-A 뼈대·CI 시작. 사용자 결정 OD-03 Jua+Pretendard · OD-05 기기 마련 · OD-06 Windows O / Linux 연기 · OD-23 플레이테스트 불가 → BRIEF D-040 |
| 11-29 | P1-A 완료 — Queen 직접 `run_ci.sh` PASS(108 testcase)·심은 실패 FAIL 확인·hostname 기록 제거, D-041~043, 커밋 bf6a8c9(push). 단계 1 공통 지시 PHASE1_WAVE1_BRIEF(bf42b2c) → P1-B·C·D worktree 3개 동시 착수 |
| 11-29 | P1-C 완료·병합(2efd742) — worktree·메인 모두 Queen 직접 CI PASS(177 testcase). 병합 직후 메인 FAIL: 저장소 안 `.claude/worktrees/`를 `check_brand.sh`가 훑음 → 제외 추가 후 PASS. P1-C 결정 요청(람다 구독 규칙·IT-LO-08 대체 배치·토스트 상한·문서 정정 N-C01·02·05·09·10·글꼴 시스템 대체)은 단계 1 전원 보고 뒤 일괄 처리 |
| 11-29 | P1-B 완료·병합(9c58148) — 병합 직후 L10N-T03이 B·C의 안내 키 이름 불일치 2건을 잡음(정본에 이름 없음) → SaveManager를 카탈로그 키로(fdd4d4e), 메인 CI PASS 227 testcase. 결정 대기: 불러오기 안내 표시 경로 하나로, SD-T26 → P1-E, fixtures `saves/` 확인 |
| 11-29 | P1-D 완료·병합(eb0fe94) — Q-D1 승인(골격 단언을 실제 동작으로), L10N-T03이 `core.module.resting.title` 누락 잡음 → MODULE_SYSTEM 문구로 module.json 추가, 메인 CI PASS 348 testcase(61e2d98). D-044·D-045, 단계 2 지시 PHASE1_STEP2_BRIEF → P1-E(셸·조립)·P1-F(정본 동기화) 착수 |
| 11-29 | 사용량 한도로 P1-E·P1-F 중단 → 재개. P1-F 완료·병합(45af53a, 문서만 — 115행 분류 가 78·나 11·다 26), 메인 R1 ALL PASS·sim ALL OK. D-046 (나) 11건 결정 → PHASE1_FIX_LIST(F-01~07 코드·F-11~18 표기). P1-E 진행 중 |
| 11-29 | P1-E 완료·병합(29e02b0). Queen 스크린샷 직접 확인(ko·en·1280×720 — 슬로건·섬 배경 겹침 F-08 발견, 시험 장소 버튼은 디버그 전용 확인). Q-E1 승인(T14 시험 씬 일시정지 — ARCHITECTURE v0.9.2), **`run_ci.sh --phase 1 --windowed` PASS(required=118 missing=0, 364 testcase, W1 pass)** run 20261129T101105Z. 다음: 단계 3 반박 검토 |
| 11-29 | 단계 3 반박 검토 완료: A(핵심) 13건(MAJOR 5·MINOR 8, Queen이 A-01~04 직접 재현 확인), B(셸·CI·테스트 공백) 13건(MAJOR 4·MINOR 9 — 게이트 PASS는 깨끗한 사본에서 재현, 단 Queen 게이트 실행이 커밋 전 트리였음 B-08). D-047(gdlint P3 재결정)·D-048(사전 승인 계약 변경 C-1~6) → 수정 라운드 FX-1·FX-2·FX-3 착수 |
| 11-29 | 수정 라운드 완료: FX-1(007ab30)·FX-2(0628461)·FX-3(78cf860) 병합, 메인 CI PASS 420→424(F-20 Queen), 판정기 자기 검증 37 시나리오. P1-H 정본 반영 병합(4b508e9 — 51 반영·불일치 0), H-1(R1 모듈 코드 검사가 작업 메모 제외)·H-2(추출기 예외 삭제)·H-3. 다음: 커밋된 깨끗한 트리에서 최종 게이트 |
| 11-29 | **Phase 1 게이트 PASS** — `run_ci.sh --phase 1 --windowed` run 20261129T144001Z-b8eb104-skau(커밋 b8eb104 깨끗한 트리, 424+W1 4, required 118 missing 0), 증거 저장(docs/phase-reports/evidence/P1/), 화면 순회 PASS shots=6 ×2 해상도 ERROR 0. PHASE1_REPORT 작성 → 사용자 승인 대기 |
| 11-29 | **사용자 승인**: Phase 1 승인·Phase 2 시작, 변형 실행·M1~M7 해석 수용, OD-20 = "Build with code, learn through adventure!"(영어 화면 표시 — 숨김 삭제). D-049 |
| 11-30 | Phase 2 착수: 단계 0(CharacterRig 계약 파일, TEST_PLAN v0.7.2 SCN Phase·창 모드 표기 — P2 필수 ID 9개), 사용자 결정 D-050(수동 점검 사용자·CC0 효과음·기준 PC Windows), PHASE2_PLAN → P2-A·B·C worktree 착수 |
| 12-05 | Phase 2 반박 검토 완료(사용량 한도 중단 뒤 재개): A(탐험·카메라·리그) 6건 전부 재현(MAJOR 1 — 카메라가 벽 속, MAN-P2-03 그대로의 상황), B(성능 도구·측정 정직성·테스트 공백) 10건(MAJOR 4 — 보고서 편차·GPU 서술, Windows 요약 도구 CPU% 오류, PB-T09 판별력), 게이트 거짓 통과 0. D-051 → 수정 라운드 FX2-1·FX2-2 착수 |
