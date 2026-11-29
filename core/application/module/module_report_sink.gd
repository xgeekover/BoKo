@abstract
class_name ModuleReportSink
extends RefCounted
## 모듈 보고(`boko.module_report`)를 내보내는 곳(MODULE_SYSTEM §1.4 (5)·§4.1 — 계층 application/module, ARCHITECTURE §3.3).
## 실구현: core/infrastructure/module/file_module_report_sink.gd(`user://logs/module_report.json`). 쓰기 실패는 로그만(게임 계속).
## 단일 인스턴스 잠금이 held면 CompositionRoot가 이 싱크를 넣지 않는다(null — §4.2 "두 번째 인스턴스는 BoKo 파일에 쓰지 않는다").
@abstract func write(report: ModuleLoadReport) -> Error
