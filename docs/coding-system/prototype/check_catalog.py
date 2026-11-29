#!/usr/bin/env python3
"""Checks blocks.catalog.json against DATA_MODEL section 4 rules + BRIEF section 4 id list (B1 registry rules REG-1..REG-14)."""
import json, re, sys

BRIEF_IDS = ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait", "interact",
             "repeat_times", "repeat_until", "repeat_forever", "if", "if_else", "sense_blocked", "sense_item",
             "sense_goal", "function_define", "function_call", "variable_set", "variable_change", "value_number",
             "value_variable", "op_add", "op_subtract", "op_multiply", "compare_less", "compare_equal",
             "compare_greater", "logic_and", "logic_or", "logic_not"]
BLOCK_TYPES = {"command", "control", "sensor", "function_define", "function_call", "variable", "value", "operator",
               "compare", "logic"}
CATEGORIES = {"motion", "action", "loop", "condition", "function", "variable", "math", "logic"}
OUT = {"command": "none", "control": "none", "function_define": "none", "function_call": "none", "variable": "none",
       "sensor": "boolean", "compare": "boolean", "logic": "boolean", "value": "number", "operator": "number"}
SLOT_NAMES = {"body", "then", "else", "condition", "value", "left", "right", "operand"}
INPUT_TYPES = {"int", "bool", "enum", "function_ref", "variable_ref", "text"}  # text = DMP-1
CONCEPTS = {"sequencing", "loops", "conditionals", "functions", "variables", "problem_solving"}
SHAPES = {"stack", "c_block", "e_block", "reporter", "hexagon", "hat"}
HANDLERS = {
    "command": {"move", "turn", "jump", "interact", "wait"},
    "control": {"repeat_times", "repeat_until", "repeat_forever", "if", "if_else"},
    "sensor": {"blocked", "item", "goal"},
    "function": {"define", "call"},
    "variable": {"set", "change"},
    "expression": {"literal", "variable", "add", "subtract", "multiply", "less", "equal", "greater", "and", "or", "not"},
}
KEY_RE = re.compile(r"^[a-z0-9_]+(\.[a-z0-9_]+){2,}$")
ID_RE = re.compile(r"^[a-z][a-z0-9_]{0,31}$")

def fail(msgs, m):
    msgs.append(m)

def main(path):
    d = json.load(open(path, encoding="utf-8"))
    msgs = []
    assert d["format"] == "boko.blocks" and d["schema_version"] == 1
    ids = [b["block_id"] for b in d["blocks"]]
    if len(ids) != len(set(ids)):
        fail(msgs, "REG-02 duplicate ids")
    if set(ids) != set(BRIEF_IDS):
        fail(msgs, "REG-15 id set != BRIEF: missing=%s extra=%s" % (set(BRIEF_IDS) - set(ids), set(ids) - set(BRIEF_IDS)))
    for b in d["blocks"]:
        bid = b["block_id"]
        if not ID_RE.match(bid): fail(msgs, "REG-01 bad id " + bid)
        for k in ("name_key", "description_key"):
            if not KEY_RE.match(b[k]): fail(msgs, "REG-03 bad key %s %s" % (bid, k))
        if b.get("help_key") is not None and not KEY_RE.match(b["help_key"]): fail(msgs, "REG-03 help " + bid)
        if not b["icon"].startswith("res://"): fail(msgs, "REG-04 icon " + bid)
        if b["block_type"] not in BLOCK_TYPES: fail(msgs, "REG-05 type " + bid)
        if b["category"] not in CATEGORIES: fail(msgs, "REG-05 category " + bid)
        if OUT[b["block_type"]] != b["output"]: fail(msgs, "REG-06 output " + bid)
        ctx = b["placement"]["contexts"]
        if b["block_type"] == "function_define":
            if ctx != ["top_level"]: fail(msgs, "REG-07 define placement")
        elif b["output"] == "none":
            if set(ctx) - {"statement"} or not ctx: fail(msgs, "REG-07 placement " + bid)
        else:
            if ctx != ["expression"]: fail(msgs, "REG-07 placement " + bid)
        ex = b["execution"]; kind = ex["kind"]
        if kind not in HANDLERS: fail(msgs, "REG-08 kind " + bid)
        else:
            op = ex.get("op") or ex.get("command") or ex.get("sensor")
            if op not in HANDLERS[kind]: fail(msgs, "REG-08 op %s %s" % (bid, op))
            if kind == "command":
                ri = ex.get("repeat_input")
                if ri is not None and ri not in [i["name"] for i in b["inputs"]]: fail(msgs, "REG-08 repeat_input " + bid)
        names = [i["name"] for i in b["inputs"]]
        if len(names) != len(set(names)): fail(msgs, "REG-09 dup input " + bid)
        for i in b["inputs"]:
            t = i["type"]
            if t not in INPUT_TYPES: fail(msgs, "REG-09 input type %s %s" % (bid, t))
            if t in ("int", "bool", "enum") and "default" not in i: fail(msgs, "REG-09 default missing %s.%s" % (bid, i["name"]))
            if t == "int":
                lo, hi, df = i.get("min"), i.get("max"), i.get("default")
                if lo is not None and hi is not None and not (lo <= df <= hi): fail(msgs, "REG-09 default out of range " + bid)
                if not (-9999 <= lo <= 9999 and -9999 <= hi <= 9999): fail(msgs, "REG-09 range beyond int range " + bid)
            if t == "enum" and (not i.get("values") or i["default"] not in i["values"]): fail(msgs, "REG-09 enum " + bid)
            if i.get("accepts_expression") and i.get("expression_type") not in ("number", "boolean"): fail(msgs, "REG-09 expr type " + bid)
            if i.get("label_key") and not KEY_RE.match(i["label_key"]): fail(msgs, "REG-03 input label " + bid)
        sn = [s["name"] for s in b["slots"]]
        if len(sn) != len(set(sn)): fail(msgs, "REG-10 dup slot " + bid)
        for s in b["slots"]:
            if s["name"] not in SLOT_NAMES: fail(msgs, "REG-10 slot name " + bid)
            if s["kind"] == "expression":
                if s.get("expects") not in ("boolean", "number"): fail(msgs, "REG-10 expects " + bid)
                for t in s["accepts_block_types"]:
                    if OUT[t] != s["expects"]: fail(msgs, "REG-11 accepts %s %s" % (bid, t))
            else:
                for t in s["accepts_block_types"]:
                    if OUT[t] != "none" or t == "function_define": fail(msgs, "REG-11 stmt accepts %s %s" % (bid, t))
        if not (1 <= b["level"] <= 5): fail(msgs, "REG-12 level " + bid)
        if set(b["concepts"]) - CONCEPTS: fail(msgs, "REG-12 concepts " + bid)
        if b["ui"]["shape"] not in SHAPES: fail(msgs, "REG-13 shape " + bid)
        av = b["availability"]
        if not re.match(r"^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$", av["since_core"]): fail(msgs, "REG-14 semver " + bid)
    # BRIEF level check
    lv = {b["block_id"]: b["level"] for b in d["blocks"]}
    expect = {1: BRIEF_IDS[0:7], 2: BRIEF_IDS[7:10], 3: BRIEF_IDS[10:15], 4: BRIEF_IDS[15:27], 5: BRIEF_IDS[27:30]}
    for L, lst in expect.items():
        for x in lst:
            if lv.get(x) != L: fail(msgs, "REG-16 level mismatch vs BRIEF %s" % x)
    print("CATALOG_CHECK blocks=%d issues=%d" % (len(ids), len(msgs)))
    for m in msgs: print("  ", m)
    return 1 if msgs else 0

if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
