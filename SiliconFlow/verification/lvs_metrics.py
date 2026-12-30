import sys,klayout.db as db,collections
from pathlib import Path
p=Path(sys.argv[1])
lvs=db.LayoutVsSchematic()
lvs.read(str(p/'lvs.lvsdb'))
x=lvs.xref()
for kind in ('net','device','subcircuit','pin'):
    counters=collections.Counter()
    for pair in x.each_circuit_pair():
        for item in getattr(x,'each_'+kind+'_pair')(pair):
            counters[str(item.status())]+=1
            if item.first() is None: counters['absent_layout']+=1
            if item.second() is None: counters['absent_schematic']+=1
    print(kind,dict(counters))
for pair in x.each_circuit_pair():
    problems=[item for item in x.each_net_pair(pair) if str(item.status())=='Mismatch']
    if problems:
        print(pair.first().name if pair.first() else '?',len(problems),'net mismatches')
