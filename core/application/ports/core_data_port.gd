@abstract
class_name CoreDataPort
extends RefCounted
## Core 소유 읽기 전용 데이터(core/data/**, localization/**)의 출처 (ARCHITECTURE §5.14.8, v0.4).
## 실구현 core/infrastructure/data/core_data_loader.gd(CoreDataLoader). 모듈 파일은 ModuleSourcePort만 읽는다.
## 쓰기 메서드 없음. 나열은 ResourceLoader.list_directory()(A1 실측 — 내보낸 빌드).
@abstract func read_core_data(relative_path: String) -> TextReadResult       # "blocks/blocks.json" → res://core/data/blocks/blocks.json
@abstract func list_catalog_locales() -> PackedStringArray                  # res://localization/ 아래 폴더 이름
@abstract func list_catalog_files(locale: String) -> PackedStringArray      # res://localization/<locale>/*.json
@abstract func read_catalog(path: String) -> TextReadResult
