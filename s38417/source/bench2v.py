#!/usr/bin/env python3
"""Convert an ISCAS'89 .bench file to synthesizable Verilog.
DFFs become one always block on CK (same clock name as s27). No reset, like the original."""
import re, sys
src, top, out = sys.argv[1], sys.argv[2], sys.argv[3]
ins, outs, dffs, gates = [], [], [], []
for line in open(src):
    line = line.split('#')[0].strip()
    if not line: continue
    m = re.match(r'(INPUT|OUTPUT)\((\w+)\)$', line)
    if m:
        (ins if m.group(1) == 'INPUT' else outs).append(m.group(2)); continue
    m = re.match(r'(\w+)\s*=\s*(\w+)\(([^)]*)\)$', line)
    if not m: sys.exit('cannot parse: ' + line)
    lhs, fn, args = m.group(1), m.group(2).upper(), [a.strip() for a in m.group(3).split(',')]
    if fn == 'DFF': dffs.append((lhs, args[0]))
    else: gates.append((lhs, fn, args))
prim = {'AND': 'and', 'NAND': 'nand', 'OR': 'or', 'NOR': 'nor', 'NOT': 'not', 'BUF': 'buf', 'BUFF': 'buf', 'XOR': 'xor', 'XNOR': 'xnor'}
regs = {q for q, _ in dffs}
wires = sorted({g[0] for g in gates} - set(outs))
with open(out, 'w') as f:
    f.write(f'// {top}: converted from the original ISCAS\'89 {top}.bench\n')
    f.write(f'// {len(ins)} inputs, {len(outs)} outputs, {len(dffs)} D flip-flops, {len(gates)} gates\n\n')
    f.write(f'module {top} ( CK, ' + ', '.join(ins + outs) + ' );\n')
    f.write('  input CK;\n')
    for n in ins: f.write(f'  input {n};\n')
    for n in outs: f.write(f'  output {n};\n')
    for n in sorted(regs): f.write(f'  reg {n};\n')
    for n in wires:
        if n not in regs: f.write(f'  wire {n};\n')
    f.write('\n')
    for i, (lhs, fn, args) in enumerate(gates):
        f.write(f'  {prim[fn]} U{i} ( {lhs}, ' + ', '.join(args) + ' );\n')
    f.write('\n  always @(posedge CK) begin\n')
    for q, d in dffs: f.write(f'    {q} <= {d};\n')
    f.write('  end\nendmodule\n')
print(len(ins), len(outs), len(dffs), len(gates))
