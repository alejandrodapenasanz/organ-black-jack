"""Run H10 plus the existing H0–H9 suites with separate logs/manifests.

python tools/validate_h10.py --godot <console executable> --mode headless
python tools/validate_h10.py --godot <console executable> --mode rendered
The two modes share test fixtures and must be run sequentially.
"""
import validate_h9 as runner

runner.LABEL = "h10"
runner.MODELS = runner.MODELS + ["run_h10_tests", "run_h10_balance_tests"]
runner.UI = runner.UI + ["check_h10_casino"]
runner.RENDERED = runner.RENDERED + ["check_h10_casino"]
runner.PROCESSES["check_h10_process"] = ["prepare", "resolve", "collect", "verify"]

if __name__ == "__main__":
    runner.main()
