"""Run isolated Godot H9/regression suites; never access the normal profile.

python tools/validate_h9.py --godot <console executable> --mode headless
python tools/validate_h9.py --godot <console executable> --mode rendered
Logs/manifests stay in ignored .godot/. Python standard library only.
"""
import argparse
import json
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LABEL = "h9"
MODELS = """run_tests run_config_tests run_economy_tests run_run_save_tests
run_organ_tests run_inventory_tests run_save_tests run_shop_tests run_world_tests
run_encounter_tests run_pressure_tests run_phase_tests run_offer_tests
run_pressure_rules_tests run_encounter_queue_tests run_transition_rules_tests
run_ability_set_tests run_pipeline_rules_tests run_h8_integrity_tests
run_h9_bankruptcy_tests run_h9_cancellation_tests run_h9_collar_tests
run_h9_countdown_tests run_h9_dismantlement_tests run_h9_forced_tests
run_h9_freedom_tests run_h9_last_organ_tests run_h9_integrity_tests""".split()
UI = """check_ui check_resolution check_organs check_inventory check_inventory_review
check_shop check_shop_review check_runs check_run_recovery check_run_review
check_world_hub check_world_navigation check_world_recovery check_world_review
check_h6_entry check_encounter_review check_encounter_recovery
check_visual_refinement check_organ_sequences check_h9_families""".split()
RENDERED = """check_h9_families check_h9_collar check_pressure_presentation
check_encounter_review check_run_review check_world_hub check_world_review""".split()
PROCESSES = {
    "check_save_process": ["prepare", "resume", "verify"],
    "check_shop_process": ["prepare", "resume", "repurchase", "verify"],
    "check_run_process": ["prepare", "accept", "extract", "verify"],
    "check_world_process": ["prepare", "shop", "start", "accept", "extract", "loss", "verify"],
    "check_encounter_process": ["prepare", "accept", "deal", "resolve", "verify"],
    "check_h9_process": ["prepare", "reopen", "verify"],
}

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", required=True)
    parser.add_argument("--mode", choices=["headless", "rendered"], default="headless")
    parser.add_argument("--only", nargs="+", help="Repeat named suites after a relevant fix")
    args = parser.parse_args()
    runs = [(s, []) for s in (RENDERED if args.mode == "rendered" else MODELS + UI)]
    if args.mode == "headless":
        runs.append(("check_h9_collar", ["--wall-clock"]))
        for suite, stages in PROCESSES.items():
            runs.extend((suite, ["--" + stage]) for stage in stages)
    if args.only:
        runs = [(s, a) for s, a in runs if s in args.only]
        if not runs:
            parser.error("No matching suite")
    output = ROOT / ".godot"
    output.mkdir(exist_ok=True)
    manifest = output / (LABEL + "-final-" + args.mode + ".json")
    results = json.loads(manifest.read_text()) if args.only and manifest.exists() else {}
    failed = False
    for suite, user_args in runs:
        tag = suite + ("-" + user_args[0].removeprefix("--") if user_args else "")
        log = output / (LABEL + "-final-" + args.mode + "-" + tag + ".log")
        cmd = [str(Path(args.godot).resolve())]
        if args.mode == "headless":
            cmd.append("--headless")
        cmd += ["--path", str(ROOT), "--script", "res://tests/" + suite + ".gd", "--log-file", str(log)]
        if user_args:
            cmd += ["--"] + user_args
        startup = None
        if hasattr(subprocess, "STARTUPINFO"):
            startup = subprocess.STARTUPINFO()
            startup.dwFlags |= subprocess.STARTF_USESHOWWINDOW
            startup.wShowWindow = 0
        with log.with_suffix(".stdout.log").open("w", encoding="utf-8") as capture:
            try:
                run = subprocess.run(cmd, cwd=ROOT, stdout=capture, stderr=subprocess.STDOUT,
                                     startupinfo=startup, timeout=300)
                code = run.returncode
            except subprocess.TimeoutExpired:
                code = -1
        text = log.read_text(encoding="utf-8", errors="replace") if log.exists() else ""
        matches = re.findall(r"(\d+) checks, (\d+) failures", text)
        errors = bool(re.search(r"(?m)^(?:SCRIPT )?ERROR:|^WARNING:", text))
        ok = code == 0 and bool(matches) and all(int(f) == 0 for _, f in matches) and not errors
        count = int(matches[-1][0]) if matches else 0
        results[tag] = dict(checks=count, ok=ok, exit_code=code, log=str(log.relative_to(ROOT)), command=cmd)
        manifest.write_text(json.dumps(results, indent=2), encoding="utf-8")
        print(f"{tag}: {count} checks, {'PASS' if ok else 'FAIL (inspect log)'}", flush=True)
        failed |= not ok
    print(f"{args.mode}: {sum(x['checks'] for x in results.values() if x['ok'])} passing checks; "
          f"{sum(not x['ok'] for x in results.values())} failed executions", flush=True)
    raise SystemExit(1 if failed else 0)

if __name__ == "__main__":
    main()
