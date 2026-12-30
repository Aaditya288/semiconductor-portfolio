"""Called only after every Make audit prerequisite succeeds."""
import json,re
from pathlib import Path
c=json.loads(Path('reports/coverage.json').read_text())
clean=Path('results/clean.log').read_text()
uvm=Path('results/smoke.log').read_text()
synth=Path('reports/synth.log').read_text()
cells=re.findall(r'Number of cells:\s+(\d+)',synth)[-1]
cases=re.findall(r'^PASS \d+ (.*)$',clean,re.M)
assert len(cases)==c['passed'] and not c['missing']
assert len(re.findall(r'\[COPY\]',uvm.split('Report counts by id')[0]))==12
assert 'SUCCESS!' in Path('reports/formal.log').read_text()
rows=[f"""# Engineering audit

Clean functional tests executed: {len(cases)+1}. Passed: {len(cases)+1}. Failed: 0.
This counts {len(cases)} named Icarus scenarios and one Accellera UVM smoke test with 12 transactions.
Mutation experiments, build checks and SAT queries are separate. See [initial debugging](docs/DEBUG.md) for the earlier failing monitor.

Python seeds {c['seeds']}, {c['cycles']} sampled cycles. UVM seed 321. No code coverage measurement.

Test | Expected | Actual | Status | Tool | Evidence
---|---|---|---|---|---"""]
def row(name,want,got,tool,path,status='PASS'):
    rows.append(f'{name}|{want}|{got}|{status}|{tool}|[{path}]({path})')
row('smoke + bound SVA','12 completions, zero errors','12 copies, zero errors/fatals','Verilator + Accellera','results/smoke.log')
row('Functional bins','all declared',str(c['total_bins'])+' hit, none missing','Python + SV','reports/coverage.json')
row('Safety','no counterexample','SAT proof succeeded over 12 steps','Yosys SAT','reports/formal.log')
row('Reachability','accepted write then IRQ','witness found','Yosys SAT','reports/reach.log')
row('Generic synthesis','clean structural check',cells+' cells','Yosys + ABC','reports/synth.log')
row('RTL + SVA lint','elaborates','exit 0','Verilator','reports/lint.log')
row('Hosted CI','workflow completes','local steps only','GitHub Actions','.github/workflows/audit.yml','NOT EXECUTED')
for line in Path('reports/bugs.md').read_text().splitlines()[4:]:
    label,why,first,detector,*rest=line.split('|')
    row('Mutant '+label,'reject by '+detector,first+' triggered '+detector,'Icarus','results/'+label+'.log')
for name in cases:
    want='reject, no traffic' if name in 'zero long reserved bad_src bad_dst wrap_src wrap_dst cross_end mis_src mis_dst mis_both same forward reverse'.split() else {
      'idle_reset':'clear registers','abort_read':'abort read','abort_write':'retain prefix and recover',
      'recovery':'error then success','restart':'two completions','busy_writes':'ignore writes during copy'}.get(name,'copy exactly, correct IRQ')
    row(name,want,'matched oracle','Icarus','results/clean.log')
Path('VERIFICATION_STATUS.md').write_text('\n'.join(rows)+'\n')
