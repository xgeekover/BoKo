class_name StudioEntry
extends RefCounted
## 내 스튜디오 목록의 카드 하나(STUDIO.md 3.1절). 읽을 수 없는 파일도 카드로 보인다(readable = false — 지우기만 된다).

var studio_id: String = ""
var readable: bool = false
var ready: bool = false                 # 완성(아니면 만드는 중)
var title_key: String = ""
var title_args: Dictionary = {}         # LocText key_arg_names = title_args.keys()
var best_stars: int = 0
var updated_at: int = 0
var stage: Dictionary = {}              # 카드 그림용 스테이지 사전(읽기 전용)
