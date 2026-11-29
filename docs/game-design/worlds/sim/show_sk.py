from sketches import S
for mod,loc,st,seq,kw in S:
    print(mod,loc,st["board"]["size"],"start",st["actor"]["start"])
    for r in st["board"]["tiles"]: print("   |"+r+"|")
