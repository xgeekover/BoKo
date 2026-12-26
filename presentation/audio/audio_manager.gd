class_name AudioManager
extends Node
## 버스 음량·효과음·음악 — ARCHITECTURE §5.15(Main 자식, process_mode = ALWAYS). P2 기본 + **P6 다듬기(P6-SN — v0.9.17 P6 블록)**:
## - 버스: Master(프로젝트 기본) + Music·Sfx·Voice(없으면 실행 중에 만들어 Master로 보낸다 — 버스 배치 파일 없이, 규칙 ④). settings audio.*
##   0~1 → dB, 0이면 그 버스 음소거(`events.settings_changed(&"audio")` 구독 — 메서드 Callable, D44-6).
## - 효과음 풀 8개(AudioStreamPlayer, Sfx 버스): play_sfx(ref)가 소리 참조(Core 키 `core.sfx.*`)를 AssetLoaderPort.resolve → load_now(core 범위 —
##   공용 효과음 §7.3)로 푼다. 풀이 차면 가장 오래 재생 중인 소리를 끊고 재생. 해석·로드 실패 = false + WARN(참조마다 한 번 — 소리 없이 진행).
## - UI 소리: play_ui(kind)(버튼 tap·뒤로 back·토스트 — 모두 `core.sfx.ui_tap` — UI_UX_SPEC §6.14 규칙 ④: 옛 `ui_press`는 키가 아니다). 화면은 AudioManager를
##   모른다 → 트리에 들어오는 **모든 BaseButton의 pressed**를 여기서 받아 tap을 낸다(SceneTree.node_added — 셸 수명 동안 하나).
##   같은 길(node_added)로 **보드 표현기**(BoardPresenter.command_started — 보드 사건 소리) · **대화 상자**(DialogueBox.line_started — NPC 옹알이) ·
##   **끝 화면**(EndingScreen — 들어오면 엔딩 곡, 나가면 되돌림)도 받는다. 화면 파일은 고치지 않는다.
## - 미리 듣기(수정 라운드 B-03 — WF-11 §1): 설정 화면 손잡이 → UIManager.audio_preview_requested → preview_volume()이 **저장 전에**
##   그 버스에 건다. 저장된 값이 따라잡으면(settings_changed(&"audio")) 그 미리 듣기 항목을 지운다.
## - 효과음 표 SFX_TABLE(정본 GAME_DESIGN §10.1): 키마다 재생 음량(dB — 기본 설정 음량 Master·Sfx 0.8에서 피크 ≤ −6 dBFS가 되게, 자산 파일은
##   그대로) · 시작 위치(s — 자산 앞쪽 −40 dBFS 아래 구간이 20 ms를 넘으면 그만큼 건너뛴다). 표에 없는 키 = 0 dB·0 s. 시험 test_sfx_levels가
##   파일로 다시 잰다. P6 합성 31개(`assets/audio/sfx/boko_synth/` — tools/development/audio/synth_sfx.py, 파일 피크 −4 dBFS)도 이 표에 있다(규칙 ②).
## - **음악(P6)**: 플레이어 둘(MusicA ↔ MusicB, Music 버스)을 MUSIC_FADE_SEC 교차 페이드. 곡 고르기 = music_for(흐름, 월드 theme.music, 끝 화면) —
##   GameManager.route_requested(전환이 시작될 때 미리)·state_changed(끝난 흐름으로 다시 맞춤)를 setup에서 잇는다. 같은 참조면 다시 시작하지
##   않는다. 월드 theme.music이 null이면 멈춤(N-S-09). 곡을 풀 수 없으면 WARN 한 번 + 멈춤(소리 없이 진행). 곡이 끝나면(반복 꺼진 파일) 다시 튼다.
## - **실행 중 소리 결(P6 — GAME_DESIGN §10.3 한 곡 + 실행 중 변화, N-S-14)**: set_run_intensity(false) = 편집 중(Music 버스 저역 통과 ≈ 3,000 Hz +
##   음악 −3 dB) · true = 실행 중(필터 풀림 · 0 dB) · RUN_FILTER_SEC 동안 바뀐다. PUZZLE 흐름에 들어오면 편집 중으로, 그 밖 흐름이나 곡이 바뀌면 필터 없음.
##   필터 = Music 버스의 AudioEffectLowPassFilter 하나(그때 더하고, 쓰지 않으면 끈다 — 규칙 ④). −3 dB는 음악 플레이어 음량에 더한다(버스 음량 =
##   설정 값과 다투지 않게). 값은 추정 — 사람 귀 확인 대기(D-112).
## - **보드 사건 → 소리(P6 — UI_UX_SPEC §6.14 "보드 사건" 열)**: sfx_for_event(정적·결정적) + EVENT_RULES 표(16종 전부 — 규칙 ① 대응 누락 = 시험 실패).
##   play_for_events(사건 열) = 사건마다 소리, 한 명령 안 같은 키는 한 번(규칙 ②). 보드 표현기에서 받은 명령은 BoardPresenter.plan의 시작 시각
##   (÷ 표현 속도)에 맞춰 낸다 — 표현이 취소되면(멈춤·처음 자리로 — 보드 즉시 배치 sync_to·새 세대) 남은 소리는 내지 않는다. goal은 그 목표가 참으로 **바뀔 때만**(실행 세대마다 새로).
##   발소리 = 그 월드 theme.tile_style(grass·metal·forest·space → foot_grass·metal·moss·panel, 모르는 값 = grass).
## - **실행 결과 소리(BUG-0111 — UI_UX_SPEC §6.14 "성공"·"실패" 줄)**: play_result(성공, 별 수, 보드 표현기) = 퍼즐 화면이 성공 말풍선·배너나 실패 패널을 띄우는
##   바로 그때 한 번(화면 짝이 없으면 소리도 없다). 성공 = 별 수별 success_1~3, 실패 = fail(부드러운 "어—오"). 떨어짐·목표처럼 막 나고 있는 보드 소리가 있으면
##   그 소리가 잦아든 뒤에 낸다(겹쳐 시끄럽지 않게 — 최대 RESULT_WAIT_MAX_SEC). 기다리는 동안 멈춤·다시 하기·떠나기로 끊기면 내지 않는다(보드 소리와 같은 규칙).
## - **NPC 옹알이**: play_npc_voice(npc_id) = core.sfx.npc_voice를 npc_voice_pitch(npc_id)(FNV-1a 32비트 해시 → 0.85~1.25배)로.
## - **업적 소리(P6)**: `events.achievement_unlocked` → `core.sfx.achievement`(화면 짝 = 업적 토스트 — UI_UX_SPEC §6.14. 토스트를 띄우는 쪽은 소리를 따로 내지 않는다).
## - **창 떠나면 소리 끄기(P6 규칙 ③)**: 앱이 포커스를 잃으면(NOTIFICATION_APPLICATION_FOCUS_OUT) settings audio.mute_when_unfocused가 참일 때 Master 음소거 +
##   읽어 주기 stop()(SP-5 — AppServices.speech가 있으면). 돌아오면 풀린다. set_focus_muted는 그 결과 동작(시험·진단도 부른다).
## - **객체 규칙(P6)**: 페이드·소리 결·보드 소리 시각은 _process가 진행(Tween·SceneTreeTimer 없음), 플레이어마다 마지막 재생 객체를 다음 재생까지 쥔다 —
##   화면을 떠난 뒤 객체 수가 흔들리지 않게(N-SN-17). 오디오 드라이버가 Dummy(출력 없음)면 play()를 하지 않는다(종료 때 재생 객체가 남지 않게 — N-SN-16).
## 기록(시험·진단): get_play_log()(재생 요청한 효과음 참조 — 최근 64개), played_count(ref). 음악은 기록에 넣지 않는다(get_music_ref).
signal music_changed(ref: StringName)
signal sfx_played(ref: StringName)

const MASTER_BUS: int = 0
const BUS_NAMES: Dictionary = {"music": &"Music", "sfx": &"Sfx", "voice": &"Voice"}   # settings audio.<키> → 버스 이름
const SFX_POOL_SIZE: int = 8
const UI_SOUNDS: Dictionary = {&"tap": &"core.sfx.ui_tap", &"back": &"core.sfx.ui_tap", &"toast": &"core.sfx.ui_tap"}
const PLAY_LOG_MAX: int = 64
## 키 → {"volume_db": 재생 음량, "start_sec": 시작 위치}. (0.6.0 — ADR-0032) 소리는 파일에서 이미 종류별로 크기를 맞췄다(tools/development/audio/music/sfx.py LEVEL —
## 자주 나는 것일수록 작게, 피크 ≤ −5 dBFS, 들리기 전 빈 앞머리 ≤ 10 ms) → 표는 모두 0 dB · 처음부터. 귀로 듣고 하나만 바꾸고 싶을 때 이 표를 쓴다.
const SFX_TABLE: Dictionary = {
	&"core.sfx.foot_grass": {"volume_db": 0.0},
	&"core.sfx.jump": {"volume_db": 0.0},
	&"core.sfx.land": {"volume_db": 0.0},
	&"core.sfx.interact": {"volume_db": 0.0},
	&"core.sfx.ui_tap": {"volume_db": 0.0},
	&"core.sfx.success_1": {"volume_db": 0.0},
	&"core.sfx.success_2": {"volume_db": 0.0},
	&"core.sfx.success_3": {"volume_db": 0.0},
	&"core.sfx.fail": {"volume_db": 0.0},
	&"core.sfx.block_pick": {"volume_db": 0.0},
	&"core.sfx.block_snap": {"volume_db": 0.0},
	&"core.sfx.block_reject": {"volume_db": 0.0},
	&"core.sfx.block_delete": {"volume_db": 0.0},
	&"core.sfx.param_change": {"volume_db": 0.0},
	&"core.sfx.rewind": {"volume_db": 0.0},
	&"core.sfx.star": {"volume_db": 0.0},
	&"core.sfx.run_start": {"volume_db": 0.0},
	&"core.sfx.step": {"volume_db": 0.0},
	&"core.sfx.stop": {"volume_db": 0.0},
	&"core.sfx.reset": {"volume_db": 0.0},
	&"core.sfx.foot_metal": {"volume_db": 0.0},
	&"core.sfx.foot_moss": {"volume_db": 0.0},
	&"core.sfx.foot_panel": {"volume_db": 0.0},
	&"core.sfx.turn": {"volume_db": 0.0},
	&"core.sfx.bump": {"volume_db": 0.0},
	&"core.sfx.fall": {"volume_db": 0.0},
	&"core.sfx.cloud_puff": {"volume_db": 0.0},
	&"core.sfx.splash": {"volume_db": 0.0},
	&"core.sfx.pickup_gem": {"volume_db": 0.0},
	&"core.sfx.coin": {"volume_db": 0.0},
	&"core.sfx.pickup_item": {"volume_db": 0.0},
	&"core.sfx.switch": {"volume_db": 0.0},
	&"core.sfx.bridge_extend": {"volume_db": 0.0},
	&"core.sfx.door_open": {"volume_db": 0.0},
	&"core.sfx.door_locked": {"volume_db": 0.0},
	&"core.sfx.device_on": {"volume_db": 0.0},
	&"core.sfx.conveyor": {"volume_db": 0.0},
	&"core.sfx.deliver": {"volume_db": 0.0},
	&"core.sfx.nothing": {"volume_db": 0.0},
	&"core.sfx.goal": {"volume_db": 0.0},
	&"core.sfx.level_up": {"volume_db": 0.0},
	&"core.sfx.achievement": {"volume_db": 0.0},
	&"core.sfx.unlock_world": {"volume_db": 0.0},
	&"core.sfx.equip": {"volume_db": 0.0},
	&"core.sfx.hint_open": {"volume_db": 0.0},
	&"core.sfx.wind_bell": {"volume_db": 0.0},
	&"core.sfx.npc_voice": {"volume_db": 0.0},
}
## (0.6.0 — ADR-0032) 음높이가 또렷한 소리는 **지금 흐르는 음악의 조로** 옮겨 튼다 — 동전 · 별 · 성공이 음악과 어긋나지 않게. 파일은 모두 마장조(E).
const TUNED_SFX: Array[StringName] = [&"core.sfx.block_snap", &"core.sfx.block_reject", &"core.sfx.rewind", &"core.sfx.star", &"core.sfx.run_start", &"core.sfx.stop",
		&"core.sfx.reset", &"core.sfx.interact", &"core.sfx.bump", &"core.sfx.pickup_gem", &"core.sfx.coin", &"core.sfx.pickup_item", &"core.sfx.door_open",
		&"core.sfx.device_on", &"core.sfx.deliver", &"core.sfx.nothing", &"core.sfx.goal", &"core.sfx.success_1", &"core.sfx.success_2", &"core.sfx.success_3",
		&"core.sfx.fail", &"core.sfx.level_up", &"core.sfx.achievement", &"core.sfx.unlock_world", &"core.sfx.equip", &"core.sfx.hint_open", &"core.sfx.wind_bell"]
## 곡 → 마장조에서 그 곡의 조까지 반음(다 · 사 · 바 · 내림마 · 라 · 다장조). 표에 없는 곡(모듈 곡) · 음악 없음 = 0
const MUSIC_KEY_SHIFT: Dictionary = {&"core.music.title": -4, &"core.music.island": 3, &"core.music.factory": 1, &"core.music.forest": -1,
		&"core.music.space": -2, &"core.music.ending": -4}

# --- P6 음악(GAME_DESIGN §10.3 · ARCHITECTURE §5.15 v0.9.17) ---
const MUSIC_FADE_SEC: float = 1.0                     # 곡을 바꿀 때 MusicA ↔ MusicB 교차 페이드
const RUN_FILTER_SEC: float = 0.5                     # 편집 ↔ 실행 소리 결이 바뀌는 시간(GAME_DESIGN §10.3)
const RUN_FILTER_HZ: float = 3000.0                   # 편집 중 Music 버스 저역 통과 차단(N-S-14 — 추정, 사람 귀 확인 대기)
const RUN_EDIT_DB: float = -3.0                       # 편집 중 음악 음량(N-S-14)
const FILTER_OPEN_HZ: float = 20000.0                 # 필터 풀림(이 값에 닿으면 효과를 끈다)
## 페이드 바닥(이득 0일 때 플레이어 음량 — 들리지 않는 크기. 이득 0을 그대로 dB로 바꾸면 −inf)
const MUSIC_SILENT_DB: float = -60.0
const MUSIC_SILENT_GAIN: float = 0.001     # = −60 dB
const MUSIC_TITLE: StringName = &"core.music.title"
const MUSIC_ENDING: StringName = &"core.music.ending"
const MUSIC_PLAYER_NAMES: Array[String] = ["MusicA", "MusicB"]
## 곡마다 재생 음량(dB). (0.6.0 — ADR-0032) 여섯 곡 모두 만들 때 −19 ~ −20 LUFS로 맞췄다(차분하게 — 전의 곡 셋은 −11.6이었다) → 0 dB. 표에 없는 곡(모듈 곡) = 0 dB
const MUSIC_TABLE: Dictionary = {
	&"core.music.title": {"volume_db": 0.0},
	&"core.music.island": {"volume_db": 0.0},
	&"core.music.factory": {"volume_db": 0.0},
	&"core.music.forest": {"volume_db": 0.0},
	&"core.music.space": {"volume_db": 0.0},
	&"core.music.ending": {"volume_db": 0.0},
}
## 실행 소리 결 상태(get_run_state)
const RUN_NONE: int = 0          # 필터 없음(허브·월드맵·보상 — 퍼즐 밖)
const RUN_EDITING: int = 1       # 편집 중(저역 통과 + −3 dB)
const RUN_RUNNING: int = 2       # 실행 중(풀림 + 0 dB)

# --- P6 보드 사건 → 소리(UI_UX_SPEC §6.14 "보드 사건" 열, v0.4.17) ---
const NPC_VOICE: StringName = &"core.sfx.npc_voice"
const NPC_PITCH_MIN: float = 0.85
const NPC_PITCH_MAX: float = 1.25
const FOOT_DEFAULT: StringName = &"core.sfx.foot_grass"
## theme.tile_style → 발소리(GAME_DESIGN §10.2 v0.4.10 — 모르는 값 = foot_grass)
const FOOT_BY_STYLE: Dictionary = {&"grass": &"core.sfx.foot_grass", &"metal": &"core.sfx.foot_metal", &"forest": &"core.sfx.foot_moss",
		&"space": &"core.sfx.foot_panel"}
## 사건 종류 → 규칙(16종 전부 — SimulationEventTypes.ALL과 같은 키 집합이어야 한다: 규칙 ① "대응 누락 = 시험 실패").
## 값 = 소리 키 그대로 · &"" = 소리 없는 사건(표 "소리 없는 사건" 행) · &"@…" = 사건 필드로 고르는 규칙(아래 sfx_for_event)
const EVENT_RULES: Dictionary = {
	&"actor_moved": &"@foot",                 # 한 칸 걷기 → 그 월드 tile_style 발소리
	&"actor_turned": &"core.sfx.turn",
	&"actor_jumped": &"core.sfx.jump",
	&"actor_blocked": &"core.sfx.bump",
	&"actor_fell": &"@fell",                  # hazard fall → fall · water → splash
	&"actor_waited": &"",                     # 1박자 쉼(소리 없음)
	&"actor_conveyed": &"core.sfx.conveyor",
	&"out_of_fuel": &"",                      # HUD 연료 깜빡(실패 소리는 결과 때 fail)
	&"item_collected": &"@collected",         # gem → pickup_gem · coin → coin · key·package·fuel_cell(그 밖) → pickup_item
	&"item_used": &"",                        # 문 열림은 뒤따르는 entity_state_changed가 낸다
	&"item_delivered": &"core.sfx.deliver",
	&"entity_state_changed": &"@state",       # 스위치 · 다리 extended · 문 open · 장치 on · 구름(cause tick) · 그 밖 소리 없음
	&"interacted_nothing": &"@nothing",       # reason needs_key → door_locked · 그 밖 → nothing
	&"npc_spoke": &"@npc",                    # core.sfx.npc_voice(음높이 = NPC마다)
	&"resource_changed": &"",                 # HUD 숫자
	&"goal_progress": &"@goal",               # satisfied 참 → goal(참으로 바뀔 때만 — 재생 쪽이 거른다)
}
const FELL_SFX: Dictionary = {"fall": &"core.sfx.fall", "water": &"core.sfx.splash"}
const COLLECT_SFX: Dictionary = {"gem": &"core.sfx.pickup_gem", "coin": &"core.sfx.coin", "key": &"core.sfx.pickup_item",
		"package": &"core.sfx.pickup_item", "fuel_cell": &"core.sfx.pickup_item"}
const COLLECT_DEFAULT: StringName = &"core.sfx.pickup_item"
## entity_state_changed: 엔티티 종류 → {to_state(또는 "*") → 키}. 구름 발판(timed_platform)은 cause tick일 때만
const STATE_SFX: Dictionary = {
	"switch": {"*": &"core.sfx.switch"},
	"bridge": {"extended": &"core.sfx.bridge_extend"},
	"door": {"open": &"core.sfx.door_open"},
	"device": {"on": &"core.sfx.device_on"},
}
const CLOUD_PUFF: StringName = &"core.sfx.cloud_puff"
const GOAL_SFX: StringName = &"core.sfx.goal"
const NOTHING_SFX: StringName = &"core.sfx.nothing"
const LOCKED_SFX: StringName = &"core.sfx.door_locked"
const ACHIEVEMENT_SFX: StringName = &"core.sfx.achievement"

# --- 실행 결과 소리(BUG-0111) ---
const FAIL_SFX: StringName = &"core.sfx.fail"
const SUCCESS_SFX: Array[StringName] = [&"core.sfx.success_1", &"core.sfx.success_2", &"core.sfx.success_3"]   # 별 1 · 2 · 3
const RESULT_WAIT_MAX_SEC: float = 1.0                # 앞 보드 소리를 기다리는 상한(그림과 너무 떨어지지 않게)
## 결과 소리와 겹쳐도 되는 끝부분(s). (0.6.0 — ADR-0032) 새 소리는 작은 방 울림이 길게 남지만 결과 소리와 **같은 조 · 같은 화음**이라 울림 위에 얹혀도 어울린다 →
## 또렷한 앞부분(0.5 s쯤)만 기다린다. 떨어짐 · 물은 가락이 아니라 이야기라서 끝까지 기다린다(표에 없음)
const RESULT_TAIL_SEC: Dictionary = {&"core.sfx.goal": 0.55, &"core.sfx.pickup_gem": 1.0, &"core.sfx.coin": 0.5, &"core.sfx.deliver": 0.5,
		&"core.sfx.device_on": 0.6, &"core.sfx.door_open": 0.6, &"core.sfx.pickup_item": 0.3}

var _services: AppServices = null
var _applied_master: float = -1.0
var _applied: Dictionary = {}    # key(String) → 적용한 0~1
var _preview: Dictionary = {}    # key(String) → 0~1 — 저장되기 전 미리 듣기 값
var _pool: Array[AudioStreamPlayer] = []
## 플레이어마다 마지막 재생 객체를 그 자리를 다시 쓸 때까지 쥔다(효과음 풀 · 음악 둘). 소리가 끝나거나 페이드로 멈춘 뒤에 재생 객체가 풀리면
## 화면을 떠난 뒤 1~2 s 사이 객체 수가 바뀐다(LK·CR-I1-1 시험이 "남은 타이머"로 읽음 — N-SN-17) → 바뀌는 때를 다음 재생(= 새 객체가 생기는 때)로 모은다
var _pool_held: Array[AudioStreamPlayback] = []
var _music_held: Array[AudioStreamPlayback] = []
var _started_msec: Dictionary = {}   # 풀 인덱스 → 재생 시작 ms(가장 오래된 것 끊기)
var _streams: Dictionary = {}    # ref(String) → AudioStream(효과음 해석 캐시 — 실패는 null)
var _warned: Dictionary = {}     # ref(String) → true
var _play_log: Array[StringName] = []
var _counts: Dictionary = {}     # ref(String) → int
var _buttons_hooked: bool = false
var _hooked_ids: Dictionary = {}   # 신호를 이은 보드 표현기·대화 상자·끝 화면 인스턴스 id → true(두 번 잇지 않게)
var _focus_muted: bool = false
## 소리 출력이 있나 — 오디오 드라이버가 Dummy(헤드리스 CI·벤치, 출력 장치 없는 PC)면 플레이어에 스트림·음량만 걸고 play()는 하지 않는다
## (들리지 않는 디코딩을 하지 않음 + 재생 중에 프로세스가 끝나면 엔진이 재생 객체를 풀지 못해 "leaked at exit"을 남긴다 — Godot 4.7.2 실측, N-SN-16).
## 기록(play_log)·곡 고르기·페이드·소리 결 상태는 그대로. 시험은 set_output_enabled_for_test(true)로 실제 재생 길을 본다
var _output: bool = AudioServer.get_driver_name() != "Dummy"
# 음악
var _music: Array[AudioStreamPlayer] = []
var _music_active: int = 0                 # 지금 곡을 튼 플레이어(0 | 1)
var _music_ref: StringName = &""
var _music_gain: Array[float] = [0.0, 0.0] # 플레이어마다 페이드 이득(0~1)
var _music_track_db: Array[float] = [0.0, 0.0]   # 플레이어마다 그 곡의 MUSIC_TABLE 음량
# 교차 페이드(_process로 진행 — Tween·타이머 객체를 만들지 않는다: 화면을 떠난 뒤 객체 수가 흔들리지 않게 — N-SN-17)
var _fading: bool = false
var _fade_from: int = -1
var _fade_to: int = -1
var _fade_sec: float = 0.0
var _fade_t: float = 0.0
var _fade_g0: Array[float] = [0.0, 0.0]
var _flow: GameState.Flow = GameState.Flow.BOOT
var _ending_open: int = 0                  # 트리에 있는 끝 화면 수
# 실행 중 소리 결
var _run_state: int = RUN_NONE
var _run_db: float = 0.0                   # 음악 플레이어 음량에 더하는 값(편집 중 −3 dB)
var _cutoff_hz: float = FILTER_OPEN_HZ
var _run_moving: bool = false
var _run_t: float = 0.0
var _run_sec: float = 0.0
var _run_hz0: float = FILTER_OPEN_HZ
var _run_hz1: float = FILTER_OPEN_HZ
var _run_db0: float = 0.0
var _run_db1: float = 0.0
# 보드 소리 대기열 — {left: 남은 s, cue, gen, presenter, sync}(트리 일시정지 = 표현과 함께 멈춤)
var _cue_queue: Array[Dictionary] = []
# 보드 사건
var _board_gen: int = -1
var _board_id: int = 0                      # (BUG-0130) 지금 소리를 내는 보드(BoardPresenter) — 실행 번호는 스테이지마다 1부터라 번호만으로는 새 실행을 모른다
var _goal_satisfied: Dictionary = {}       # goal_index → bool(이번 실행 세대)
var _board_ring_end_ms: int = 0            # (BUG-0111) 낸 보드 소리가 잦아드는 때(Time.get_ticks_msec 기준 — 결과 소리가 기다린다)
var _npc_ids: Dictionary = {}              # 보드 엔티티 id → npc_id(스테이지마다 — _npc_stage)
var _npc_stage: StringName = &""


func setup(services: AppServices) -> void:
	_services = services
	_ensure_buses()
	_ensure_pool()
	_ensure_music_players()
	if services != null and services.events != null:
		if not services.events.settings_changed.is_connected(_on_settings_changed):
			services.events.settings_changed.connect(_on_settings_changed)
		if not services.events.achievement_unlocked.is_connected(_on_achievement_unlocked):
			services.events.achievement_unlocked.connect(_on_achievement_unlocked)
	if services != null and services.game != null:
		if not services.game.state_changed.is_connected(_on_flow_changed):
			services.game.state_changed.connect(_on_flow_changed)
		if not services.game.route_requested.is_connected(_on_route_requested):
			services.game.route_requested.connect(_on_route_requested)
		_flow = services.game.get_state()
	apply_volumes(_audio_section())
	_hook_buttons()


## 0~1 → dB, 0이면 음소거. master → Master, music/sfx/voice → 그 버스(머리 주석). 창 밖 음소거(set_focus_muted) 중이면 Master는 음소거 그대로
func apply_volumes(audio: Dictionary) -> void:
	var master: float = clampf(float(audio.get("master", 0.8)), 0.0, 1.0)
	_applied_master = master
	_set_bus(MASTER_BUS, master)
	_applied["master"] = master
	for key: String in BUS_NAMES.keys():
		if not audio.has(key):
			continue
		var idx: int = AudioServer.get_bus_index(BUS_NAMES[key])
		if idx < 0:
			continue
		var v: float = clampf(float(audio[key]), 0.0, 1.0)
		_set_bus(idx, v)
		_applied[key] = v


func get_applied_master() -> float:
	return _applied_master


## 적용한 음량(0~1) — 키 master·music·sfx·voice. 없으면 -1
func get_applied_volume(key: String) -> float:
	return float(_applied.get(key, -1.0))


## 저장 전 미리 듣기(설정 화면 손잡이 — key = "master"·"music"·"sfx"·"voice", 0~1)
func preview_volume(key: StringName, value: float) -> void:
	_preview[String(key)] = clampf(value, 0.0, 1.0)
	apply_volumes(_merged())


## 효과음 하나. ref = Core 소리 키(core.sfx.*) 또는 res:// 경로. 성공 = 재생 시작 true, 해석 실패 = false + WARN(참조마다 한 번)
func play_sfx(ref: StringName) -> bool:
	return _play(ref, 1.0)


## 효과음 표의 재생 음량(dB) — 표에 없으면 0
static func sfx_volume_db(ref: StringName) -> float:
	return float((SFX_TABLE.get(ref, {}) as Dictionary).get("volume_db", 0.0))


## 효과음 표의 시작 위치(s) — 표에 없으면 0
static func sfx_start_sec(ref: StringName) -> float:
	return float((SFX_TABLE.get(ref, {}) as Dictionary).get("start_sec", 0.0))


## 이 소리를 지금 곡의 조로 옮기는 배율(가락 없는 소리 · 모르는 곡 = 1)
static func tuned_pitch(ref: StringName, music: StringName) -> float:
	return pow(2.0, float(MUSIC_KEY_SHIFT.get(music, 0)) / 12.0) if TUNED_SFX.has(ref) else 1.0


## 버튼·뒤로·토스트 소리(kind = &"tap" | &"back" | &"toast"). 모르는 kind = tap
func play_ui(kind: StringName) -> void:
	play_sfx(UI_SOUNDS.get(kind, UI_SOUNDS[&"tap"]) as StringName)


# ------------------------------------------------------------------ 보드 사건 → 소리(P6)

## 보드 사건 → 소리 키(UI_UX_SPEC §6.14 표 "보드 사건" 열 — 정적·결정적). 소리 없는 사건 = &"". tile_style = 그 월드 theme.tile_style(발소리 고르기).
## goal_progress는 satisfied가 참이면 goal(“참으로 바뀐 때만”은 재생 쪽 — play_for_events·보드 표현기 연결 — 이 실행 세대 기록으로 거른다)
static func sfx_for_event(event: SimulationEvent, tile_style: StringName) -> StringName:
	if event == null or not EVENT_RULES.has(event.type):
		return &""
	var rule: StringName = EVENT_RULES[event.type]
	if not String(rule).begins_with("@"):
		return rule
	var d: Dictionary = event.data
	match rule:
		&"@foot":
			return foot_key_for_style(tile_style)
		&"@fell":
			return FELL_SFX.get(String(d.get("hazard", "fall")), FELL_SFX["fall"]) as StringName
		&"@collected":
			return COLLECT_SFX.get(String(d.get("entity_type", "")), COLLECT_DEFAULT) as StringName
		&"@state":
			var kind: String = String(d.get("entity_type", ""))
			if kind == "timed_platform":
				return CLOUD_PUFF if String(d.get("cause", "")) == "tick" else &""
			var by_state: Dictionary = STATE_SFX.get(kind, {}) as Dictionary
			if by_state.has("*"):
				return by_state["*"] as StringName
			return by_state.get(String(d.get("to_state", "")), &"") as StringName
		&"@nothing":
			return LOCKED_SFX if String(d.get("reason", "")) == "needs_key" else NOTHING_SFX
		&"@npc":
			return NPC_VOICE
		&"@goal":
			return GOAL_SFX if bool(d.get("satisfied", false)) else &""
	return &""


## theme.tile_style → 발소리 키(모르는 값·빈 값 = foot_grass)
static func foot_key_for_style(tile_style: StringName) -> StringName:
	return FOOT_BY_STYLE.get(tile_style, FOOT_DEFAULT) as StringName


## 지금 월드(GameManager.get_current_world_id)의 theme.tile_style — 월드가 없으면 &""
func current_tile_style() -> StringName:
	var w: WorldDefinition = _current_world_definition()
	if w == null:
		return &""
	return StringName(String(w.theme.get("tile_style", "")))


## 지금 월드의 발소리 키(탐험 ExploreSfx·퍼즐 보드가 같은 것을 쓴다)
func current_foot_key() -> StringName:
	return foot_key_for_style(current_tile_style())


## 사건 열 하나(한 명령)를 바로 낸다: 사건마다 sfx_for_event → 소리. 같은 키는 한 번(규칙 ②). npc_spoke = play_npc_voice.
## goal은 이번 세대에서 그 목표가 참으로 바뀔 때만. 보드 표현기를 거치는 길(_on_board_command)은 같은 판단에 시각만 맞춘다.
func play_for_events(events: Array[SimulationEvent]) -> void:
	for cue: Dictionary in _cues_for(events, current_tile_style(), {}):
		_play_cue(cue)


## 명령 하나의 사건 열 → 낼 소리 목록 [{key, pitch, at}](at = 1배속 초 — plan의 그 사건 시작, 없으면 0). 같은 키는 처음 것 하나
func _cues_for(events: Array[SimulationEvent], tile_style: StringName, at_by_seq: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var seen: Dictionary = {}
	for e: SimulationEvent in events:
		if e == null:
			continue
		var key: StringName = sfx_for_event(e, tile_style)
		if e.type == SimulationEventTypes.GOAL_PROGRESS:
			var idx: int = int(e.data.get("goal_index", 0))
			var now: bool = bool(e.data.get("satisfied", false))
			var before: bool = bool(_goal_satisfied.get(idx, false))
			_goal_satisfied[idx] = now
			if before or not now:
				key = &""
		if key == &"" or seen.has(key):
			continue
		seen[key] = true
		var pitch: float = 1.0
		if key == NPC_VOICE:
			pitch = npc_voice_pitch(_npc_id_for(String(e.data.get("entity_id", ""))))
		out.append({"key": key, "pitch": pitch, "at": float(at_by_seq.get(e.seq, 0.0))})
	return out


func _play_cue(cue: Dictionary) -> void:
	var key: StringName = cue["key"]
	_play(key, float(cue["pitch"]))
	_board_ring_end_ms = maxi(_board_ring_end_ms, Time.get_ticks_msec() + int(_ring_sec(key) * 1000.0))


# ------------------------------------------------------------------ 실행 결과 소리(BUG-0111)

## 결과 소리 키: 성공 = 별 수별(1~3 밖이면 가까운 쪽), 실패 = fail
static func result_key(success: bool, stars: int) -> StringName:
	return SUCCESS_SFX[clampi(stars, 1, SUCCESS_SFX.size()) - 1] if success else FAIL_SFX


## 실행 하나의 결과 소리(머리 주석) — 부르는 쪽(퍼즐 화면)이 실행마다 한 번만 부른다. 앞 보드 소리가 남아 있으면 대기열에 넣어 그 뒤에
func play_result(success: bool, stars: int, presenter: BoardPresenter) -> void:
	var cue: Dictionary = {"key": result_key(success, stars), "pitch": 1.0}
	var wait: float = minf(_board_ring_left(presenter), RESULT_WAIT_MAX_SEC)
	if wait <= 0.01 or not is_inside_tree() or not is_instance_valid(presenter):
		_play_cue(cue)
		return
	_cue_queue.append({"left": wait, "cue": cue, "gen": _board_gen, "presenter": presenter, "sync": presenter.sync_calls})
	set_process(true)


## 보드 소리가 잦아들 때까지 남은 시간(s): 이미 나는 것 + 아직 대기 중인 그 보드의 것(마지막 박자의 목표 소리는 결과와 같은 프레임에 아직 대기열에 있다)
func _board_ring_left(presenter: BoardPresenter) -> float:
	var left: float = float(_board_ring_end_ms - Time.get_ticks_msec()) / 1000.0
	for item: Dictionary in _cue_queue:
		if is_instance_valid(item["presenter"]) and item["presenter"] == presenter:
			left = maxf(left, float(item["left"]) + _ring_sec((item["cue"] as Dictionary)["key"] as StringName))
	return maxf(0.0, left)


## 그 소리가 크게 들리는 길이(s) — 파일 길이 − 시작 위치 − 끝부분. 무작위 묶음(발소리)은 길이 0 = 기다리지 않음
func _ring_sec(key: StringName) -> float:
	var stream: AudioStream = _stream_for(String(key))
	return maxf(0.0, stream.get_length() - sfx_start_sec(key) - float(RESULT_TAIL_SEC.get(key, 0.0))) if stream != null else 0.0


# ------------------------------------------------------------------ NPC 옹알이(P6)

## NPC 말풍선 옹알이 — core.sfx.npc_voice를 그 NPC 음높이로(GAME_DESIGN §10.2 — 키에 NPC 이름을 쓰지 않는다)
func play_npc_voice(npc_id: StringName) -> void:
	_play(NPC_VOICE, npc_voice_pitch(npc_id))


## npc_id → 음높이 배율 NPC_PITCH_MIN~MAX(같은 id = 늘 같은 값). FNV-1a 32비트(UTF-8 바이트) — 엔진 판의 String.hash()에 기대지 않는다
static func npc_voice_pitch(npc_id: StringName) -> float:
	var h: int = 2166136261
	for b: int in String(npc_id).to_utf8_buffer():
		h = ((h ^ b) * 16777619) & 0xFFFFFFFF
	return NPC_PITCH_MIN + (NPC_PITCH_MAX - NPC_PITCH_MIN) * float(h % 1001) / 1000.0


# ------------------------------------------------------------------ 음악(P6)

## 곡 고르기(GAME_DESIGN §10.3): 끝 화면 = core.music.ending · MAIN_MENU·WORLD_MAP = core.music.title · HUB·PUZZLE·RESULT = 그 월드 theme.music
## (빈 값 = 멈춤 — N-S-09) · BOOT = 멈춤. 판단만 하는 정적 함수(시험이 표로 본다)
static func music_for(flow: GameState.Flow, world_music: StringName, ending: bool) -> StringName:
	if ending:
		return MUSIC_ENDING
	match flow:
		GameState.Flow.MAIN_MENU, GameState.Flow.WORLD_MAP, GameState.Flow.STUDIO:
			return MUSIC_TITLE
		GameState.Flow.HUB, GameState.Flow.PUZZLE, GameState.Flow.RESULT:
			return world_music
	return &""


## 곡 틀기 — 같은 참조면 다시 시작하지 않는다. 빈 참조 = stop_music. 풀 수 없으면 WARN 한 번 + 멈춤. fade_sec 0 = 바로
func play_music(ref: StringName, fade_sec: float = MUSIC_FADE_SEC) -> void:
	if ref == &"":
		stop_music(fade_sec)
		return
	_ensure_music_players()
	if ref == _music_ref:
		return
	var stream: AudioStream = _music_stream(String(ref))
	if stream == null:
		stop_music(fade_sec)
		return
	_settle_fade()
	var old: int = _music_active
	var nxt: int = 1 - old
	var player: AudioStreamPlayer = _music[nxt]
	player.stop()
	player.stream = stream
	_music_track_db[nxt] = music_volume_db(ref)
	_music_gain[nxt] = 0.0 if fade_sec > 0.0 and is_inside_tree() else 1.0
	_apply_music_volume(nxt)
	if _output:
		player.play()
		_music_held[nxt] = player.get_stream_playback()
	_music_active = nxt
	_music_ref = ref
	_set_run_state(RUN_EDITING if _flow == GameState.Flow.PUZZLE else RUN_NONE, 0.0)   # 곡이 바뀌면 소리 결을 그 흐름에 맞춰 바로
	_crossfade(old, nxt, fade_sec)
	music_changed.emit(ref)


## 음악 멈춤(페이드 뒤 플레이어 정지). 이미 멈췄으면 아무것도 하지 않는다
func stop_music(fade_sec: float = MUSIC_FADE_SEC) -> void:
	_ensure_music_players()
	if _music_ref == &"" and not _music[0].playing and not _music[1].playing:
		return
	_settle_fade()
	_music_ref = &""
	_crossfade(_music_active, -1, fade_sec)
	music_changed.emit(&"")


## 곡 표의 재생 음량(dB) — 표에 없으면 0
static func music_volume_db(ref: StringName) -> float:
	return float((MUSIC_TABLE.get(ref, {}) as Dictionary).get("volume_db", 0.0))


## (P6-I0 CR-SN-4) 끝낼 때: 음악·효과음·보드 소리 대기열을 **바로** 모두 멈추고 쥔 재생 객체를 놓는다(페이드 없음). 앱(App._quit)이 이것을
## 부른 뒤 몇 프레임(≥ 100 ms) 기다려 끝낸다 — 재생 중(또는 멈춘 지 ~50 ms 안)에 프로세스가 끝나면 엔진이 재생 객체를 풀지 못해 종료 경고가 남는다(N-SN-16).
## 곡 참조도 비운다(music_changed("")) — 다시 부르기 전에는 아무것도 틀지 않는다
func stop_all_sound() -> void:
	_ensure_pool()
	_ensure_music_players()
	_fading = false
	_fade_from = -1
	_fade_to = -1
	_cue_queue.clear()
	var had_music: bool = _music_ref != &""
	_music_ref = &""
	for p: AudioStreamPlayer in _pool + _music:
		p.stop()
	for i: int in range(_pool_held.size()):
		_pool_held[i] = null
	for i: int in range(_music_held.size()):
		_music_held[i] = null
	if had_music:
		music_changed.emit(&"")


## 지금 소리가 나는 플레이어가 있나(효과음 풀 · 음악 — 시험·진단)
func is_any_playing() -> bool:
	for p: AudioStreamPlayer in _pool + _music:
		if p.playing:
			return true
	return false


## 실제 재생 여부(시험 전용 — 머리 주석 _output). 끄면 지금 소리를 모두 멈춘다
func set_output_enabled_for_test(on: bool) -> void:
	_output = on
	if not on:
		for p: AudioStreamPlayer in _pool + _music:
			p.stop()


func is_output_enabled() -> bool:
	return _output


## 지금 고른 곡 참조(멈춤 = &"")
func get_music_ref() -> StringName:
	return _music_ref


## 지금 곡을 트는 플레이어(시험·진단)
func get_music_player() -> AudioStreamPlayer:
	_ensure_music_players()
	return _music[_music_active]


## 흐름·끝 화면으로 곡을 다시 고른다(state_changed·끝 화면 들어옴/나감이 부른다). 지금 월드 = GameManager.get_current_world_id
func refresh_music(fade_sec: float = MUSIC_FADE_SEC) -> void:
	play_music(music_for(_studio_flow(_flow), _world_music(_current_world_id()), _ending_open > 0), fade_sec)


## 실행 중 소리 결(GAME_DESIGN §10.3 · Q-PB-3): true = 실행 중(필터 풀림 · 0 dB) · false = 편집 중(저역 통과 RUN_FILTER_HZ · RUN_EDIT_DB).
## 퍼즐 밖에서는 필터 없음(set_run_intensity를 부르지 않고 흐름·곡이 바뀌면 풀린다)
func set_run_intensity(running: bool) -> void:
	_set_run_state(RUN_RUNNING if running else RUN_EDITING, RUN_FILTER_SEC)


## RUN_NONE · RUN_EDITING · RUN_RUNNING
func get_run_state() -> int:
	return _run_state


## Music 버스 저역 통과 차단 주파수(지금 값 — 풀림 = FILTER_OPEN_HZ) · 음악 음량 더하기(dB) — 시험·진단
func get_music_cutoff_hz() -> float:
	return _cutoff_hz


func get_music_run_db() -> float:
	return _run_db


## Music 버스의 저역 통과 효과(없으면 null) — 시험·진단
func get_music_filter() -> AudioEffectLowPassFilter:
	var bus: int = AudioServer.get_bus_index(BUS_NAMES["music"])
	if bus < 0:
		return null
	for i: int in range(AudioServer.get_bus_effect_count(bus)):
		var fx := AudioServer.get_bus_effect(bus, i) as AudioEffectLowPassFilter
		if fx != null:
			return fx
	return null


## Music 버스 저역 통과 효과가 켜져 있나
func is_music_filter_enabled() -> bool:
	var bus: int = AudioServer.get_bus_index(BUS_NAMES["music"])
	var idx: int = _filter_index()
	return bus >= 0 and idx >= 0 and AudioServer.is_bus_effect_enabled(bus, idx)


# ------------------------------------------------------------------ 창 포커스(P6 규칙 ③ · SP-5)

## 창이 뒤로 가면 모든 소리 0(Master 음소거) + 읽어 주기 멈춤. false = 설정 음량대로 되돌림
func set_focus_muted(muted: bool) -> void:
	_focus_muted = muted
	AudioServer.set_bus_mute(MASTER_BUS, muted or _applied_master <= 0.0)
	if muted and _services != null and _services.speech != null:
		_services.speech.stop()


func is_focus_muted() -> bool:
	return _focus_muted


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if _mute_when_unfocused():
			set_focus_muted(true)
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		if _focus_muted:
			set_focus_muted(false)


func _ready() -> void:
	set_process(_fading or _run_moving or not _cue_queue.is_empty())


## 페이드·소리 결 전환·보드 소리 대기열만 진행(할 일이 없으면 _process를 끈다). 음악 페이드·소리 결은 트리 일시정지에도 진행
## (이 노드 = ALWAYS), 보드 소리는 트리가 일시정지면 멈춘다(표현과 함께). Tween·SceneTreeTimer를 쓰지 않는다(N-SN-17)
func _process(delta: float) -> void:
	if _fading:
		_advance_fade(delta)
	if _run_moving:
		_advance_run(delta)
	if not _cue_queue.is_empty() and not get_tree().paused:
		_advance_cues(delta)
	if not _fading and not _run_moving and _cue_queue.is_empty():
		set_process(false)


func get_play_log() -> Array[StringName]:
	return _play_log.duplicate()


func played_count(ref: StringName) -> int:
	return int(_counts.get(String(ref), 0))


func clear_play_log() -> void:
	_play_log.clear()
	_counts.clear()


func get_pool_size() -> int:
	return _pool.size()


# ------------------------------------------------------------------------------------------------
func _play(ref: StringName, pitch: float) -> bool:
	var stream: AudioStream = _stream_for(String(ref))
	if stream == null:
		return false
	_ensure_pool()
	var slot: int = _free_slot()
	var player: AudioStreamPlayer = _pool[slot]
	player.stop()
	player.stream = stream
	player.volume_db = sfx_volume_db(ref)
	player.pitch_scale = pitch * tuned_pitch(ref, _music_ref)
	if _output:
		player.play(sfx_start_sec(ref))
		_pool_held[slot] = player.get_stream_playback()
	_started_msec[slot] = Time.get_ticks_msec()
	_record(ref)
	sfx_played.emit(ref)
	return true


func _stream_for(ref: String) -> AudioStream:
	if _streams.has(ref):
		return _streams[ref] as AudioStream
	var stream: AudioStream = null
	var path: String = ref
	if _services != null and _services.assets != null:
		if AssetKeyTable.is_asset_key(ref):
			path = _services.assets.resolve(ref, "")
		if path.begins_with("res://"):
			stream = _services.assets.load_now(path, AssetLoaderPort.SCOPE_CORE) as AudioStream
	if stream == null:
		_warn_once(ref)
		return null
	_streams[ref] = stream
	return stream


## 음악 참조 → 스트림. core.music.* = core 범위(공용 — 월드를 오가도 다시 읽지 않는다), 모듈 상대 참조 = 그 월드 범위(지금 월드 root로 해석).
## 효과음 캐시에 넣지 않는다(곡은 지금 것만 플레이어가 쥔다)
func _music_stream(ref: String) -> AudioStream:
	var stream: AudioStream = null
	if _services != null and _services.assets != null:
		if AssetKeyTable.is_asset_key(ref):
			var path: String = _services.assets.resolve(ref, "")
			if path.begins_with("res://"):
				stream = _services.assets.load_now(path, AssetLoaderPort.SCOPE_CORE) as AudioStream
		else:
			var reg: RegisteredWorld = _current_registered_world()
			if reg != null:
				var mpath: String = _services.assets.resolve(ref, reg.root)
				if not mpath.is_empty():
					stream = _services.assets.load_now(mpath, AssetLoaderPort.world_scope(reg.module_id)) as AudioStream
	if stream == null:
		_warn_once(ref)
	return stream


func _warn_once(ref: String) -> void:
	if _warned.has(ref):
		return
	_warned[ref] = true
	if _services != null and _services.logger != null:
		_services.logger.warn(&"scene", "sound reference could not be played — continuing without it",
				{"code": "sfx_unresolved", "ref": ref})


func _free_slot() -> int:
	var oldest: int = 0
	var oldest_ms: int = 9223372036854775807
	for i: int in range(_pool.size()):
		if not _pool[i].playing:
			return i
		var t: int = int(_started_msec.get(i, 0))
		if t < oldest_ms:
			oldest_ms = t
			oldest = i
	return oldest


func _ensure_pool() -> void:
	if not _pool.is_empty():
		return
	var bus: StringName = BUS_NAMES["sfx"] if AudioServer.get_bus_index(BUS_NAMES["sfx"]) >= 0 else &"Master"
	for i: int in range(SFX_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "Sfx%d" % i
		p.bus = bus
		add_child(p)
		_pool.append(p)
		_pool_held.append(null)


func _ensure_music_players() -> void:
	if not _music.is_empty():
		return
	var bus: StringName = BUS_NAMES["music"] if AudioServer.get_bus_index(BUS_NAMES["music"]) >= 0 else &"Master"
	for i: int in range(MUSIC_PLAYER_NAMES.size()):
		var p := AudioStreamPlayer.new()
		p.name = MUSIC_PLAYER_NAMES[i]
		p.bus = bus
		p.volume_db = MUSIC_SILENT_DB
		p.finished.connect(_on_music_finished.bind(i))
		add_child(p)
		_music.append(p)
		_music_held.append(null)


## Music·Sfx·Voice 버스가 없으면 만든다(실행 중 — AudioServer는 앱 하나에 하나라 이름으로 찾아 두 번 만들지 않는다)
func _ensure_buses() -> void:
	for key: String in BUS_NAMES.keys():
		var bus_name: StringName = BUS_NAMES[key]
		if AudioServer.get_bus_index(bus_name) >= 0:
			continue
		AudioServer.add_bus()
		var idx: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, &"Master")


func _set_bus(idx: int, value: float) -> void:
	AudioServer.set_bus_mute(idx, value <= 0.0 or (idx == MASTER_BUS and _focus_muted))
	if value > 0.0:
		AudioServer.set_bus_volume_db(idx, linear_to_db(value))


func _record(ref: StringName) -> void:
	_play_log.append(ref)
	if _play_log.size() > PLAY_LOG_MAX:
		_play_log.remove_at(0)
	_counts[String(ref)] = int(_counts.get(String(ref), 0)) + 1


# --- 음악 내부 ---

## from 플레이어를 줄이고(멈춤) to 플레이어를 키운다(to = -1이면 줄이기만). sec 0(또는 트리 밖) = 바로. 진행은 _process
func _crossfade(from: int, to: int, sec: float) -> void:
	_fade_from = from
	_fade_to = to
	if sec <= 0.0 or not is_inside_tree():
		_end_fade()
		return
	_fade_sec = sec
	_fade_t = 0.0
	_fade_g0 = [_music_gain[0], _music_gain[1]]
	_fading = true
	set_process(true)


## 진행 중 페이드를 그 끝 상태로 바로(새 곡을 고르기 전에 — 플레이어 둘만 돌려 쓴다)
func _settle_fade() -> void:
	if _fading:
		_end_fade()


func _advance_fade(delta: float) -> void:
	_fade_t += delta
	var k: float = clampf(_fade_t / maxf(_fade_sec, 0.001), 0.0, 1.0)
	if k >= 1.0:
		_end_fade()
		return
	if _fade_from >= 0 and _fade_from != _fade_to:
		_music_gain[_fade_from] = lerpf(_fade_g0[_fade_from], 0.0, k)
		_apply_music_volume(_fade_from)
	if _fade_to >= 0:
		_music_gain[_fade_to] = lerpf(_fade_g0[_fade_to], 1.0, k)
		_apply_music_volume(_fade_to)


func _end_fade() -> void:
	_fading = false
	if _fade_from >= 0 and _fade_from != _fade_to:
		_music_gain[_fade_from] = 0.0
		_apply_music_volume(_fade_from)
		if _fade_from != _music_active or _music_ref == &"":
			_music[_fade_from].stop()
	if _fade_to >= 0:
		_music_gain[_fade_to] = 1.0
		_apply_music_volume(_fade_to)
	if _fade_to < 0 and _music_ref == &"":
		for p: AudioStreamPlayer in _music:
			p.stop()
	_fade_from = -1
	_fade_to = -1


func _apply_music_volume(index: int) -> void:
	var g: float = _music_gain[index]
	_music[index].volume_db = maxf(linear_to_db(maxf(g, MUSIC_SILENT_GAIN)) + _run_db + _music_track_db[index], MUSIC_SILENT_DB)


## 반복이 꺼진 곡 파일도 끊기지 않게: 지금 곡의 플레이어가 끝나면 다시 튼다
func _on_music_finished(index: int) -> void:
	if index == _music_active and _music_ref != &"":
		_music[index].play()
		_music_held[index] = _music[index].get_stream_playback()


func _world_music(world_id: StringName) -> StringName:
	var reg: RegisteredWorld = _registered(world_id)
	if reg == null or reg.world == null:
		return &""
	return StringName(reg.world.music)


func _current_world_id() -> StringName:
	if _services == null or _services.game == null:
		return &""
	return _services.game.get_current_world_id()


func _registered(world_id: StringName) -> RegisteredWorld:
	if world_id == &"" or _services == null or _services.worlds == null or not _services.worlds.has_world(world_id):
		return null
	return _services.worlds.get_world(world_id)


func _current_registered_world() -> RegisteredWorld:
	return _registered(_current_world_id())


func _current_world_definition() -> WorldDefinition:
	var reg: RegisteredWorld = _current_registered_world()
	return reg.world if reg != null else null


func _on_flow_changed(_previous: GameState.Flow, current: GameState.Flow) -> void:
	_flow = current
	refresh_music()
	if current == GameState.Flow.PUZZLE:
		if _run_state == RUN_NONE:
			_set_run_state(RUN_EDITING, RUN_FILTER_SEC)
	else:
		_set_run_state(RUN_NONE, RUN_FILTER_SEC)


## 전환이 시작될 때(구름 닦기 동안) 곡을 미리 바꾼다 — 끝난 뒤 state_changed가 같은 곡이면 그대로 둔다. 시험 씬·오류 화면은 건드리지 않는다
func _on_route_requested(route: Route) -> void:
	if route == null:
		return
	var flow: GameState.Flow = GameState.Flow.BOOT
	match route.kind:
		Route.Kind.MAIN_MENU:
			flow = GameState.Flow.MAIN_MENU
		Route.Kind.WORLD_MAP:
			flow = GameState.Flow.WORLD_MAP
		Route.Kind.HUB:
			flow = GameState.Flow.HUB
		Route.Kind.STUDIO:
			flow = GameState.Flow.STUDIO
		Route.Kind.PUZZLE:
			flow = GameState.Flow.PUZZLE
		_:
			return
	var world: StringName = route.world_id if route.world_id != &"" else _current_world_id()
	play_music(music_for(_studio_flow(flow), _world_music(world), _ending_open > 0))


## (0.4.0) 스튜디오 스테이지의 퍼즐은 섬이 없다 → 스튜디오와 같은 곡이 이어진다
func _studio_flow(flow: GameState.Flow) -> GameState.Flow:
	var play: bool = _services != null and _services.game != null and _services.game.is_studio_play()
	return GameState.Flow.STUDIO if play and (flow == GameState.Flow.PUZZLE or flow == GameState.Flow.RESULT) else flow


# --- 실행 중 소리 결 내부 ---

func _set_run_state(state: int, sec: float) -> void:
	if state == _run_state and not _run_moving:
		return
	_run_state = state
	var target_hz: float = RUN_FILTER_HZ if state == RUN_EDITING else FILTER_OPEN_HZ
	var target_db: float = RUN_EDIT_DB if state == RUN_EDITING else 0.0
	if state == RUN_EDITING:
		_enable_filter(true)
	_run_hz0 = _cutoff_hz
	_run_hz1 = target_hz
	_run_db0 = _run_db
	_run_db1 = target_db
	if sec <= 0.0 or not is_inside_tree():
		_run_moving = false
		_set_run_mix(1.0, _run_hz0, _run_hz1, _run_db0, _run_db1)
		_after_run_change()
		return
	_run_sec = sec
	_run_t = 0.0
	_run_moving = true
	set_process(true)


func _advance_run(delta: float) -> void:
	_run_t += delta
	var k: float = clampf(_run_t / maxf(_run_sec, 0.001), 0.0, 1.0)
	_set_run_mix(k, _run_hz0, _run_hz1, _run_db0, _run_db1)
	if k >= 1.0:
		_run_moving = false
		_after_run_change()


## t 0~1: 차단 주파수는 음정으로 고르게(로그), 음량은 dB로 고르게
func _set_run_mix(t: float, hz0: float, hz1: float, db0: float, db1: float) -> void:
	_cutoff_hz = exp(lerpf(log(maxf(hz0, 1.0)), log(maxf(hz1, 1.0)), t))
	_run_db = lerpf(db0, db1, t)
	var fx: AudioEffectLowPassFilter = get_music_filter()
	if fx != null:
		fx.cutoff_hz = _cutoff_hz
	for i: int in range(_music.size()):
		_apply_music_volume(i)


func _after_run_change() -> void:
	if _run_state != RUN_EDITING:
		_enable_filter(false)


func _filter_index() -> int:
	var bus: int = AudioServer.get_bus_index(BUS_NAMES["music"])
	if bus < 0:
		return -1
	for i: int in range(AudioServer.get_bus_effect_count(bus)):
		if AudioServer.get_bus_effect(bus, i) is AudioEffectLowPassFilter:
			return i
	return -1


## Music 버스 저역 통과 효과 켜기·끄기(없으면 켤 때 하나 더한다 — 이름으로 찾지 않고 종류로 하나만)
func _enable_filter(on: bool) -> void:
	var bus: int = AudioServer.get_bus_index(BUS_NAMES["music"])
	if bus < 0:
		return
	var idx: int = _filter_index()
	if idx < 0:
		if not on:
			return
		var fx := AudioEffectLowPassFilter.new()
		fx.cutoff_hz = _cutoff_hz
		AudioServer.add_bus_effect(bus, fx)
		idx = AudioServer.get_bus_effect_count(bus) - 1
	AudioServer.set_bus_effect_enabled(bus, idx, on)


# --- 트리에 들어오는 것(버튼·보드 표현기·대화 상자·끝 화면) ---

## 셸 수명 동안 한 번: 지금 셸(부모 — Main) 아래 있는 것 + 앞으로 트리에 들어오는 것(메서드 Callable — 그 노드가 해제되면
## 엔진이 끊는다). 트리 뿌리는 보지 않는다(R-3 — /root 접근은 presentation/app만). 부팅 때 setup은 화면보다 먼저라 대부분 node_added로 잡힌다.
func _hook_buttons() -> void:
	if _buttons_hooked or not is_inside_tree():
		return
	_buttons_hooked = true
	get_tree().node_added.connect(_on_node_added)
	if get_parent() != null:
		_hook_existing(get_parent())


func _hook_existing(n: Node) -> void:
	_on_node_added(n)
	for c: Node in n.get_children():
		_hook_existing(c)


func _on_node_added(n: Node) -> void:
	var b := n as BaseButton
	if b != null:
		if not b.pressed.is_connected(_on_button_pressed):
			b.pressed.connect(_on_button_pressed)
		return
	if _hooked_ids.has(n.get_instance_id()):
		return
	var presenter := n as BoardPresenter
	if presenter != null:
		_hooked_ids[n.get_instance_id()] = true
		presenter.command_started.connect(_on_board_command.bind(presenter))
		return
	var dialogue := n as DialogueBox
	if dialogue != null:
		_hooked_ids[n.get_instance_id()] = true
		dialogue.line_started.connect(_on_dialogue_line.bind(dialogue))
		return
	var ending := n as EndingScreen
	if ending != null:
		_hooked_ids[n.get_instance_id()] = true
		ending.tree_exiting.connect(_on_ending_exiting.bind(ending), CONNECT_ONE_SHOT)
		_ending_open += 1
		refresh_music()


func _on_button_pressed() -> void:
	play_ui(&"tap")


## 보드 표현기가 명령 하나를 그리기 시작했다 → 사건마다 소리를 plan 시각(÷ 속도)에 맞춰 낸다. 새 실행 세대이거나 **다른 보드**면 목표 기록을 비운다
## (BUG-0130 — 전에는 번호만 봐서, 스테이지마다 한 번에 푼 아이는 둘째 스테이지부터 목표 팡파르를 못 들었다)
func _on_board_command(events: Array[SimulationEvent], generation: int, _command_seq: int, presenter: BoardPresenter) -> void:
	var board_id: int = presenter.get_instance_id() if is_instance_valid(presenter) else 0
	if generation != _board_gen or board_id != _board_id:
		_board_gen = generation
		_board_id = board_id
		_goal_satisfied.clear()
	var plan: Dictionary = BoardPresenter.plan(events)
	var at_by_seq: Dictionary = {}    # 사건 seq → 그 사건 첫 단계 시작(1배속 s)
	var end_by_seq: Dictionary = {}   # 사건 seq → 그 사건 단계가 끝나는 때
	for st: Dictionary in (plan.get("steps", []) as Array):
		var ev: SimulationEvent = st.get("event", null) as SimulationEvent
		if ev == null:
			continue
		if not at_by_seq.has(ev.seq):
			at_by_seq[ev.seq] = float(st["t"])
		end_by_seq[ev.seq] = maxf(float(end_by_seq.get(ev.seq, 0.0)), float(st["t"]) + float(st["d"]))
	var last_end: float = 0.0
	for e: SimulationEvent in events:   # 단계가 없는 사건(목표 진행 등) = 앞 단계가 끝나는 때(목표 칸에 닿는 순간)
		if e == null:
			continue
		if end_by_seq.has(e.seq):
			last_end = maxf(last_end, float(end_by_seq[e.seq]))
		else:
			at_by_seq[e.seq] = last_end
	var speed: float = maxf(presenter.get_speed(), 0.01) if is_instance_valid(presenter) else 1.0
	for cue: Dictionary in _cues_for(events, current_tile_style(), at_by_seq):
		var delay: float = float(cue["at"]) / speed
		if delay <= 0.01 or not is_inside_tree() or not is_instance_valid(presenter):
			_play_cue(cue)
		else:
			_cue_queue.append({"left": delay, "cue": cue, "gen": generation, "presenter": presenter, "sync": presenter.sync_calls})
			set_process(true)


## 대기 중인 보드 소리를 delta만큼 당긴다(트리가 일시정지면 _process가 부르지 않는다 — 표현과 함께 멈춤).
## (P6-F2 BUG-0070) 보드(퍼즐 장면)가 이미 해제됐으면 그 소리는 **캐스트하기 전에** 조용히 버린다 — 해제된 객체를 `as`로 바꾸면 SCRIPT ERROR
func _advance_cues(delta: float) -> void:
	var due: Array[Dictionary] = []
	var keep: Array[Dictionary] = []
	for item: Dictionary in _cue_queue:
		if not is_instance_valid(item.get("presenter")):
			continue
		item["left"] = float(item["left"]) - delta
		if float(item["left"]) <= 0.0:
			due.append(item)
		else:
			keep.append(item)
	_cue_queue = keep
	for item2: Dictionary in due:
		_on_board_cue_due(item2["cue"] as Dictionary, int(item2["gen"]), item2["presenter"] as Object, int(item2["sync"]))


func _on_board_cue_due(cue: Dictionary, generation: int, presenter_obj: Object, sync_at: int) -> void:
	# 표현이 취소됐으면 그 명령의 남은 소리는 내지 않는다: 멈춤·처음 자리로·표현 시간 초과는 모두 세대 +1·cancel_upto·sync_to(ExecutionController §6.3)
	# → 새 세대가 시작됐거나 보드가 즉시 배치됐다(sync_calls가 늘었다). 명령이 제 시간에 끝난 경우(마지막 박자의 목표 소리)는 그대로 낸다
	if generation != _board_gen or not is_instance_valid(presenter_obj):
		return
	var presenter := presenter_obj as BoardPresenter
	if presenter == null or presenter.sync_calls != sync_at:
		return
	_play_cue(cue)


func _on_dialogue_line(_index: int, _line_key: String, dialogue: DialogueBox) -> void:
	if is_instance_valid(dialogue):
		play_npc_voice(dialogue.get_npc_id())


func _on_ending_exiting(ending: EndingScreen) -> void:
	_hooked_ids.erase(ending.get_instance_id())
	_ending_open = maxi(_ending_open - 1, 0)
	if is_inside_tree():
		refresh_music()


## 보드 엔티티 id → npc_id(지금 스테이지 원본 entities[].params.npc_id — 스테이지마다 한 번 읽어 둔다). 없으면 엔티티 id 그대로
func _npc_id_for(entity_id: String) -> StringName:
	if _services == null or _services.stage_manager == null:
		return StringName(entity_id)
	var session: StageSession = _services.stage_manager.get_session()
	if session == null or session.stage == null:
		return StringName(entity_id)
	if session.stage.stage_id != _npc_stage:
		_npc_stage = session.stage.stage_id
		_npc_ids.clear()
		var src: Dictionary = session.stage.to_dict()
		for item: Variant in (src.get("entities", []) as Array):
			if typeof(item) != TYPE_DICTIONARY:
				continue
			var ent: Dictionary = item
			var raw: Variant = ent.get("params", null)
			var params: Dictionary = raw if typeof(raw) == TYPE_DICTIONARY else {}
			if String(ent.get("type", "")) == "npc" and params.has("npc_id"):
				_npc_ids[String(ent.get("id", ""))] = StringName(String(params["npc_id"]))
	return _npc_ids.get(entity_id, StringName(entity_id)) as StringName


func _exit_tree() -> void:
	if _buttons_hooked and get_tree() != null and get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.disconnect(_on_node_added)
	_buttons_hooked = false


func _on_achievement_unlocked(_achievement_id: StringName) -> void:
	play_sfx(ACHIEVEMENT_SFX)


func _on_settings_changed(section: StringName) -> void:
	if section == &"audio":
		var saved: Dictionary = _audio_section()
		for k: Variant in _preview.keys():
			if saved.has(k) and is_equal_approx(float(saved[k]), float(_preview[k])):
				_preview.erase(k)
		apply_volumes(_merged())


func _merged() -> Dictionary:
	var out: Dictionary = _audio_section()
	for k: Variant in _preview.keys():
		out[k] = _preview[k]
	return out


func _audio_section() -> Dictionary:
	if _services == null or _services.settings == null:
		return {}
	var s: SettingsData = _services.settings.get_settings()
	var out: Dictionary = {}
	for k: String in ["master", "music", "sfx", "voice"]:
		out[k] = s.get_value("audio", k)
	return out


func _mute_when_unfocused() -> bool:
	if _services == null or _services.settings == null:
		return true
	return bool(_services.settings.get_settings().get_value("audio", "mute_when_unfocused"))
