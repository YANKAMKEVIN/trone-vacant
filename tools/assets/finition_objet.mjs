#!/usr/bin/env node
// Finition d'un modèle Meshy pour le poids de l'APK : retire la carte métal/rugosité (remplacée
// par une rugosité uniforme, la peinture porte déjà la matière) et nomme chaque texture par son
// rôle (« couleur », « normale ») pour que `gltf-transform resize --pattern` la vise.
//
// Usage : node finition_objet.mjs <entrée.glb> <sortie.glb> [rugosité, défaut 0.9]
// Dépendances : celles de @gltf-transform/cli 4 (GLTF_TRANSFORM_MODULES=dossier node_modules).
import { createRequire } from "node:module";
import { execFileSync } from "node:child_process";
import path from "node:path";

function modulesDir() {
	if (process.env.GLTF_TRANSFORM_MODULES) return process.env.GLTF_TRANSFORM_MODULES;
	const root = execFileSync("npm", ["root", "-g"], { encoding: "utf8" }).trim();
	return path.join(root, "@gltf-transform", "cli", "node_modules");
}

const [input, output, roughnessArg] = process.argv.slice(2);
if (!input || !output) {
	console.error("Usage : finition_objet.mjs <entrée.glb> <sortie.glb> [rugosité]");
	process.exit(2);
}
const require = createRequire(path.join(modulesDir(), "_"));
const { NodeIO } = require("@gltf-transform/core");
const { ALL_EXTENSIONS } = require("@gltf-transform/extensions");
const { prune } = require("@gltf-transform/functions");

const roughness = Number(roughnessArg ?? "0.9");
const io = new NodeIO().registerExtensions(ALL_EXTENSIONS);
const doc = await io.read(input);
for (const material of doc.getRoot().listMaterials()) {
	material.setMetallicRoughnessTexture(null);
	material.setMetallicFactor(0);
	material.setRoughnessFactor(roughness);
	material.getBaseColorTexture()?.setName("couleur");
	material.getNormalTexture()?.setName("normale");
}
await doc.transform(prune());
await io.write(output, doc);
