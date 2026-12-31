import sys,subprocess,tarfile,json,hashlib,time,shutil,os
from pathlib import Path
root=Path.cwd();copy=Path('/private/tmp/codex-kossa-mother-play');commit=json.loads((copy/'build/source-mbanda-final.json').read_text())['commit']
manifest=json.loads((copy/'build/source-mbanda-final.json').read_text())['sources']
assert all(hashlib.sha256((copy/f).read_bytes()).hexdigest()==h for f,h in manifest.items())
(copy/'build/source-60c-continuity.json').write_text(json.dumps({'commit':commit,'sources':manifest},indent=2))
assert 'var folder:=\"/private/tmp/codex-reprise18-3bce-c6-films\"' in (copy/'build/reprise18_c6_3bce/recorder.gd').read_text()
sys.path.insert(0,str(root/'tools/qa'));from campaign_audit import isolated_profile
out=root/'build/qa-campagne/reprise18/continuite-3bce-ch6';out.mkdir(parents=True,exist_ok=False)
slot='qa_session_reprise_c5_3bce';origin=root/'build/qa-campagne/reprise18/continuite-fdc-ch5/chapitre5_region-save.json'
with isolated_profile(copy):
 cfg=copy/'override.cfg';original=cfg.read_text();qa_name='CodexCampaignQA_C6_'+str(os.getpid());userdata=Path.home()/'Library/Application Support'/qa_name;assert not userdata.exists();userdata.mkdir();shutil.copy2(origin,userdata/(slot+'.json'));cfg.write_text(original.replace('CodexCampaignQA_'+str(os.getpid()),qa_name)+'\n[display]\nwindow/size/mode=1\n')
 try:
  start=time.monotonic()
  with (out/'film.log').open('w') as log:
   p=subprocess.run(['nice','-n','10','/opt/homebrew/bin/godot','--path',str(copy),'--audio-driver','Dummy','--resolution','1170x540','--disable-vsync','--disable-render-loop','--fixed-fps','24','-s','res://build/reprise18_c6_3bce/run.gd','--','--bot=chapitre6_region','--reprendre='+slot,'--langue=fr','--cadence-film=24','--limite-film=6800','--sortie='+str(out)],stdout=log,stderr=subprocess.STDOUT,timeout=1000)
  bad=[f for f,h in manifest.items() if hashlib.sha256((copy/f).read_bytes()).hexdigest()!=h];v={'code':p.returncode,'secondes_reelles':time.monotonic()-start,'source':commit,'fichiers_figes':len(manifest),'derive':bad,'origine_sauvegarde':'vraie fin QA C5 sur fdc42833 (film refusé, état reconstruit)','sauvegarde_sha256':hashlib.sha256(origin.read_bytes()).hexdigest(),'audio':'Dummy','controle_natif_minimise':True};(out/'execution.json').write_text(json.dumps(v,indent=2));print(v,flush=True)
  from check_session import check
  check(out);assert p.returncode==0 and not bad
 finally:cfg.write_text(original)
