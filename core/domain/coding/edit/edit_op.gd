class_name EditOp
extends RefCounted
## [P3 단계 0 스텁 — 구현 P3-A] 편집 연산(명령 패턴 — CODING_ENGINE §3.2, ADR-0014). ProgramModel.apply(op)로만 적용한다.
## 연산 종류(정본 표 ED-INS·ED-MOV·ED-DEL·ED-SET·ED-WRAP·ED-UNWRAP·ED-DUP·ED-FN·ED-VAR·ED-BATCH)와 인수는 §3.2 표가 정본이다.
## GDScript 모양(하위 클래스 또는 종류 값 + 정적 생성자)·종류 값·"함수 삭제" 연산 이름은 정본에 없다 →
## PHASE3_NOTES_S "계약 변경 요청" CR-1. Queen 결정 전에는 이 기반 클래스만 둔다(ProgramModel.apply·can_apply 시그니처용).
