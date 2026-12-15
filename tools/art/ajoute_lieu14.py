#!/usr/bin/env python3
"""Ajoute (ou remplace) l'entrée d'un lieu dans sons.json et lumiere.json sans reformater le fichier.
Usage : ajoute_lieu14.py <lieu> '<json sons>' '<json lumiere>'"""
import json, re, sys, os
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")


def put(path, lieu, value, last_key_indent, close_indent):
    s = open(os.path.join(ROOT, path)).read()
    line = f'{last_key_indent}"{lieu}": {json.dumps(value, ensure_ascii=False)}'
    pat = re.compile(r'^' + re.escape(last_key_indent) + r'"' + lieu + r'": .*?(,?)$', re.M)
    if pat.search(s):
        s = pat.sub(lambda m: line + m.group(1), s, count=1)
    else:  # avant la fin de l'objet "lieux" : dernière ligne d'entrée du fichier
        i = s.rindex("\n" + close_indent + "}")
        head = s[:i]
        if not head.rstrip().endswith(","):
            head = head.rstrip() + ","
        s = head + "\n" + line + s[i:]
    open(os.path.join(ROOT, path), "w").write(s)


lieu = sys.argv[1]
put("data/deux_d/sons.json", lieu, json.loads(sys.argv[2]), "  ", " ")
put("data/deux_d/lumiere.json", lieu, json.loads(sys.argv[3]), "    ", "  ")
