"""Score an analyzer against the labeled set.

    python scripts/evaluate.py                       # reference pipeline
    python scripts/evaluate.py --factory mypkg.mod:build_analyzer   # your real pipeline
    python scripts/evaluate.py --verbose             # show every score

The factory must return an object with .analyze(text) -> something with .verdict/.score
(or a dict with those keys). Exit code is 1 if any dangerous error occurs:
a SCAM scored SAFE (missed scam) or a SAFE message scored SCAM (blocked legit message).
"""
import argparse, importlib, json, os, sys
from collections import Counter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, ROOT)

LABELS = ["SAFE", "SUSPICIOUS", "SCAM"]


def load_factory(spec):
    if not spec:
        from scamshield import build_default_analyzer
        return build_default_analyzer
    mod, fn = spec.split(":")
    return getattr(importlib.import_module(mod), fn)


def get(r, k):
    v = r[k] if isinstance(r, dict) else getattr(r, k)
    return getattr(v, "value", v)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--factory"); ap.add_argument("--verbose", action="store_true")
    ap.add_argument("--data", default=os.path.join(ROOT, "tests", "data", "labeled_messages.json"))
    a = ap.parse_args()
    analyzer = load_factory(a.factory)()
    data = json.load(open(a.data, encoding="utf-8"))

    cm, per_cat, wrong, dangerous = Counter(), {}, [], []
    for d in data:
        r = analyzer.analyze(d["text"])
        got, exp = get(r, "verdict"), d["expected_verdict"]
        cm[(exp, got)] += 1
        ok = got == exp
        c = per_cat.setdefault(d["category"], [0, 0]); c[0] += ok; c[1] += 1
        if a.verbose:
            print(f"{'OK ' if ok else 'BAD'} {d['id']} exp={exp:<10} got={got:<10} score={get(r,'score')}")
        if not ok:
            wrong.append((d["id"], exp, got, get(r, "score")))
        if (exp, got) in (("SCAM", "SAFE"), ("SAFE", "SCAM")):
            dangerous.append(d["id"])

    n = len(data); correct = sum(cm[(l, l)] for l in LABELS)
    print(f"\nAccuracy: {correct}/{n} = {correct/n:.1%}\n")
    print("Confusion matrix (rows = expected, cols = predicted)")
    print(f"{'':<12}" + "".join(f"{l:>12}" for l in LABELS))
    for e in LABELS:
        print(f"{e:<12}" + "".join(f"{cm[(e,g)]:>12}" for g in LABELS))
    print("\nPer category")
    for c, (k, t) in sorted(per_cat.items()):
        print(f"  {c:<20} {k}/{t}")
    if wrong:
        print("\nMisclassified:")
        for w in wrong:
            print("  %s expected %s got %s (score %s)" % w)
    if dangerous:
        print("\nDANGEROUS ERRORS:", ", ".join(dangerous))
    sys.exit(1 if dangerous else 0)


if __name__ == "__main__":
    main()
