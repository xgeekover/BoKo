#!/usr/bin/env python3
"""B1 block catalog generator: one source of truth -> blocks.catalog.json + markdown tables + locale json.
Usage: python3 -I gen_catalog.py <out_dir>
"""
import json, sys, os

STMT = ["command", "control", "function_call", "variable"]
BOOL = ["sensor", "compare", "logic"]
NUM = ["value", "operator"]

def body(name="body"):
    return {"name": name, "kind": "statements", "required": False, "min_items": 0, "max_items": None,
            "accepts_block_types": STMT}

def expr(name, expects):
    return {"name": name, "kind": "expression", "expects": expects, "required": True,
            "accepts_block_types": BOOL if expects == "boolean" else NUM}

FUNC_PRESETS = ["core.func.preset_%s" % c for c in "abcdefgh"]

B = []
def blk(block_id, block_type, category, output, level, concepts, execution, ui, inputs=None, slots=None,
        placement=None, counts=True, help_key=True, names=None):
    if placement is None:
        placement = ["statement"] if output == "none" else ["expression"]
    d = {
        "block_id": block_id,
        "name_key": "core.block.%s.name" % block_id,
        "description_key": "core.block.%s.desc" % block_id,
        "help_key": ("core.block.%s.help" % block_id) if help_key else None,
        "icon": "res://assets/ui/icons/blocks/%s.svg" % block_id,
        "block_type": block_type,
        "category": category,
        "output": output,
        "inputs": inputs or [],
        "slots": slots or [],
        "placement": {"contexts": placement},
        "execution": execution,
        "level": level,
        "concepts": concepts,
        "availability": {"enabled": True, "since_core": "0.1.0", "experimental": False},
        "counts_as_block": counts,
        "ui": {"shape": ui},
    }
    B.append((d, names))

def steps_input(bid):
    return [{"name": "steps", "type": "int", "default": 1, "min": 1, "max": 9,
             "accepts_expression": True, "expression_type": "number",
             "label_key": "core.block.%s.input.steps" % bid}]

# ---------- L1 ----------
blk("move_forward", "command", "motion", "none", 1, ["sequencing"],
    {"kind": "command", "command": "move", "args": {"direction": "forward"}, "repeat_input": "steps"}, "stack",
    inputs=steps_input("move_forward"),
    names=("앞으로 가기", "Move forward",
           "보코가 보고 있는 쪽으로 칸 수만큼 걸어가요.", "Boko walks forward that many tiles."))
blk("move_backward", "command", "motion", "none", 1, ["sequencing"],
    {"kind": "command", "command": "move", "args": {"direction": "backward"}, "repeat_input": "steps"}, "stack",
    inputs=steps_input("move_backward"),
    names=("뒤로 가기", "Move back",
           "보는 쪽은 그대로 두고 뒤로 칸 수만큼 걸어가요.", "Boko steps back that many tiles, still facing the same way."))
blk("turn_left", "command", "motion", "none", 1, ["sequencing"],
    {"kind": "command", "command": "turn", "args": {"turn": "left"}, "repeat_input": None}, "stack",
    names=("왼쪽으로 돌기", "Turn left", "제자리에서 왼쪽으로 한 번(90도) 돌아요.", "Boko turns left once (90°) in place."))
blk("turn_right", "command", "motion", "none", 1, ["sequencing"],
    {"kind": "command", "command": "turn", "args": {"turn": "right"}, "repeat_input": None}, "stack",
    names=("오른쪽으로 돌기", "Turn right", "제자리에서 오른쪽으로 한 번(90도) 돌아요.", "Boko turns right once (90°) in place."))
blk("jump", "command", "motion", "none", 1, ["sequencing"],
    {"kind": "command", "command": "jump", "args": {}, "repeat_input": None}, "stack",
    names=("점프", "Jump", "앞 칸으로 뛰어요. 한 칸 높거나 낮은 곳에도 갈 수 있어요.",
           "Boko jumps to the tile ahead, even one step up or down."))
blk("wait", "command", "action", "none", 1, ["sequencing"],
    {"kind": "command", "command": "wait", "args": {}, "repeat_input": None}, "stack",
    names=("기다리기", "Wait", "그 자리에서 한 박자 쉬어요.", "Boko waits for one beat."))
blk("interact", "command", "action", "none", 1, ["sequencing"],
    {"kind": "command", "command": "interact", "args": {}, "repeat_input": None}, "stack",
    names=("상호작용", "Use hand",
           "발밑이나 바로 앞에 있는 것을 손으로 써요: 줍기, 스위치 누르기, 문 열기, 건네주기.",
           "Boko uses a hand on what is underfoot or just ahead: pick up, press, open, give."))
# ---------- L2 ----------
blk("repeat_times", "control", "loop", "none", 2, ["loops"],
    {"kind": "control", "op": "repeat_times"}, "c_block",
    inputs=[{"name": "count", "type": "int", "default": 2, "min": 0, "max": 20,
             "accepts_expression": True, "expression_type": "number",
             "label_key": "core.block.repeat_times.input.count"}],
    slots=[body()],
    names=("N번 반복", "Repeat N times", "안에 넣은 블록을 정한 횟수만큼 되풀이해요.", "Runs the blocks inside that many times."))
blk("repeat_until", "control", "loop", "none", 2, ["loops", "conditionals"],
    {"kind": "control", "op": "repeat_until"}, "c_block",
    slots=[expr("condition", "boolean"), body()],
    names=("~할 때까지 반복", "Repeat until",
           "조건이 '예'가 될 때까지 안의 블록을 되풀이해요. 처음부터 '예'면 한 번도 하지 않아요.",
           "Repeats the blocks inside until the condition is yes. If it is yes at the start, it does nothing."))
blk("repeat_forever", "control", "loop", "none", 2, ["loops"],
    {"kind": "control", "op": "repeat_forever"}, "c_block",
    slots=[body()],
    names=("계속 반복", "Repeat forever",
           "안의 블록을 계속 되풀이해요. 목표를 이루면 거기서 끝나요.",
           "Keeps repeating the blocks inside. It stops when the goal is reached."))
# ---------- L3 ----------
blk("if", "control", "condition", "none", 3, ["conditionals"],
    {"kind": "control", "op": "if"}, "c_block",
    slots=[expr("condition", "boolean"), body("then")],
    names=("만약", "If", "조건이 '예'일 때만 안의 블록을 해요.", "Runs the blocks inside only when the condition is yes."))
blk("if_else", "control", "condition", "none", 3, ["conditionals"],
    {"kind": "control", "op": "if_else"}, "e_block",
    slots=[expr("condition", "boolean"), body("then"), body("else")],
    names=("만약-아니면", "If / else", "조건이 '예'면 위쪽을, '아니요'면 아래쪽을 해요.",
           "Yes runs the top part; no runs the bottom part."))
blk("sense_blocked", "sensor", "condition", "boolean", 3, ["conditionals"],
    {"kind": "sensor", "sensor": "blocked"}, "hexagon",
    names=("앞이 막혔나?", "Way blocked?",
           "바로 앞 칸으로 걸어갈 수 없으면 '예'예요. 벽·바위·닫힌 문·구멍·물·높이가 다른 칸이 그래요.",
           "Yes if Boko cannot walk to the tile ahead: wall, rock, closed door, hole, water, or a different height."))
blk("sense_item", "sensor", "condition", "boolean", 3, ["conditionals"],
    {"kind": "sensor", "sensor": "item"}, "hexagon",
    names=("아이템 위인가?", "On an item?", "발밑에 주울 수 있는 것(보석·열쇠·소포·연료)이 있으면 '예'예요.",
           "Yes if there is something to pick up underfoot (gem, key, package, fuel)."))
blk("sense_goal", "sensor", "condition", "boolean", 3, ["conditionals"],
    {"kind": "sensor", "sensor": "goal"}, "hexagon",
    names=("목표에 도착했나?", "At the goal?", "목표 칸 위에 있거나, 미션 목표를 모두 이뤘으면 '예'예요.",
           "Yes if Boko is on a goal tile or every mission goal is done."))
# ---------- L4 ----------
blk("function_define", "function_define", "function", "none", 4, ["functions"],
    {"kind": "function", "op": "define"}, "hat",
    inputs=[{"name": "function_id", "type": "function_ref"},
            {"name": "label_key", "type": "enum", "values": FUNC_PRESETS, "default": FUNC_PRESETS[0],
             "label_key": "core.block.function_define.input.label_key"},
            {"name": "label", "type": "text", "max_length": 12}],
    slots=[body()], placement=["top_level"],
    names=("함수 만들기", "Make a function", "블록 묶음에 이름을 붙여 둬요. 만들기만 해서는 실행되지 않아요.",
           "Gives a group of blocks a name. Making it does not run it."))
blk("function_call", "function_call", "function", "none", 4, ["functions"],
    {"kind": "function", "op": "call"}, "stack",
    inputs=[{"name": "function_id", "type": "function_ref", "label_key": "core.block.function_call.input.function_id"}],
    names=("함수 부르기", "Call function", "만들어 둔 함수의 블록을 실행하고, 끝나면 다음 블록으로 돌아와요.",
           "Runs the blocks of a function you made, then comes back to the next block."))
blk("variable_set", "variable", "variable", "none", 4, ["variables"],
    {"kind": "variable", "op": "set"}, "stack",
    inputs=[{"name": "variable_id", "type": "variable_ref", "label_key": "core.block.variable_set.input.variable_id"}],
    slots=[expr("value", "number")],
    names=("변수 정하기", "Set variable", "변수에 새 숫자를 넣어요.", "Puts a new number into a variable."))
blk("variable_change", "variable", "variable", "none", 4, ["variables"],
    {"kind": "variable", "op": "change"}, "stack",
    inputs=[{"name": "variable_id", "type": "variable_ref", "label_key": "core.block.variable_change.input.variable_id"}],
    slots=[expr("value", "number")],
    names=("변수 바꾸기", "Change variable", "변수에 숫자를 더해요. 음수를 넣으면 줄어요.",
           "Adds a number to a variable. A negative number makes it smaller."))
blk("value_number", "value", "math", "number", 4, ["variables"],
    {"kind": "expression", "op": "literal"}, "reporter",
    inputs=[{"name": "value", "type": "int", "default": 1, "min": -99, "max": 99,
             "label_key": "core.block.value_number.input.value"}],
    counts=False,
    names=("숫자", "Number", "숫자 하나예요.", "A number."))
blk("value_variable", "value", "variable", "number", 4, ["variables"],
    {"kind": "expression", "op": "variable"}, "reporter",
    inputs=[{"name": "variable_id", "type": "variable_ref", "label_key": "core.block.value_variable.input.variable_id"}],
    names=("변수 값", "Variable value", "변수에 지금 들어 있는 숫자예요.", "The number a variable holds right now."))
for bid, op, ko, en, kd, ed in [
    ("op_add", "add", "더하기", "Add", "두 숫자를 더해요.", "Adds two numbers."),
    ("op_subtract", "subtract", "빼기", "Subtract", "앞 숫자에서 뒤 숫자를 빼요.", "Takes the second number away from the first."),
    ("op_multiply", "multiply", "곱하기", "Multiply", "두 숫자를 곱해요.", "Multiplies two numbers.")]:
    blk(bid, "operator", "math", "number", 4, ["variables"], {"kind": "expression", "op": op}, "reporter",
        slots=[expr("left", "number"), expr("right", "number")], names=(ko, en, kd, ed))
for bid, op, ko, en, kd, ed in [
    ("compare_less", "less", "작다(<)", "Less than", "앞 숫자가 뒤 숫자보다 작으면 '예'예요.", "Yes if the first number is smaller."),
    ("compare_equal", "equal", "같다(=)", "Equals", "두 숫자가 같으면 '예'예요.", "Yes if the two numbers are the same."),
    ("compare_greater", "greater", "크다(>)", "Greater than", "앞 숫자가 뒤 숫자보다 크면 '예'예요.", "Yes if the first number is bigger.")]:
    blk(bid, "compare", "math", "boolean", 4, ["variables", "conditionals"], {"kind": "expression", "op": op}, "hexagon",
        slots=[expr("left", "number"), expr("right", "number")], names=(ko, en, kd, ed))
# ---------- L5 ----------
blk("logic_and", "logic", "logic", "boolean", 5, ["conditionals", "problem_solving"],
    {"kind": "expression", "op": "and"}, "hexagon",
    slots=[expr("left", "boolean"), expr("right", "boolean")],
    names=("그리고", "And", "두 조건이 모두 '예'일 때만 '예'예요.", "Yes only when both are yes."))
blk("logic_or", "logic", "logic", "boolean", 5, ["conditionals", "problem_solving"],
    {"kind": "expression", "op": "or"}, "hexagon",
    slots=[expr("left", "boolean"), expr("right", "boolean")],
    names=("또는", "Or", "둘 중 하나라도 '예'면 '예'예요.", "Yes when at least one is yes."))
blk("logic_not", "logic", "logic", "boolean", 5, ["conditionals", "problem_solving"],
    {"kind": "expression", "op": "not"}, "hexagon",
    slots=[expr("operand", "boolean")],
    names=("아니다", "Not", "'예'를 '아니요'로, '아니요'를 '예'로 바꿔요.", "Turns yes into no, and no into yes."))

def main(out_dir):
    blocks = [d for d, _ in B]
    catalog = {
        "format": "boko.blocks",
        "schema_version": 1,
        "x_source": "docs/coding-system/CODING_ENGINE.md section 1 (B1, Phase 0). Generated - edit the generator, not this file.",
        "blocks": blocks,
    }
    with open(os.path.join(out_dir, "blocks.catalog.json"), "w", encoding="utf-8") as f:
        json.dump(catalog, f, ensure_ascii=False, indent=2)
        f.write("\n")
    # locale
    for loc, idx_name, idx_desc in (("ko", 0, 2), ("en", 1, 3)):
        msgs = {}
        for d, names in B:
            msgs[d["name_key"]] = names[idx_name]
            msgs[d["description_key"]] = names[idx_desc]
        json.dump(msgs, open(os.path.join(out_dir, "_names_%s.json" % loc), "w", encoding="utf-8"),
                  ensure_ascii=False, indent=2)
    print("blocks:", len(blocks))

if __name__ == "__main__":
    main(sys.argv[1])
