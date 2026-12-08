extends RawDirModuleSource
## [테스트 도우미 — tests/support 전용, MODULE_SYSTEM §12.2] 가져오기 하지 않는 원본 트리(`tests/fixtures/modules_text/`·`docs/module-system/examples/` —
## `.gdignore`라 ResourceLoader가 모르는 폴더)를 읽는 모듈 출처.
## **(P4-FT — Queen D-087 · D-076 Q-S8 "단계 6 합침") 얇은 래퍼**: 몸통 = 제품 도구 `RawDirModuleSource`(tools/module_validator/raw_dir_module_source.gd —
## 모듈 검증 CLI `--source raw`, MODULE_SYSTEM §9.1)를 그대로 쓴다 — 시험과 CLI가 같은 원본 트리 출처를 본다(같은 동작을 두 벌 두지 않는다).
## 쓰는 쪽(preload `RawDir.new(root[, source_id, trust_level])`)은 그대로 둔다. 새 시험은 `RawDirModuleSource`를 바로 써도 된다.
## 전과 다른 점 하나: 옛 도우미는 나열에서 `.import`·`.uid` 옆 파일을 뺐고, 도구 것은 원본 트리에 있으면 준다(지금 이 도우미를 쓰는 시험
## — MT-180·181 씬 검사 · 출처 단순 동작 — 은 그 파일을 나열하지 않는다: 메모 PHASE4_NOTES_FT).
## class_name 없음(R-10 — 이름은 도구 클래스 하나).
