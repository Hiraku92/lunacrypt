"""Résume les parties du joueur automatique : réussite par monde et par arme, salles meurtrières, dégâts par attaquant, valeur des dons."""
import collections
import json
import pathlib
import statistics
import sys

d = pathlib.Path(sys.argv[1])
parties, autres = [], []
for l in (d / "bot.jsonl").read_text(encoding="utf-8").splitlines():
    try:
        parties.append(json.loads(l))
    except ValueError:
        autres.append(l)
print(f"{len(parties)} parties, {len(autres)} lignes illisibles")
for l in autres[:10]:
    print("  ?", l[:200])


def ligne(nom, ps):
    v = sum(p["victoire"] for p in ps)
    s = sorted(p["salle"] for p in ps)
    dur = statistics.median(p["duree"] for p in ps) / 60
    vic = [p["duree"] / 60 for p in ps if p["victoire"]]
    print(f"{nom:<22} n={len(ps):<4} gagnées {100 * v / len(ps):5.1f} %  salle médiane {s[len(s) // 2]:>2}  quart {s[len(s) // 4]:>2}  durée {dur:4.1f} min"
          + (f"  victoire {statistics.median(vic):4.1f} min" if vic else "") + (f"  BLOQUÉES {sum(p['bloque'] for p in ps)}" if any(p["bloque"] for p in ps) else ""))


print("\n== par monde")
for ch in range(6):
    ps = [p for p in parties if p["ch"] == ch]
    if ps:
        ligne(f"monde {ch + 1}", ps)
print("\n== par arme")
for a in ("dagues", "arbalete", "faux", "orbe"):
    ps = [p for p in parties if p["arme"] == a]
    if ps:
        ligne(a, ps)
print("\n== par pouvoir")
for a in ("croissant", "eclipse", "maree", "rousse"):
    ps = [p for p in parties if p["pouvoir"] == a]
    if ps:
        ligne(a, ps)
print("\n== où l'on tombe (monde : salle x fois)")
for ch in range(6):
    c = collections.Counter(p["salle"] for p in parties if p["ch"] == ch and not p["victoire"])
    print(f"monde {ch + 1} :", ", ".join(f"{s}×{n}" for s, n in c.most_common(9)))
print("\n== qui blesse (part des dégâts reçus par monde)")
for ch in range(6):
    c = collections.Counter()
    for p in parties:
        if p["ch"] == ch:
            c.update(p["degats"])
    t = sum(c.values()) or 1
    print(f"monde {ch + 1} :", ", ".join(f"{k or '?'} {100 * n / t:.0f} %" for k, n in c.most_common(9)))
print("\n== dons : salle atteinte en plus de la moyenne du monde quand on les a")
moy = {ch: statistics.mean([p["salle"] + 12 * p["victoire"] for p in parties if p["ch"] == ch] or [0]) for ch in range(6)}
vals = collections.defaultdict(list)
for p in parties:
    if len(p["dons"]) >= 4:
        for x in p["dons"][:8]:
            vals[x].append(p["salle"] + 12 * p["victoire"] - moy[p["ch"]])
for x, l in sorted(vals.items(), key=lambda kv: -statistics.mean(kv[1])):
    print(f"  {x:<14} {statistics.mean(l):+6.1f}   ({len(l)})")
print("\n== campagnes (un joueur qui part de zéro)")
par = collections.defaultdict(list)
for l in (d / "campagnes.txt").read_text(encoding="utf-8").splitlines():
    if l.startswith("{"):
        r = json.loads(l)
        par[r["monde"]].append(r)
    elif l.strip():
        print("  " + l[:160])
for m in sorted(par):
    e = [r["essais"] for r in par[m]]
    print(f"monde {m} : essais médians {statistics.median(e)}  (de {min(e)} à {max(e)}), {statistics.median(r['minutes'] for r in par[m])} min, talents {statistics.median(r['talents'] for r in par[m])}, finis {sum(r['fini'] for r in par[m])}/{len(par[m])}")
