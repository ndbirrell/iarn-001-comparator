"""Run the official comparator on a fresh Linux copy, or check an existing JSON report.

Use this script only after reviewing it, the challenge and the dependency lock.
Python standard library. No network calls by this script itself. Lake resolves dependencies.
"""
import argparse, hashlib, json, os, re, shutil, subprocess, sys, tempfile
from pathlib import Path
root = Path(__file__).resolve().parent
args = argparse.ArgumentParser()
args.add_argument('--negative', action='store_true', help='deliberately replace 19/20 by 20/20')
args.add_argument('--paranoid', action='store_true', help='request all five extra kernels')
args.add_argument('--inspect', type=Path, help='read an existing report instead of executing Lake')
args.add_argument('--out', type=Path, help='new JSON output file, outside the temporary copy')
a = args.parse_args()
def require(ok, problem):
    if not ok:
        raise SystemExit(problem)
def sha(f):
    return hashlib.sha256(f.read_bytes()).hexdigest()
def source(n):
    return (root / n).read_text(encoding='utf8')
if (root / 'SHA256.txt').exists():
    for line in source('SHA256.txt').splitlines():
        digest, name = line.split('  ', 1)
        f = (root / name).resolve()
        require(f.is_relative_to(root) and sha(f)==digest, 'Changed file: '+name)
cfg = json.loads(source('comparator.json'))
theorems = cfg['theorem_names']
require(len(theorems)==17 and len(set(theorems))==17, 'Unexpected target count')
require(set(cfg['permitted_axioms'])=={'propext','Quot.sound','Classical.choice'},'Unexpected axioms')
require(cfg['definition_names']==[], 'Unexpected definition holes')
for filename in ['Challenge.lean','Solution.lean']:
    s = source(filename)
    require(['EnergyBit.'+n for n in re.findall(r'^theorem (\S+)',s,re.M)]==theorems,filename+' targets')
    if filename=='Challenge.lean':
        require(all(n.startswith('Mathlib.') for n in re.findall(r'^import (\S+)',s,re.M)),'Check imports')
        require(len(re.findall(r'^  sorry$',s,re.M))==len(theorems),'Check challenge holes')
    else:
        require(re.findall(r'^import (\S+)',s,re.M)==['Light'],'Unexpected solution import')
for filename in ['Light.lean','Solution.lean']:
    require(not re.search(r'\b(sorry|sorryAx|native_decide)\b|^\s*(axiom|opaque|unsafe|admit)\b',
                          source(filename),re.M),filename+' requires inspection')
print('Source inventory matches all 17 targets.',flush=True)
status = None
if a.inspect:
    doc = json.loads(a.inspect.read_bytes())
else:
    require(sys.platform=='linux' and os.geteuid()!=0,'Run in an unprivileged Linux account.')
    require(all(shutil.which(x) for x in ['lake','bwrap','git','which','env']),'Missing Lake, bubblewrap, Git, which or env')
    require(a.out is not None and not a.out.exists(),'Choose a new --out JSON file')
    require(not (a.negative and a.paranoid),'Use the basic comparator for the negative control.')
    with tempfile.TemporaryDirectory(prefix='iarn001-') as td:
        cwd=Path(td)
        for n in ['Challenge.lean','Solution.lean','Light.lean','comparator.json','lakefile.toml','lake-manifest.json','lean-toolchain']:
            shutil.copyfile(root/n,cwd/n)
        if a.negative:
            old='unrestricted (1/4) (19/20)'
            s=source('Challenge.lean')
            require(s.count(old)==1,'Negative control needs updating')
            (cwd/'Challenge.lean').write_text(s.replace(old,'unrestricted (1/4) (20/20)'),encoding='utf8')
        cmd=['lake','comparator','--json']
        if a.paranoid:cmd.append('--paranoid')
        env=os.environ.copy()
        for k in ['LEAN_PATH','LEAN_SRC_PATH','LAKE_HOME','COMPARATOR_BWRAP','LEAN_SYSROOT','LEAN_GITHASH','LEAN_TOOLCHAIN','ELAN_TOOLCHAIN']:
            env.pop(k,None)
        require(not (cwd/'.lake').exists(),'Build directory must be absent')
        ret=subprocess.run(cmd,cwd=cwd,env=env,stdout=subprocess.PIPE)
        status=ret.returncode
        with a.out.open('xb') as file:
            file.write(ret.stdout)
        require(bool(ret.stdout),'No JSON produced. Inspect the Lake or bubblewrap error.')
        doc=json.loads(ret.stdout)
rep=doc['report']
require(rep['config']==cfg,'Wrong problem or permitted axioms')
if not a.inspect:
    require(doc.get('sandboxed') is True,'No sandbox')
    for stage in ['resolve_dependencies','build_challenge','build_solution','export_challenge','export_solution']:
        require(rep[stage]['judgement']=='success','Unconfirmed stage '+stage)
if a.negative:
    err=rep['compare_statements']
    require(status in (None,1) and doc['judgement']=='failure' and err['judgement']=='failure'
            and 'EnergyBit.quarter' in json.dumps(err),'Negative control did not fail at quarter')
    print('Expected mismatch detected at EnergyBit.quarter.')
else:
    require(status in (None,0) and doc['judgement']=='accepted','Comparator did not accept')
    require(all(rep[k]['judgement']=='success' for k in ['check_axioms','compare_statements']),'Statement/axiom check incomplete')
    ks=rep['kernel_reports']
    require('Lean default' in ks and all(x['judgement']=='success' for x in ks.values()),'Missing kernel success')
    if a.paranoid:require(len(ks)==6,'Expected all six checkers')
    print('Accepted kernels:', ', '.join(ks))
print('Sandboxed:',doc.get('sandboxed'), 'Mode:', 'read existing JSON only' if a.inspect else 'new run')
