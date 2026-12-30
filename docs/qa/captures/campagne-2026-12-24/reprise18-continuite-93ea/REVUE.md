# Continuité C3 → C4 sur `93ea335f`

Source `93ea335fa0297f146d3661f65fc02f2de123f37e`, 13 670 fichiers figés, aucun changement de ces fichiers pendant la capture. Démarrage C3 régional, puis C4 sans réinitialisation. Fenêtre minimisée dès démarrage, audio Dummy, profil QA isolé. Simulation 24 Hz, capture 8 images/s (14 772 images C3, 19 467 C4) : cette cadence ne démontre pas la fluidité réelle.

Code retour 0 ; contrôle de session vert, 179 repères, 634,265 s réelles. Deux parcours terminés, aucune scène passée. Fermeture : 7 textures, non corrigée. Les deux sauvegardes sont reconstruites via SaveEnvelope / GameState, progression valide. Sika niveau 7 à la fin C3, son équipe conservée après le retour à Kamé au début C5. Le départ direct QA C3 ne pose pas `objet.demi_cle_aube` : valeur fausse au départ et à la fin, contrairement au parcours depuis C1 où elle est vraie. Ce banc ne prouve donc pas la conservation de la clé depuis le prologue. La première assertion du conducteur attendait à tort Sika comme héroïne active après C4 et une clé déjà semée : corrigée après lecture du profil et de l’équipe rangée, sans modifier la sauvegarde ni le jeu.

## Relecture ciblée, pas revue exhaustive

Images natives réellement examinées : C3 230, 550, 6140, 6250, 6340, 6515 ; C4 2068, 2470, 9720, 9820, 10010 et 15000. Les originaux sont joints, leurs positions sont rapportées à la phase locale, avec correspondance moteur dans capture.json.

- Ndèye : nouveau buste et visage tournés vers Sika, portrait lisible au-dessus du vrai panneau ; chemise encore très claire, sourire stylisé. Le correctif d’accueil fonctionne dans le parcours continu.
- Aya / demi-clé (avant chantier courant) : l’enfant demeure loin derrière Aya alors que le texte décrit un contact. Défaut du jeu reproduit ; l’approche et la manipulation font l’objet du lot suivant.
- Premier soin dans la Gorge : l’approche et le groupe à genoux sont bien présents. La vue couchée 6250 donne une impression de jambes suspendues : **mesurer les appuis du vrai maillage couché avant toute correction**, sans confondre la vue avec une mesure de pénétration ou de flottement. Tano, Sika et Ndèye restent séparés dans la vue 6340. Le tableau final est également visible. La qualité de tous les appuis n’est pas acquise par ces seuls instants.
- Kossa : le portrait de Sika et la mère sont visibles mais les soins restent décrits ; malade / appuis / contact non montrés dans les images examinées. La mère utilise une silhouette très jeune : vérifier identité et choix de modèle avant correction, sans attribuer un âge depuis une seule vue. Le passage 12 → 19 ans de Sika est conservé.
- Tombeau : le texte annonce une vision et un lambeau de tissu ; les images examinées montrent des portraits dans une cour, aucun tissu lisible ni reprise physique de l’objet par Aya. Corps d’Aya de trois quarts dos, regard sur l’épaule ; départ décrit au lieu d’être joué. Prochain lot prioritaire de C4 après Aya / clé et le réveil C3.
- Ewané : groupe de gardes identifiable, trois corps séparés, nom et texte lisibles. Un seul instant vérifié, aucune validation d’ensemble de l’affrontement.

Aucune note 18/20. Les tests de parcours prouvent la progression, et les défauts de mise en scène demeurent inscrits au programme.

### Mesure complémentaire de la pose couchée

Sur le même corps `ndeye_haut.glb` et la même pose de chute (inchangée dans le candidat Aya), mesure headless haut : semelles à +3,15 / +5,24 cm minimum, mollets à +4,61 / +7,76 cm, 8 998 sommets de jambes, liaisons complètes, erreur de repos 0,038 mm. Enveloppe des sommets dominés par Spine : minimum −7,61 cm, maximum +24,85 cm. Le torse inclut peau et tissu : isoler le dos / le vêtement avant de conclure à une pénétration de peau. Ces résultats justifient un lot spécifique aux appuis couchés ; aucune correction de cette pose n’est revendiquée par le lot Aya.
