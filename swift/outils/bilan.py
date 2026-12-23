"""Résume les parties du joueur automatique : réussite par réglage, par monde et par arme, salles meurtrières, dégâts par attaquant, valeur des dons."""
import collections
import json
import pathlib
import statistics as st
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
    print("  ?", l[:300])
variantes = list(dict.fromkeys(p["variante"] for p in parties))
variantes.sort()


def pc(ps):
    return f"{100 * sum(p['victoire'] for p in ps) / len(ps):3.0f}%/{sorted(p['salle'] for p in ps)[len(ps) // 2]:<2}" + (f"b{sum(p['bloque'] for p in ps)}" if any(p["bloque"] for p in ps) else "  ")


print("\n== victoires / salle médiane (b = parties bloquées), par réglage et par monde")
print(f"{'':<12}" + "".join(f"monde {c + 1:<7}" for c in range(6)) + "  min/partie  s/salle  s/boss")
for v in variantes:
    ps = [p for p in parties if p["variante"] == v]
    sec = [s for p in ps for s in p["secondes"][:49]]
    boss = [p["secondes"][49] for p in ps if len(p["secondes"]) >= 50]
    print(f"{v:<12}" + "".join(f"{pc([p for p in ps if p['ch'] == c]):<13}" for c in range(6)) + f"  {st.median(p['duree'] for p in ps) / 60:5.1f}   {st.mean(sec):5.1f}   {st.mean(boss) if boss else 0:5.1f}")
print("\n== par arme (tous réglages)")
for a in ("dagues", "arbalete", "faux", "orbe"):
    ps = [p for p in parties if p["arme"] == a]
    if ps:
        print(f"{a:<10}", pc(ps), f"durée {st.median(p['duree'] for p in ps) / 60:.1f} min")
print("\n== par pouvoir")
for a in ("croissant", "eclipse", "maree", "rousse"):
    ps = [p for p in parties if p["pouvoir"] == a]
    if ps:
        print(f"{a:<10}", pc(ps))
print("\n== où l'on tombe")
for ch in range(6):
    c = collections.Counter(p["salle"] for p in parties if p["ch"] == ch and not p["victoire"] and not p["bloque"])
    print(f"monde {ch + 1} :", ", ".join(f"{s}×{n}" for s, n in sorted(c.items(), key=lambda kv: -kv[1])[:12]))
print("\n== qui blesse (part des dégâts reçus) et qui achève")
for ch in range(6):
    c, k = collections.Counter(), collections.Counter()
    for p in parties:
        if p["ch"] == ch:
            c.update(p["degats"])
            if p["tueur"] and not p["bloque"]:
                k[p["tueur"]] += 1
    t = sum(c.values()) or 1
    print(f"monde {ch + 1} :", ", ".join(f"{x or '?'} {100 * n / t:.0f}%" for x, n in c.most_common(9)), " | achèvent :", ", ".join(f"{x}×{n}" for x, n in k.most_common(6)))
print("\n== dons : salle atteinte par rapport à la moyenne du même monde et du même réglage")
grp = collections.defaultdict(list)
for p in parties:
    grp[(p["variante"], p["ch"])].append(p["salle"] + 12 * p["victoire"])
vals = collections.defaultdict(list)
for p in parties:
    if len(p["dons"]) >= 3 and not p["bloque"]:
        for x in p["dons"][:10]:
            vals[x].append(p["salle"] + 12 * p["victoire"] - st.mean(grp[(p["variante"], p["ch"])]))
print("  " + ", ".join(f"{x} {st.mean(l):+.1f}({len(l)})" for x, l in sorted(vals.items(), key=lambda kv: -st.mean(kv[1]))))
print("\n== blocages")
for p in [p for p in parties if p["bloque"]][:14]:
    print(f"- monde {p['ch'] + 1} salle {p['salle']} {p['arme']} {p['variante']} dons {','.join(p['dons'][-6:])}\n    {p['diag'][:1100]}")
print("\n== campagnes (un joueur qui part de zéro)")
par = collections.defaultdict(list)
for l in (d / "campagnes.txt").read_text(encoding="utf-8").splitlines():
    v, _, r = l.partition(" ")
    if r.startswith("{"):
        r = json.loads(r)
        par[(v, r["monde"])].append(r)
    elif r.strip().startswith("campagne") or "ARRÊT" in r:
        print("  " + l[:160])
for (v, m) in sorted(par):
    e = [r["essais"] for r in par[(v, m)]]
    print(f"{v} monde {m} : essais médians {st.median(e)} ({min(e)}-{max(e)}), {st.median(r['minutes'] for r in par[(v, m)])} min, talents {st.median(r['talents'] for r in par[(v, m)])}, finis {sum(r['fini'] for r in par[(v, m)])}/{len(e)}")
