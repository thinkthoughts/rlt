"""Audit named theorem coverage in a Lean 4 export format 3.1.0 artifact."""
import argparse
import hashlib
import json
from collections import Counter
from pathlib import Path


def require(condition, message):
    if not condition:
        raise ValueError(message)


def natural(value):
    return type(value) is int and value >= 0


def parse(data):
    # Preserve typed name components: numeric 0 and string "0" differ.
    names = {0: ()}
    theorems = Counter()
    records = Counter()
    metadata = None
    for line in data.splitlines():
        obj = json.loads(line)
        require(isinstance(obj, dict), "expected object")
        records.update(obj.keys())
        if "meta" in obj:
            require(metadata is None, "duplicate metadata")
            metadata = obj["meta"]
            require(metadata["format"]["version"] == "3.1.0", "unsupported format")
        if "in" in obj:
            idx = obj["in"]
            require(natural(idx) and idx not in names, "invalid or duplicate name index")
            kind = "str" if "str" in obj else "num"
            require(set(obj) == {"in", kind}, "invalid name record")
            node = obj[kind]
            field = "str" if kind == "str" else "i"
            require(set(node) == {"pre", field}, "invalid name fields")
            parent, part = node["pre"], node[field]
            require(natural(parent) and parent in names, "unknown name parent")
            require(type(part) is str if kind == "str" else natural(part),
                    "invalid name component")
            names[idx] = names[parent] + (part,)
        if "thm" in obj:
            idx = obj["thm"]["name"]
            require(natural(idx) and idx in names, "unknown theorem name")
            theorems[names[idx]] += 1
    require(metadata is not None, "missing metadata")
    return theorems, records


def check_coverage(theorems, roots, count=504):
    expected = {("RltPde001B", f"case_{i:04d}") for i in range(1, count+1)}
    actual = {name for name in theorems if name[:1] == ("RltPde001B",)
              and len(name) >= 2 and isinstance(name[1], str)
              and name[1].startswith("case_")}
    direct = {name for name in actual if len(name) == 2}
    nested = actual - direct
    auxiliary = {name + ("_proof_1_1",) for name in expected}
    require(direct == expected, "missing or unexpected direct research theorem")
    require(nested == auxiliary, "missing or unexpected auxiliary theorem")
    require(all(theorems[name] == 1 for name in expected | auxiliary),
            "duplicate research or auxiliary theorem")
    expected_roots = [".".join(("RltPde001B", f"case_{i:04d}"))
                      for i in range(1, count+1)]
    require(roots == expected_roots, "root inventory mismatch")
    return len(direct)


def main():
    p = argparse.ArgumentParser()
    p.add_argument("export", type=Path)
    p.add_argument("roots", type=Path)
    p.add_argument("--sha256", required=True)
    p.add_argument("--roots-sha256", required=True)
    args = p.parse_args()
    data, roots = args.export.read_bytes(), args.roots.read_bytes()
    require(hashlib.sha256(data).hexdigest() == args.sha256, "export digest mismatch")
    require(hashlib.sha256(roots).hexdigest() == args.roots_sha256, "roots digest mismatch")
    theorems, records = parse(data)
    count = check_coverage(theorems, roots.decode().splitlines())
    print("Requested roots:", count)
    print("Exported research theorems:", count)
    print("Verified auxiliary theorems:", count)
    print("Total theorem records:", sum(theorems.values()))
    print("Record inventory:", dict(sorted(records.items())))
    print("EXPORTED THEOREM COVERAGE: PASS")


if __name__ == "__main__":
    main()
