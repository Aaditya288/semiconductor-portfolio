"""Run each negative control on a temporary source tree and check its diagnostic."""
from pathlib import Path
from tempfile import TemporaryDirectory
from subprocess import run, PIPE, STDOUT
from shutil import copytree

cases = [
    ("bridge", "mask <= wstrb", "mask <= 4'hf", "write conversion"),
    ("bridge", "ACCESS: if (pready)", "ACCESS: if (1'b1)", "APB phase"),
    ("bridge", "if (rready) rvalid", "if (1'b1) rvalid", "R changed"),
    ("apb_bank", "data & ~lanes", "data & lanes", "read 40003000"),
    ("apb_timer", "count > 1", "count > 2", "early IRQ"),
    ("apb_uart", "tdiv <= divisor", "tdiv <= divisor+1", "TX bit"),
]
for unit,old,new,diagnostic in cases:
    with TemporaryDirectory() as scratch:
        rtl = Path(scratch)/"rtl"
        copytree("rtl",rtl)
        src=rtl/(unit+".sv")
        code=src.read_text()
        assert code.count(old)==1
        src.write_text(code.replace(old,new))
        exe=Path(scratch)/"sim"
        run(["iverilog","-g2012","-s","system_tb","-o",exe,*sorted(rtl.glob("*.sv")),"tb/system_tb.sv"],check=True)
        p=run(["vvp",exe],stdout=PIPE,stderr=STDOUT,text=True,timeout=15)
        if p.returncode==0 or "FATAL:" not in p.stdout or diagnostic not in p.stdout:
            raise RuntimeError(p.stdout)
        print(f"DETECTED {unit} | {old} -> {new} | {diagnostic}")
