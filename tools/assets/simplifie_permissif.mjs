#!/usr/bin/env node
// Simplifie un modèle dont les coutures d'UV bloquent `gltf-transform simplify` (modèles Meshy :
// atlas de textures très découpé). meshoptimizer en mode « Permissive » autorise les fusions à
// travers les coutures ; la tolérance d'erreur reste bornée, la silhouette est gardée.
//
// Usage : node simplifie_permissif.mjs <entrée.glb> <sortie.glb> <part des triangles> [erreur]
//         node simplifie_permissif.mjs <entrée.glb> <sortie.glb> --parts=<maillage>:<part>,… [erreur]
//   (personnages riggés : une part par maillage, coutures d'UV gardées, normales et UV pesées)
// Dépendances : celles de @gltf-transform/cli 4 (GLTF_TRANSFORM_MODULES=dossier node_modules).
import { createRequire } from "node:module";
import { execFileSync } from "node:child_process";
import path from "node:path";

function modulesDir() {
	if (process.env.GLTF_TRANSFORM_MODULES) return process.env.GLTF_TRANSFORM_MODULES;
	const root = execFileSync("npm", ["root", "-g"], { encoding: "utf8" }).trim();
	return path.join(root, "@gltf-transform", "cli", "node_modules");
}

const [input, output, ratioArg, errorArg] = process.argv.slice(2);
if (!input || !output || !ratioArg) {
	console.error("Usage : simplifie_permissif.mjs <entrée.glb> <sortie.glb> <part> [erreur]");
	process.exit(2);
}
const require = createRequire(path.join(modulesDir(), "_"));
const { NodeIO } = require("@gltf-transform/core");
const { ALL_EXTENSIONS } = require("@gltf-transform/extensions");
const { prune, compactPrimitive } = require("@gltf-transform/functions");
const { MeshoptSimplifier } = require("meshoptimizer");

const parts = ratioArg.startsWith("--parts=")
	? new Map(ratioArg.slice(8).split(",").map((p) => [p.split(":")[0], Number(p.split(":")[1])]))
	: null;
const ratio = Number(ratioArg);
const error = Number(errorArg ?? "0.02");
await MeshoptSimplifier.ready;
const io = new NodeIO().registerExtensions(ALL_EXTENSIONS);
const doc = await io.read(input);

// Normale (3) et UV (2) de chaque sommet, pour que la simplification garde ombrage et peinture.
function attributes(prim, count) {
	const normal = prim.getAttribute("NORMAL").getArray();
	const uv = prim.getAttribute("TEXCOORD_0").getArray();
	const out = new Float32Array(count * 5);
	for (let i = 0; i < count; i++) {
		out.set([normal[3 * i], normal[3 * i + 1], normal[3 * i + 2], uv[2 * i], uv[2 * i + 1]], 5 * i);
	}
	return out;
}

let before = 0;
let after = 0;
let worst = 0;
for (const mesh of doc.getRoot().listMeshes()) {
	if (parts && !parts.has(mesh.getName())) continue;
	const share = parts ? parts.get(mesh.getName()) : ratio;
	for (const prim of mesh.listPrimitives()) {
		const indices = prim.getIndices();
		const position = prim.getAttribute("POSITION");
		if (!indices || !position) continue;
		const source = new Uint32Array(indices.getArray());
		const target = Math.max(3, Math.floor((source.length * share) / 3) * 3);
		const positions = new Float32Array(position.getArray());
		const [result, reached] = parts
			? MeshoptSimplifier.simplifyWithAttributes(source, positions, 3,
				attributes(prim, position.getCount()), 5, [0.5, 0.5, 0.5, 1, 1], null, target, error)
			: MeshoptSimplifier.simplify(source, positions, 3, target, error, ["Permissive"]);
		before += source.length / 3;
		after += result.length / 3;
		worst = Math.max(worst, reached);
		indices.setArray(new Uint32Array(result));
		compactPrimitive(prim);
	}
}
await doc.transform(prune({ keepLeaves: parts !== null, keepExtras: parts !== null }));
await io.write(output, doc);
console.error(`${path.basename(input)} : ${before} → ${after} triangles (erreur atteinte ${worst.toFixed(4)})`);
