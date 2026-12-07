"""W2~W4 서술 텍스트."""

W2P = "`move_forward` `move_backward` `turn_left` `turn_right` `jump` `interact` `repeat_times`"
W3P = W2P + " `repeat_forever` `repeat_until` `sense_goal` `if` `sense_blocked` `sense_item` `if_else`"
W4P = W3P + " `function_define` `function_call`"
W4V = W4P + " `variable_set` `variable_change` `value_number` `value_variable`"


def head(mod, title, rows, palette_rows, objectives, missions, hub, extra=""):
    t = "# %s (`%s`) · 개요 + 스테이지 스케치 v0.2\n\n" % (title, mod)
    t += "| 항목 | 내용 |\n|---|---|\n| 목적 | 월드의 주제·분위기·NPC·미션과 스테이지 약 10개의 개요·보드 스케치를 정한다(Phase 5에서 W1처럼 완전 명세) |\n| 상위 문서 | `docs/game-design/GAME_DESIGN.md` §2·§3·§5·§7 |\n| 관련 REQ | REQ-WORLD-001~003·%s·901~903, REQ-PLAY-014·015, REQ-BLOCK-024~026·041, REQ-SAFE-802 |\n| 상태 | Proposed · 2026-11-28 · B3 작성, 수정 라운드 1 반영(F2) |\n\n" % rows["reqs"]
    t += "## 1. 월드 개요\n\n| 항목 | 내용 |\n|---|---|\n"
    for k in ("주제 (원문 §6)", "학습 목표", "이야기", "분위기", "지형", "메커닉(BRIEF §5)", "NPC", "음악 분위기", "블록 범위", "스테이지"):
        t += "| %s | %s |\n" % (k, rows[k])
    t += "\n### 1.1 색 팔레트 (`theme.palette` + 보조색 — Compatibility 렌더러에서 Phase 2 재조정)\n\n| 이름 | 값 | 쓰는 곳 |\n|---|---|---|\n"
    for r in palette_rows:
        t += "| %s | `%s` | %s |\n" % r
    t += "\n## 2. 학습 목표 · NPC · 미션\n\n| objective_id | category | level | 제목(ko) | 원문 주제 | 스테이지 |\n|---|---|---|---|---|---|\n"
    for r in objectives:
        t += "| `%s.%s` | %s | %s | %s | %s | %s |\n" % ((mod,) + r)
    t += "\n| mission_id | NPC | 미션 제목 (ko / en) | stage_ids | 수락 대사(ko 초안) | 미션 보상 |\n|---|---|---|---|---|---|\n"
    for r in missions:
        t += "| `%s.%s` | %s | %s | %s | %s | %s |\n" % ((mod,) + r)
    t += "\n월드 해금·완료·보상: GAME_DESIGN §7.1·§7.4 표(해금 = W2: W1 s10 완료 · W3: W2 s09 완료 · W4: W3 s09 완료 — 도전·선택 종합 스테이지는 해금에 필요 없음, 완료 = 모든 스테이지, `world_complete` 코인 100·XP 150 + 월드 모자).\n"
    t += "\n## 3. 허브\n\n" + hub + "\n" + extra
    return t


def tail(mod, extra_rows="", history=""):
    return ("\n## 5. 미결정 · 변경 이력\n\n| ID | 내용 | 기본안 | 결정 |\n|---|---|---|---|\n" + extra_rows +
            "\n| 날짜 | 내용 |\n|---|---|\n| 2026-11-28 | v0.1 최초 작성(B3) — 스케치 점검은 CODING_ENGINE §8 규칙의 스크래치 시뮬레이터(Phase 0 임시) |\n"
            "| 2026-11-28 | v0.2 수정 라운드 1(F2): 도전이 아닌 스테이지 `max_blocks ≥ 의도 해답 + 2`(QD-7·R2-005, 못 지킨 곳은 사유), 새 블록 1개 원칙(2개면 사유), "
            "점검에 프로그램 검증·**앞 월드 전략** 추가(R2-023 — 시험한 것만 주장), 미점검 행 = Phase 5 검증 예정, 해금 문장(W2 = W1 s10). 시뮬레이터 v0.3(감지 `tick + 1`) |\n" + history)


# =====================================================================================
W2_ROWS = {
    "reqs": "007·008(a~d)·009(a~c)",
    "주제 (원문 §6)": "**반복문** — 반복 · 반복 횟수 · 중첩 반복 · 명령 최적화",
    "학습 목표": "똑같은 일을 `N번 반복`으로 줄인다 · 반복 횟수를 정확히 센다(넘치면 떨어진다) · 반복 안에 반복을 넣는다 · 목표를 이루면 멈추는 `계속 반복` · 정해진 블록 수 안에 해낸다",
    "이야기": "바람개비 발전기로 돌던 공장섬. 탱글이의 재채기에 공장의 **박자**가 엉켜 기계가 모두 멈췄다. 공장장 오토와 꼬마 로봇 도·레·미를 도와 생산 라인의 리듬을 되찾으면 숲섬으로 가는 바람길이 열린다",
    "분위기": "따뜻한 늦은 오후 햇살, 놋쇠·청록 기계, 둥근 리벳 금속판, 돌아가는 바람개비, 굴뚝 대신 비눗방울 같은 바람 구름. 시끄럽거나 위험한 공장이 아니라 **장난감 공방** 같은 느낌",
    "지형": "리벳 금속판 발판, 컨베이어 벨트, 장치(램프·조립 팔·충전기), 벽 = 기계 상자, 빈 곳 = 공장 비계 사이 하늘",
    "메커닉(BRIEF §5)": "tile: `ground` `void` `wall` `goal` / entity: `device` `conveyor` `switch` `door`(스위치형) `bridge` `gem` `coin`",
    "NPC": "**오토**(공장장·안내, 박자 맞춰 말함), **도·레·미**(같은 말을 돌림노래처럼 되풀이하는 꼬마 로봇 3대) — GAME_DESIGN §3.6",
    "음악 분위기": "실로폰·우드블록·째깍 소리의 장난스러운 기계 타악기, 100 BPM(추정), **4마디 반복 리프**(반복 주제와 같은 구조). 실행 중엔 리듬 레이어가 하나씩 더해진다",
    "블록 범위": "L1 + L2(`repeat_times`, `repeat_forever`). `repeat_until`은 조건 블록(L3)이 필요해 **W3에서 도입**(CODING_ENGINE BD-10, ADR-0019)",
    "스테이지": "10개 — 일반 9(s01~s09) + 도전 1(s10)",
}
W2_PAL = [("sky_top", "#7FB8E6", "하늘 위"), ("sky_bottom", "#FBE3C4", "따뜻한 오후 노을빛"), ("tile_top", "#9FB2C4", "밝은 회청 금속판"),
          ("tile_side", "#5B6C80", "금속판 옆면"), ("accent", "#FF8C42", "신호 주황 — 목표·켜진 스위치"), ("fog", "#F3E6D8", "옅은 증기"),
          ("보조 brass", "#D9A441", "놋쇠 기계·톱니"), ("보조 teal", "#3DD6C6", "청록 불빛"), ("보조 device_off / on", "#8A94A6 / #7CF0C0", "꺼진 장치 / 켜진 장치(모양도 다름: 꺼짐 = 닫힌 뚜껑, 켜짐 = 열린 뚜껑 + 빛)")]
W2_OBJ = [("obj_repeat", "loops", 2, "N번 반복하기", "(a) 반복", "s01·s02·s04"),
          ("obj_count", "loops", 2, "반복 횟수 정확히 세기", "(b) 반복 횟수", "s03·s08"),
          ("obj_nested", "loops", 2, "반복 안의 반복", "(c) 중첩 반복", "s06·s07·s09"),
          ("obj_optimize", "loops", 2, "블록 아껴 쓰기", "(d) 명령 최적화", "s09·s10"),
          ("obj_forever", "loops", 2, "목표까지 계속 반복", "원문 「Repeat」(D-027)", "s08·s10"),
          ("obj_challenge", "problem_solving", 5, "최적화된 반복 설계", "L5 최적화된 명령 작성", "s10")]
W2_MIS = [("m01", "오토", "공장을 깨워라 / Wake the Factory", "s01, s02, s03", "\"하나-둘! 멈춘 기계를 박자에 맞춰 깨워 줘!\"", "코인 20 · XP 30"),
          ("m02", "도·레·미", "램프와 라인 / Lamps and Lines", "s04, s05", "\"램프 켜 줘! 켜 줘! 켜 줘!\"", "코인 20 · XP 30"),
          ("m03", "오토", "창고와 충전소 / Shelves and Chargers", "s06, s07", "\"줄마다 똑같이, 그걸 또 똑같이!\"", "코인 20 · XP 30"),
          ("m04", "도·레·미", "끝없는 라인 / The Endless Line", "s08, s09", "\"끝까지! 끝까지! 끝까지!\"", "코인 20 · XP 30"),
          ("m05", "오토", "공장장의 시험 / Otto's Challenge", "s10 (도전)", "\"블록 열네 개로 공장 전체를!\"", "코인 30 · XP 40")]
W2_HUB = "바람개비 언덕(착륙) · 생산 라인 홀(오토) · 창고 선반 거리 · 충전소 마당(도·레·미) · 바람길 정거장(숲섬으로). 바람방울 8개는 컨베이어 위(올라타면 실려 가며 줍기)·바람개비 꼭대기(점프)·상자 더미 사이에. **허브 변화**: m01 후 바람개비가 돌기 시작, m02 후 홀의 램프가 켜짐, m03 후 선반에 상자가 정리됨, m04 후 컨베이어가 허브 안에서 움직여 탈 수 있음(탐험 재미), s09 후 바람길 정거장 점등."

W2_ST = [
    dict(loc="s01", ko="생산 라인 깨우기", en="Wake the Line", mission="m01", concept="N번 반복 도입", new="`repeat_times`",
         palette=W2P, goal="`activate_all device`",
         story="장치 네 대가 나란히 잠들어 있다. 오토: \"하나-둘! 똑같은 일을 네 번!\" — 블록 칸은 6개뿐이라 하나씩 쓰면 모자란다",
         hints=["보코가 장치마다 하는 일은 몇 블록이고, 몇 번 되풀이되지?", "'N번 반복' 블록 안에 되풀이할 블록 두 개를 넣어 봐", "반복 블록과 그 안의 첫 블록(흐린 블록)"],
         note="코치 마크: 반복 블록에 블록을 '감싸 넣는' 동작을 처음 보여 준다(UI_UX_SPEC §5.12). 순서만으로는 8블록 > `max_blocks` 6"),
    dict(loc="s02", ko="지그재그 점검길", en="Zigzag Check", mission="m01", concept="반복 안에 블록 여러 개", new="—",
         palette=W2P, goal="`reach` [3,1]",
         story="계단처럼 꺾인 점검 통로를 따라 오토에게. \"오른쪽-왼쪽, 오른쪽-왼쪽!\"",
         hints=["한 계단을 오르는 데 블록이 몇 개 필요해?", "한 계단 묶음을 반복 안에 넣고, 몇 계단인지 세어 봐", "반복 블록과 첫 두 블록"]),
    dict(loc="s03", ko="몇 번일까?", en="How Many Times?", mission="m01", concept="반복 횟수 정확히 세기", new="—",
         palette=W2P, goal="`activate_all device`",
         story="두 칸마다 장치가 있고 줄 끝은 낭떠러지. 한 번 더 반복하면 떨어진다!",
         hints=["장치는 모두 몇 대야? 손가락으로 세어 봐", "횟수 숫자를 바꿀 수 있어. 장치 수와 같게!", "반복 블록 + 앞으로(2)"],
         note="실패 예시(Phase 5 기준 해답에 넣을 것): `반복 5번{앞으로(2); 손}` → `fell_void`(넘침). 원문 (b) 반복 횟수"),
    dict(loc="s04", ko="네 변의 램프", en="Four-Side Lamps", mission="m02", concept="반복으로 여러 장치 활성화(응용)", new="—",
         palette=W2P, goal="`activate_all device`",
         story="원문 예시 「반복 명령으로 여러 장치를 활성화하라」 — 네모난 통로의 네 변 가운데마다 램프. 도·레·미: \"켜 줘! 켜 줘!\"",
         hints=["한 변에서 하는 일이 네 번 똑같이 되풀이되지 않아?", "한 변 = 앞으로(2), 손, 앞으로(2), 돌기", "반복 블록과 첫 두 블록"]),
    dict(loc="s05", ko="로봇 생산 라인", en="Robot Assembly Line", mission="m02", concept="반복 앞뒤에 다른 블록(응용)", new="—",
         palette=W2P, goal="`activate_all device` ∧ `reach` [8,1]",
         story="원문 예시 「로봇 생산 라인을 작동시켜라」 — 스위치로 출하 컨베이어를 켜고, 조립 로봇 다섯 대를 깨운 뒤, 컨베이어를 타고 출하장으로",
         hints=["처음 한 번만 하는 일, 다섯 번 하는 일, 마지막에 한 번 하는 일로 나눠 봐", "스위치는 맨 처음에! 컨베이어는 켜져 있어야 실어 줘", "앞으로, 손, 반복 블록(흐린 블록)"],
         note="컨베이어(`conveyor`)는 들어가면 1칸씩 실어 감(CODING_ENGINE §8.6). 스위치 `links` = 컨베이어, 시작 상태 `off`"),
    dict(loc="s06", ko="창고 선반 정리", en="Shelf Sweep", mission="m03", concept="중첩 반복 도입", new="(중첩)",
         palette=W2P, goal="`activate_all device`",
         story="선반 세 줄에 상자 장치가 셋씩. 오토: \"한 줄 하는 법을 반복하고, 그걸 또 반복!\"",
         hints=["한 줄(위로 가며 셋 켜기)을 먼저 반복으로 만들어 봐", "한 줄이 끝나면 뒷걸음으로 내려와 옆 줄로 — 그 전체를 세 번", "바깥 반복과 안쪽 반복(흐린 블록 2개)"],
         note="바깥 반복 하나만 쓰면 11블록 > `max_blocks` 10 → 중첩이 필요. `move_backward`(W1) 복습"),
    dict(loc="s07", ko="충전소 네 줄", en="Four Charging Rows", mission="m03", concept="중첩 반복 연습", new="—",
         palette=W2P, goal="`activate_all device`",
         story="충전기 네 줄, 줄마다 두 대. 도·레·미를 차례로 충전해 주자",
         hints=["s06과 무엇이 같고 무엇이 달라?", "안쪽 반복 횟수와 바깥 반복 횟수를 각각 세어 봐", "바깥 반복과 안쪽 반복"],
         note="`max_blocks` 10 = par + 2(v0.3, QD-7 — 연습 스테이지에도 ★★ 여유). 바깥 반복 하나만 쓴 풀이(9블록)도 이제 들어와 ★★ — 중첩이 **꼭** 필요한 곳은 s06(11블록 > 10)이 맡는다"),
    dict(loc="s08", ko="끝없는 라인", en="Never-Ending Line", mission="m04", concept="`계속 반복` 도입 — 목표를 이루면 멈춘다", new="`repeat_forever`",
         palette=W2P + " `repeat_forever`", goal="`activate_all device`",
         story="장치가 열한 대, 줄 끝은 낭떠러지. \"끝까지! 끝까지!\" — 세지 않아도 되는 반복",
         hints=["장치를 하나하나 세지 않고도 끝낼 수 있을까?", "'계속 반복'은 목표를 이루는 순간 멈춰", "계속 반복 + 앞으로(흐린 블록)"],
         note="`repeat_times(11)`도 같은 블록 수(3) — 별은 같다. 배울 점: 세지 않아도 되고, 12번 반복처럼 넘쳐 떨어질 걱정이 없다(목표 확인은 명령마다, CE §5.10). 원문 「Repeat」(D-027)"),
    dict(loc="s09", ko="블록이 모자라!", en="Short on Blocks", mission="m04", concept="제한된 블록으로 정상화(최적화)", new="—",
         palette=W2P + " `repeat_forever`", goal="`activate_all device`",
         story="원문 예시 「제한된 블록으로 공장을 정상화하라」 — 위아래 두 줄 라인(4+4대)을 **블록 7개**로",
         hints=["위 줄과 아래 줄에서 하는 일이 같지 않아?", "한 줄 + U자 돌기를 묶어 두 번 반복", "바깥 반복·안쪽 반복·앞으로(흐린 블록 3개)"],
         note="`max_blocks` 9 = par + 2(v0.3 — v0.2의 7 = par는 여유 0이라 덜 효율적인 맞는 풀이를 시도조차 못 했다, R2-005). 순서만으로는 불가(점검). 중첩 없이 반복 두 개(9블록)는 ★★, 중첩(7블록)은 ★★★ — '제한된 블록'의 뜻은 별로 남는다. **W3 해금 조건**(GAME_DESIGN §7.1)"),
    dict(loc="s10", ko="오토의 시험", en="Otto's Challenge", mission="m05", concept="L5 최적화된 명령 작성 — 계속 반복 + 중첩", new="—", challenge=True,
         palette=W2P + " `repeat_forever`", goal="`activate_all device`",
         story="공장 전체 네 줄(5대씩)을 블록 14개 안에. \"`N번 반복` 두 번으로 감싸면 마지막에 떨어진다? 그럼…\"",
         hints=["두 줄 왕복 한 번을 블록으로 만들면 몇 개야?", "몇 번 왕복할지 세지 말고 '계속 반복' — 목표를 이루면 멈춰", "계속 반복 안의 첫 반복(흐린 블록 3개)"],
         note="`반복 2번{…}`으로 감싸면 마지막 왕복의 '돌아 내려가기'가 보드 밖으로 → 떨어짐. `repeat_forever`는 마지막 장치가 켜지는 순간 성공(CE §5.10) — 계속 반복의 진짜 쓸모를 발견하는 도전"),
]

# =====================================================================================
W3_ROWS = {
    "reqs": "010·011(a~e)·012(a~c)",
    "주제 (원문 §6)": "**조건문** — If · If/Else · 장애물 감지 · 아이템 감지 · 조건에 따른 행동",
    "학습 목표": "감지 블록으로 상황을 살핀다 · `만약`으로 그때만 행동한다 · `만약-아니면`으로 두 갈래를 고른다 · `될 때까지 반복`과 결합한다 · 상황에 따라 다른 행동을 고르는 프로그램 하나로 불규칙한 길을 끝까지 간다",
    "이야기": "구름 위 숲섬. 탱글이의 재채기로 **안개**가 깔려 길이 자꾸 달라 보이고 반딧불 등불이 꺼졌다. 반딧불 요정 반디가 \"만약 ~라면?\"을 물으며 길을 찾게 돕는다. 숲지기 모스의 시험을 통과하면 안개가 걷히고 별항구로 가는 바람길이 열린다",
    "분위기": "포근한 해 질 녘, 라벤더빛 옅은 안개, 큰 버섯과 이끼, 반딧불 등불. **무섭지 않게**(REQ-SAFE-802): 밝기를 낮추지 않는다, 뾰족한 가지·눈 달린 나무·어두운 그림자 없음, 동물은 귀엽게",
    "지형": "이끼 덮인 흙 블록, 버섯 갓 발판(높이), 작은 시냇물(물), 굵은 나무 밑동(벽), 쓰러진 통나무(장애물), 덩굴 문(문)",
    "메커닉(BRIEF §5)": "tile: `ground` `void` `water` `wall` `goal` / entity: `gem`(반딧불 열매) `key` `door` `obstacle` `npc` `package` `coin`",
    "NPC": "**반디**(반딧불 요정·안내, 입버릇 \"만약 ~라면?\"), **모스**(이끼 거북 숲지기, 시험 출제), **포리와 소리**(늘 반대 길을 고르는 버섯 쌍둥이 — `만약-아니면`의 상징)",
    "음악 분위기": "첼레스타·하프·부드러운 플루트, 85 BPM(추정), 따뜻한 장조에 신비로운 7화음. 무서운 저음 드론 금지",
    "블록 범위": "L1·L2 + L3(`if` `if_else` `sense_blocked` `sense_item` `sense_goal`) + **`repeat_until`(L2 블록이지만 조건이 필요해 여기서 처음 등장)**",
    "스테이지": "10개 — 일반 9(s01~s09) + 도전 1(s10)",
}
W3_PAL = [("sky_top", "#7B6FD6", "해 질 녘 하늘 위(밝은 보라)"), ("sky_bottom", "#F6C6E0", "분홍 노을"), ("tile_top", "#5DB88A", "이끼"),
          ("tile_side", "#7A5C8C", "보랏빛 흙"), ("accent", "#FFE66D", "반딧불 등불 — 목표·발밑 화살표"), ("fog", "#DCD3F7", "옅은 라벤더 안개(밝게)"),
          ("보조 mushroom", "#E46F9C", "버섯 갓"), ("보조 firefly", "#FFF3A3", "반딧불 열매(보석)"), ("보조 water", "#5FC8E0", "시냇물")]
W3_OBJ = [("obj_until", "loops", 2, "될 때까지 반복", "(원문 「Repeat」 해석 1, D-027)", "s01·s02~s06·s08~s10"),
          ("obj_if", "conditionals", 3, "만약 ~라면", "(a) If", "s02·s03·s05"),
          ("obj_if_else", "conditionals", 3, "만약 ~라면, 아니면", "(b) If/Else", "s04·s06·s08·s09"),
          ("obj_sense_blocked", "conditionals", 3, "앞이 막혔나 살피기", "(c) 장애물 감지", "s02·s04·s06"),
          ("obj_sense_item", "conditionals", 3, "발밑 아이템 살피기", "(d) 아이템 감지", "s03·s07·s09"),
          ("obj_choose", "conditionals", 3, "상황에 따라 행동 고르기", "(e) 조건에 따른 행동", "s05·s06·s09"),
          ("obj_challenge", "problem_solving", 5, "반복과 조건을 함께", "L5 반복과 조건의 결합", "s10")]
W3_MIS = [("m01", "반디", "반딧불 길 / The Firefly Trail", "s01, s02, s03", "\"만약 길이 안 보이면? 살펴보면 되지!\"", "코인 20 · XP 30"),
          ("m02", "포리와 소리", "갈림길 쌍둥이 / The Fork Twins", "s04, s05, s06", "\"막혔으면 저쪽!\" \"아니면 이쪽!\"", "코인 20 · XP 30"),
          ("m03", "모스", "숲지기의 심부름 / The Keeper's Errands", "s07, s08, s09", "\"천천히… 살피고… 고르렴…\"", "코인 20 · XP 30"),
          ("m04", "모스", "숲지기의 시험 / The Keeper's Challenge", "s10 (도전)", "\"안개 숲 끝까지, 프로그램 하나로.\"", "코인 30 · XP 40")]
W3_HUB = "버섯 광장(착륙) · 반딧불 연못(반디) · 쌍둥이 갈림길(포리와 소리 — 실제로 두 갈래 길, 한쪽은 바람방울) · 거북 바위(모스) · 바람길 정거장(별항구로). **안개**: 허브에서도 먼 곳이 옅게 가려져 있고 미션을 끝낼 때마다 한 구역씩 걷힌다(허브 변화). 바람방울 8개 중 3개는 안개가 걷힌 구역에서만 보인다."

W3_ST = [
    dict(loc="s01", ko="반딧불 길", en="Firefly Trail", mission="m01", concept="`될 때까지 반복` + `목표에 왔나?`", new="`repeat_until`, `sense_goal`",
         palette="`move_forward` `turn_left` `turn_right` `jump` `interact` `repeat_until` `sense_goal` (이 스테이지만 `repeat_times` 없음 — 세지 말고 '도착할 때까지'를 배우게)",
         goal="`reach` [9,1]",
         story="오르락내리락 버섯 길 끝에 반디의 등불. \"몇 걸음인지 몰라도 돼. 도착할 때까지 폴짝!\"",
         hints=["보코가 하는 일은 계속 같은 것 하나야. 언제 멈추면 될까?", "'될 때까지 반복'의 조건 칸에 '목표에 왔나?'", "반복 블록(흐린 블록 1개)"],
         note="점프는 평지에서도 앞으로 1칸(CE §8.4) → 높이가 들쭉날쭉해도 `점프` 하나로 된다. 순서만으로는 9블록 > 5. **새 블록 2개(QD-7 사유)**: `될 때까지 반복`은 조건 칸이 비면 뜻이 없어 감지 블록 하나와 짝으로만 처음 보여 줄 수 있다(CE BD-10, ADR-0019)"),
    dict(loc="s02", ko="막혔나 살펴봐", en="Look Before You Step", mission="m01", concept="`만약` + `앞이 막혔나?` 도입", new="`if`, `sense_blocked`",
         palette="L1 + `repeat_times` `repeat_until` `sense_goal` `if` `sense_blocked`", goal="`reach` [3,4]",
         story="원문 예시 「길을 막는 장애물을 확인하라」 — 안개 속 오른쪽으로만 꺾이는 소용돌이 길. 꺾이는 곳이 불규칙하다",
         hints=["보코가 돌아야 하는 때는 언제야? 앞이 어떨 때?", "'만약 앞이 막혔나?'면 오른쪽으로 돌기, 그리고 앞으로", "될 때까지 반복과 그 안의 만약(흐린 블록)"],
         note="`sense_blocked`는 빈 곳도 '막힘'(CE §8.3) → 구멍으로 떨어지지 않고 돈다. 길이 4·5·3·2·1로 불규칙해 `N번 반복`으로는 줄일 수 없다. 순서만으로 9블록 > 8(`max_blocks` 8 = par + 2, v0.3). **새 블록 2개(QD-7 사유)**: `만약`은 조건 칸에 넣을 감지가 있어야 처음 쓸 수 있다 — 감지 하나(`앞이 막혔나?`)와 짝"),
    dict(loc="s03", ko="반딧불 열매", en="Glowberries", mission="m01", concept="`아이템 위인가?` 도입", new="`sense_item`",
         palette="L1 + `repeat_times` `repeat_until` `sense_goal` `if` `sense_blocked` `sense_item`", goal="`collect_all gem` ∧ `reach` [9,1]",
         story="곧은 길 곳곳에 열매가 떨어져 있다(불규칙). \"열매가 있는 칸에서만 주워!\"",
         hints=["열매가 있는 칸과 없는 칸에서 보코가 할 일이 어떻게 달라?", "'만약 아이템 위인가?'면 손", "반복 안의 만약(흐린 블록)"],
         note="목표 칸에는 열매를 두지 않는다(반복이 목표에서 먼저 끝나므로). 순서만으로 11블록 > 8(`max_blocks` 8 = par + 2, v0.3)"),
    dict(loc="s04", ko="포리와 소리의 갈림길", en="Pori & Sori's Fork", mission="m02", concept="`만약-아니면` 도입", new="`if_else`",
         palette=W3P, goal="`reach` [3,4]",
         story="포리: \"막혔으면 왼쪽!\" 소리: \"아니면 앞으로!\" — 왼쪽으로 감기는 길",
         hints=["막혔을 때와 안 막혔을 때 할 일이 둘 다 있지?", "'만약-아니면'의 위 칸엔 왼쪽 돌기, 아래 칸엔 앞으로", "반복 + 만약-아니면(흐린 블록)"],
         note="`max_blocks` 8 = par + 2(v0.3 — v0.2의 6 = par는 도입 스테이지에 여유 0, R2-005). `만약` + 따로 `앞으로`(6블록)와 `만약-아니면`(6블록)이 같다 — 둘 다 3별. 차이는 '한 번에 하나만' 한다는 점"),
    dict(loc="s05", ko="특정 조건에서만 문을 열어라", en="Only When It's Locked", mission="m02", concept="두 조건을 차례로 살피기(열쇠 줍기·문 열기)", new="—",
         palette=W3P, goal="`reach` [10,1]",
         story="원문 예시 「특정 조건에서만 문을 열어라」 — 덩굴 문 세 개, 문 앞 어딘가에 열쇠. 문이 앞을 막을 때만 손을 쓴다",
         hints=["열쇠가 발밑에 있을 때, 문이 앞을 막을 때 — 각각 무엇을 할까?", "만약 아이템이면 손 / 만약-아니면 막혔으면 손, 아니면 앞으로", "반복과 첫 만약(흐린 블록)"],
         note="닫힌 문은 막힘 감지 '예'(CE §8.3). 열쇠 없이 문을 두드리면 `door_locked` 경고(실패 아님). 순서만으로 11블록 > 10. `max_blocks` 10 = par + 1 — 11로 올리면 순서 풀이(11블록)가 들어온다(QD-7 예외, 응용 스테이지). **⚠ 점검(v0.3)**: 앞 월드 전략 `계속{앞으로; 손}`(3블록)으로도 풀린다 — 빈손 손짓·잠긴 문 두드리기가 경고일 뿐 실패가 아니라서(D-032). 조건이 꼭 필요하게 하는 재설계는 **Phase 5**(예: 손을 아무 데나 쓰면 손해가 되는 장치, 또는 `block_limits`로 `interact` 개수 제한)"),
    dict(loc="s06", ko="상황에 맞게 경로를 선택하라", en="Choose the Way", mission="m02", concept="중첩 조건 — 왼쪽이 막혔으면 오른쪽", new="—",
         palette=W3P, goal="`reach` [6,5]",
         story="원문 예시 「상황에 맞게 경로를 선택하라」 — 왼쪽·오른쪽이 섞여 꺾이는 길. \"먼저 왼쪽을 보고, 거기도 막혔으면 오른쪽!\"",
         hints=["꺾이는 곳마다 어느 쪽이 열려 있는지 어떻게 알 수 있을까?", "막혔으면 왼쪽으로 돌고, 또 막혔으면 오른쪽 두 번", "만약-아니면 안의 만약(흐린 블록)"],
         note="순서만으로 11블록 > `max_blocks` 10. `max_blocks` 10 = par — 올리면 순서 풀이(11블록)가 들어와 **QD-7(par + 2)을 지키지 못한다**: Phase 5에서 보드를 길게 해 순서 풀이를 par + 3 이상으로 만든다. 8~9세에게 가장 어려운 일반 스테이지(추정) — 힌트 2단계를 그림(갈림길 화살표)으로"),
    dict(loc="s07", ko="열매 세기", en="Count and Check", mission="m03", concept="`N번 반복` + `만약`(W2 복습)", new="—",
         palette="L1 + `repeat_times` `repeat_forever` `if` `if_else` 감지 3종 (이 스테이지만 `repeat_until` 없음)", goal="`collect_all gem` ∧ `reach` [8,1]",
         story="모스: \"여덟 걸음, 걸음마다 열매가 있나 보렴.\" 길이를 아는 길",
         hints=["걸음 수를 알면 어떤 반복을 쓸 수 있지?", "반복 8번 안에 '만약 아이템이면 손' + 앞으로", "반복 + 만약(흐린 블록)"],
         note="W2 `repeat_times`를 W3 조건과 섞는 복습(§5.1-3). 순서만으로 9블록 > 7(`max_blocks` 7 = par + 2, v0.3). **⚠ 점검(v0.3)**: `계속{앞으로; 손}`(3블록)으로도 풀린다(빈손 손짓은 경고 — 명령 수가 늘어 ★★★만 놓침). 조건 필수성은 s02·s03·s04·s06·s08·s09가 맡고, 이 스테이지 재설계는 Phase 5"),
    dict(loc="s08", ko="반디에게 등불 배달", en="Lantern Delivery", mission="m03", concept="반복 뒤에 이어지는 블록 · `목표에 왔나?`", new="—",
         palette=W3P, goal="`deliver package → npc` ∧ `reach` [3,4]",
         story="등불(소포)을 들고 오른쪽 소용돌이 길 끝의 반디에게. 도착하면 반디가 바로 앞에 있다",
         hints=["등불은 언제 줍고, 반디에게는 언제 줄까?", "줍기 → '목표에 왔나?' 될 때까지 반복 → 손", "첫 두 블록(흐린 블록)"],
         note="도착 목표 없이 전달만 두면 바깥 길에서 반디 옆을 지나며 건네는 지름길(6블록)이 생긴다 → `reach` 목표를 함께 둬 막음(점검으로 발견). `max_blocks` 10 = par + 2(v0.3)"),
    dict(loc="s09", ko="모스의 심부름", en="Moss's Errand", mission="m03", concept="조건에 따른 행동 — 세 갈래(막힘 → 돌기 / 아이템 → 줍기 / 아니면 → 가기)", new="—",
         palette=W3P, goal="`collect_all gem` ∧ `reach` [4,3]",
         story="왼쪽으로 감기는 이끼 길에 열매 넷. 모스: \"막히면 돌고, 열매면 줍고, 아니면 걷거라.\"",
         hints=["보코가 고를 수 있는 행동은 세 가지야. 무엇과 무엇?", "만약-아니면 안에 만약-아니면을 넣어 봐", "바깥 만약-아니면(흐린 블록)"],
         note="**W4 해금 조건**(GAME_DESIGN §7.1). 순서만으로 불가(점검). `max_blocks` 11 = par + 2(v0.3)"),
    dict(loc="s10", ko="숲지기의 시험", en="Forest Keeper's Challenge", mission="m04", concept="L5 반복과 조건의 결합", new="—", challenge=True,
         palette=W3P, goal="`collect_all gem` ∧ `reach` [6,4]",
         story="왼쪽·오른쪽이 섞인 길 + 흩어진 열매. 모스: \"프로그램 하나로 끝까지.\"",
         hints=["s06의 길 찾기와 s03의 열매 줍기를 합치면?", "반복 안: 열매면 줍기 → 막혔으면 왼쪽(또 막혔으면 오른쪽 둘) 아니면 앞으로", "반복 + 첫 만약(흐린 블록)"],
         note="`max_blocks` 14 = par + 1"),
]

# =====================================================================================
W4_ROWS = {
    "reqs": "013·014(a~e)·015(a~c)·016",
    "주제 (원문 §6)": "**함수와 변수** — 함수 정의 · 함수 호출 · 변수 · 변수 변경 · 복합 문제 해결",
    "학습 목표": "되풀이되는 묶음에 이름을 붙여(함수) 여러 곳에서 부른다 · 숫자를 기억해 두고(변수) 바꿔 가며 쓴다 · 간단한 계산(+ − ×)과 비교(< = >) · 마지막 구간(L5)에서 복합 조건(그리고·또는·아니다)과 함수 재사용으로 큰 문제를 푼다",
    "이야기": "하늘이 별로 바뀌는 군도 꼭대기의 별항구. 탱글이의 재채기로 별자리 지도가 엉켜 별돛배가 뜨지 못한다. 노바 선장의 조종 훈련과 계산 로봇 셈의 계산 교실을 거쳐 별자리를 다시 잇고, 마지막에 하늘 꼭대기 구름 둥지의 탱글이와 \"바람의 춤\"을 춘다(엔딩, GAME_DESIGN §2.4)",
    "분위기": "별빛 가득하지만 **어둡지 않은** 밝은 남보라 하늘, 달빛 같은 흰 패널 발판, 청록 신호등, 둥실 떠 있는 작은 행성 장식. 무서운 우주(블랙홀·외계 괴물) 없음",
    "지형": "달빛 패널 발판, 도킹 포트(장치), 연료 전지 칸, 별 조각(보석), 우주 정거장 벽(벽), 별 사이 하늘(빈 곳)",
    "메커닉(BRIEF §5)": "tile: `ground` `void` `wall` `goal` / entity: `device`(도킹 포트·신호등) `fuel_cell` `switch` `door` `gem`(별 조각) `npc` `package` `coin`, 스테이지 `resource_rules.fuel`(s06)",
    "NPC": "**노바 선장**(안내, \"먼저 계획부터!\"), **셈**(계산 로봇, \"기억해 둘게! 지금 3이야\"), **탱글이**(엔딩)",
    "음악 분위기": "신스 아르페지오 + 글로켄슈필 + 부드러운 패드, 95 BPM(추정), 반짝이는 장조. 엔딩은 W1~W3 주제 선율을 겹친 메들리",
    "블록 범위": "L1~L3 + L4(함수·변수·계산·비교) + **L5는 s09~s12 마지막 구간**(`logic_and` `logic_or` `logic_not`, D-019). **새 블록은 스테이지마다 1개, 짝이 꼭 필요할 때만 2개**(QD-7, v0.3): s01 `function_call` · s02 `function_define` · s05 `value_variable`+`variable_change` · s06 `variable_set`+`op_add` · s07 `op_subtract` · s08 `compare_equal`+`compare_less` · s09 `op_multiply`+`compare_greater` · s10 `logic_and` · s11 `logic_or`+`logic_not` (`value_number`는 W1 s04부터 쓰던 숫자 칩 — 자동 채움·블록 수에 안 셈, CE BD-3·BD-6)",
    "스테이지": "12개 — 일반 8(s01~s08) + L5 구간 4(s09~s12, s12 = 최종 도전·엔딩)",
}
W4_PAL = [("sky_top", "#3B3F9E", "밝은 남색 별하늘(검정 금지)"), ("sky_bottom", "#8A7BE0", "보랏빛 은하수"), ("tile_top", "#D3DCEB", "달빛 패널"),
          ("tile_side", "#7A86A8", "패널 옆면"), ("accent", "#4DF0FF", "청록 신호등 — 목표·발밑 화살표"), ("fog", "#5A5FB8", "먼 별 안개"),
          ("보조 planet", "#FF8FB1", "작은 행성 장식"), ("보조 star", "#FFF6C2", "별 조각(보석)·별빛"), ("보조 fuel", "#7CF07A", "연료 전지")]
W4_OBJ = [("obj_func_call", "functions", 4, "함수 부르기", "(b) 함수 호출", "s01·s02·s03"),
          ("obj_func_define", "functions", 4, "함수 만들기", "(a) 함수 정의", "s02·s03·s04"),
          ("obj_variable", "variables", 4, "변수에 숫자 기억하기", "(c) 변수", "s05·s06"),
          ("obj_variable_change", "variables", 4, "변수 바꾸기", "(d) 변수 변경", "s05·s07·s08"),
          ("obj_math", "variables", 4, "간단한 계산과 비교", "원문 L4 간단한 계산", "s06·s07·s08·s09"),
          ("obj_problem", "problem_solving", 5, "여러 개념을 묶어 풀기", "(e) 복합 문제 해결", "s09~s12"),
          ("obj_logic", "problem_solving", 5, "그리고·또는·아니다", "L5 복합 조건", "s10·s11·s12"),
          ("obj_reuse", "problem_solving", 5, "함수 다시 쓰기", "L5 함수 재사용", "s09·s12")]
W4_MIS = [("m01", "노바 선장", "별돛배 조종 훈련 / Pilot Training", "s01, s02, s03, s04", "\"정거장 들르기, 매번 똑같지? 이름을 붙여 두자!\"", "코인 20 · XP 30"),
          ("m02", "셈", "셈의 계산 교실 / Sem's Number Class", "s05, s06, s07, s08", "\"숫자를 기억해 두면 편해. 지금 1!\"", "코인 20 · XP 30"),
          ("m03", "노바 선장", "별자리 잇기 / Connect the Stars", "s09, s10, s11", "\"다 배운 걸 합칠 때야.\"", "코인 20 · XP 30"),
          ("m04", "탱글이", "탱글이와 바람의 춤 / Dance with Tangly", "s12 (최종 도전)", "\"…나랑 놀아 줄 거야?\"", "코인 50 · XP 60 + `core.cos_acc_tangly`")]
W4_HUB = "착륙 데크(착륙) · 조종 훈련장(노바) · 계산 교실(셈 — 칠판에 변수 값이 실시간으로 바뀌는 장식) · 별자리 관측대(별자리 지도가 미션마다 이어짐 = 허브 변화) · 출항 부두(별돛배, 엔딩 출발). 바람방울 8개는 낮은 중력 구역(점프가 더 높음 — 허브 연출만, 퍼즐 규칙과 무관)에 둔다."

W4_ST = [
    dict(loc="s01", ko="우주선을 조종하라", en="Pilot the Ship", mission="m01", concept="함수 부르기 도입(정의는 잠긴 시작 블록으로 제공)", new="`function_call`",
         palette="W3 블록 − `jump` + `function_call` (이 스테이지만 `jump` 없음 — 패드에 오르는 길은 '도킹' 함수뿐. `function_define`은 잠긴 시작 블록으로만 보이고 팔레트에는 s02부터)",
         goal="`activate_all device` ∧ `reach` [7,1]",
         story="원문 예시 「우주선을 조종하라」 — 통로의 도킹 패드 셋(한 칸 높음, 간격 불규칙). 노바: \"'도킹'은 내가 만들어 뒀어. 패드 앞에서 부르기만 해!\"",
         hints=["패드마다 보코가 하는 일이 같지?", "패드 앞에서 '함수 부르기'로 도킹을 불러", "부르기(흐린 블록 1개). 다음 패드까지는?"],
         note="v0.3 재설계(R2-005 — v0.2는 par 13으로 최종 도전 수준이었다): `starter_program`에 `function_define 도킹 = {점프; 손; 점프}` **잠금**(locked, 팔레트 밖 허용 — DATA_MODEL §7.2). **par 8** = 잠긴 4 + 아이가 놓는 4(부르기 → 앞으로 → 부르기 → 부르기, CE EV-1). `max_blocks` 10 = par + 2. 점프가 팔레트에 없어 순서 블록만으로는 패드에 못 오른다"),
    dict(loc="s02", ko="반복되는 작업을 함수로 만들어라", en="Make It a Function", mission="m01", concept="함수 만들기", new="`function_define`",
         palette=W4P, goal="`activate_all device` ∧ `reach` [9,1]",
         story="원문 예시 「반복되는 작업을 함수로 만들어라」 — 이번엔 남쪽 포트 넷, 간격이 1·2·1·3으로 들쭉날쭉. 직접 함수를 만든다",
         hints=["간격이 들쭉날쭉하면 반복으로 줄이기 어려워. 대신 무엇을 묶을까?", "'함수 만들기'에 포트 들르기 5블록을 넣고 이름(그림)을 골라", "함수 정의(흐린 블록)"],
         note="순서만으로 25블록 > 17(`max_blocks` 17 = par + 2)"),
    dict(loc="s03", ko="두 번 쓰는 함수", en="One Function, Two Loops", mission="m01", concept="함수 + 반복", new="—",
         palette=W4P, goal="`activate_all device`", par="≈ 10 / ≈ 30 (추정)", size="9×9", max_blocks="12",
         sketch=". d . d . d . . .   ← 북쪽 줄: 태양 돛 3개(2칸 간격)\n. . . . . . . . .\n^ . . . . . . . .   시작(0,2) 동쪽 보기 … 동쪽 줄을 마친 뒤 북쪽으로 꺾어\n(세로 줄에도 같은 간격의 돛 3개)",
         solution="함수 f1 = { 앞으로(2); 왼쪽; 앞으로; 손; 뒤로; 오른쪽 } → 반복 3번{ 부르기 f1 } → 왼쪽 → 반복 3번{ 부르기 f1 }",
         story="태양 돛이 동쪽 줄과 북쪽 줄에 셋씩. 같은 '돛 펴기'를 두 반복에서 다시 쓴다",
         hints=["두 줄에서 하는 일이 같다면 한 번만 만들 수 있을까?", "함수 안에 '돛 하나 펴기'를 넣고 반복에서 불러", "함수 정의(흐린 블록)"],
         note="Phase 5에서 보드 확정 시 '함수 없이 반복 두 개'(블록 13+)가 `max_blocks`를 넘는지 점검"),
    dict(loc="s04", ko="똑똑한 함수", en="Smart Function", mission="m01", concept="함수 안의 조건(W3 복습)", new="—",
         palette=W4P, goal="`collect_all gem` ∧ `reach`", par="≈ 9 / ≈ 20 (추정)", size="8×6", max_blocks="10",
         sketch="* . . * . *  G      ← 둘째 통로(북쪽 방향, 별 조각 불규칙)\n. \n^ * . * * .         ← 첫 통로(동쪽 방향, 별 조각 불규칙)",
         solution="함수 f1 = { 만약 아이템?{ 손 }; 앞으로 } → 반복 5번{ 부르기 f1 } → 왼쪽 → 반복 4번{ 부르기 f1 }",
         story="별 조각이 불규칙하게 흩어진 두 통로. \"살피고-줍고-걷기\"를 함수 하나로",
         hints=["별 조각을 만날지 말지 모를 때 쓰던 블록은?", "함수 안에 '만약 아이템이면 손' + 앞으로", "함수 정의(흐린 블록)"],
         note="Phase 5 점검: 함수 없이 `도착까지{만약 아이템?{손}; 앞으로}`(W3 전략)로 풀리지 않게 통로 모양을 정한다(R2-023)"),
    dict(loc="s05", ko="나선 성운", en="Spiral Nebula", mission="m02", concept="변수 도입 — 기억한 숫자 꺼내 쓰기·바꾸기", new="`value_variable` `variable_change`",
         palette=W4P + " `variable_change` `value_number` `value_variable` · 스테이지 변수 '칸 수'(`palette.preset_variables`, 처음 1)",
         goal="`reach` (나선 끝)",
         story="셈: \"'칸 수'를 1로 기억해 뒀어. 성운 길은 꺾을 때마다 한 칸씩 길어져. 칸 수를 하나씩 늘리자!\"",
         hints=["꺾을 때마다 걷는 칸 수가 어떻게 변해?", "앞으로(칸 수) 뒤에 '칸 수 바꾸기 +1'", "반복과 앞으로(칸 수)(흐린 블록)"],
         note="v0.3: 새 블록 2개(QD-7 사유) — 변수는 '꺼내 쓰기'(`value_variable`)와 '바꾸기'(`variable_change`)가 함께 있어야 처음 뜻이 생긴다. '정하기'(`variable_set`)는 셈이 대신 해 둠(스테이지 `preset_variables`) → s06에서 처음. `value_number`는 숫자 칩(안 셈). 의도 해답 5블록, `max_blocks` 7 = par + 2. 순서만으로 13블록 > 7. **v0.2 점검의 빈틈을 막음**: v0.2 보드는 W3 '벽 따라가기'(`도착까지{만약 막혔나?{오른쪽}; 앞으로}`, 6블록)로 변수 없이 풀렸다 → 다섯째 구간 끝에 막다른 곁길 1칸을 둬 벽 따라가기가 곁길로 빠져 떨어지게 했다(앞 월드 전략 점검 ✅)"),
    dict(loc="s06", ko="연료를 계산해 목적지에 도착하라", en="Fuel Math", mission="m02", concept="변수 정하기 + 더하기 — 계산해서 기억하기, 연료 자원", new="`variable_set` `op_add`",
         palette=W4P + " `variable_change` `value_number` `value_variable` `variable_set` `op_add`", goal="`reach` ∧ `resource_at_least fuel 2`", par="≈ 10 / ≈ 25 (추정)", size="10×5", max_blocks="12",
         sketch="f f f f f              ← 연료 전지 줄(각 3)\n^ . . . . . . . . G     ← 시작 연료 1, 이동 1칸 = 연료 1, 도착 때 연료 2 남기기(착륙 예비)\n(전지 줄에서 몇 개를 실을지 계산)",
         solution="필요 ← 9 + 2 (= 11, 가는 칸 + 예비) → 실을 전지 수를 아이가 확인(전지 하나 3, 4개면 12 + 시작 1 ≥ 11) → 반복 4번{ 손; 앞으로 } → … 목적지로. 수치는 Phase 5에서 더하기만으로 확인되게 확정",
         story="원문 예시 「연료를 계산해 목적지에 도착하라」 — 셈: \"가는 데 9칸, 착륙 예비 2. 둘을 더해 기억해 두자!\"",
         hints=["필요한 연료 = 가는 칸 수 + 예비. 지금 연료는?", "'정하기'로 필요 ← 9 + 2", "변수 정하기(흐린 블록)"],
         note="v0.3: 새 블록 2개(QD-7 사유) — 계산 결과는 담을 곳이 있어야 쓸 수 있어 '정하기'와 첫 계산 기호 '더하기'를 함께. 빼기·곱하기는 s07·s09로 나눔(v0.2는 계산 블록 3개를 한 번에). 연료 규칙 `resource_rules.fuel{cost_per_move:1}`. 나눗셈 블록 없음(CE K-10). **위험**: 결정적 보드에서 '계산'이 꼭 필요하게 만들기 어렵다 — Phase 5에서 순서 풀이 > `max_blocks`·앞 월드 전략 점검 + 플레이테스트"),
    dict(loc="s07", ko="줄어드는 궤도", en="Shrinking Orbit", mission="m02", concept="빼기 — 변수를 계산으로 줄이기", new="`op_subtract`",
         palette=W4P + " `variable_set` `value_number` `value_variable` `op_add` `op_subtract` (이 스테이지만 `variable_change` 없음 — '빼기'로 줄이게)",
         goal="`reach` (궤도 중심)",
         story="바깥에서 안으로 감기는 궤도, 한 번 꺾을 때마다 한 칸씩 짧아진다",
         hints=["이번엔 칸 수가 늘어나? 줄어들어?", "칸 수 ← 칸 수 − 1", "변수 정하기(흐린 블록)"],
         note="v0.3: `variable_change`를 팔레트에서 빼 새 블록 `op_subtract` 하나에 집중(GD §5.1-3 — v0.2는 `variable_change −1`로도 같은 블록 수라 빼기가 필요 없었다). 의도 해답 8블록, `max_blocks` 10 = par + 2. 순서만으로 13블록 > 10. 첫 구간 끝에 막다른 곁길 1칸 → '벽 따라가기'로는 안 풀림(점검 ✅)"),
    dict(loc="s08", ko="별 세기", en="Counting Stars", mission="m02", concept="비교(같다·작다)와 세는 변수", new="`compare_equal` `compare_less`",
         palette=W4V + " `op_add` `op_subtract` `compare_equal` `compare_less`", goal="`collect_count gem 3` ∧ `reach`(셈 앞)", par="≈ 9 / ≈ 20 (추정)", size="12×3", max_blocks="—(위험 참조)",
         sketch="^ . * . . * * . * . * G   ← 별 조각 6개, 셈은 '딱 3개째' 다음 칸에서 기다림\n(안개 DM-GD-06 `fog_radius`로 3칸 앞까지만 보임)",
         solution="개수 ← 0 → (개수 = 3) 될 때까지{ 만약 아이템?{ 손; 개수 += 1 }; 앞으로 }  (또는 '(개수 < 3)인 동안' — 같은 문제의 두 말투)",
         story="셈: \"별 조각을 딱 세 개만 모아 와. 세 개째를 주우면 바로 그 다음 칸에서 멈춰!\"",
         hints=["몇 개 주웠는지 어디에 기억해 둘까?", "주울 때마다 개수 += 1, 개수 = 3이 될 때까지 반복", "개수 ← 0(흐린 블록)"],
         note="v0.3: 새 블록 2개(QD-7 사유) — '딱 3개'(같다)와 '3개보다 적은 동안'(작다)은 같은 세기 문제의 두 말투라 함께 보여 주고 비교한다. `compare_greater`는 s09로. **설계 위험(ADR-0019)**: 보드가 보이면 순서 풀이(7블록)가 세는 변수 풀이(9블록)보다 짧다 → `max_blocks`로 비교 블록을 강제할 수 없다. 대안: ① 안개(DM-GD-06 채택, DATA_MODEL §7.12 `fog_radius` — 표현 전용이라 시뮬레이션상 강제는 아님) ② 보드 변형(DM-GD-08, 보류) ③ 학습 목표 스테이지로만 두고 별 기준은 관대하게. Phase 5 결정"),
    dict(loc="s09", ko="별자리 잇기", en="Connect the Stars", mission="m03", concept="L5 함수 재사용(구간 시작) · 곱하기·크다", new="`op_multiply` `compare_greater`",
         palette=W4V + " 계산(+ − ×)·비교(= < >) 블록", goal="`activate_all device`", par="≈ 12 / ≈ 40 (추정)", size="10×10", max_blocks="14",
         sketch="별자리 세 개(크기 1·2·4 — 두 배씩 커지는 네모 고리)에 신호등 장치\n함수 f1 = 고리 한 바퀴(변수 '변 길이'를 읽음)",
         solution="변 ← 1 → (변 > 4) 될 때까지{ 부르기 f1; (다음 별자리로 이동); 변 ← 변 × 2 } / f1 = 반복 4번{ 앞으로(변); 손; 오른쪽 }",
         story="엉킨 별자리 세 개를 하나씩 다시 잇는다. 모양은 같고 크기가 두 배씩 커진다",
         hints=["세 별자리에서 똑같은 것과 다른 것은?", "다른 것(크기)은 변수로 두 배씩, 같은 것(한 바퀴)은 함수로", "함수 정의(흐린 블록)"],
         note="v0.3: 새 블록 두 개(QD-7 사유) — '두 배로 커지는 수'(곱하기)와 '얼마보다 커졌나'(크다)는 한 이야기라 함께. v1 함수는 매개변수가 없어(BRIEF §4) **전역 변수**로 크기를 넘긴다 — 매개변수 도입 여부(PRD Q-09)에 따라 다시 설계. 함수 재사용(REQ-BLOCK-025)의 필수성은 Phase 5 점검"),
    dict(loc="s10", ko="그리고!", en="And!", mission="m03", concept="`그리고` — 두 조건이 모두 맞을 때", new="`logic_and`",
         palette=W4V + " 계산·비교 + `logic_and` · **`block_limits: {if: 1, if_else: 1}`**", goal="`collect_all gem` ∧ `reach`", par="≈ 11 / ≈ 30 (추정)", size="8×8", max_blocks="13",
         sketch="길 모퉁이(앞이 막힌 칸) 중 별 조각이 있는 곳에서만 '신호'를 남기고 왼쪽, 별 조각 없는 모퉁이는 오른쪽",
         solution="…까지{ 만약 (아이템? 그리고 막혔나?){ 손; 왼쪽 } 아니면 { 만약… } } — `if` 1개 제한으로 '만약 안의 만약' 대신 `그리고`가 필요",
         story="노바: \"별 조각이 있는 **그리고** 길이 막힌 곳 — 둘 다일 때만 그 표시야.\"",
         hints=["두 가지를 동시에 확인해야 하는 곳은 어디야?", "'그리고' 블록 양쪽에 조건 두 개", "만약-아니면 + 그리고(흐린 블록)"],
         note="블록 수만으로는 `그리고`가 중첩 `만약`보다 짧지 않다(둘 다 같음 — 분석). 그래서 **`palette.block_limits`로 `if`·`if_else` 개수를 제한**해 논리 블록이 필요하게 만든다(DATA_MODEL §7.6에 있는 필드). `max_blocks` 13 ≥ par + 2(추정 par 11)"),
    dict(loc="s11", ko="또는, 아니다", en="Or, Not", mission="m03", concept="`또는`·`아니다`", new="`logic_or` `logic_not`",
         palette=W4V + " 계산·비교 + `logic_and` `logic_or` `logic_not` · `block_limits`", goal="`activate_all device` ∧ `reach`", par="≈ 11 / ≈ 30 (추정)", size="8×8", max_blocks="13",
         sketch="문이 닫혔거나(막힘) 목표가 아닌 동안 계속… / 장치 위이거나 별 조각 위면 손",
         solution="(목표? 또는 …) 될 때까지{ 만약 (아니다 막혔나?){ 앞으로 } 아니면 { 왼쪽 } … }",
         story="셈: \"'또는'은 하나만 맞아도 예, '아니다'는 거꾸로!\" — 신호등(장치)과 별 조각 중 아무거나 있으면 손",
         hints=["'둘 중 하나라도'를 블록으로 어떻게 말할까?", "'또는' + 감지 두 개. 거꾸로가 필요하면 '아니다'", "반복과 첫 조건(흐린 블록)"],
         note="새 블록 2개(QD-7 사유): 원문 L5 「복합 조건」의 나머지 두 낱말이고 최종 도전(s12) 전 마지막 일반 스테이지라 더 나눌 자리가 없다 — 스테이지 수를 늘리지 않는 대신 사유 기록. `또는`은 같은 행동을 두 번 쓰지 않게 해 블록을 줄인다(분석: `만약 A{X}; 만약 B{X}`보다 X 길이만큼 짧음) — `max_blocks`로 강제 가능. `아니다`는 `block_limits`로 `if_else`를 막아 필요하게"),
    dict(loc="s12", ko="탱글이와 바람의 춤", en="Dance with Tangly", mission="m04", concept="최종 도전 — 차례·반복·조건·함수·변수·논리 모두", new="—", challenge=True,
         palette="전체 30종(L1~L5)", goal="`activate_all device` ∧ `reach`", par="≈ 15 / ≈ 60 (추정)", size="12×12", max_blocks="17",
         sketch="네 구역(모험섬·공장·숲·별항구를 닮은 네 모서리)에 바람 장치가 있고,\n구역마다 '돌기 + 장치 켜기' 패턴은 같지만 크기(변수)와 길(조건)이 다르다.\n가운데 탱글이 둥지 = 목표",
         solution="함수 '바람 잇기'(조건 포함) + 변수 '구역 크기' + 계속 반복 — 마지막 장치가 켜지면 탱글이가 춤추며 성공(계속 반복의 목표 확인)",
         story="하늘 꼭대기 구름 둥지. 시무룩한 탱글이 둘레 네 바람길을 한 번에 다시 이으면, 바람이 노래하고 탱글이가 웃는다(엔딩 컷신으로 이어짐)",
         hints=["네 구역에서 똑같은 일은 무엇이고, 다른 것은 무엇이야?", "같은 일은 함수로, 다른 크기는 변수로, 끝은 '계속 반복'에 맡겨", "함수 정의(흐린 블록)"],
         note="엔딩 진입 스테이지라 **힌트 3단계를 다른 스테이지보다 많이 보여 준다**(흐린 블록 최대 ⌊par/2⌋). 너무 어려우면 엔딩을 못 보는 아이가 생긴다 — 플레이테스트 가설 H9(GAME_DESIGN §11)"),
]

_t2 = tail("robo_factory", "| Q-W2-01 | s08 `계속 반복`이 `N번 반복`보다 블록이 적지 않음(같음) | 학습 목표 스테이지로 두고, s10 도전에서 `계속 반복`이 꼭 필요하게 함 | B3(Phase 5) |\n| Q-W2-02 | 허브 컨베이어를 탐험 모드에서 탈 수 있게(물리) 할지 | 할 것(재미) — 성능 측정 후 | PERFORMANCE_PLAN |\n")
_t3 = tail("mystery_forest", "| Q-W3-01 | 안개 연출(DM-GD-06 `presentation.fog_radius`)로 조건이 '필요해 보이게' 할지 | 채택 권장(시뮬레이션 영향 없음) | A2·B4 |\n| Q-W3-02 | `sense_blocked`가 구멍·물에도 '예'인 것을 8~9세가 받아들이는가(CE U-CE-12) | 설명 문구 + s02 힌트에 그림 | Phase 5 플레이테스트 |\n| Q-W3-03 | s01·s07처럼 팔레트에서 블록을 일부러 빼는 것이 아이에게 혼란스럽지 않은가 | 새 블록 카드로 '이번엔 이 블록으로!' 안내 | B4 |\n",
           "| 2026-12-08 | 블록 이름 정정(Queen D-058 CR-A3 · D-065 단계 6, P3-N): `~할 때까지 반복` → **`될 때까지 반복`**, `목표에 도착했나?` → **`목표에 왔나?`**(CODING_ENGINE §1.3·카탈로그 이름, UI_UX_SPEC UX-R12 8자) — 학습 목표·목표 표·s01·s02·s08 개념·힌트. 이야기 대사(\"도착할 때까지 폴짝!\")와 설계 메모의 '도착할 때까지'(배울 개념을 말하는 자연어)는 블록 이름 인용이 아니라 그대로 둠. 스케치·해답·점검 불변(`verify.py` ALL OK) |\n")
_t4 = tail("space_adventure", "| Q-W4-01 | 함수 매개변수(PRD Q-09) | v1 없음 — s09는 전역 변수로 크기 전달 | 사용자 |\n| Q-W4-02 | 비교 블록이 꼭 필요한 스테이지(s08) 설계 방법 | 안개(DM-GD-06) 또는 보드 변형(DM-GD-08) — Phase 5 | B3·A2 |\n| Q-W4-03 | 논리 블록 강제를 `block_limits`로 하는 방식이 아이에게 공정하게 느껴지는가 | 팔레트에 '만약 블록 1개만!' 표시 | B4·플레이테스트 |\n| Q-W4-05 | 변수 도입 순서: s05 = 미리 만든 변수 + `value_variable`·`variable_change`, s06 = `variable_set`·`op_add`(R2-005 제안 「s05 = set + value_variable, s07 = change」와 다름) | 이 안 — 바꾸기 없는 변수는 결정적 보드에서 쓸모가 없어 도입 문제가 안 된다. GAME_DESIGN §5.2와 일치 | B3(Phase 5 플레이테스트) |\n| Q-W4-04 | s12 최종 도전을 못 깨면 엔딩을 못 보는가 | 엔딩은 s12 성공 시. 대신 힌트를 넉넉히, s12 실패 3회 뒤 '노바와 함께 풀기'(힌트 3단계 자동 제안 — 정답 공개는 아님) | 사용자(§12 Q-GD-08) |\n")

WORLDS = [
    (dict(mod="robo_factory", head=head("robo_factory", "World 2 — 로보 공장섬 Robo Factory", W2_ROWS, W2_PAL, W2_OBJ, W2_MIS, W2_HUB)), W2_ST, _t2),
    (dict(mod="mystery_forest", head=head("mystery_forest", "World 3 — 신비의 숲섬 Mystery Forest", W3_ROWS, W3_PAL, W3_OBJ, W3_MIS, W3_HUB)), W3_ST, _t3),
    (dict(mod="space_adventure", head=head("space_adventure", "World 4 — 별항구 Space Adventure", W4_ROWS, W4_PAL, W4_OBJ, W4_MIS, W4_HUB)), W4_ST, _t4),
]
