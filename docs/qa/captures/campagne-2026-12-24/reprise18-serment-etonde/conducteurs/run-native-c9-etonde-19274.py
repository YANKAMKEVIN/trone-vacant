import sys,subprocess,tarfile,json,hashlib,time,shutil,os
from pathlib import Path
root=Path.cwd();copy=Path('/private/tmp/codex-kossa-mother-play');commit=json.loads((copy/'build/source-mbanda-final.json').read_text())['commit']
manifest=json.loads((copy/'build/source-mbanda-final.json').read_text())['sources']
assert all(hashlib.sha256((copy/f).read_bytes()).hexdigest()==h for f,h in manifest.items())
(copy/'build/source-60c-continuity.json').write_text(json.dumps({'commit':commit,'sources':manifest},indent=2))
sys.path.insert(0,str(root/'tools/qa'));from campaign_audit import isolated_profile
from compile_probe import compile_probe
print(compile_probe(copy,'res://build/c9_etonde_portrait_final/recorder.gd')['ok'],flush=True)
out=root/'build/qa-campagne/reprise18/continuite-19274e21-ch9';out.mkdir(parents=True,exist_ok=False)
slot='qa_session_reprise_c8_a897';origin=root/'build/qa-campagne/reprise18/continuite-blesse-a8977bc6-paix-ch8/chapitre8_region_paix-save.json'
with isolated_profile(copy):
 cfg=copy/'override.cfg';original=cfg.read_text();qa_name='CodexCampaignQA_C9_'+str(os.getpid());userdata=Path.home()/'Library/Application Support'/qa_name;assert not userdata.exists();userdata.mkdir();shutil.copy2(origin,userdata/(slot+'.json'));cfg.write_text(original.replace('CodexCampaignQA_'+str(os.getpid()),qa_name)+'\n[display]\nwindow/size/mode=1\n')
 try:
  start=time.monotonic()
  with (out/'controle.log').open('w') as log:
   p=subprocess.run(['nice','-n','10','/opt/homebrew/bin/godot','--path',str(copy),'--audio-driver','Dummy','--resolution','1170x540','--disable-vsync','--disable-render-loop','--fixed-fps','24','-s','res://build/c9_etonde_portrait_final/run.gd','--','--bot=chapitre9_region','--reprendre='+slot,'--langue=fr','--cadence-film=24','--limite-film=10000','--sortie='+str(out)],stdout=log,stderr=subprocess.STDOUT,timeout=1000)
  bad=[f for f,h in manifest.items() if hashlib.sha256((copy/f).read_bytes()).hexdigest()!=h];v={'code':p.returncode,'secondes_reelles':time.monotonic()-start,'source':commit,'fichiers_figes':len(manifest),'derive':bad,'origine_sauvegarde':'vraie fin QA C8 paix native sur a8977bc6','sauvegarde_sha256':hashlib.sha256(origin.read_bytes()).hexdigest(),'audio':'Dummy','controle_natif_minimise':True};(out/'execution.json').write_text(json.dumps(v,indent=2));print(v,flush=True)
  from check_session import check
  assert p.returncode==0 and not bad
  report=json.loads((out/"session.json").read_text());log=(out/"controle.log").read_text()
  assert not report["controle_headless"] and report["terminee"] and report["bot"]["ok"] and not report["suite_restante"]
  assert all(v["bot"]["ok"] for v in report["phases_precedentes"])
  envelope=json.loads((out/'chapitre9_region-save.json').read_text())
  payload=envelope.get('payload',envelope.get('etat',envelope))
  assert payload['flags'].get('combat.silure_fleuve') and payload['bestiaire']['combat']['grand_silure']['vaincus']>=1
  (out/'etat-final-brut.json').write_text(json.dumps(envelope,ensure_ascii=False,indent=2))
  assert not any(tag in log for tag in ["SCRIPT ERROR", "ERROR:", "WARNING:", "SESSION_INCOMPLETE"])
 finally:cfg.write_text(original)
