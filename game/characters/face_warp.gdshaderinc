// Visage vivant (docs/tech/visage.md, « Mimiques ») : la peinture du visage HD est à plat dans sa carte UV ;
// on la fait glisser pour fermer les paupières, bouger les sourcils et ouvrir la bouche. Aucun sommet ne
// bouge, aucune texture en plus. Repères en UV par visage : data/personnages/mimiques.json.

uniform float visage_vivant = 0.0;
uniform vec4 oeil_g = vec4(0.42, 0.46, 0.5, 0.02);  // coin gauche, coin droit, milieu (v), demi-ouverture
uniform vec4 oeil_d = vec4(0.54, 0.58, 0.5, 0.02);
uniform vec2 sourcils_v = vec2(0.45, 0.45);
uniform vec4 bouche = vec4(0.5, 0.05, 0.7, 0.03);   // milieu (u), demi-largeur, ligne des lèvres (v), demi-hauteur
// x : paupières (0 ouvertes, 1 closes), y : sourcils (-1 à 1), z : colère (0 à 1), w : bouche ouverte (0 à 1).
instance uniform vec4 mimique = vec4(0.0);
instance uniform float sourire = 0.0;

vec2 sourcil(vec2 uv, vec4 oeil, float brow, float side) {
	float reach = (oeil.z - oeil.w - brow) * 0.95;
	float away = 1.0 - smoothstep(0.35, 1.0, abs(uv.y - brow) / max(reach, 0.001));
	float mid = (oeil.x + oeil.y) * 0.5;
	float wide = (oeil.y - oeil.x) * 0.5;
	float x = (uv.x - mid) / wide;
	away *= 1.0 - smoothstep(1.1, 1.9, abs(x));
	float inner = smoothstep(-0.6, 1.2, x * side);
	uv.y += away * reach * (0.42 * mimique.y - 0.5 * mimique.z * inner);
	uv.x -= away * wide * 0.16 * mimique.z * side * inner;
	return uv;
}

vec2 paupiere(vec2 uv, vec4 oeil, float brow) {
	float x = (uv.x - (oeil.x + oeil.y) * 0.5) / ((oeil.y - oeil.x) * 0.5);
	if (abs(x) >= 1.0 || mimique.x <= 0.001) {
		return uv;
	}
	float open = oeil.w * sqrt(1.0 - x * x);
	float top = oeil.z - open;
	float low = oeil.z + open;
	// Sourcil collé à l'œil : pas assez de peau au-dessus, c'est la paupière du bas qui monte.
	float room = clamp((oeil.z - oeil.w - brow) / (oeil.w * 2.0), 0.0, 1.0);
	float shut = oeil.z + open * mix(-0.75, 0.55, room);
	float lid = mix(top, shut, mimique.x);
	float under = mix(low, shut, mimique.x);
	float over_edge = max(top - oeil.w * 1.1, mix(brow, top, 0.5));
	float under_edge = low + oeil.w * 0.9;
	if (uv.y > over_edge && uv.y < lid) {
		uv.y = over_edge + (uv.y - over_edge) * (top - over_edge) / (lid - over_edge);
	} else if (uv.y > under && uv.y < under_edge) {
		uv.y = under_edge - (under_edge - uv.y) * (under_edge - low) / (under_edge - under);
	}
	return uv;
}

vec2 levres(vec2 uv, out float trou) {
	trou = 0.0;
	float x = (uv.x - bouche.x) / bouche.y;
	float h = bouche.w;
	float near = 1.0 - smoothstep(1.0, 2.6, abs(uv.y - bouche.z) / (h * 1.6));
	// Sourire (ou moue) : les coins montent (ou tombent), puis le mouvement se perd dans la joue.
	float corner = smoothstep(0.35, 1.0, abs(x)) * (1.0 - smoothstep(1.0, 1.7, abs(x)));
	uv.y += near * corner * sourire * h * 0.55;
	uv.x -= near * corner * sign(x) * max(sourire, 0.0) * bouche.y * 0.10;
	if (abs(x) >= 0.92 || mimique.w <= 0.001) {
		return uv;
	}
	float gap = mimique.w * h * 1.05 * sqrt(1.0 - x * x / 0.8464);
	float up = bouche.z - gap * 0.3;
	float down = bouche.z + gap * 0.7;
	float up_edge = bouche.z - h * 1.3;
	float down_edge = bouche.z + h * 2.6;
	if (uv.y > up_edge && uv.y < up) {
		uv.y = up_edge + (uv.y - up_edge) * (bouche.z - up_edge) / (up - up_edge);
	} else if (uv.y > down && uv.y < down_edge) {
		uv.y = down_edge - (down_edge - uv.y) * (down_edge - bouche.z) / (down_edge - down);
	} else if (uv.y >= up && uv.y <= down) {
		// Le creux : sombre, avec l'éclat des dents du haut quand la bouche s'ouvre bien.
		float edge = min(uv.y - up, down - uv.y) / max(gap, 0.0001);
		float teeth = (1.0 - smoothstep(0.22, 0.34, (uv.y - up) / max(gap, 0.0001))) * smoothstep(0.35, 0.7, mimique.w)
			* (1.0 - smoothstep(0.5, 0.8, abs(x)));
		trou = smoothstep(0.0, 0.14, edge) * (1.0 + teeth);
		uv.y = bouche.z;
	}
	return uv;
}

// Où lire la peinture en [uv] ; [trou] : 0 peau, 1 intérieur de la bouche, vers 2 les dents.
vec2 visage(vec2 uv, out float trou) {
	uv = sourcil(uv, oeil_g, sourcils_v.x, 1.0);
	uv = sourcil(uv, oeil_d, sourcils_v.y, -1.0);
	uv = paupiere(uv, oeil_g, sourcils_v.x);
	uv = paupiere(uv, oeil_d, sourcils_v.y);
	return levres(uv, trou);
}
