class_name SaveEnvelope
extends RefCounted
## Enveloppe d'une sauvegarde : format, version, somme de contrôle, contenu.
##
## Fichier écrit :
## [codeblock]
## { "format": "trone-vacant", "version": 1, "checksum": "9f3a…", "payload": { … } }
## [/codeblock]
## La somme FNV-1a 32 bits porte sur le texte canonique du contenu (clés triées, flottants en
## pleine précision). Le contenu est d'abord normalisé par un aller-retour JSON : les entiers
## deviennent des flottants comme à la relecture, si bien que la somme recalculée sur le
## contenu relu est identique à celle de l'écriture. Classe pure, sans disque.

const FORMAT: String = "trone-vacant"
const FNV_OFFSET: int = 0x811c9dc5
const FNV_PRIME: int = 0x01000193
const MASK_32: int = 0xffffffff


## Somme FNV-1a 32 bits de [param text] (UTF-8), en 8 chiffres hexadécimaux.
static func fnv1a(text: String) -> String:
	var hash := FNV_OFFSET
	for byte in text.to_utf8_buffer():
		hash = ((hash ^ byte) * FNV_PRIME) & MASK_32
	return "%08x" % hash


## Texte canonique d'un contenu déjà normalisé.
static func canonical(payload: Dictionary) -> String:
	return JSON.stringify(payload, "", true, true)


## Contenu tel qu'il sera relu (aller-retour JSON). Rend {} si [param payload] n'est pas
## représentable en JSON.
static func normalize(payload: Dictionary) -> Dictionary:
	var parsed: Variant = JSON.parse_string(canonical(payload))
	return parsed if parsed is Dictionary else {}


## Texte du fichier pour [param payload] à la version [param version].
static func wrap(payload: Dictionary, version: int) -> String:
	var normalized := normalize(payload)
	var root := {
		"format": FORMAT,
		"version": version,
		"checksum": "00000000",
		"payload": normalized,
	}
	# Godot peut modifier un ultime bit flottant en relisant son propre JSON.
	# Sceller les valeurs effectivement relues, puis remplacer seulement le champ racine :
	# ne plus réencoder le corps, ne pas arrondir les coordonnées ni affaiblir la validation.
	var text := JSON.stringify(root, "\t", false, true)
	var stored: Dictionary = JSON.parse_string(text)
	var checksum := fnv1a(canonical(stored.payload))
	var marker := '"checksum": "00000000"'
	var at := text.find(marker)
	if at < 0:
		push_error("Champ de contrôle absent de l’enveloppe sérialisée")
		return ""
	return text.left(at) + marker.replace("00000000", checksum) + text.substr(at + marker.length())


## Ouvre une enveloppe. Rend { ok, error, version, payload } ; [code]error[/code] est un
## message lisible (vide si ok).
static func unwrap(text: String) -> Dictionary:
	var result := {"ok": false, "error": "", "version": 0, "payload": {}}
	if text.strip_edges().is_empty():
		result.error = "fichier vide"
		return result
	var json := JSON.new()
	var parsed: Variant = json.data if json.parse(text) == OK else null
	if not parsed is Dictionary:
		result.error = "JSON illisible"
		return result
	var root: Dictionary = parsed
	if root.get("format") != FORMAT:
		result.error = "format inconnu"
		return result
	var version: Variant = root.get("version")
	if not (version is float or version is int) or int(version) < 1 or float(version) != int(version):
		result.error = "version invalide"
		return result
	var payload: Variant = root.get("payload")
	if not payload is Dictionary:
		result.error = "contenu absent"
		return result
	if root.get("checksum") != fnv1a(canonical(payload)):
		result.error = "somme de contrôle fausse"
		return result
	result.ok = true
	result.version = int(version)
	result.payload = payload
	return result
