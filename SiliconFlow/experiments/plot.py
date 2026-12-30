import csv,matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
with open('reports/timing.csv') as f:
    rows=[r for r in csv.DictReader(f) if not r['stage'].startswith('period')]
fig,axes=plt.subplots(1,2,figsize=(11,4.7),layout='constrained')
for ax,key,title in zip(axes,['max_slack_ns','min_slack_ns'],['Setup slack','Hold slack']):
    for name in sorted(set(r['run'] for r in rows)):
        pts=[r for r in rows if r['run']==name]
        ax.plot([r['stage'] for r in pts],[float(r[key]) for r in pts],marker='o',label=name)
    ax.axhline(0,color='black',lw=.8)
    ax.set_title(title+' (ns)')
    ax.grid(alpha=.2)
axes[0].legend(fontsize=8)
fig.suptitle('SKY130 HD   /   TT 1.80 V, 25 °C   /   20 ns')
fig.savefig('reports/slack.png',dpi=165)
