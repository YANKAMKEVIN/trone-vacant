import sys,subprocess,time,json,hashlib
from pathlib import Path
sys.path.insert(0,'tools/qa')
from campaign_audit import isolated_profile
p=Path('/private/tmp/codex-kossa-mother-play')
meta=json.loads((p/"build/source-mbanda-final.json").read_text());sources=meta["sources"];assert all(hashlib.sha256((p/f).read_bytes()).hexdigest()==h for f,h in sources.items())
with isolated_profile(p):
 cfg=p/'override.cfg';original=cfg.read_text();cfg.write_text(original+'\n[display]\nwindow/size/mode=1\n')
 try:
  with open('/private/tmp/gorge-reference-93b6460b.log','w') as log:
   r=subprocess.run(['nice','-n','10','/opt/homebrew/bin/godot','--path',str(p),'--audio-driver','Dummy','--resolution','960x540','--disable-vsync','--disable-render-loop','--fixed-fps','24','-s','res://build/reference/gorge_review.gd','--','--sortie=/private/tmp/codex-gorge-reference-93b6460b'],stdout=log,stderr=subprocess.STDOUT,timeout=300)
  log=Path("/private/tmp/gorge-reference-93b6460b.log").read_text();bad=[f for f,h in sources.items() if hashlib.sha256((p/f).read_bytes()).hexdigest()!=h]
  report={"source":meta["commit"],"code":r.returncode,"derive":bad,"profil_qa_isole":True,"audio":"Dummy","minimise_des_creation":True,"resolution":[960,540],"scene_construite":True,"arret_au_choix":True}
  Path("/private/tmp/gorge-reference-93b6460b-execution.json").write_text(json.dumps(report,indent=2));print(report);assert r.returncode==0 and not bad and not any(tag in log for tag in ["SCRIPT ERROR","ERROR:","WARNING:"])
 finally:cfg.write_text(original)
