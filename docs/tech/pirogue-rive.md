# C9 — poussée et pagaie sur la rive

La prise réemploie `Salle/Batisses/pirogue_13`, sans seconde coque. Le nouvel objet `decor` anime sa position absolue dans le repère du décor, puis transporte uniquement les passagers déjà possédés par la prise. `_apply` remet leurs trajectoires avant chaque déplacement : ni dérive cumulative ni étirement.

La main gauche de Pa Eboa est orientée avant l’approche. Son retrait s’effectue encore sous contrainte, avant de rendre le bras à la pose de garde. La coque attend la poussée, puis dérive de 0,65 m, 1,4 m et 2,4 m au fil des trois prises. La flottaison ambiante de cette seule coque est suspendue pendant le contact et restaurée à la fin ; les autres bateaux restent inchangés. La dernière prise propriétaire restaure le transform d’origine ; une ancienne prise libérée après transfert ne remet pas le bateau au départ.

La même pagaie en bois passe de `rive_pousse` à `rive_ordre`, puis `rive_perche`. Les deux paumes guident une hampe rigide, avec les portages déjà employés au chenal C6. Les inserts d’Ekwalla suivent son siège déplacé ; le dernier cadre a été recomposé après refus d’un insert caché par une racine.

Les tests distinguent la peau réelle de Pa Eboa / les vrais triangles de poupe, la rigidité de la pagaie et les longueurs des bras, les passages rapides, les mouvements réduits et la restauration. Conséquences, statistiques et équipement ne changent pas. La 2D n’exécute pas ces prises 3D.

Limites : prise de la perche, contact de l’estoc de Modou, chute physique de la perche, réactions fines de Kamé et funérailles restent à traiter séparément. Ce lot ne termine pas toute la mort de Pa Eboa.
