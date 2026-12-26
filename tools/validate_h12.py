"""H12 plus H0-H11 regression. Uses existing isolated sequential runner.

python tools/validate_h12.py --godot <Godot 4.7.2 console> --mode headless
python tools/validate_h12.py --godot <Godot 4.7.2 console> --mode rendered
Do not run modes simultaneously: historical process fixtures are shared.
"""
import validate_h11
runner = validate_h11.runner
runner.LABEL = "h12"
runner.MODELS += ["run_h12_preferences_tests", "run_h12_balance_tests"]
runner.UI += ["check_h12_release"]
runner.UI += ["check_dealer_visual", "check_visual", "check_visual_preview", "check_world_map"]
runner.RENDERED += ["check_h12_release"]

if __name__ == "__main__":
    runner.main()
