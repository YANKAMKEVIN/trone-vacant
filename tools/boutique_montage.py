#!/usr/bin/env python3
"""Montage de la bande-annonce Play Store (après tools/boutique_bande_annonce.sh).

Entrée : build/trailer/<lang>/<plan>/f########.png + depart.txt (image où la prise commence).
Sortie : build/trailer/<lang>/bande_annonce.mp4 (H.264 + AAC, 1920x1080, 30 i/s, -16 LUFS) et des planches de
relecture (images extraites de la vidéo finie). Cartons titre au style de l'interface (jetons
`data/ui/tokens.json`, polices Marcellus et Barlow du dépôt). Musique du jeu déjà au dépôt, droits au registre.
Usage : tools/boutique_montage.py <fr|en>
"""
import json
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
LANG = sys.argv[1] if len(sys.argv) > 1 else "fr"
WORK = ROOT / "build" / "trailer" / LANG
FPS = 30
XFADE = 0.5            # fondu entre deux plans (s) [D]
CARD = 3.2             # durée d'un carton titre (s) [D]
MUSIC = ROOT / "assets/audio/musique/regions/capitale_jour.ogg"   # [D] palais du royaume, jour
LUFS = -16.0
TEXTS = {
    "fr": ("LE TRÔNE VACANT", "Deux enfants. Sept ans. Une guerre.", "Ce que tu sauves te suivra."),
    "en": ("THE EMPTY THRONE", "Two children. Seven years. One war.", "What you save will follow you."),
}
TOK = json.loads((ROOT / "data/ui/tokens.json").read_text())["colors"]


def rgb(name: str) -> tuple[int, int, int]:
    return tuple(int(TOK[name][i:i + 2], 16) for i in (0, 2, 4))


def sh(*cmd: str) -> str:
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(f"Échec : {' '.join(cmd)}\n{r.stderr[-1500:]}")
    return r.stderr + r.stdout


def card(path: Path, title: str, line: str) -> None:
    w, h = 1920, 1080
    top, bot = (18, 23, 46), (8, 9, 20)
    img = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(img)
    for y in range(h):
        t = y / h
        d.line([(0, y), (w, y)], fill=tuple(int(top[i] * (1 - t) + bot[i] * t) for i in range(3)))
    halo = Image.new("L", (w, h), 0)
    ImageDraw.Draw(halo).ellipse([w // 2 - 700, h // 2 - 330, w // 2 + 700, h // 2 + 330], fill=70)
    halo = halo.filter(ImageFilter.GaussianBlur(180))
    img = Image.composite(Image.new("RGB", (w, h), rgb("LAITON")), img, halo)
    d = ImageDraw.Draw(img)
    ftitle = ImageFont.truetype(str(ROOT / "assets/fonts/Marcellus-Regular.ttf"), 128)
    fline = ImageFont.truetype(str(ROOT / "assets/fonts/BarlowSemiCondensed-Medium.ttf"), 46)
    laiton, ivoire, orc = rgb("LAITON"), rgb("IVOIRE"), rgb("OR")
    d.text((w // 2, 470), title, font=ftitle, fill=orc, anchor="mm")
    d.line([(w // 2 - 260, 560), (w // 2 + 260, 560)], fill=laiton, width=2)
    d.polygon([(w // 2, 548), (w // 2 + 12, 560), (w // 2, 572), (w // 2 - 12, 560)], fill=laiton)
    d.text((w // 2, 640), line, font=fline, fill=ivoire, anchor="mm")
    img.save(path)


def main() -> None:
    plans = json.loads((ROOT / "data/boutique/bande_annonce.json").read_text())["plans"]
    title, tag_start, tag_end = TEXTS[LANG]
    clips: list[tuple[Path, float]] = []
    for kind, line in (("debut", tag_start), ("fin", tag_end)):
        png = WORK / f"carton_{kind}.png"
        card(png, title, line)
    # carton de début, plans, carton de fin
    c_start = WORK / "c_debut.mp4"
    c_end = WORK / "c_fin.mp4"
    for kind, out in (("debut", c_start), ("fin", c_end)):
        sh("ffmpeg", "-y", "-loop", "1", "-framerate", str(FPS), "-i", str(WORK / f"carton_{kind}.png"),
           "-t", str(CARD), "-vf", f"fade=t=in:st=0:d=0.8,fade=t=out:st={CARD - 0.8}:d=0.8,format=yuv420p",
           "-c:v", "libx264", "-crf", "12", "-preset", "fast", str(out))
    clips.append((c_start, CARD))
    for p in plans:
        d = WORK / p["id"]
        start = int((d / "depart.txt").read_text())
        n = int(round(p["duree"] * FPS))
        frames = sorted(d.glob("f*.png"))
        first = int(frames[0].stem[1:])
        out = WORK / f"{p['id']}.mp4"
        sh("ffmpeg", "-y", "-framerate", str(FPS), "-start_number", str(max(start, first)), "-i", str(d / "f%08d.png"),
           "-frames:v", str(n), "-vf", "scale=1920:1080:flags=lanczos,format=yuv420p",
           "-c:v", "libx264", "-crf", "12", "-preset", "fast", str(out))
        clips.append((out, p["duree"]))
    clips.append((c_end, CARD))
    # enchaînement avec fondus courts
    cmd = ["ffmpeg", "-y"]
    for c, _ in clips:
        cmd += ["-i", str(c)]
    chain, label, total = [], "[0:v]", clips[0][1]
    for i in range(1, len(clips)):
        off = total - XFADE
        nxt = f"[v{i}]"
        chain.append(f"{label}[{i}:v]xfade=transition=fade:duration={XFADE}:offset={off:.3f}{nxt}")
        label, total = nxt, off + clips[i][1]
    video = WORK / "video.mp4"
    sh(*cmd, "-filter_complex", ";".join(chain), "-map", label, "-c:v", "libx264", "-crf", "12", "-preset", "fast",
       "-pix_fmt", "yuv420p", str(video))
    # musique : -16 LUFS intégrés (deux passes), fondus d'entrée et de sortie
    fade_out = 3.0
    af = f"afade=t=in:st=0:d=1.5,afade=t=out:st={total - fade_out:.2f}:d={fade_out}"
    pre = f"atrim=0:{total:.2f},asetpts=PTS-STARTPTS"
    stats = sh("ffmpeg", "-y", "-i", str(MUSIC), "-af", f"{pre},loudnorm=I={LUFS}:TP=-1.5:LRA=11:print_format=json",
               "-f", "null", "-")
    j = json.loads(stats[stats.rindex("{"):stats.rindex("}") + 1])
    ln = (f"loudnorm=I={LUFS}:TP=-1.5:LRA=11:measured_I={j['input_i']}:measured_TP={j['input_tp']}:"
          f"measured_LRA={j['input_lra']}:measured_thresh={j['input_thresh']}:offset={j['target_offset']}:linear=true")
    final = WORK / "bande_annonce.mp4"
    for crf in (22, 25, 28, 31):
        sh("ffmpeg", "-y", "-i", str(video), "-i", str(MUSIC), "-filter_complex",
           f"[1:a]{pre},{ln},{af}[a]", "-map", "0:v", "-map", "[a]", "-c:v", "libx264", "-profile:v", "high",
           "-preset", "slow", "-crf", str(crf), "-maxrate", "5M", "-bufsize", "10M", "-pix_fmt", "yuv420p",
           "-c:a", "aac", "-b:a", "160k", "-ar", "48000", "-t", f"{total:.2f}", "-movflags", "+faststart", str(final))
        if final.stat().st_size < 28_000_000:
            break
    mes = sh("ffmpeg", "-i", str(final), "-af", "ebur128=peak=true", "-f", "null", "-")
    summary = mes[mes.rindex("Summary"):]
    print(f"{final} {final.stat().st_size / 1e6:.1f} Mo, {total:.1f} s, crf {crf}\n{summary}")
    # planches de relecture : images extraites de la vidéo finie (une par seconde et demie), 4 colonnes
    rev = WORK / "revue"
    rev.mkdir(exist_ok=True)
    sh("ffmpeg", "-y", "-i", str(final), "-vf", "fps=1/1.5,scale=960:540", str(rev / "i%03d.jpg"))
    imgs = sorted(rev.glob("i*.jpg"))
    for s in range(0, len(imgs), 8):
        grp = imgs[s:s + 8]
        sheet = Image.new("RGB", (1920, 540 * ((len(grp) + 1) // 2)))
        for k, f in enumerate(grp):
            sheet.paste(Image.open(f), ((k % 2) * 960, (k // 2) * 540))
        sheet.save(WORK / f"planche_{s // 8 + 1}.jpg", quality=85)


main()
