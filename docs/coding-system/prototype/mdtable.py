import json,sys
d=json.load(open(sys.argv[1],encoding="utf-8"))
ko=json.load(open(sys.argv[2],encoding="utf-8")); en=json.load(open(sys.argv[3],encoding="utf-8"))
def inp(b):
    out=[]
    for i in b["inputs"]:
        t=i["type"]; s="`%s`: %s"%(i["name"],t)
        if t=="int": s+=" %s~%s, 기본 %s"%(i["min"],i["max"],i["default"])
        if t=="enum": s+=" (%d개 프리셋), 기본 `%s`"%(len(i["values"]),i["default"].split(".")[-1])
        if t=="text": s+=" ≤%d자, 선택"%i["max_length"]
        if t in("function_ref","variable_ref"): s+=", 필수(기본 없음)"
        if i.get("accepts_expression"): s+=", 식 허용(%s)"%i["expression_type"]
        out.append(s)
    return "<br>".join(out) or "—"
def conn(b):
    s="놓이는 곳: "+"/".join(b["placement"]["contexts"])
    for sl in b["slots"]:
        if sl["kind"]=="statements": s+="<br>슬롯 `%s`: 문장 목록(비어도 됨)"%sl["name"]
        else: s+="<br>슬롯 `%s`: %s 식 1개(필수)"%(sl["name"],sl["expects"])
    return s
def exe(b):
    e=b["execution"]; k=e["kind"]
    if k=="command":
        a=",".join("%s=%s"%kv for kv in e["args"].items())
        s="`command:%s`"%e["command"]+(" {%s}"%a if a else "")
        if e.get("repeat_input"): s+=" × `%s` 단위"%e["repeat_input"]
        return s
    if k=="sensor": return "`sensor:%s` → `sense()`"%e["sensor"]
    return "`%s:%s`"%(k,e["op"])
print("| # | block_id | 표시 이름 ko / en (`name_key`) | 설명 ko (`description_key`) | 유형 · 카테고리 · 출력 · 모양 | 입력 파라미터 (타입·범위·기본값) | 허용 연결 관계 | 실행 명령 (`execution`) | 레벨 · 개념 | 집계 |")
print("|---|---|---|---|---|---|---|---|---|---|")
for n,b in enumerate(d["blocks"],1):
    bid=b["block_id"]
    print("| %d | `%s` | %s / %s | %s | %s · %s · %s · %s | %s | %s | %s | L%d · %s | %s |"%(
        n,bid,ko[b["name_key"]],en[b["name_key"]],ko[b["description_key"]],
        b["block_type"],b["category"],b["output"],b["ui"]["shape"],inp(b),conn(b),exe(b),b["level"],
        ", ".join(b["concepts"]),"센다" if b["counts_as_block"] else "**안 셈**"))
