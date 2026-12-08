class_name FileAssetStats
extends ModuleAssetStats
## FULL F4 자산 예산의 크기 출처 — 모듈 검증 CLI 전용(tools, FileAccess). MODULE_SYSTEM §3.4.9 SIZE_*·§3.10(값은 PERFORMANCE_PLAN).
## 그림 크기: PNG는 IHDR 머리(바이트 16~23 — 빅엔디언)만 읽는다(엔진 디코드 없음), 그 밖(jpg·webp)은 Image.load_*_from_buffer.
## 읽지 못하면 "모름"(−1·ZERO) — 그 검사를 건너뛴다. P4-M(메모 N-M04).

const PNG_SIGNATURE: Array[int] = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]


func file_size(path: String) -> int:
	if not FileAccess.file_exists(path):
		return -1
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return -1
	var n: int = f.get_length()
	f.close()
	return n


func image_size(path: String) -> Vector2i:
	if not FileAccess.file_exists(path):
		return Vector2i.ZERO
	var ext: String = path.get_extension().to_lower()
	if ext == "png":
		var f: FileAccess = FileAccess.open(path, FileAccess.READ)
		if f == null:
			return Vector2i.ZERO
		var head: PackedByteArray = f.get_buffer(24)
		f.close()
		if head.size() < 24:
			return Vector2i.ZERO
		for i: int in range(PNG_SIGNATURE.size()):
			if head[i] != PNG_SIGNATURE[i]:
				return Vector2i.ZERO
		return Vector2i(_be32(head, 16), _be32(head, 20))
	if ext == "jpg" or ext == "jpeg" or ext == "webp":
		var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
		var img := Image.new()
		var err: Error = img.load_jpg_from_buffer(bytes) if ext != "webp" else img.load_webp_from_buffer(bytes)
		return Vector2i(img.get_width(), img.get_height()) if err == OK else Vector2i.ZERO
	return Vector2i.ZERO


static func _be32(b: PackedByteArray, at: int) -> int:
	return (b[at] << 24) | (b[at + 1] << 16) | (b[at + 2] << 8) | b[at + 3]
