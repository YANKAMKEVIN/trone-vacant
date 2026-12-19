# Inventaire des attaques — état du 18 décembre 2026

Généré avec les vrais résolveurs par `tools/capture/inventaire_attaques.gd`.
223 techniques jouables ; 230 combinaisons technique/arme. Les surcharges adulte,
clips importés et 2D nécessitent une revue physique : les profils partagés ci-dessous
ne prouvent pas que les images finales sont identiques. `portee` décrit le ciblage,
pas nécessairement une projection visible.

## Surcharges 3D actuellement disponibles

Le générateur décrit aussi les profils conditionnels, leurs sources, marqueurs et durées.
Cela ne remplace ni les règles de ciblage ni une revue visuelle dans chaque configuration.
La colonne distance du catalogue reste la présentation générique ; les pilotes ci-dessous
la remplacent seulement lorsque leurs conditions runtime sont satisfaites.

| Technique | Arme | Pilote | Caméra | Contact(s), durée(s) en secondes |
|---|---|---|---|---|
| balayage | lance | contact | duel_balayage | 0.54 / 1.25 |
| cercle_de_lance | lance | projection | projection_cercle | 0.9 / 1.85 |
| coup_de_tambour | masse | contact | masse_tambour | 0.72 / 1.6 |
| fracas | masse | contact | masse_fracas | 0.96 / 1.9 |
| frapper_lance | lance | contact | duel_lance | 0.42 / 1 |
| frapper_masse | masse | contact | masse_poids | 0.78 / 1.45 |
| frapper_sabre | sabre | contact | sabre_croise | 0.43 / 0.78 ; 0.38 / 0.94 |
| garde_lointaine | lance | projection | projection_garde | 0.82 / 1.7 |
| percee | lance | contact | duel_percee | 0.56 / 1.2 |
| trait_du_pere | lance | projection | large | 0.72 / 1.5 |

Contacts physiques :Kamé adulte, non enraciné, seul allié contre un garde d’Essomba.
Projections :Kamé adulte/lance, effectifs variables, porteur sur place. Les configurations
non relues restent à vérifier. Les coûts, effets, dégâts et déblocages du catalogue sont inchangés.
[Sources et réserves artistiques](../qa/duel-adulte-journee-3d.md).

## Répartition générique

| Présentation | Combinaisons |
|---|---:|
| cinematique_liee | 15 |
| contact | 117 |
| projection | 44 |
| sur_place | 54 |

## Catalogue

| Technique | Arme | Distance | Geste | Profil | Trajet | Caméra |
|---|---|---|---|---|---|---|
| aile_d_epreuve | — | contact | melee | balayage | — | epaule |
| aile_de_brume | baton | projection | incantation | appel | esprit | zone |
| anneaux | — | sur_place | soi | garde | — | zone |
| anneaux_d_epreuve | — | sur_place | soi | garde | — | zone |
| art_du_maitre | — | contact | melee | balayage | — | zone |
| art_du_palais | — | contact | melee | taille_sabre | — | zone |
| balayage | lance | contact | melee | lance_balayage | — | zone |
| baton_adverse | — | contact | melee | poing | — | large |
| baton_collecteur | — | contact | melee | poing | — | large |
| battement_de_guerre | — | sur_place | incantation | soin | — | large |
| baume_partage | — | sur_place | incantation | soin | — | large |
| bec_du_calao | — | contact | melee | morsure | — | large |
| bec_du_heron | — | contact | melee | morsure | — | large |
| bond_des_brumes | — | contact | bond | charge | — | cible |
| bouclier_allie | — | sur_place | soi | garde | — | large |
| bouclier_d_orage | — | cinematique_liee | incantation | foudre | — | cible |
| bouclier_du_frere | — | sur_place | soi | garde | — | large |
| bouclier_peage | — | contact | melee | bouclier_frappe | — | large |
| boutoir | — | contact | bond | charge | — | cible |
| braise_de_vie | — | cinematique_liee | soi | garde | — | large |
| braise_jetee | marteau | projection | tir | lancer | boule_de_feu | large |
| brandon | — | projection | tir | lancer | boule_de_feu | large |
| brise_garde | — | contact | melee | poing | — | large |
| brume_du_fleuve | — | cinematique_liee | soi | garde | — | large |
| brume_du_lac | perche | sur_place | incantation | soin | — | large |
| brume_trompeuse | — | sur_place | incantation | voile | — | large |
| bucher_jumeau | — | cinematique_liee | tir | lancer | boule_de_feu | large |
| carreau_perceur | — | projection | tir | arc | fleche | large |
| cercle_de_lance | lance | contact | melee | lance_balayage | — | zone |
| chaine_des_ames | — | sur_place | incantation | lien | — | cible |
| chapardage | — | contact | melee | poing | — | large |
| charge | — | contact | bond | charge | — | cible |
| charge_belier | — | contact | bond | charge | — | cible |
| charge_d_ewane | — | contact | bond | charge | — | cible |
| charge_de_l_ecole | — | contact | bond | charge | — | cible |
| charge_du_berger | baton_ferre | contact | bond | charge | — | cible |
| charge_furieuse | — | contact | bond | charge | — | cible |
| charge_hippo | — | contact | bond | charge | — | cible |
| ciel_ouvert | — | sur_place | incantation | foudre | — | zone |
| colere_d_essomba | — | contact | melee | ecrasement | — | large |
| coup_de_bouclier | — | contact | melee | bouclier_frappe | — | large |
| coup_de_bouclier_fort | — | contact | melee | bouclier_frappe | — | large |
| coup_de_corne | — | contact | melee | poing | — | large |
| coup_de_modou | — | contact | melee | poing | — | large |
| coup_de_pilon | — | contact | melee | ecrasement | — | cible |
| coup_de_pilon | pilon | contact | melee | ecrasement | — | cible |
| coup_de_queue | — | contact | melee | balayage | — | large |
| coup_de_tambour | masse | contact | melee | ecrasement | — | cible |
| coup_du_traqueur | — | contact | melee | balayage | — | zone |
| coup_lourd | — | contact | melee | balayage | — | zone |
| cri_des_galeries | — | sur_place | cri | ordre | — | zone |
| crochet_du_traqueur | — | contact | melee | morsure | — | large |
| crue_montante | pagaie | contact | melee | balayage | — | zone |
| curee | — | contact | melee | morsure | — | large |
| curee_orage | — | sur_place | incantation | foudre | — | cible |
| danse_des_lames | sabre | contact | melee | taille_sabre | — | cible |
| decharge | — | sur_place | incantation | foudre | — | cible |
| dernier_mur | lance_courte | sur_place | soi | garde | — | large |
| double_jet | fronde | projection | tir | fronde | pierre | large |
| enlacement | — | sur_place | soi | garde | — | cible |
| estoc_long | — | contact | estoc | estoc_lance | — | epaule |
| etreinte | baton | projection | incantation | appel | esprit | zone |
| eveil | baton | sur_place | incantation | soin | — | large |
| faille | — | projection | incantation | vision | regard | cible |
| fauve_de_braise | — | cinematique_liee | tir | lancer | boule_de_feu | large |
| feu_de_berger | baton_ferre | contact | estoc | baton | — | large |
| filet | — | sur_place | soi | garde | — | cible |
| fleche | — | projection | tir | arc | fleche | large |
| fleche_de_veille | arc | projection | tir | arc | fleche | large |
| fleche_du_col | — | projection | tir | arc | fleche | large |
| fleche_fleuve | — | projection | tir | arc | fleche | large |
| foudre | baton | sur_place | incantation | foudre | — | cible |
| foudre_des_conduits | — | sur_place | incantation | foudre | — | zone |
| foudre_en_chaine | — | sur_place | incantation | foudre | — | cible |
| fracas | masse | contact | melee | ecrasement | — | cible |
| frapper_arc | arc | projection | tir | arc | fleche | large |
| frapper_baton | baton | contact | estoc | baton | — | epaule |
| frapper_baton_ferre | baton_ferre | contact | estoc | baton | — | epaule |
| frapper_couteau | couteau | contact | melee | poing | — | epaule |
| frapper_dagues | dagues | contact | melee | dagues | — | epaule |
| frapper_forge | — | contact | melee | ecrasement | — | cible |
| frapper_fronde | fronde | projection | tir | fronde | pierre | large |
| frapper_fronde_eleve | — | projection | tir | fronde | pierre | large |
| frapper_garde | — | contact | estoc | estoc_lance | — | large |
| frapper_lance | lance | contact | estoc | lance_deux_mains | — | epaule |
| frapper_lance_courte | lance_courte | contact | estoc | estoc_court | — | epaule |
| frapper_lance_courte_eleve | — | contact | estoc | estoc_lance | — | epaule |
| frapper_mains | mains | contact | melee | poing | — | large |
| frapper_marteau | marteau | contact | melee | ecrasement | — | cible |
| frapper_masse | masse | contact | melee | ecrasement | — | cible |
| frapper_modou | — | contact | melee | poing | — | large |
| frapper_pagaie | pagaie | contact | melee | balayage | — | epaule |
| frapper_perche | perche | contact | estoc | baton | — | epaule |
| frapper_pilon | pilon | contact | melee | ecrasement | — | cible |
| frapper_pilon_eleve | — | contact | melee | ecrasement | — | cible |
| frapper_sabre | sabre | contact | melee | taille_sabre | — | epaule |
| frapper_sabre_ramata | sabre_ramata | contact | melee | taille_sabre | — | epaule |
| frapper_torche | torche | projection | tir | lancer | boule_de_feu | large |
| garde_de_fer | — | sur_place | soi | garde | — | large |
| garde_de_la_source | — | sur_place | soi | garde | — | large |
| garde_de_la_source | baton_ferre | sur_place | soi | garde | — | large |
| garde_du_palais | — | sur_place | soi | garde | — | large |
| garde_du_roi | — | cinematique_liee | soi | garde | — | large |
| garde_lointaine | lance | contact | estoc | lance_deux_mains | — | zone |
| grande_lance | — | contact | estoc | estoc_lance | — | epaule |
| grele_de_pierres | — | projection | tir | fronde | pierre | large |
| griffes | — | contact | melee | morsure | — | large |
| griffure | — | contact | melee | poing | — | large |
| gueule_du_silure | — | contact | melee | morsure | — | large |
| gueule_grand_silure | — | contact | melee | morsure | — | large |
| harpon | — | projection | tir | harpon | harpon | large |
| harpon_tire | — | projection | tir | harpon | harpon | large |
| hurlement | — | sur_place | cri | ordre | — | large |
| jet_de_pierres | fronde | projection | tir | fronde | pierre | large |
| lame_basse | dagues | contact | melee | dagues | — | epaule |
| lame_de_bakary | — | contact | melee | taille_sabre | — | epaule |
| lame_de_chasse | — | contact | melee | taille_sabre | — | epaule |
| lame_de_zoa | — | contact | melee | taille_sabre | — | epaule |
| lame_du_fourneau | marteau | projection | tir | lancer | boule_de_feu | large |
| lame_du_maitre | — | contact | melee | taille_sabre | — | epaule |
| lame_du_palais | — | contact | melee | taille_sabre | — | epaule |
| lame_du_vent | sabre | contact | melee | taille_sabre | — | epaule |
| lame_fantome | — | cinematique_liee | melee | poing | — | epaule |
| lance_d_orage | — | cinematique_liee | incantation | foudre | — | cible |
| lance_de_kouassi | — | contact | estoc | estoc_lance | — | epaule |
| lance_du_chasseur | — | contact | estoc | estoc_lance | — | epaule |
| lance_eclaireur | — | contact | estoc | estoc_lance | — | epaule |
| lance_fort | — | contact | estoc | estoc_lance | — | epaule |
| lance_gravee | — | sur_place | incantation | foudre | — | cible |
| lance_modou | — | contact | estoc | estoc_lance | — | epaule |
| lance_peage | — | contact | estoc | estoc_lance | — | epaule |
| lancer_torche | — | projection | tir | lancer | boule_de_feu | large |
| les_deux_moities | — | cinematique_liee | melee | poing | — | zone |
| lever_bouclier | — | sur_place | soi | bouclier_garde | — | large |
| lien | baton | sur_place | incantation | lien | — | cible |
| lien_vital | baton | sur_place | incantation | lien | — | cible |
| machoire_de_kouassi | — | contact | melee | morsure | — | zone |
| machoires_de_givre | — | contact | melee | morsure | — | large |
| machoires_du_maitre | — | contact | melee | morsure | — | large |
| mandibules | — | contact | melee | morsure | — | large |
| morsure | — | contact | melee | morsure | — | large |
| morsure_braise | — | projection | tir | lancer | boule_de_feu | large |
| morsure_essaim | — | contact | melee | morsure | — | large |
| morsure_fleuve | — | contact | melee | morsure | — | large |
| morsure_grand_lycaon | — | contact | melee | morsure | — | large |
| morsure_lycaon | — | contact | melee | morsure | — | large |
| morsure_profonde | — | contact | melee | morsure | — | large |
| morsure_varan | — | contact | melee | morsure | — | large |
| mur_brise | masse | contact | melee | ecrasement | — | cible |
| mur_de_boucliers | — | sur_place | soi | bouclier_garde | — | large |
| mur_de_l_ecole | lance_courte | sur_place | soi | garde | — | large |
| mur_qui_rend | — | sur_place | incantation | rempart | — | large |
| muraille_d_ekondo | — | cinematique_liee | cri | ordre | — | zone |
| noeud_serre | — | sur_place | incantation | lien | — | cible |
| oeil_de_l_orage | — | cinematique_liee | incantation | foudre | — | cible |
| ombre_du_couvert | dagues | contact | melee | dagues | — | epaule |
| onguent | couteau | sur_place | incantation | soin | — | large |
| onguent | mains | sur_place | incantation | soin | — | large |
| ordre_de_la_lance | — | sur_place | cri | ordre | — | large |
| ordre_de_zoa | — | sur_place | cri | ordre | — | large |
| ordre_du_col | — | sur_place | cri | ordre | — | large |
| parade_de_bakary | — | sur_place | soi | garde | — | large |
| pas_d_avance | — | cinematique_liee | melee | poing | — | epaule |
| pas_de_ramata | sabre | contact | melee | taille_sabre | — | large |
| pas_du_buffle | — | cinematique_liee | cri | ordre | — | zone |
| passage_des_servantes | dagues | sur_place | cri | ordre | — | large |
| percee | lance | contact | estoc | lance_deux_mains | — | epaule |
| percee_du_chasseur | — | contact | estoc | estoc_lance | — | epaule |
| pierre_aveuglante | fronde | projection | tir | fronde | pierre | large |
| pierre_de_veille | — | projection | tir | fronde | pierre | large |
| pierre_de_veille | arc | projection | tir | fronde | pierre | large |
| pierre_de_veille | fronde | projection | tir | fronde | pierre | large |
| pierre_lourde | — | projection | tir | fronde | pierre | large |
| pique | — | contact | melee | morsure | — | large |
| pique_aigle | baton | projection | incantation | appel | esprit | zone |
| pique_du_calao | — | contact | melee | morsure | — | large |
| pique_noir | — | contact | melee | morsure | — | large |
| piqure | — | contact | melee | morsure | — | large |
| piqures | — | contact | melee | morsure | — | large |
| plaques_de_fer | — | sur_place | soi | garde | — | large |
| plaques_de_forge | — | sur_place | soi | garde | — | large |
| poing_de_fer | — | contact | melee | ecrasement | — | cible |
| poussiere_harmattan | fronde | contact | melee | balayage | — | zone |
| racines_du_couvert | dagues | contact | melee | poing | — | large |
| regard_d_ensemble | — | projection | incantation | vision | regard | cible |
| regard_de_la_source | — | projection | incantation | vision | regard | cible |
| regard_du_palais | dagues | projection | incantation | vision | regard | cible |
| remous | perche | projection | estoc | baton | goutte | large |
| remous_ekwalla | pagaie | contact | melee | balayage | — | large |
| rempart | baton | sur_place | incantation | rempart | — | large |
| rempart_adverse | — | sur_place | soi | garde | — | large |
| rempart_commun | — | sur_place | incantation | rempart | — | large |
| retour_du_poteau | — | contact | melee | poing | — | large |
| riposte | sabre | contact | melee | taille_sabre | — | large |
| ronger | — | contact | melee | morsure | — | large |
| roulade | — | contact | melee | balayage | — | cible |
| sabre_de_ngambi | — | contact | melee | taille_sabre | — | epaule |
| seisme | masse | contact | melee | ecrasement | — | zone |
| semer_pieges | — | sur_place | tir | lancer | — | large |
| serres | — | contact | melee | morsure | — | large |
| soin | baton | sur_place | incantation | soin | — | large |
| souffle_de_braise | — | projection | tir | lancer | boule_de_feu | large |
| souffle_de_source | — | sur_place | incantation | soin | — | large |
| source_des_veilleuses | — | cinematique_liee | incantation | appel | — | large |
| taillade | — | contact | melee | taille_sabre | — | epaule |
| taillade_modou | — | contact | melee | taille_sabre | — | epaule |
| taille_du_vent | — | contact | melee | balayage | — | epaule |
| tir_arbalete | — | projection | tir | arbalete | fleche | large |
| tir_arc | — | projection | tir | arc | fleche | large |
| tir_precis | — | projection | tir | arc_precision | fleche | large |
| tisane_amere | mains | sur_place | incantation | soin | — | large |
| torche_de_zoa | — | projection | tir | lancer | boule_de_feu | large |
| tourbillon | — | cinematique_liee | melee | poing | — | epaule |
| trait_du_pere | lance | contact | estoc | lance_deux_mains | — | epaule |
| trempe | marteau | sur_place | soi | garde | — | large |
| tribut | — | contact | melee | poing | — | large |
| vague_de_vase | — | projection | tir | lancer | goutte | large |
| veille_de_la_source | arc | sur_place | incantation | soin | — | large |
| veille_de_la_source | fronde | sur_place | incantation | soin | — | large |
| vent_d_ardoise | — | contact | melee | balayage | — | epaule |
| vent_des_cretes | — | contact | melee | balayage | — | epaule |
| vent_des_cretes | sabre_ramata | contact | melee | balayage | — | epaule |
| vision | baton | projection | incantation | vision | regard | cible |
| voile | baton | sur_place | incantation | voile | — | large |
| voile_commun | — | sur_place | incantation | voile | — | large |
| volee | — | projection | tir | arc_volee | fleche | large |
| volee_chasse | — | projection | tir | arc_volee_chasse | fleche | large |
| volee_de_fronde | fronde | projection | tir | fronde | pierre | large |
| volee_du_col | — | projection | tir | arc_volee | fleche | large |
| volee_fleuve | — | projection | tir | arc_volee | fleche | large |

## Bases à différencier en priorité

Frapper lance, Percée et Trait du père partagent le profil générique de lance.
Le duel adulte différencie déjà Frapper/Percée/Balayage par des clips dédiés.
Trait du père peut porter le pilote de projection, tandis que Frapper garde le
contact physique et Percée son identité d’estoc puissant. Coûts, dégâts et
déblocages restent ceux du catalogue. Ce choix de présentation reste à réaliser.

## Reproduction

```bash
godot --headless --audio-driver Dummy --path . -s tools/capture/inventaire_attaques.gd
```

Le JSON détaillé local `build/audit_attaques/fiches.json` contient pour chaque cas
l’intention existante, la cible, le plan résolu, les poses génériques, le rythme,
les effets, les usagers et les bases communes. Il ne valide pas leur beauté.
