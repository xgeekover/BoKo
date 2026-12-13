# Phase 6 메모 — P6-S 단계 0 (계약 고정: 꾸미기·업적·종 계약 · 소리·음악 키 · 새 화면 4개 · 읽어 주기 포트 · 새 계획 ID · 결함 목록) (작업자 메모, 정본 아님)

> 지시: Queen → P6-S(2026-12-13). 읽은 것: `PHASE6_PLAN.md` 전부(특히 "단계 0 — 계약 목록" 1~14 · 부록 A Q-PB-1~19 · Q-PA-1~12),
> `docs/_shared/BRIEF.md` D-109~D-112, `PHASE6_SURVEY_STRUCTURE.md` · `PHASE6_SURVEY_TESTS.md` 전부, `PHASE5_NOTES_S.md`(형식) · `PHASE4_STEP2_BRIEF.md` 2·3절,
> 고친 정본의 해당 절, 관련 코드(ProgressionService · GameState · AppServices · AudioManager · EditorSfx · CosmeticDefinition · AchievementDefinition · CoreDataLoader · `text_limits.json` · `extract_planned_tests.py` · `test_ci_selftest.gd`).
> 기준 커밋 `f589f5a`(`git merge-base --is-ancestor f589f5a HEAD` 참). **단계 0만 하고 멈춘다.**

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `f589f5a`, 작업 트리 깨끗, 기준선 추출 `total=658 r4=pass` · R1·R2 종료 0 |
| WAV 가져오기 확인(위험 E-1) | 완료 | 아래 7.1절 — 저장소 밖 임시 프로젝트 |
| A. 정본 계약 | 진행 중 | |
| B. 코드 스텁 | 대기 | |
| C. 예약(THIRD_PARTY 접두 · 로케일 파일 · 글자 수 범주) | 대기 | |
| D. 결함 목록 | 대기 | |
| 검증(추출 · R1·R2 · CI) | 대기 | |

## 7. 실제로 돌린 명령과 결과

### 7.1 Godot WAV 가져오기 확인 (위험 E-1)

- 자리: 저장소 밖 임시 프로젝트(`build/scratch/S/wavcheck` — git 무시, 지금은 지움). Godot `4.7.2.stable.official.ed1daf0bf`, `BOKO_GODOT_HOME` = 격리 폴더.
- 입력: Python 표준 `wave`로 만든 16비트 모노 44.1 kHz · 0.3초 · 440 Hz 사인(최고 12000). 외부 도구(ffmpeg·sox·oggenc·numpy) 없음.
- `--import` 종료 0. 기본 `.wav.import` = importer `wav`, 형 `AudioStreamWAV`, 결과 `.sample`. 기본 값 `compress/mode=2`, `edit/trim=false`, `edit/normalize=false`, `edit/loop_mode=0`, `force/mono=false`, `force/max_rate=false`.
- `AudioStreamWAV.Format` = `FORMAT_8_BITS, FORMAT_16_BITS, FORMAT_IMA_ADPCM, FORMAT_QOA`. 엔진 안내 글 = "PCM (Uncompressed), IMA ADPCM, Quite OK Audio".

| `compress/mode` | 가져온 형식 | `.sample` 크기 | 길이 |
|---|---|---|---|
| 0 | 16비트 PCM | 26,831 B | 0.300 s |
| 1 | IMA ADPCM | 6,991 B | 0.300 s |
| **2(기본)** | **QOA** | 5,747 B | 0.300 s |
| 3 · 4(범위 밖) | 16비트 PCM | 26,831 B | 0.300 s |

- 헤드리스 디코드: `instantiate_playback()` → `start()` → `mix_audio(1.0, n)`이 세 형식 모두 된다. 최고값 PCM 0.3662 · ADPCM 0.3670 · QOA 0.3664(기대 0.3662). → `tests/unit/presentation/audio/test_sfx_levels.gd`의 디코드 방식이 WAV(어느 압축이든)에 그대로 쓰인다.
- 결론: 합성 효과음은 **WAV로 넣고 기본 가져오기(QOA)**로 둔다 — 원본 대비 약 1/4.7, 디코드·음량 시험 가능. `AudioStreamWAV.save_to_wav`는 PCM만 저장한다(엔진 안내 "Saving IMA_ADPCM and QOA samples is not supported yet") — 도구가 WAV를 쓸 때는 Python `wave`(PCM)로 쓰고 압축은 가져오기에 맡긴다.
