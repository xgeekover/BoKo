class_name ModuleAssetStats
extends RefCounted
## FULL F4 자산 예산 검사(MODULE_SYSTEM §3.4.9 SIZE_ASSET_LARGE·SIZE_MODULE_LARGE·SIZE_THUMBNAIL — 값은 PERFORMANCE_PLAN)의 크기 출처.
## ModuleSourcePort에는 파일 크기·그림 크기 질의가 없다(ARCHITECTURE §5.5) — 텍스트로 읽으면 바이너리 자산에서 UTF-8 해석 오류가 난다.
## 그래서 FULL을 조립하는 쪽(모듈 검증 CLI)이 ValidationOptions.asset_stats로 넣는다(P4-M, 메모 N-M04 — 정본 포트 추가는 변경 요청).
## 이 기본 구현은 "모름"(−1·ZERO)을 돌려준다 = 그 파일 예산 검사를 건너뛴다.


## path = 출처 경로(예: res://modules/<id>/assets/ui/thumbnail.png). 모르면 −1
func file_size(_path: String) -> int:
	return -1


## 그림 크기(픽셀). 모르거나 그림이 아니면 Vector2i.ZERO
func image_size(_path: String) -> Vector2i:
	return Vector2i.ZERO
