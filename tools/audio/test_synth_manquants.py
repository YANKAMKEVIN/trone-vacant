"""Contrôle par l'analyse des sons synthétisés (python3 -m unittest discover tools/audio -p "test_synth_manquants.py").
Personne ne peut les écouter : on vérifie les fichiers livrés par le spectre, l'enveloppe, le silence et le
bouclage, puis le branchement dans les données. Prérequis : numpy et ffmpeg."""
import json
import os
import shutil
import sys
import unittest

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from importer import RATE, read_wav  # noqa: E402
from synth_ambiances import AMBIANCES  # noqa: E402
from synth_objets import SONS  # noqa: E402
from synth_pas import SOLS, pas  # noqa: E402

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
AUDIO = os.path.join(ROOT, "assets", "audio")


def lire(*chemin) -> np.ndarray:
    return read_wav(os.path.join(AUDIO, *chemin))[:, 0]


def charger(*chemin) -> dict:
    with open(os.path.join(ROOT, *chemin), encoding="utf-8") as f:
        return json.load(f)


def centroide(x: np.ndarray) -> float:
    s = np.abs(np.fft.rfft(x)) ** 2
    return float((s * np.fft.rfftfreq(len(x), 1 / RATE)).sum() / (s.sum() + 1e-18))


def part(x: np.ndarray, lo: float, hi: float) -> float:
    """Part de l'énergie entre lo et hi Hz."""
    s = np.abs(np.fft.rfft(x)) ** 2
    f = np.fft.rfftfreq(len(x), 1 / RATE)
    return float(s[(f >= lo) & (f < hi)].sum() / (s.sum() + 1e-18))


def enveloppe(x: np.ndarray, fenetre_s: float = 0.05) -> np.ndarray:
    w = int(fenetre_s * RATE)
    n = len(x) // w
    return np.sqrt((x[:n * w].reshape(n, w) ** 2).mean(axis=1))


def bande(x: np.ndarray, lo: float, hi: float) -> np.ndarray:
    f = np.fft.rfftfreq(len(x), 1 / RATE)
    s = np.fft.rfft(x)
    s[(f < lo) | (f > hi)] = 0
    return np.fft.irfft(s, len(x))


def autocorr(x: np.ndarray, lag_s: float) -> float:
    """Autocorrélation circulaire normalisée au retard lag_s."""
    x = x - x.mean()
    c = np.fft.irfft(np.abs(np.fft.rfft(x)) ** 2, len(x))
    return float(c[int(round(lag_s * RATE))] / c[0])


@unittest.skipUnless(shutil.which("ffmpeg"), "ffmpeg absent")
class PasTest(unittest.TestCase):
    CENTROIDES = {"eau": (600, 2000), "pierre": (250, 900), "metal": (500, 1800), "boue": (100, 500), "sable": (900, 3000)}

    def test_quatre_variantes_par_sol_toutes_differentes(self):
        for sol in SOLS:
            xs = [lire("sons", "monde", f"pas_{sol}_{n}.ogg") for n in range(1, 5)]
            for i in range(4):
                for j in range(i + 1, 4):
                    k = min(len(xs[i]), len(xs[j]))
                    c = abs(np.corrcoef(xs[i][:k], xs[j][:k])[0, 1])
                    self.assertLess(c, .8, f"pas_{sol}_{i + 1} ressemble à pas_{sol}_{j + 1}")

    def test_un_pas_a_une_attaque_nette_et_une_fin_muette(self):
        for sol in SOLS:
            for n in range(1, 5):
                x = lire("sons", "monde", f"pas_{sol}_{n}.ogg")
                nom = f"pas_{sol}_{n}"
                self.assertTrue(.4 <= len(x) / RATE <= .6, nom)
                crete = np.abs(x).max()
                self.assertGreater(crete, .3, f"{nom} : trop faible")
                self.assertGreater(np.abs(x[:int(.1 * RATE)]).max(), .9 * crete, f"{nom} : l'attaque n'est pas au début")
                self.assertLess(np.abs(x[-int(.02 * RATE):]).max(), .05 * crete, f"{nom} : fin coupée net")

    def test_chaque_sol_a_son_timbre(self):
        for sol, (bas, haut) in self.CENTROIDES.items():
            for n in range(1, 5):
                c = centroide(lire("sons", "monde", f"pas_{sol}_{n}.ogg"))
                self.assertTrue(bas <= c <= haut, f"pas_{sol}_{n} : centroïde {c:.0f} Hz hors de {bas}-{haut}")
        sable = np.mean([part(lire("sons", "monde", f"pas_sable_{n}.ogg"), 2000, 10000) for n in range(1, 5)])
        boue = np.mean([part(lire("sons", "monde", f"pas_boue_{n}.ogg"), 2000, 10000) for n in range(1, 5)])
        self.assertGreater(sable, 5 * boue, "le sable (grains) est plus aigu que la boue")

    def test_un_pas_dure_assez_pour_deux_temps(self):
        """Talon puis pointe : l'énergie n'est pas ramassée sur un clic (centre de gravité dans le temps
        entre 20 et 150 ms) et le son met au moins 100 ms à retomber de 20 dB."""
        for sol in SOLS:
            for n in range(1, 5):
                x = pas(sol, n)
                e = x ** 2
                centre = float((e * np.arange(len(e))).sum() / e.sum() / RATE)
                self.assertTrue(.02 <= centre <= .15, f"{sol} {n} : centre {centre * 1000:.0f} ms")
                niveau = enveloppe(x, .01)
                dernier = int(np.flatnonzero(niveau > .1 * niveau.max())[-1])
                self.assertGreaterEqual(dernier, 10, f"{sol} {n} : retombe en moins de 100 ms")

    def test_reproductible(self):
        self.assertTrue(np.array_equal(pas("eau", 1), pas("eau", 1)))
        self.assertFalse(np.array_equal(pas("eau", 1), pas("eau", 2)))


@unittest.skipUnless(shutil.which("ffmpeg"), "ffmpeg absent")
class BruitagesTest(unittest.TestCase):
    DOSSIER = {"pont_levis": "objets", "banniere_plantee": "objets", "coup_bouclier": "combat",
               "fleche_passe": "combat", "sort_glace_ou_sceau": "combat"}
    DUREES = {"pont_levis": 4.0, "banniere_plantee": 1.5, "coup_bouclier": .8, "fleche_passe": .8, "sort_glace_ou_sceau": 1.8}

    def son(self, nom):
        return lire("sons", self.DOSSIER[nom], nom + ".ogg")

    def test_durees_et_fins_muettes(self):
        for nom, d in self.DUREES.items():
            x = self.son(nom)
            self.assertAlmostEqual(len(x) / RATE, d, delta=.05, msg=nom)
            self.assertLess(np.abs(x[-int(.02 * RATE):]).max(), .03 * np.abs(x).max(), nom)

    def test_pont_levis_chaines_gemissement_puis_choc(self):
        x = self.son("pont_levis")
        e = enveloppe(x, .1)
        self.assertTrue(30 <= int(np.argmax(e)) <= 33, "le choc tombe vers 3,05 s")
        avant = e[1:29]
        self.assertGreater(avant.min(), .01 * e.max(), "la descente fait du bruit en continu (pas de trou)")
        self.assertLess(avant.max(), .6 * e.max(), "le choc final domine")
        self.assertGreater(part(x[:int(3 * RATE)], 1200, 5000), .02, "chaînes : cliquetis dans les aigus")
        self.assertGreater(part(x[int(3.05 * RATE):int(3.5 * RATE)], 30, 200), .3, "le choc est grave")

    def test_banniere_attaque_puis_etoffe(self):
        x = self.son("banniere_plantee")
        self.assertLess(int(np.argmax(np.abs(x))) / RATE, .12, "la hampe frappe d'abord")
        e = enveloppe(x, .05)
        self.assertGreater(e[8:14].max(), .1 * e.max(), "l'étoffe fouette après le choc")
        self.assertGreater(part(x[int(.3 * RATE):int(.8 * RATE)], 200, 3000), .6, "l'étoffe est un bruit médium")

    def test_bouclier_sourd_et_court(self):
        x = self.son("coup_bouclier")
        self.assertLess(int(np.argmax(np.abs(x))) / RATE, .05)
        self.assertGreater(part(x[:int(.05 * RATE)], 40, 500), .5, "un choc de bois : grave")
        self.assertGreater(part(x[int(.1 * RATE):], 400, 3500), .5, "puis la bosse de fer qui cliquette")

    def test_fleche_siffle_avant_de_planter(self):
        x = self.son("fleche_passe")
        e = enveloppe(x, .02)
        self.assertGreater(part(x[:int(.28 * RATE)], 1500, 8000), .4, "sifflement aigu")
        self.assertGreater(e[:13].max(), .05 * e.max(), "le souffle existe avant le choc")
        self.assertTrue(.3 <= int(np.argmax(np.abs(x))) / RATE <= .4, "le choc dans le bois tombe vers 0,32 s")
        self.assertGreater(part(x[int(.32 * RATE):int(.4 * RATE)], 60, 800), .4, "le choc est grave")

    def test_sceau_tintements_qui_montent_puis_eclat(self):
        x = self.son("sort_glace_ou_sceau")
        self.assertGreater(part(x[:int(.7 * RATE)], 700, 4500), .5, "carillon de verre")
        self.assertGreater(part(x, 5000, 14000), .005, "un scintillement aigu")
        e = enveloppe(x, .1)
        self.assertGreater(e[8:11].max(), e[0:2].max() * .5, "l'éclat suit la montée")
        self.assertLess(e[-1], .1 * e.max(), "le tintement s'éteint avant la fin")


@unittest.skipUnless(shutil.which("ffmpeg"), "ffmpeg absent")
class AmbiancesTest(unittest.TestCase):
    def amb(self, nom):
        return lire("ambiance", nom + ".ogg")

    def test_durees(self):
        for nom, (_f, d) in AMBIANCES.items():
            self.assertAlmostEqual(len(self.amb(nom)) / RATE, d, delta=.1, msg=nom)

    def test_boucles_sans_couture(self):
        """Le saut entre la fin et le début n'excède pas un pas ordinaire du signal ; le spectre des
        deux bouts est le même (pas de fondu, pas de coupure) ; avant l'encodage, c'est exact."""
        for nom, (fabrique, _d) in AMBIANCES.items():
            x = self.amb(nom)
            pas_normal = np.percentile(np.abs(np.diff(x)), 99.9)
            self.assertLess(abs(float(x[0] - x[-1])), 1.5 * pas_normal, f"{nom} : saut à la couture")
            y = fabrique()
            self.assertLess(abs(float(y[0] - y[-1])), 1.5 * np.percentile(np.abs(np.diff(y)), 99.9), f"{nom} (brut)")
            w = RATE // 2
            ratio = np.sqrt((x[:w] ** 2).mean() / (np.sqrt((x[-w:] ** 2).mean()) ** 2 + 1e-18))
            self.assertTrue(.3 < ratio < 3.0, f"{nom} : niveau différent aux deux bouts")

    def test_pas_de_trou_ni_de_pic_isole(self):
        for nom in AMBIANCES:
            e = enveloppe(self.amb(nom), 1.0)
            self.assertGreater(e.min(), .15 * e.max(), f"{nom} : un trou de silence")
            self.assertGreater(e.min(), 1e-3, nom)

    def test_foule_de_bataille_vent_foule_et_tambours(self):
        x = self.amb("amb_foule_bataille")
        self.assertGreater(part(x, 40, 1800), .85, "grave et médium : étouffé, loin")
        beat = 30.0 / 36
        env = np.convolve(bande(x, 40, 100) ** 2, np.ones(441) / 441, "same")
        self.assertGreater(env.max() / env.mean(), 6, "des coups de tambour nets, pas un bruit continu")
        self.assertGreater(autocorr(env, 4 * beat), .3, "le motif de quatre pulsations (72 par minute) se répète")
        self.assertGreater(autocorr(env, 4 * beat), 3 * abs(autocorr(env, 3 * beat)), "la mesure, pas le hasard")

    def test_cachot_gouttes_dans_un_grondement(self):
        x = self.amb("amb_cachot")
        self.assertGreater(part(x, 20, 250), .6, "grondement sourd")
        gouttes = np.abs(bande(x, 900, 2600))
        env = np.convolve(gouttes, np.ones(441) / 441, "same")
        seuil = 4 * np.median(env)
        pics = np.flatnonzero((env[1:-1] > seuil) & (env[1:-1] >= env[:-2]) & (env[1:-1] > env[2:]))
        groupes = 1 + int(np.sum(np.diff(pics) > .3 * RATE)) if len(pics) else 0
        self.assertTrue(6 <= groupes <= 24, f"gouttes isolées comptées : {groupes}")

    def test_nuit_du_palais_tres_calme_et_grave(self):
        x = self.amb("amb_nuit_palais")
        self.assertGreater(part(x, 30, 1300), .9, "air et pas lointains : tout dans le grave")
        e = enveloppe(x, 1.0)
        self.assertLess(e.max() / e.mean(), 2.5, "aucun sursaut : un palais qui dort")

    def test_hum_ancien_est_tonal_sur_la_fondamentale(self):
        x = self.amb("amb_hum_ancien")
        s = np.abs(np.fft.rfft(x))
        f = np.fft.rfftfreq(len(x), 1 / RATE)
        for hz in (110.0, 220.0):
            k = int(np.argmin(np.abs(f - hz)))
            self.assertGreater(s[k - 3:k + 4].max(), 20 * np.median(s), f"raie à {hz} Hz")
        plat = float(np.exp(np.mean(np.log(s[(f > 50) & (f < 4000)] ** 2 + 1e-12))) / np.mean(s[(f > 50) & (f < 4000)] ** 2))
        self.assertLess(plat, .05, "spectre en raies (tonal), pas du bruit")
        e = enveloppe(x, .25)
        self.assertGreater(e.max() / e.min(), 1.1, "il pulse lentement")

    def test_treuil_cran_toutes_les_demi_secondes(self):
        x = self.amb("amb_chaine_treuil")
        cliquets = np.convolve(np.abs(bande(x, 1500, 6000)), np.ones(220) / 220, "same")
        self.assertGreater(autocorr(cliquets, .5), .25, "un cran toutes les 0,5 s")
        self.assertGreater(autocorr(cliquets, .5), 3 * abs(autocorr(cliquets, .37)), "le rythme, pas le hasard")
        self.assertGreater(part(x, 100, 3000), .85, "fleuve et fer, rien de strident")


class CatalogueTest(unittest.TestCase):
    def test_tous_les_sons_sont_au_catalogue_avec_mesure_et_droits(self):
        audio, climat = charger("data", "audio", "audio.json"), charger("data", "climat", "sons.json")
        mesures = charger("data", "audio", "niveaux.json")["fichiers"]
        with open(os.path.join(ROOT, "docs", "droits", "registre.md"), encoding="utf-8") as f:
            registre = f.read()
        for sol in SOLS:
            self.assertEqual(len(audio["sons"][f"pas_{sol}"]["fichiers"]), 4, sol)
        for nom in ("pont_levis", "banniere_plantee", "coup_bouclier", "fleche_passe", "sort_glace_ou_sceau"):
            self.assertIn(nom, audio["sons"])
        for nom in AMBIANCES:
            self.assertTrue(climat["boucles"][nom].get("synthese"), nom)
        fichiers = [f for e in audio["sons"].values() for f in e["fichiers"]] + [b["fichier"] for b in climat["boucles"].values()]
        for res in fichiers:
            if any(k in res for k in ("pas_eau", "pas_pierre", "pas_metal", "pas_boue", "pas_sable", "pont_levis",
                                      "banniere_plantee", "coup_bouclier", "fleche_passe", "sceau", "amb_")):
                self.assertTrue(os.path.exists(os.path.join(ROOT, res[6:])), res)
                self.assertIn(res, mesures, res)
                self.assertLessEqual(mesures[res]["crete_dbtp"], -1.0, res)
        self.assertIn("synthese_manquants.py", registre)

    def test_la_liste_a_generer_est_vide_et_les_lieux_branches(self):
        self.assertEqual(charger("tools", "audio", "a_generer.json")["manquants"], [])
        sons = charger("data", "deux_d", "sons.json")["lieux"]
        attendu = {"gue_deux_rives": "pas_eau", "gue_hippopotames": "pas_eau", "chenal_roseaux": "pas_eau",
                   "porte_fleuve": "pas_eau", "geoles_palais": "pas_pierre", "couloir_sans_lune": "pas_pierre",
                   "forge_sommet": "pas_metal", "grand_fourneau": "pas_metal", "mine_profonde": "pas_metal",
                   "rizieres_terrasses": "pas_boue", "digue_kossa": "pas_boue", "piste_limon": "pas_boue",
                   "salines": "pas_sable", "rive_est": "pas_sable", "rive_ouest": "pas_sable"}
        for lieu, sol in attendu.items():
            self.assertEqual(sons[lieu]["pas"], sol, lieu)
        boucles = {"plaine_siege": "amb_foule_bataille", "breche_sud": "amb_foule_bataille", "geoles_palais": "amb_cachot",
                   "couloir_sans_lune": "amb_nuit_palais", "chambre_scellee": "amb_hum_ancien",
                   "porte_fleuve": "amb_chaine_treuil", "tour_chaine": "amb_chaine_treuil"}
        for lieu, b in boucles.items():
            self.assertIn(b, [p["boucle"] for p in sons[lieu]["points"]], lieu)

    def test_declencheurs_directs(self):
        scenes = {"ch14_02_plaine": "pont_levis", "ch12_01_camp": "banniere_plantee", "ch13_04_chambre": "sort_glace_ou_sceau"}
        for scene, son in scenes.items():
            etapes = charger("data", "recit", "scenes", scene + ".json")["etapes"]
            self.assertIn({"evenement": "son", "id": son}, etapes, scene)
        mise = charger("data", "battle", "mises_en_scene.json")["techniques"]
        for tech, son in (("fleche_fleuve", "fleche_passe"), ("volee_fleuve", "fleche_passe"),
                          ("lever_bouclier", "coup_bouclier"), ("bouclier_allie", "coup_bouclier")):
            self.assertEqual(mise[tech]["son_impact"], son, tech)


if __name__ == "__main__":
    unittest.main()
