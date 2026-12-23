"""Check the edits of the library with programs that share no code with it.

    python replay.py generate cases.json
    (JSONPathReplay in Pharo reads cases.json and writes results.jsonl)
    python replay.py check cases.json results.jsonl

See README.md.
"""

import argparse
import copy
import json
import random
import sys
from collections import Counter
from pathlib import Path

import jsonpatch
import jsonpath_rfc9535

SUITE = Path(__file__).parent.parent / "compliance" / "cts.json"
BATCHES = 2000
SEED = 9535


# Paths, pointers and values


def parse_path(path):
    """The keys of a normalized path of RFC 9535: names and indices."""
    keys = []
    position = 1
    escapes = {"b": "\b", "t": "\t", "n": "\n", "f": "\f", "r": "\r", "'": "'", "\\": "\\"}
    assert path[0] == "$", path
    while position < len(path):
        assert path[position] == "[", path
        position += 1
        if path[position] != "'":
            end = path.index("]", position)
            keys.append(int(path[position:end]))
            position = end + 1
            continue
        position += 1
        name = []
        while path[position] != "'":
            if path[position] != "\\":
                name.append(path[position])
                position += 1
            elif path[position + 1] == "u":
                name.append(chr(int(path[position + 2 : position + 6], 16)))
                position += 6
            else:
                name.append(escapes[path[position + 1]])
                position += 2
        assert path[position + 1] == "]", path
        position += 2
        keys.append("".join(name))
    return tuple(keys)


def pointer(keys):
    """The JSON Pointer of RFC 6901 for the keys."""
    return "".join("/" + str(key).replace("~", "~0").replace("/", "~1") for key in keys)


def value_at(document, keys):
    for key in keys:
        document = document[key]
    return document


def same(one, other, ordered):
    """Whether two JSON values are the same, without mixing 1, 1.0 and true."""
    if type(one) is not type(other):
        return False
    if isinstance(one, dict):
        if ordered and list(one) != list(other):
            return False
        return one.keys() == other.keys() and all(same(one[k], other[k], ordered) for k in one)
    if isinstance(one, list):
        return len(one) == len(other) and all(same(a, b, ordered) for a, b in zip(one, other))
    return one == other


# What an edit should do


def new_value(rule, path, document):
    if "value" in rule:
        return rule["value"]
    return {"path": path, "old": value_at(document, parse_path(path))}


def expected_outcome(document, rules, matches):
    """The changes in the order of the preview, or why there can be none."""
    changes = []
    writers = Counter()
    for rule, paths in zip(rules, matches):
        for path in dict.fromkeys(paths):
            if rule["op"] == "remove" and path == "$":
                return "root", None
            writers[parse_path(path)] += 1
            changes.append((rule, path))
    conflicts = {keys for keys, count in writers.items() if count > 1}
    for keys in writers:
        for size in range(len(keys)):
            if keys[:size] in writers:
                conflicts |= {keys, keys[:size]}
    if conflicts:
        return "conflict", conflicts
    return "result", changes


def edited(document, changes):
    """Walk the original document once, keeping, replacing or leaving out each
    child at its original place."""
    tree = {}
    for rule, path in changes:
        keys = parse_path(path)
        if not keys:
            return new_value(rule, path, document)
        branch = tree
        for key in keys[:-1]:
            branch = branch.setdefault(key, {})
        branch[keys[-1]] = (rule, path)

    def walk(value, branch):
        places = value.items() if isinstance(value, dict) else enumerate(value)
        kept = []
        for key, child in places:
            change = branch.get(key)
            if isinstance(change, tuple):
                rule, path = change
                if rule["op"] == "remove":
                    continue
                child = new_value(rule, path, document)
            elif change is not None:
                child = walk(child, change)
            kept.append((key, child))
        return dict(kept) if isinstance(value, dict) else [child for _, child in kept]

    return walk(document, tree)


# Applying a patch


def needs_plain_replay(patch):
    """jsonpatch 1.33 refuses to replace a member named "-", which is allowed:
    only in an array does "-" mean something else."""
    return any(op["op"] == "replace" and op["path"].endswith("/-") for op in patch)


def plain_replay(document, patch):
    """Apply replace and remove as RFC 6901 and RFC 6902 say."""
    document = copy.deepcopy(document)
    for op in patch:
        tokens = [t.replace("~1", "/").replace("~0", "~") for t in op["path"].split("/")[1:]]
        if not tokens:
            document = op["value"]
            continue
        parent = document
        for token in tokens[:-1]:
            parent = parent[int(token) if isinstance(parent, list) else token]
        key = int(tokens[-1]) if isinstance(parent, list) else tokens[-1]
        parent[key]
        if op["op"] == "remove":
            del parent[key]
        else:
            parent[key] = op["value"]
    return document


def replay(document, patch):
    return jsonpatch.apply_patch(document, json.dumps(patch), in_place=False)


# The cases


def suite_cases():
    for number, case in enumerate(json.loads(SUITE.read_text("utf-8"))["tests"]):
        invalid = case.get("invalid_selector", False)
        alternatives = None if invalid else case.get("results_paths") or [case["result_paths"]]
        # The reference fails some cases with regular expressions, which the
        # random edits do not use. It must pass all the others.
        if not invalid and "match(" not in case["selector"] and "search(" not in case["selector"]:
            found = [node.path() for node in jsonpath_rfc9535.find(case["selector"], case["document"])]
            assert found in alternatives, f"The reference finds {found} for {case['name']}"
        for op in ("replace", "remove"):
            yield {
                "id": f"suite {number} {op}: {case['name']}",
                "document": case.get("document"),
                "rules": [{"op": op, "path": case["selector"]}],
                "matches": None if invalid else [[paths] for paths in alternatives],
            }


NAMES = ["a", "b", "c", "", "/", "~", "~1", "a/b", "m~n", "0", "1", "it's", '"', "\\", "\n", "\u0001", "é", "𝄞", "-"]
SCALARS = [0, 1, 1, 2, -3, 1.5, True, False, None, None, "x", "x", "", "1"]


class Batches:
    def __init__(self, seed):
        self.random = random.Random(seed)

    def scalar(self):
        return self.random.choice(SCALARS)

    def name(self):
        return self.random.choice(NAMES if self.random.random() < 0.5 else NAMES[:3])

    def document(self, depth):
        kind = self.random.random()
        if depth == 0 or (depth < 4 and kind < 0.25):
            return self.scalar()
        size = self.random.randrange(0, 8)
        if kind < 0.65:
            return [self.document(depth - 1) for _ in range(size)]
        return {self.name(): self.document(depth - 1) for _ in range(size)}

    def selector(self, value):
        """A selector that has a chance to match a child of the value."""
        chance = self.random.random()
        if chance < 0.15:
            return self.random.choice(["?@.a == 1", "?@.b", "?@ == null", "?@.a != @.b", "?@ == 1", '?@ == "x"', "?!@.c", "?@.c == $[0].c"])
        if chance < 0.2:
            return "*"
        if isinstance(value, list):
            size = len(value)
            if chance < 0.55:
                ends = [str(self.random.randint(-size - 1, size + 1)) if self.random.random() < 0.6 else "" for _ in range(2)]
                return f"{ends[0]}:{ends[1]}:{self.random.choice([-3, -2, -1, 1, 2, 3])}"
            return str(self.random.randint(-size - 1, size))
        if isinstance(value, dict) and value and chance < 0.9:
            return json.dumps(self.random.choice(list(value)))
        return json.dumps(self.name())

    def query(self, document):
        """Walk down the document, so that most queries match something."""
        value = document
        query = "$"
        while True:
            selectors = [self.selector(value) for _ in range(self.random.choice([1, 1, 1, 2, 3]))]
            if self.random.random() < 0.2:
                selectors.append(selectors[0])
            dots = ".." if self.random.random() < 0.06 else ""
            query += f"{dots}[{', '.join(selectors)}]"
            children = list(value.values()) if isinstance(value, dict) else value if isinstance(value, list) else []
            children = [child for child in children if isinstance(child, (dict, list)) and child]
            if not children or self.random.random() < 0.35:
                return query
            value = self.random.choice(children)

    def rule(self, path):
        chance = self.random.random()
        if chance < 0.5:
            return {"op": "remove", "path": path}
        if chance < 0.75:
            return {"op": "replace", "path": path}
        return {"op": "replace", "path": path, "value": self.random.choice([None, 0, "new", [1, {"a": None}], {"~/": [True]}])}

    def batch(self, number):
        document = self.document(4)
        if number % 100 == 0:
            rules = [self.rule("$")]
        elif number % 10 == 1:
            # Each rule reads the field that the other one changes.
            document = [{"a": self.random.choice([1, 2]), "b": self.random.choice([1, 2]), "c": self.scalar()} for _ in range(5)]
            rules = [self.rule("$[?@.b == 1].a"), self.rule("$[?@.a == 1].b")]
        elif number % 10 in (2, 3):
            document, rules = self.siblings()
        else:
            rules = [self.rule(self.query(document)) for _ in range(self.random.randint(1, 4))]
        return document, rules

    def siblings(self):
        """Some elements of an array go, and others change or lose elements."""
        document = {"a": [[self.scalar() for _ in range(self.random.randint(1, 5))] for _ in range(self.random.randint(4, 8))]}
        rules = []
        for index in range(len(document["a"])):
            inner = self.random.choice(["", "", f"[{self.selector(document['a'][index])}]", "[0, -1, 0]", "[::-2]", "[1:]"])
            if self.random.random() < 0.8:
                rules.append(self.rule(f"$.a[{index}]{inner}"))
        self.random.shuffle(rules)
        return document, rules


def matches_of(document, rules):
    return [[node.path() for node in jsonpath_rfc9535.find(rule["path"], document)] for rule in rules]


def random_cases(seed, count):
    batches = Batches(seed)
    for number in range(count):
        document, rules = batches.batch(number)
        yield {"id": f"batch {number}", "document": document, "rules": rules, "matches": [matches_of(document, rules)]}


def fixed_cases():
    """The cases that the controls of `check` spoil, and the member "-"."""
    cases = [
        ("order", [1, 2, 3, 4], [{"op": "remove", "path": "$[0, 1]"}]),
        ("escape", {"a/b": 1, "m~n": 2, "a": {"b": 3}}, [{"op": "remove", "path": '$["a/b"]'}, {"op": "remove", "path": '$["m~n"]'}]),
        ("dash", {"-": {"-": 1}, "a": [1, 2]}, [{"op": "replace", "path": '$["-"]["-"]', "value": 2}, {"op": "remove", "path": "$.a[-1]"}]),
        ("dash removed", {"-": 1, "a": 1}, [{"op": "remove", "path": '$["-"]'}]),
    ]
    for name, document, rules in cases:
        yield {"id": name, "document": document, "rules": rules, "matches": [matches_of(document, rules)]}


def generate(arguments):
    cases = [*suite_cases(), *random_cases(arguments.seed, arguments.count), *fixed_cases()]
    arguments.cases.write_text(json.dumps(cases), "utf-8")
    print(f"{len(cases)} cases, with seed {arguments.seed}")


# Checking the results


class Failure(Exception):
    pass


def expect(condition, message):
    if not condition:
        raise Failure(message)


def check_case(case, result, seen):
    document, rules = case["document"], case["rules"]
    ordered = result["reader"] != "default"
    expect(result["original"], "the original document changed")
    if case["matches"] is None:
        expect(result["outcome"] == "invalid", "an invalid selector was accepted")
        seen["invalid selector"] += 1
        return
    expect(result["outcome"] != "invalid", "a valid selector was refused")
    matches = result["matches"]
    accepted = case["matches"]
    if not ordered and case["id"].startswith("batch"):
        # A Dictionary has an order of its own. The suite lists each order it
        # accepts, but the reference gives only one for a batch.
        expect([Counter(paths) for paths in matches] == [Counter(paths) for paths in accepted[0]], f"matches {matches}")
    else:
        expect(matches in accepted, f"matches {matches}")
    if any(len(set(paths)) < len(paths) for paths in matches):
        seen["repeated match"] += 1
    outcome, detail = expected_outcome(document, rules, matches)
    expect(result["outcome"] == outcome, f"outcome {result['outcome']} instead of {outcome}")
    seen[{"result": "edited", "conflict": "refused, conflict", "root": "refused, removes the root"}[outcome]] += 1
    if outcome != "result":
        expect(result["evaluations"] == 0, "a block ran before the edit was refused")
        if outcome == "conflict":
            found = [parse_path(path) for path in result["conflicts"]]
            expect(len(found) == len(set(found)) and set(found) == detail, f"conflicts {result['conflicts']}")
        return
    changes = detail
    computed = [path for rule, path in changes if rule["op"] == "replace" and "value" not in rule]
    expect(result["evaluations"] == len(computed), "a block did not run once for each location")
    preview = []
    for rule, path in changes:
        change = {"path": path, "operation": rule["op"], "old": value_at(document, parse_path(path))}
        if rule["op"] == "replace":
            change["new"] = new_value(rule, path, document)
        preview.append(change)
    found = [{k: json.loads(v) if k in ("old", "new") else v for k, v in change.items()} for change in result["preview"]]
    expect(same(found, preview, ordered), f"preview {found}")
    expected = edited(document, changes)
    expect(same(json.loads(result["result"]), expected, ordered), f"result {result['result']} instead of {expected}")
    patch = json.loads(result["patch"])
    operations = {pointer(parse_path(path)): rule["op"] for rule, path in changes}
    expect(len(patch) == len(changes) and {op["path"]: op["op"] for op in patch} == operations, f"patch {patch}")
    expect(all(set(op) == ({"op", "path"} if op["op"] == "remove" else {"op", "path", "value"}) for op in patch), f"patch {patch}")
    if needs_plain_replay(patch):
        seen['replaced member "-", replayed without jsonpatch'] += 1
        try:
            replay(document, patch)
        except jsonpatch.InvalidJsonPatch:
            pass
        else:
            raise Failure('jsonpatch replaced a member "-"')
        replayed = plain_replay(document, patch)
    else:
        seen["replayed with jsonpatch"] += 1
        try:
            replayed = replay(document, patch)
        except (jsonpatch.JsonPatchException, jsonpatch.JsonPointerException) as error:
            raise Failure(f"the patch {patch} cannot be applied: {error}") from error
    expect(same(replayed, expected, ordered), f"the patch {patch} gives {replayed} instead of {expected}")
    note_what_it_shows(document, rules, changes, seen)


def note_what_it_shows(document, rules, changes, seen):
    """Count the kinds of cases that a run must hold."""
    places = [parse_path(path) for _, path in changes]
    removed = [parse_path(path) for rule, path in changes if rule["op"] == "remove"]
    indices = Counter(keys[:-1] for keys in removed if keys and isinstance(keys[-1], int))
    names = {key for keys in places for key in keys if isinstance(key, str)}
    values = [json.dumps(value_at(document, keys)) for keys in places]
    kinds = {
        "no change": not changes,
        "replaced root": () in places,
        "several removals in one array": any(count > 1 for count in indices.values()),
        "removal and replacement in one array": any(
            keys and keys[:-1] in indices and keys not in removed for keys in places
        ),
        "change below an array that loses an element": any(
            keys[:size] in indices for keys in places for size in range(len(keys) - 1)
        ),
        "equal values at different places": len(set(values)) < len(values),
        "null": any(value_at(document, keys) is None for keys in places) or any("value" in r and r["value"] is None for r in rules),
        "reverse slice": any(":-" in rule["path"] for rule in rules),
        "escaped key": any("/" in name or "~" in name for name in names),
        "empty key": "" in names,
        "numeric name": bool(names & {"0", "1"}),
        "quote or control character in a key": any(c in name for name in names for c in "'\"\\\n\x01"),
        "filter reads a changed field": [rule["path"] for rule in rules] == ["$[?@.b == 1].a", "$[?@.a == 1].b"] and len({k[-1] for k in places}) == 2,
    }
    for kind, holds in kinds.items():
        seen[kind] += holds


def spoiled(document, patch):
    """What a wrong patch gives, or None when it cannot be applied."""
    try:
        return replay(document, patch)
    except (jsonpatch.JsonPatchException, jsonpatch.JsonPointerException):
        return None


def check_controls(cases, results):
    """Two wrong patches, made from good ones, that the comparison must refuse."""
    case, patch = cases["order"], json.loads(results["order"]["patch"])
    expect([op["path"] for op in patch] == ["/1", "/0"], f"control order: {patch}")
    good = json.loads(results["order"]["result"])
    expect(same(replay(case["document"], patch), good, True), "control order: the good patch fails")
    expect(not same(spoiled(case["document"], patch[::-1]), good, True), "control order: the wrong patch passes")
    case, patch = cases["escape"], json.loads(results["escape"]["patch"])
    good = json.loads(results["escape"]["result"])
    expect(same(replay(case["document"], patch), good, True), "control escape: the good patch fails")
    for escape, wrong in (("~1", "/"), ("~0", "~1")):
        bad = [{**op, "path": op["path"].replace(escape, wrong)} for op in patch]
        expect(bad != patch, "control escape: nothing to spoil")
        expect(not same(spoiled(case["document"], bad), good, True), "control escape: the wrong patch passes")
    print("controls: removals in the wrong order and wrong escapes are both found")


def check(arguments):
    cases = {case["id"]: case for case in json.loads(arguments.cases.read_text("utf-8"))}
    with arguments.results.open(encoding="utf-8") as lines:
        results = [json.loads(line) for line in lines]
    failures = 0
    counts = {}
    for reader in ("default", "ordered", "symbols"):
        mine = {result["id"]: result for result in results if result["reader"] == reader}
        if mine.keys() != cases.keys():
            sys.exit(f"{len(mine)} results for {len(cases)} cases with the reader {reader}")
        for name, case in cases.items():
            group = name.split()[0] if name.startswith(("suite", "batch")) else "fixed"
            seen = counts.setdefault((reader, group), Counter())
            seen["cases"] += 1
            try:
                check_case(case, mine[name], seen)
            except Failure as failure:
                failures += 1
                print(f"FAILED {name}, reader {reader}: {failure}\n  {json.dumps(case)}")
        if not failures:
            check_controls(cases, mine)
    for (reader, group), seen in counts.items():
        print(f"\n{group}, reader {reader}")
        for kind, count in seen.items():
            print(f"  {count:5} {kind}")
        if group == "batch" and (missing := [kind for kind, count in seen.items() if not count]):
            sys.exit(f"No case shows: {', '.join(missing)}")
    if failures:
        sys.exit(f"\n{failures} failures")
    print("\nEverything agrees")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(required=True)
    command = commands.add_parser("generate")
    command.add_argument("cases", type=Path)
    command.add_argument("--seed", type=int, default=SEED)
    command.add_argument("--count", type=int, default=BATCHES)
    command.set_defaults(run=generate)
    command = commands.add_parser("check")
    command.add_argument("cases", type=Path)
    command.add_argument("results", type=Path)
    command.set_defaults(run=check)
    arguments = parser.parse_args()
    arguments.run(arguments)


if __name__ == "__main__":
    main()
