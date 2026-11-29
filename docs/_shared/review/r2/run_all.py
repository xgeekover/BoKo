#!/usr/bin/env python3
"""R2 검토 스크립트 일괄 실행 (읽기 전용 — 출력은 docs/_shared/review/r2/out/ 에만 쓴다).

    python3 docs/_shared/review/r2/run_all.py

1. req_coverage.py — Must REQ가 PRD "담당 문서"에 인용되는가 (R2-011 근거)
2. text_length.py  — W1 문구·실패 예문 길이 vs UI_UX_SPEC §1.3·UX-R13 (R2-015 근거)
3. adr_map.py      — ADR 형식 5절 + D-번호 인용 대조 (R2-006·R2-010 근거)
표준 라이브러리만 쓴다(Python 3.10+). 프로젝트 루트 어디서 실행해도 경로는 이 파일 기준으로 잡는다.
"""
import runpy
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
for name in ("req_coverage.py", "text_length.py", "adr_map.py"):
    print(f"\n===== {name} =====")
    sys.argv = [str(HERE / name)]
    try:
        runpy.run_path(str(HERE / name), run_name="__main__")
    except SystemExit as e:
        if e.code not in (None, 0):
            raise
print(f"\n출력 폴더: {HERE / 'out'}")
