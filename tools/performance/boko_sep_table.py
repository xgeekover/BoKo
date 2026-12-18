"""BUG-0064 재측정 표(P6-M — PHASE6_STEP4_BRIEF 6 · D-121) — 표준 라이브러리만, `python3 -I`.
대본 p6_boko(tools/development/auto_playcheck/run_p4_flow.sh --plan p6_boko [--size 1920x1080])의 stdout.log에서 `BOKO_SEP ` 줄을 읽어:
  ① 월드 × 자리(허브 · 퍼즐) × 몸 색 표 — 창 크기마다(가장자리 |ΔL*| 중앙값 · p10, 가장자리 ΔE00 중앙값 · p10, 영역 ΔE00(몸 ↔ 둘레 바닥),
     몸 화소 수, 판정(옛 제안 문턱 PASS/FAIL 또는 INVALID))
  ② 규칙 ② 후보(아래 RULES)마다 통과 수 — 전체 · 창 크기 × 자리, 떨어진 (월드, 자리, 색)
  ③ 줄인 원자료 boko_sep_rows.json(줄마다 숫자 전부)
판정 스크립트가 아니다(규칙 ②는 Queen이 정한다 — 후보와 지금 통과 수만 보인다).
사용: python3 -I tools/performance/boko_sep_table.py <이름>=<stdout.log> [<이름>=<stdout.log> …] --out <출력 폴더>
      (이름 = 창 크기 꼬리표, 예: 1280x720=build/evidence/P6M/boko_sep/stdout.log)
"""
import json
import os
import sys

RULES = [
    ("old", "옛 제안(P6-D): 가장자리 ΔL* 절댓값 중앙값 ≥ 15 그리고 p10 ≥ 5", lambda r: r["dl_med"] >= 15 and r["dl_p10"] >= 5),
    ("E1", "가장자리 ΔE00 중앙값 ≥ 20 그리고 p10 ≥ 10", lambda r: r["de_med"] >= 20 and r["de_p10"] >= 10),
    ("E2", "가장자리 ΔE00 중앙값 ≥ 25 그리고 p10 ≥ 13", lambda r: r["de_med"] >= 25 and r["de_p10"] >= 13),
    ("R1", "가장자리 ΔE00 p10 ≥ 13 그리고 영역 ΔE00(몸 ↔ 둘레 바닥) ≥ 12", lambda r: r["de_p10"] >= 13 and r["region_de"] >= 12),
    ("R2", "영역 ΔE00(몸 ↔ 둘레 바닥) ≥ 10", lambda r: r["region_de"] >= 10),
]
WORLD_ORDER = ["adventure_island", "robo_factory", "mystery_forest", "space_adventure"]
COLOR_ORDER = ["coral", "lavender", "ocean", "berry", "gold"]


def parse(tag, path):
    rows = []
    with open(path, encoding="utf-8") as f:
        for line in f:
            if not line.startswith("BOKO_SEP "):
                continue
            p = line.split()
            r = {"size": tag, "world": p[1], "where": p[2], "color": p[3].replace("core.cos_color_", "")}
            for kv in p[4:]:
                if "=" not in kv:
                    continue
                k, v = kv.split("=", 1)
                try:
                    r[k] = float(v)
                except ValueError:
                    r[k] = v
            if "de_med" not in r:          # 옛 도구 줄(ΔE00 없음)은 세지 않는다
                continue
            rows.append(r)
    return rows


def main(argv):
    if "--out" not in argv:
        print("usage: boko_sep_table.py <size>=<stdout.log>... --out <dir>", file=sys.stderr)
        return 2
    i = argv.index("--out")
    out = argv[i + 1]
    srcs = [a for a in argv[:i] + argv[i + 2:] if "=" in a]
    rows = []
    for s in srcs:
        tag, path = s.split("=", 1)
        rows.extend(parse(tag, path))
    os.makedirs(out, exist_ok=True)
    sizes = sorted({r["size"] for r in rows})
    md = ["# BUG-0064 재측정 표(boko_sep_table.py — M4-DEV 참고(기준 기기 아님))", ""]
    md.append("줄 수 %d · INVALID %d · 창 크기 %s" % (len(rows), sum(1 for r in rows if r.get("proposed") == "INVALID"), " · ".join(sizes)))
    md.append("")
    md.append("칸 = `ΔL* 절댓값 중앙값 / p10 · ΔE00 중앙값 / p10 · 영역 ΔE00 · 몸 px · 판정(옛 제안)` (가장자리 = 몸 가면 테두리 안팎 2 px 쌍, 영역 = 몸 평균색 ↔ 몸에서 3~10 px 고리 바닥 평균색)")
    md.append("")
    for size in sizes:
        md.append("## 창 %s" % size)
        md.append("")
        md.append("| 월드 | 자리 | " + " | ".join(COLOR_ORDER) + " |")
        md.append("|---|---|" + "---|" * len(COLOR_ORDER))
        for w in WORLD_ORDER:
            for where in ("hub", "puzzle"):
                cells = []
                for c in COLOR_ORDER:
                    m = [r for r in rows if r["size"] == size and r["world"] == w and r["where"] == where and r["color"] == c]
                    if not m:
                        cells.append("—")
                        continue
                    r = m[0]
                    cells.append("%.1f / %.1f · %.1f / %.1f · %.1f · %d · %s" % (r["dl_med"], r["dl_p10"], r["de_med"], r["de_p10"], r["region_de"],
                                                                         int(r["body_px"]), r.get("proposed")))
                md.append("| %s | %s | %s |" % (w, "허브" if where == "hub" else "퍼즐", " | ".join(cells)))
        md.append("")
    md.append("## 규칙 ② 후보 — 지금 통과 수")
    md.append("")
    groups = [(s, wh) for s in sizes for wh in ("hub", "puzzle")]
    md.append("| 후보 | 규칙 | 전체 | " + " | ".join("%s %s" % (s, "허브" if wh == "hub" else "퍼즐") for s, wh in groups) + " | 떨어진 (월드 · 자리 · 색) |")
    md.append("|---|---|---|" + "---|" * len(groups) + "---|")
    rules_out = {}
    for rid, text, f in RULES:
        valid = [r for r in rows if r.get("proposed") != "INVALID"]
        ok = [r for r in valid if f(r)]
        per = []
        for s, wh in groups:
            g = [r for r in valid if r["size"] == s and r["where"] == wh]
            per.append("%d/%d" % (sum(1 for r in g if f(r)), len(g)))
        fails = sorted({"%s %s %s" % (r["world"], r["where"], r["color"]) for r in valid if not f(r)})
        rules_out[rid] = {"rule": text, "pass": len(ok), "of": len(valid), "per": dict(zip(["%s|%s" % g for g in groups], per)), "fails": fails}
        md.append("| %s | %s | %d/%d | %s | %s |" % (rid, text, len(ok), len(valid), " | ".join(per),
                                                 "; ".join(fails) if len(fails) <= 12 else "%d개 — 표 참고" % len(fails)))
    md.append("")
    for k in ("dl_med", "dl_p10", "de_med", "de_p10", "region_de", "behind_de"):
        v = sorted(r[k] for r in rows)
        if v:
            md.append("- %s: 최소 %.1f · 중앙값 %.1f · 최대 %.1f" % (k, v[0], v[len(v) // 2], v[-1]))
    with open(os.path.join(out, "boko_sep_table.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(md) + "\n")
    with open(os.path.join(out, "boko_sep_rows.json"), "w", encoding="utf-8") as f:
        json.dump({"format": "boko.boko_sep_rows", "rows": rows, "rules": rules_out}, f, ensure_ascii=False, indent=1, sort_keys=True)
    print("BOKO_SEP_TABLE rows=%d invalid=%d " % (len(rows), sum(1 for r in rows if r.get("proposed") == "INVALID"))
          + " ".join("%s=%d/%d" % (k, v["pass"], v["of"]) for k, v in rules_out.items()))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
