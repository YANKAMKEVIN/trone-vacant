"""Le carnet Colab embarque kaggle/generer.py : il doit rester identique (sinon relancer
colab/fabriquer_carnet.py). Vérifie aussi que generer.py se compile."""
import json
import os
import py_compile
import unittest

ICI = os.path.dirname(os.path.abspath(__file__))


class TestCarnet(unittest.TestCase):
	def test_generer_compile(self):
		py_compile.compile(os.path.join(ICI, "kaggle", "generer.py"), doraise=True)

	def test_carnet_colab_a_jour(self):
		code = open(os.path.join(ICI, "kaggle", "generer.py"), encoding="utf-8").read()
		carnet = json.load(open(os.path.join(ICI, "colab", "image3d.ipynb"), encoding="utf-8"))
		embarque = ["".join(c["source"]) for c in carnet["cells"] if c["cell_type"] == "code"]
		self.assertIn("%%writefile /content/generer.py\n" + code.strip(), embarque,
			"carnet Colab périmé : python3 tools/image3d/colab/fabriquer_carnet.py")


if __name__ == "__main__":
	unittest.main()
