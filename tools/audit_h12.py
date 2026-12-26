"""Read-only source, assets and toolchain audit. Generated evidence stays in .godot.

python tools/audit_h12.py
No credentials or personal save contents are inspected or printed.
"""
import hashlib
import json
import os
import re
import shutil
import struct
import subprocess
import wave
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def audit():
    sources = [p for folder in ("scripts", "scenes", "resources", "tests")
               for p in (ROOT / folder).rglob("*") if p.is_file()]
    sources += [ROOT / "project.godot", ROOT / "casino_table.tscn", ROOT / "world_hub.tscn"]
    broken = []
    negative_fixtures = []
    refs = {}
    network = []
    for p in sources:
        if p.suffix not in (".gd", ".tscn", ".tres", ".json", ".godot"):
            continue
        text = p.read_text(encoding="utf-8")
        for ref in re.findall(r'["\']res://([^"\'\n]+)["\']', text):
            if any(x in ref for x in ("%", "*", ".godot/")) or ref.endswith("/"):
                continue
            refs.setdefault(ref, []).append(str(p.relative_to(ROOT)))
            if not (ROOT / ref).exists():
                row={"source":p.relative_to(ROOT).as_posix(), "reference":ref}
                if (row["source"],ref) in {
                    ("tests/run_h11_world_tests.gd","missing_dialogues.json"),
                    ("tests/run_h9_countdown_tests.gd","evil.gd"),
                }:
                    negative_fixtures.append(row)
                else: broken.append(row)
        if "scripts" in p.parts and re.search(r"HTTPRequest|HTTPClient|WebSocket|ENetMultiplayer|TCPServer|UDPServer|OS\.execute|shell_open",text):
            network.append(str(p.relative_to(ROOT)))
    assets = []
    for p in sorted((ROOT / "assets").rglob("*")):
        if not p.is_file() or p.suffix in (".import", ".md", ".uid"): continue
        data = p.read_bytes()
        row = {"path":str(p.relative_to(ROOT)).replace("\\", "/"), "bytes":len(data),
               "sha256":hashlib.sha256(data).hexdigest(), "release_status":"PROVISIONAL"}
        if p.suffix == ".png": row["dimensions"] = struct.unpack(">II",data[16:24])
        if p.suffix == ".wav":
            with wave.open(str(p),"rb") as w:
                raw=w.readframes(w.getnframes())
                width=w.getsampwidth()
                samples = struct.unpack("<"+"h"*(len(raw)//2),raw) if width == 2 else []
                row.update(channels=w.getnchannels(),hz=w.getframerate(),seconds=w.getnframes()/w.getframerate(),
                           peak=max((abs(x) for x in samples),default=0), full_scale_samples=sum(abs(x)>=32767 for x in samples))
        assets.append(row)
    groups={}
    for row in assets: groups.setdefault(row["sha256"],[]).append(row["path"])
    gd_scripts = sorted(str(p.relative_to(ROOT)).replace("\\","/") for p in sources if p.suffix==".gd")
    # Dynamic construction prevents proof of non-use; never delete candidates.
    no_literal_ref = [p for p in gd_scripts if p not in refs]
    tools = {name:shutil.which(name) for name in ("python","java","javac","adb","sdkmanager","xcodebuild")}
    paths = [Path(os.environ.get("LOCALAPPDATA","."))/"Android/Sdk",
             Path(os.environ.get("APPDATA","."))/"Godot/export_templates",
             Path(os.environ.get("LOCALAPPDATA","."))/"Godot/export_templates"]
    report={"date":date.today().isoformat(), "source_files":len(sources), "broken_literal_references":broken,
            "intentional_invalid_test_references":negative_fixtures,
            "network_or_process_api_candidates":network,"assets":assets,
            "duplicate_asset_groups":[x for x in groups.values() if len(x)>1],
            "scripts_without_literal_path_reference":no_literal_ref,
            "note":"Class-name and dynamic loads require inspection; no-reference does not mean UNUSED.",
            "toolchain":tools,"toolchain_directories":{str(p):[c.name for c in p.iterdir()] if p.is_dir() else None for p in paths},
            "git_head":subprocess.check_output(["git","rev-parse","HEAD"],cwd=ROOT,text=True).strip()}
    output=ROOT/".godot/h12-source-audit.json"
    output.parent.mkdir(exist_ok=True)
    output.write_text(json.dumps(report,indent=2),encoding="utf-8")
    print(f"Audited {len(sources)} source files, {len(assets)} assets; {len(broken)} unresolved literal references.")
    for row in broken: print(row)
    return report

if __name__ == "__main__":
    result=audit()
    raise SystemExit(1 if result["broken_literal_references"] else 0)
