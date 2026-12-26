shader_type spatial;
// Sol d'une arête au-dessus des nuages ([RidgeGround]). L'herbe est projetée sur trois axes : sur une
// pente, elle garde sa taille au lieu de s'étirer ; la roche, fracturée, est lue à deux échelles et
// prend un relief ; une brume peinte monte des nuages le long des parois.
// Coût : quatre lectures sur l'herbe, cinq sur la roche ; les deux seulement à la lisière.
render_mode cull_disabled;

uniform sampler2D herbe_image : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D roche_image : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D roche_relief : hint_normal, repeat_enable, filter_linear_mipmap;
uniform vec4 herbe_teinte : source_color = vec4(1.0);
uniform vec4 roche_teinte : source_color = vec4(1.0);
uniform float herbe_echelle = 0.33;
uniform float roche_echelle = 0.2;
uniform float relief = 0.8;
// Deux plans de plus, à 45° : sans eux, un talus moyen est vu de biais par les trois axes et l'herbe s'allonge.
uniform bool incline = false;
uniform vec2 pente = vec2(0.22, 0.4);
uniform vec2 brume_y = vec2(-100.0, -99.0);
uniform vec4 brume : source_color = vec4(0.78, 0.82, 0.87, 1.0);

varying vec3 lieu;
varying vec3 dehors;

void vertex() {
	lieu = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	dehors = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	// Le pied déjà noyé plonge sous les nuages : sinon il dépasse d'un creux en plaque unie.
	VERTEX.y -= 24.0 * (1.0 - smoothstep(brume_y.x - 2.0, brume_y.x + 2.0, lieu.y));
}

vec3 trois(sampler2D image, vec3 p, vec3 w, vec3 dx, vec3 dy) {
	return textureGrad(image, p.zy, dx.zy, dy.zy).rgb * w.x + textureGrad(image, p.xz, dx.xz, dy.xz).rgb * w.y
		+ textureGrad(image, p.xy, dx.xy, dy.xy).rgb * w.z;
}

void fragment() {
	vec3 n = normalize(dehors);
	vec3 w = pow(abs(n), vec3(5.0));
	w /= w.x + w.y + w.z;
	vec3 dx = dFdx(lieu);
	vec3 dy = dFdy(lieu);
	// Lisière irrégulière : l'herbe descend dans les creux, la roche perce sur les bosses.
	float bord = 0.05 * (sin(lieu.x * 1.7 + lieu.y * 0.9) * sin(lieu.z * 1.3 - lieu.y * 1.1)
		+ 0.6 * sin(lieu.x * 4.1 - lieu.z * 3.3));
	float raide = smoothstep(pente.x, pente.y, 1.0 - n.y + bord);
	// Plus bas que l'arête, dans la brume, plus rien ne pousse.
	raide = max(raide, 1.0 - smoothstep(brume_y.y - 1.0, brume_y.y + 5.0, lieu.y + bord * 30.0));
	vec3 couleur = vec3(0.0);
	if (raide < 0.99) {
		vec3 herbe = trois(herbe_image, lieu * herbe_echelle, w, dx * herbe_echelle, dy * herbe_echelle) * herbe_teinte.rgb;
		// Une seconde lecture, tournée et plus large, prend le relais par taches : la trame disparaît.
		mat2 tour = mat2(vec2(0.79, 0.61), vec2(-0.61, 0.79)) * (herbe_echelle * 0.63);
		vec3 autre = textureGrad(herbe_image, tour * lieu.xz, tour * dx.xz, tour * dy.xz).rgb * herbe_teinte.rgb;
		float tache = smoothstep(-0.25, 0.35, sin(lieu.x * 0.73 + 1.7 * sin(lieu.z * 0.41)) * sin(lieu.z * 0.67 - lieu.x * 0.19));
		if (incline) {
			vec3 e = lieu * herbe_echelle;
			vec3 ex = dx * herbe_echelle;
			vec3 ey = dy * herbe_echelle;
			vec2 sens = vec2(n.x < 0.0 ? -1.0 : 1.0, n.z < 0.0 ? -1.0 : 1.0);
			// Le long de la pente : x (ou z) et y, comptés sur le plan à 45°.
			vec3 vx = vec3(0.7071 * sens.x, -0.7071, 0.0);
			vec3 vz = vec3(0.0, -0.7071, 0.7071 * sens.y);
			vec2 biais = pow(max(vec2(abs(n.x), abs(n.z)) + n.y, 0.0) * 0.7071, vec2(14.0));
			vec3 axes = pow(abs(n), vec3(14.0));
			float somme = axes.x + axes.y + axes.z + biais.x + biais.y;
			vec3 plans = trois(herbe_image, e, axes, ex, ey);
			plans += textureGrad(herbe_image, vec2(e.z, dot(e, vx)), vec2(ex.z, dot(ex, vx)), vec2(ey.z, dot(ey, vx))).rgb * biais.x;
			plans += textureGrad(herbe_image, vec2(e.x, dot(e, vz)), vec2(ex.x, dot(ex, vz)), vec2(ey.x, dot(ey, vz))).rgb * biais.y;
			herbe = plans / somme * herbe_teinte.rgb;
			tache *= smoothstep(0.82, 0.94, n.y);
		}
		herbe = mix(herbe, autre, incline ? tache : tache * w.y);
		// Grandes plages plus vertes ou plus sèches : le motif ne se compte plus.
		float plage = 0.5 + 0.5 * sin(lieu.x * 0.31 + 1.3 * sin(lieu.z * 0.23)) * sin(lieu.z * 0.27 + lieu.x * 0.11);
		couleur = herbe * mix(vec3(0.78, 0.86, 0.72), vec3(1.08, 1.02, 0.94), plage) * (1.0 - raide);
	}
	if (raide > 0.01) {
		// Roche : grands pans, puis éclats fins ; jamais la même rencontre des deux.
		vec3 p = lieu * roche_echelle;
		vec2 cote = w.x > w.z ? p.zy : p.xy;
		vec2 cote_dx = (w.x > w.z ? dx.zy : dx.xy) * roche_echelle;
		vec2 cote_dy = (w.x > w.z ? dy.zy : dy.xy) * roche_echelle;
		vec3 pans = textureGrad(roche_image, cote * 0.37 + 0.21, cote_dx * 0.37, cote_dy * 0.37).rgb;
		vec3 fin = trois(roche_image, p, w, dx * roche_echelle, dy * roche_echelle);
		vec3 roche = fin * (0.35 + 1.55 * pans.g) * roche_teinte.rgb;
		couleur += roche * raide;
		vec3 bosse = textureGrad(roche_relief, cote, cote_dx, cote_dy).xyz * 2.0 - 1.0;
		vec3 est = w.x > w.z ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
		vec3 pli = normalize(n + (est * bosse.x + vec3(0.0, 1.0, 0.0) * bosse.y) * relief * raide);
		NORMAL = normalize((VIEW_MATRIX * vec4(pli, 0.0)).xyz);
	}
	float noye = 1.0 - smoothstep(brume_y.x, brume_y.y, lieu.y + 1.4 * sin(lieu.x * 0.21) * sin(lieu.z * 0.17 + 1.0));
	// Teinte des sommets (parois modelées, [CliffWall]) : fentes sombres, coulées de mousse ; blanche ailleurs.
	ALBEDO = couleur * COLOR.rgb * (1.0 - noye);
	EMISSION = brume.rgb * noye;
	ROUGHNESS = 0.96;
	SPECULAR = 0.12 * (1.0 - noye);
}
