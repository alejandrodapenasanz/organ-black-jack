"""Read-only H12 delivery audit; reports reproducible evidence in .godot.

Run after the two sequential validate_h12 modes and content-pack smoke test.
Does not label mobile gates passed or inspect the player's profile.
"""
import hashlib
import json
import re
import subprocess
import zipfile
from pathlib import Path
import validate_h12

ROOT = Path(__file__).resolve().parents[1]


def main():
    def read(name):
        return (ROOT / name).read_text(encoding="utf-8-sig")
    names = sorted(set(subprocess.check_output(
        ["git", "ls-files", "--cached", "--others", "--exclude-standard"],
        cwd=ROOT, text=True, encoding="utf-8").splitlines()))
    mandatory = ["milestones/H12_POLISH_AND_RELEASE", "quality/H12_AUDIT", "quality/BUG_REGISTER",
                 "performance/MOBILE_PERFORMANCE", "ui/H12_UX_POLISH", "accessibility/ACCESSIBILITY_CHECKLIST",
                 "balance/H12_BALANCE_REPORT", "art/FINAL_ASSET_INVENTORY", "release/ANDROID_RELEASE",
                 "release/IOS_RELEASE", "release/STORE_LISTINGS", "release/PRIVACY_AND_PERMISSIONS",
                 "testing/H12_TEST_PLAN", "release/RELEASE_READINESS"]
    assert all((ROOT / ("docs/" + p + ".md")).is_file() for p in mandatory)
    docs = [n for n in names if n.endswith(".md")]
    for name in docs:
        body = read(name)
        assert "\ufffd" not in body, ("invalid text", name)
        for target in re.findall(r"\[[^\]\n]+\]\(([^)\n]+)\)", body):
            target = target.strip("<>")
            path, _, anchor = target.partition("#")
            if "://" in target or path.startswith(("C:", "c:")):
                continue
            dest = ROOT / name if not path else (ROOT / name).parent / path
            assert dest.exists(), ("broken link", name, target)
            if anchor and dest.suffix == ".md":
                text = dest.read_text(encoding="utf-8-sig")
                anchors = re.findall(r'<a id="([^"]+)"', text) + [
                    re.sub(r"[^\w\- ]", "", h.lower()).replace(" ", "-")
                    for h in re.findall(r"^#{1,6} (.+)$", text, re.M)]
                assert anchor in anchors, ("broken anchor", name, target)
    road, status = read("ROADMAP.md"), read("PROJECT_STATUS.md")
    pattern = r"^\| ((?:H\d+-T\d+)|(?:DOC-T\d+)|(?:INF-T\d+)) \|.*?\| (TODO|IN_PROGRESS|BLOCKED|IMPLEMENTED|VERIFIED|DONE) \|"
    tasks = re.findall(pattern, road, re.M)
    assert len(tasks) == len(dict(tasks)) == 119
    for h in range(13):
        section = road.split("## H%d —" % h)[1].split("\n## ")[0]
        entries = re.findall(pattern, section, re.M)
        values = [v.strip() for v in next(line for line in status.splitlines() if line.startswith("| H%d |" % h)).split("|")[1:-1]]
        assert "Estado: " + values[2] in section
        if h < 12:
            assert values[2] == "COMPLETED" and all(s == "DONE" for _, s in entries)
        total, done = len(entries), sum(s == "DONE" for _, s in entries)
        verified = sum(s in ("DONE", "VERIFIED") for _, s in entries)
        blocked = sum(s == "BLOCKED" for _, s in entries)
        assert [int(v) for v in values[3:8]] == [total, done, verified, total-done, blocked], values
    totals = {"tasks": len(tasks), "done": sum(s == "DONE" for _, s in tasks),
              "verified": sum(s in ("DONE", "VERIFIED") for _, s in tasks),
              "blocked": sum(s == "BLOCKED" for _, s in tasks)}
    phrase = f"{totals['done']} completadas, {totals['verified']} verificadas, {len(tasks)-totals['done']} pendientes, {totals['blocked']} bloqueadas"
    assert phrase in status, phrase
    assert sorted(re.findall(r"^## (D-\d{3}) —", read("DECISIONS.md"), re.M)) == [f"D-{i:03}" for i in range(1,85)]
    apps = read("docs/APPROVALS.md")
    assert sorted(re.findall(r"^## (APP-\d{3}) —", apps, re.M)+re.findall(r"^\| (APP-\d{3}) \|", apps,re.M)) == [f"APP-{i:03}" for i in range(1,36)]
    uids = {n: read(n).strip() for n in names if n.endswith(".uid")}
    assert len(uids) == len(set(uids.values()))
    assert all(n+".uid" in names for n in names if n.endswith(".gd"))
    baseline = ROOT / ".godot/h12-before.json"
    preserved = []
    if baseline.exists():
        before = json.loads(baseline.read_text(encoding="utf-8"))
        for name, digest in before.items():
            assert (ROOT / name).is_file(), ("baseline file removed", name)
            current = hashlib.sha256((ROOT / name).read_bytes()).hexdigest()
            if name.endswith(".uid") or name.startswith(("scripts/core/", "scripts/encounters/", "scripts/organs/", "scripts/runs/", "scripts/shop/", "resources/", "assets/")) and not name.endswith(".md") or name in ["AGENTS.md", "casino_table.tscn", "world_hub.tscn", "scripts/systems/save_codec.gd", "scripts/systems/save_store.gd"]:
                assert current == digest, ("protected baseline changed", name)
            if current == digest: preserved.append(name)
    tests = {}
    for mode in ["headless", "rendered"]:
        manifest = json.loads(read(f".godot/h12-final-{mode}.json"))
        runner = validate_h12.runner
        expected = set(runner.RENDERED if mode == "rendered" else runner.MODELS + runner.UI)
        if mode == "headless":
            expected.add("check_h9_collar-wall-clock")
            expected.update(suite + "-" + stage for suite, stages in runner.PROCESSES.items() for stage in stages)
        assert set(manifest) == expected, ("incomplete manifest", mode, sorted(expected-set(manifest)))
        for key, row in manifest.items():
            assert row["ok"] and row["exit_code"] == 0, (mode, key)
            log = read(row["log"])
            assert re.search(fr"\b{row['checks']} checks, 0 failures", log)
            assert not re.search(r"(?im)^(?:SCRIPT )?ERROR:|^WARNING:", log), (mode,key)
        tests[mode] = {"executions": len(manifest), "checks": sum(x["checks"] for x in manifest.values())}
    pack = ROOT / "exports/h12-content.zip"
    with zipfile.ZipFile(pack) as z:
        members = z.namelist()
        assert not any(n.startswith(("tests/", "tools/", "docs/")) for n in members)
        assert "tests/" not in z.read(".godot/global_script_class_cache.cfg").decode()
        assert not any(n.endswith((".keystore", ".jks", ".p12")) or "export_credentials" in n for n in members)
        assert any("assets/branding/app_icon_1024.png" in n for n in members), "pack predates release branding"
        for folder in ["casino_01", "world_expansion"]:
            for file in ["dialogues.json", "audio_events.json"]:
                assert isinstance(json.loads(z.read(f"resources/{folder}/{file}")),dict)
        package = {"bytes": pack.stat().st_size, "uncompressed_bytes": sum(i.file_size for i in z.infolist()),
                   "members": len(members), "sha256": hashlib.sha256(pack.read_bytes()).hexdigest()}
    assert "12 checks, 0 failures" in read(".godot/h12-pack-smoke.log")
    assert not re.search(r"(?im)^(?:SCRIPT )?ERROR:|^WARNING:", read(".godot/h12-pack-smoke.log"))
    subprocess.run(["git", "diff", "--check"], cwd=ROOT, check=True, capture_output=True)
    assert not any(n.startswith(".godot/") for n in names)
    report = {"documents": len(docs), "totals": totals, "uids":len(uids), "tests":tests,
              "baseline_files_unchanged":len(preserved), "pack":package,
              "files":{n:hashlib.sha256((ROOT/n).read_bytes()).hexdigest() for n in names}}
    (ROOT/".godot/h12-delivery-audit.json").write_text(json.dumps(report,indent=2),encoding="utf-8")
    print(json.dumps({k:v for k,v in report.items() if k != "files"},indent=2))


if __name__ == "__main__": main()
