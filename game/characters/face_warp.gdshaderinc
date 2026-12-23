// Visage vivant (docs/tech/visage.md, « Mimiques ») : la peinture du visage HD est à plat dans sa carte UV ;
// on la fait glisser pour fermer les paupières, bouger les sourcils et ouvrir la bouche. Aucun sommet ne
// bouge, aucune texture en plus. Repères en UV par visage : data/personnages/mimiques.json.

// 0 : visage immobile ; 1 : repères dans la carte UV (visage HD) ; 2 : repères en mètres autour de l'os de la
// tête (corps d'un seul tenant, dont la peinture du visage est en morceaux).
uniform float visage_vivant = 0.0;
uniform vec4 oeil_g = vec4(0.42, 0.46, 0.5, 0.02);  // coin gauche, coin droit, milieu (v), demi-ouverture
uniform vec4 oeil_d = vec4(0.54, 0.58, 0.5, 0.02);
uniform vec2 sourcils_v = vec2(0.45, 0.45);
// Mode 2 : peau des paupières (tools/assets/visage/paupieres.py), posée au lieu d'être étirée.
uniform vec3 paupiere_peau : source_color = vec3(0.4, 0.22, 0.14);
uniform vec4 bouche = vec4(0.5, 0.05, 0.7, 0.03);   // milieu (u), demi-largeur, ligne des lèvres (v), demi-hauteur
// x : paupières (0 ouvertes, 1 closes), y : sourcils (-1 à 1), z : colère (0 à 1), w : bouche ouverte (0 à 1).
instance uniform vec4 mimique = vec4(0.0);
instance uniform float sourire = 0.0;
// Où vont les iris, en part de l'œil : x vers la gauche du personnage, y vers le bas.
instance uniform vec2 regard = vec2(0.0);
// Mode 2 : du maillage vers la tête au repos (trois lignes d'une matrice).
instance uniform vec4 tete_x = vec4(0.0);
instance uniform vec4 tete_y = vec4(0.0);
instance uniform vec4 tete_z = vec4(0.0);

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

// L'iris glisse dans l'ouverture de l'œil ; ni les coins ni les paupières ne bougent.
vec2 iris(vec2 uv, vec4 oeil) {
	float wide = (oeil.y - oeil.x) * 0.5;
	float x = (uv.x - (oeil.x + oeil.y) * 0.5) / wide;
	if (abs(x) >= 1.0) {
		return uv;
	}
	float inside = 1.0 - smoothstep(0.7, 1.05, abs(uv.y - oeil.z) / (oeil.w * sqrt(1.0 - x * x) + 0.00001));
	return uv - regard * vec2(wide, oeil.w) * (1.0 - x * x) * inside;
}

// Mode 2 : part de paupière posée sur l'œil (0 à 1), plus de 1 : la ligne sombre des cils.
float voile(vec2 uv, vec4 oeil) {
	float x = (uv.x - (oeil.x + oeil.y) * 0.5) / ((oeil.y - oeil.x) * 0.5);
	if (abs(x) >= 1.0 || mimique.x <= 0.001) {
		return 0.0;
	}
	float open = oeil.w * 1.12 * sqrt(1.0 - x * x);
	float shut = oeil.z + open * 0.5;
	float lid = mix(oeil.z - open, shut, mimique.x);
	float under = mix(oeil.z + open, shut, mimique.x);
	float soft = oeil.w * 0.16;
	float over = smoothstep(oeil.z - open - soft, oeil.z - open + soft, uv.y) * (1.0 - smoothstep(lid - soft * 0.5, lid + soft * 0.5, uv.y));
	float below = smoothstep(under - soft * 0.5, under + soft * 0.5, uv.y) * (1.0 - smoothstep(oeil.z + open - soft, oeil.z + open + soft, uv.y));
	float lash = (1.0 - smoothstep(0.0, soft * 1.3, abs(uv.y - lid))) * smoothstep(0.0, 0.25, mimique.x);
	return min(over + below, 1.0) + lash;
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
	if (visage_vivant < 1.5) {
		uv = paupiere(uv, oeil_g, sourcils_v.x);
		uv = paupiere(uv, oeil_d, sourcils_v.y);
	}
	uv = iris(uv, oeil_g);
	uv = iris(uv, oeil_d);
	return levres(uv, trou);
}

// Mode 2 : le même mouvement calculé à plat devant la tête, reporté dans la carte UV du corps par la pente
// de cette carte sous le pixel. Les glissements sont courts : ils restent dans leur morceau de peinture.
vec2 visage_projete(vec2 uv, vec3 corps, out float trou, out float lid) {
	trou = 0.0;
	lid = 0.0;
	vec4 at = vec4(corps, 1.0);
	vec2 flat_ = vec2(dot(tete_x, at), -dot(tete_y, at));
	vec2 fx = dFdx(flat_);
	vec2 fy = dFdy(flat_);
	vec2 ux = dFdx(uv);
	vec2 uy = dFdy(uv);
	float det = fx.x * fy.y - fx.y * fy.x;
	if (dot(tete_z, at) < 0.03 || abs(det) < 1e-12) {
		return uv;
	}
	lid = voile(flat_, oeil_g) + voile(flat_, oeil_d);
	vec2 move = visage(flat_, trou) - flat_;
	return uv + (ux * (move.x * fy.y - move.y * fy.x) + uy * (fx.x * move.y - fx.y * move.x)) / det;
}
