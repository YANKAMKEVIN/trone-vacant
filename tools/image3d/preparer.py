"""Détoure l'image d'un objet (BiRefNet, licence MIT ; pas le modèle par défaut de rembg,
BRIA RMBG 2.0, non commercial) et remplit le fond par la couleur de l'objet la plus proche,
pour que les bords mal calés de la projection prennent la couleur de l'objet et non du blanc.
Sortie : PNG RGBA (RGB rempli, alpha = masque de l'objet)."""
from __future__ import annotations

import numpy as np
from PIL import Image


def remplir_fond(rgb: np.ndarray, masque: np.ndarray) -> np.ndarray:
	"""Chaque pixel hors masque prend la couleur du pixel de l'objet le plus proche."""
	from scipy import ndimage
	if not masque.any():
		raise ValueError("détourage vide : aucun objet trouvé dans l'image")
	_, (iy, ix) = ndimage.distance_transform_edt(~masque, return_indices=True)
	return rgb[iy, ix]


def preparer(source: str, sortie: str) -> Image.Image:
	"""Écrit l'image préparée et renvoie l'objet détouré (RGBA, fond transparent) pour Hunyuan3D."""
	from rembg import new_session, remove
	rgb = Image.open(source).convert("RGB")
	detoure = remove(rgb, session=new_session("birefnet-general"))
	masque = np.array(detoure)[:, :, 3] > 127
	rempli = remplir_fond(np.array(rgb), masque)
	Image.fromarray(np.dstack([rempli, (masque * 255).astype(np.uint8)])).save(sortie)
	return detoure.convert("RGBA")
