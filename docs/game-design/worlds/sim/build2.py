"""확장 DSL -> boko.program AST (반복·조건·함수·변수). W2~W4 스케치 점검용."""


def build2(seq, functions=None, variables=None, locked_functions=False):
    """locked_functions=True: 함수 정의를 잠긴 시작 블록으로(팔레트 밖이어도 허용 — DATA_MODEL §7.2 starter_program)."""
    c = [0]

    def nid():
        c[0] += 1
        return "n%d" % c[0]

    def expr(e):
        if isinstance(e, int):
            return {"node_id": nid(), "block_id": "value_number", "params": {"value": e}}
        op = e[0]
        if op == "var":
            return {"node_id": nid(), "block_id": "value_variable", "params": {"variable_id": e[1]}}
        if op in ("blocked", "item", "goal"):
            return {"node_id": nid(), "block_id": "sense_" + op}
        bin_ = {"add": "op_add", "sub": "op_subtract", "mul": "op_multiply", "lt": "compare_less",
                "eq": "compare_equal", "gt": "compare_greater", "and": "logic_and", "or": "logic_or"}
        if op in bin_:
            return {"node_id": nid(), "block_id": bin_[op], "left": expr(e[1]), "right": expr(e[2])}
        if op == "not":
            return {"node_id": nid(), "block_id": "logic_not", "operand": expr(e[1])}
        raise ValueError(op)

    def lit_or_expr(v):
        return v if isinstance(v, int) else expr(v)

    def st(item):
        op = item[0]
        simple = {"left": "turn_left", "right": "turn_right", "jump": "jump", "wait": "wait", "interact": "interact"}
        if op in simple:
            return {"node_id": nid(), "block_id": simple[op]}
        if op in ("fwd", "back"):
            n = {"node_id": nid(), "block_id": "move_forward" if op == "fwd" else "move_backward"}
            n["params"] = {"steps": lit_or_expr(item[1]) if len(item) > 1 else 1}
            return n
        if op == "repeat":
            n = {"node_id": nid(), "block_id": "repeat_times", "params": {"count": lit_or_expr(item[1])}}
            n["body"] = [st(x) for x in item[2]]
            return n
        if op == "forever":
            n = {"node_id": nid(), "block_id": "repeat_forever"}
            n["body"] = [st(x) for x in item[1]]
            return n
        if op == "until":
            n = {"node_id": nid(), "block_id": "repeat_until"}
            n["condition"] = expr(item[1])
            n["body"] = [st(x) for x in item[2]]
            return n
        if op == "if":
            n = {"node_id": nid(), "block_id": "if"}
            n["condition"] = expr(item[1])
            n["then"] = [st(x) for x in item[2]]
            return n
        if op == "ifelse":
            n = {"node_id": nid(), "block_id": "if_else"}
            n["condition"] = expr(item[1])
            n["then"] = [st(x) for x in item[2]]
            n["else"] = [st(x) for x in item[3]]
            return n
        if op == "call":
            return {"node_id": nid(), "block_id": "function_call", "params": {"function_id": item[1]}}
        if op == "set":
            return {"node_id": nid(), "block_id": "variable_set", "params": {"variable_id": item[1]}, "value": expr(item[2])}
        if op == "change":
            return {"node_id": nid(), "block_id": "variable_change", "params": {"variable_id": item[1]}, "value": expr(item[2])}
        raise ValueError(op)

    funcs = []
    for fid, body in (functions or []):
        fd = {"node_id": nid(), "block_id": "function_define", "params": {"function_id": fid},
              "body": [st(x) for x in body]}
        if locked_functions:
            fd["locked"] = True
        funcs.append(fd)
    main = [st(x) for x in seq]
    return {"format": "boko.program", "schema_version": 1, "next_node_seq": c[0] + 1,
            "variables": [{"variable_id": v, "initial": 0} for v in (variables or [])],
            "functions": funcs, "main": main}
