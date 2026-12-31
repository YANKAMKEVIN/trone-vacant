import sys,subprocess,time,json,hashlib
from pathlib import Path
r=Path.cwd();copy=Path('/private/tmp/codex-adjo-prototype-play');sys.path.insert(0,str(r/'tools/qa'))
from campaign_audit import isolated_profile
manifest=json.loads((copy/'build/source-mbanda-final.json').read_text())['sources'];out=r/'build/qa-campagne/reprise18/c6-mbanda-28ab-2d-native';out.mkdir(parents=True,exist_ok=True)
assert all(hashlib.sha256((copy/f).read_bytes()).hexdigest()==h for f,h in manifest.items()),'Source périmée avant lancement'
with isolated_profile(copy):
 cfg=copy/'override.cfg';original=cfg.read_text();cfg.write_text(original+'\n[display]\nwindow/size/mode=1\n')
 try:
  start=time.monotonic()
  with (out/'moteur.log').open('w') as stream:
   p=subprocess.run(['nice','-n','10','/opt/homebrew/bin/godot','--path',str(copy),'--audio-driver','Dummy','--resolution','1170x540','--fixed-fps','60','--disable-vsync','--disable-render-loop','-s','res://build/reprise18/two_d_paddle_native.gd','--','--bot=chapitre6','--depart=chapitre6','--langue=fr'],stdout=stream,stderr=subprocess.STDOUT,timeout=240)
  log=(out/'moteur.log').read_text();bad=[f for f,h in manifest.items() if hashlib.sha256((copy/f).read_bytes()).hexdigest()!=h];v={'code':p.returncode,'secondes_reelles':time.monotonic()-start,'source':'28ab55e48759cbd91d26f9bae53360bd4e5bd2d9','fichiers_figes':len(manifest),'derive':bad,'audio':'Dummy','progression_reussie':'BOT RÉUSSI' in log,'erreurs_materiau':log.count('ERROR: Parameter "material" is null.'),'erreurs_script':log.count('SCRIPT ERROR'),'controle_natif_minimise':True};(out/'execution.json').write_text(json.dumps(v,indent=2));print(v,flush=True);assert p.returncode==0 and not bad and v['progression_reussie'] and not any(tag in log for tag in ['SCRIPT ERROR','ERROR:','WARNING:'])
 finally:cfg.write_text(original)
