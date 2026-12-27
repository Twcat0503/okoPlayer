"""Write docs/licenses/windows.txt: the licences of everything built into the Windows app.

Build the app first, then run it again whenever the dependencies change:
uv run --no-project python scripts/licenses.py
"""

import json
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
GLUE = ROOT / "target" / "bern" / "windows" / "glue"
FOLDER = ROOT / "docs" / "licenses"
TARGET = "x86_64-pc-windows-msvc"
NAMES = ("LICENSE", "LICENCE", "COPYING", "UNLICENSE", "NOTICE")
RULE = "=" * 72
MIT = (ROOT / "LICENSE").read_text(encoding="utf-8").partition("Permission is hereby granted")
MIT = (MIT[1] + MIT[2]).strip()


def linked_crates():
    """Every crate linked into the app, without build and test dependencies."""
    command = ["cargo", "metadata", "--format-version", "1", "--locked", "--filter-platform", TARGET]
    meta = json.loads(subprocess.run(command, cwd=GLUE, check=True, stdout=subprocess.PIPE).stdout)
    packages = {package["id"]: package for package in meta["packages"]}
    nodes = {node["id"]: node for node in meta["resolve"]["nodes"]}
    seen, todo = set(), [meta["resolve"]["root"]]
    while todo:
        crate = todo.pop()
        if crate not in seen:
            seen.add(crate)
            todo += [dep["pkg"] for dep in nodes[crate]["deps"] if any(kind["kind"] is None for kind in dep["dep_kinds"])]
    return sorted((packages[crate] for crate in seen if packages[crate]["source"]), key=lambda p: (p["name"], p["version"]))


def licence_files(package):
    folder = pathlib.Path(package["manifest_path"]).parent
    # A crate of a git workspace may keep its licence at the workspace's root.
    folders = [folder, folder.parent, folder.parent.parent] if package["source"].startswith("git+") else [folder]
    for place in folders:
        found = [file for file in sorted(place.iterdir()) if file.is_file() and file.name.upper().startswith(NAMES)]
        if found:
            return found
    return []


def section(title, *lines):
    return [RULE, title, RULE, "", *lines, ""]


def main():
    if not GLUE.is_dir():
        sys.exit("Build the app first: scripts/build-windows.ps1")
    texts, bare, unknown = {}, [], []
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

    def kept(name):
        return (FOLDER / name).read_text(encoding="utf-8").strip()

    out = [
        "okoPlayer for Windows is built on the open source projects below.",
        "",
        "The cherry blossom icon is by Okowa0814, author of the original okoPlayer, and is",
        "used with permission. It belongs to its author and is not covered by the MIT",
        "licence below.",
        "",
        *section("okoPlayer, and Enji which it is based on", (ROOT / "LICENSE").read_text(encoding="utf-8").strip()),
        *section(
            "SudachiDict (readings for Japanese lyrics)",
            "Reduced to the entries needed for readings. Apache License 2.0, whose text is further below.",
            "https://github.com/WorksApplications/SudachiDict",
            "",
            kept("sudachidict.txt"),
        ),
        *section("Fluent UI System Icons", "https://github.com/microsoft/fluentui-system-icons", "", kept("fluentui-system-icons.txt")),
        *section(
            "Microsoft Windows App SDK and Visual C++ runtime",
            "Microsoft.WindowsAppRuntime.Bootstrap.dll, msvcp140.dll and vcruntime140*.dll are",
            "Microsoft's redistributable files, under Microsoft's own licence terms.",
        ),
    ]
    if bare:
        lines = []
        for name, package in bare:
            authors = ", ".join(re.sub(r"\s*<.*?>", "", author) for author in package["authors"]) or "its authors"
            lines.append(f'{name}: {package["license"]}. Copyright {authors}. {package["repository"] or ""}'.rstrip())
        out += section(
            "Used under the licence named by their authors, who ship no licence file",
            *lines, "",
            "Those under the MIT licence, or offered under it as a choice:", "", MIT, "",
            "Those under the MPL-2.0 are used unchanged; their source is at the addresses above,",
            "and the licence is at https://mozilla.org/MPL/2.0/.",
        )
    for text, names in texts.values():
        out += section(", ".join(dict.fromkeys(names)), text)
    target = FOLDER / "windows.txt"
    target.write_text("\n".join(out), encoding="utf-8", newline="\n")
    print(f"{target.relative_to(ROOT).as_posix()}: {len(texts)} texts, {target.stat().st_size // 1024} KB")
    if unknown:
        print("no licence stated:", ", ".join(unknown), file=sys.stderr)


if __name__ == "__main__":
    main()
