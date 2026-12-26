import engine, songs, sys
MEL={"kalimba","marimba","flute","celesta","harp","glock"}; CH={"felt_piano","rhodes","ukulele","harp","bass","pad"}
seen={}
orig=engine.Song.finish
def fin(self,*a,**k): seen["s"]=self; return self.dry
engine.Song.finish=fin
N="C C# D Eb E F F# G Ab A Bb B".split()
for n,f in songs.ALL.items():
    f(); s=seen["s"]; ev=s.events; bad={}
    for i,m,a,d in ev:
        if i not in MEL or d<0.45: continue
        for j,c,b,e in ev:
            if j not in CH or (i=="harp" and j=="harp"): continue
            ov=min(a+d,b+max(e,1.0))-max(a,b)
            if ov>=0.45 and m-c in (1,13,25) : bad.setdefault((int(a//s.beats)+1,round(a%s.beats,2),i,N[m%12]),set()).add(N[c%12]+("(bass)" if j=="bass" else ""))
    print(n,len(bad)); [print("   bar %d beat %.2f %s %s over %s"%(*k,",".join(sorted(v)))) for k,v in sorted(bad.items())]
