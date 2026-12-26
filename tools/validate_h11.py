"""H11 and preserved H0–H10 regression; isolated profiles, sequential modes.

python tools/validate_h11.py --godot <console executable> --mode headless
python tools/validate_h11.py --godot <console executable> --mode rendered
"""
import validate_h10
runner = validate_h10.runner
runner.LABEL = "h11"
runner.MODELS += ["run_h11_world_tests", "run_h11_content_tests", "run_h11_shop_tests", "run_h11_balance_tests"]
runner.UI += ["check_h11_world"]
runner.RENDERED += ["check_h11_world"]
runner.PROCESSES["check_h11_process"] = ["prepare", "unlock2", "finish2", "unlock3", "resolve3", "finish3", "unlock4", "abandon4", "finish4", "verify"]

if __name__ == "__main__":
    runner.main()
