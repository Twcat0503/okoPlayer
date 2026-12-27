#!/usr/bin/env python3
"""Write macos/Resources/Licenses.txt: the licences of everything built into the app.

Run it again after the Rust dependencies change:  python3 macos/scripts/licenses.py
"""

import collections
import json
import pathlib
import re
import subprocess
import sys

MACOS = pathlib.Path(__file__).resolve().parent.parent
ROOT = MACOS.parent
GLUE = MACOS / "rust" / "glue"
NAMES = ("LICENSE", "LICENCE", "COPYING", "UNLICENSE", "NOTICE")
RULE = "=" * 72

MIT = """Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE."""


def linked_crates():
    """Every crate linked into the app, without build and test dependencies."""
    command = ["cargo", "metadata", "--format-version", "1", "--locked", "--filter-platform", "aarch64-apple-darwin"]
    # The folder's toolchain file decides which cargo runs.
    meta = json.loads(subprocess.run(command, cwd=GLUE, check=True, stdout=subprocess.PIPE).stdout)
    packages = {package["id"]: package for package in meta["packages"]}
    nodes = {node["id"]: node for node in meta["resolve"]["nodes"]}
    seen, todo = set(), [meta["resolve"]["root"]]
    while todo:
        crate = todo.pop()
        if crate not in seen:
            seen.add(crate)
            todo += [d["pkg"] for d in nodes[crate]["deps"] if any(kind["kind"] is None for kind in d["dep_kinds"])]
    return sorted((packages[crate] for crate in seen if packages[crate]["source"]), key=lambda p: (p["name"], p["version"]))


def licence_files(package):
    folder = pathlib.Path(package["manifest_path"]).parent
    # A crate of a git workspace may keep its licence at the workspace's root.
    folders = [folder, folder.parent, folder.parent.parent] if package["source"].startswith("git+") else [folder]
    for place in folders:
        found = [f for f in sorted(place.iterdir()) if f.is_file() and f.name.upper().startswith(NAMES)]
        if found:
            return found
    return []


def main():
    texts, bare, unknown = collections.OrderedDict(), [], []
    for package in linked_crates():
        name = f'{package["name"]} {package["version"]}'
        files = licence_files(package)
        if not files and not package["license"]:
            unknown.append(name)
        elif not files:
            bare.append((name, package))
        for file in files:
            text = file.read_text(encoding="utf-8", errors="replace").strip()
            # The Apache licence is the same words everywhere but for spacing and its appendix.
            words = re.sub(r"\s+", " ", text)
            apache = "Apache License Version 2.0, January 2004" in words and "END OF TERMS AND CONDITIONS" in words
            key = words.split("END OF TERMS AND CONDITIONS")[0].strip() if apache else words
            texts.setdefault(key, (text, []))[1].append(name)

    out = [
        "okoPlayer is built on the open source projects below.",
        "",
        "The cherry blossom icon is by Okowa0814, author of the original okoPlayer, and is used with permission.",
        "It belongs to its author and is not covered by the MIT licence below.",
        "", RULE, "okoPlayer, and Enji which it is based on", RULE, "", (ROOT / "LICENSE").read_text(encoding="utf-8").strip(), "",
        RULE, "SudachiDict (readings for Japanese lyrics)", RULE, "",
        "Reduced to the entries needed for readings. Apache License 2.0, whose text is further below.",
        "https://github.com/WorksApplications/SudachiDict", "",
        (ROOT / "docs" / "licenses" / "sudachidict.txt").read_text(encoding="utf-8").strip(), "",
    ]
    if bare:
        out += [RULE, "Used under the licence named by their authors, who ship no licence file", RULE, ""]
        for name, package in bare:
            authors = ", ".join(re.sub(r"\s*<.*?>", "", author) for author in package["authors"]) or "its authors"
            out.append(f'{name}: {package["license"]}. Copyright {authors}. {package["repository"] or ""}'.rstrip())
        out += ["", "Those under the MIT licence, or offered under it as a choice:", "", MIT, "",
                "Those under the MPL-2.0 are used unchanged; their source is at the addresses above,",
                "and the licence is at https://mozilla.org/MPL/2.0/.", ""]
    for text, names in texts.values():
        out += [RULE, ", ".join(dict.fromkeys(names)), RULE, "", text, ""]
    target = MACOS / "Resources" / "Licenses.txt"
    target.write_text("\n".join(out), encoding="utf-8")
    print(f"{target.relative_to(ROOT)}: {len(texts)} texts, {target.stat().st_size // 1024} KB")
    if unknown:
        print("no licence stated:", ", ".join(unknown), file=sys.stderr)


if __name__ == "__main__":
    main()
