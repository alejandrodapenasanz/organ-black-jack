"""Check release prerequisites without printing credentials or mutating settings.

python tools/release_preflight.py --platform android --godot <console>
python tools/release_preflight.py --platform ios --godot <console>
Exit 2 means prerequisites missing, not a successful build.
"""
import argparse
import configparser
import json
import os
import platform
import shutil
import subprocess
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--platform',choices=['android','ios'],required=True)
    parser.add_argument('--godot',required=True)
    args=parser.parse_args()
    checks=[]
    def check(label,ok): checks.append({'check':label,'ok':bool(ok)})
    try:
        result=subprocess.run([args.godot,'--version'],capture_output=True,text=True,timeout=20)
        version=result.stdout.strip()
        check('Godot 4.7.2 console available',result.returncode==0 and version.startswith('4.7.2.'))
    except (OSError,subprocess.TimeoutExpired):
        version='unavailable'; check('Godot 4.7.2 console available',False)
    template_root=Path(os.environ.get('APPDATA',''))/'Godot/export_templates' if os.name=='nt' else Path.home()/('Library/Application Support/Godot/export_templates' if platform.system()=='Darwin' else '.local/share/godot/export_templates')
    templates=template_root/'4.7.2.stable'
    preset=configparser.ConfigParser(interpolation=None,strict=True)
    preset.read(ROOT/'export_presets.cfg',encoding='utf-8')
    if args.platform=='android':
        check('Android templates installed',all((templates/name).is_file() for name in ['android_debug.apk','android_release.apk','android_source.zip']))
        sdk=Path(os.environ.get('ANDROID_SDK_ROOT',os.environ.get('ANDROID_HOME',str(Path(os.environ.get('LOCALAPPDATA',''))/'Android/Sdk'))))
        jdk=Path(os.environ.get('JAVA_HOME',''))
        check('JDK available',bool(shutil.which('java')) or (jdk/'bin/java.exe').is_file() or (jdk/'bin/java').is_file())
        check('Android platform-tools available',any((sdk/'platform-tools'/x).is_file() for x in ['adb','adb.exe']))
        check('Android API36 platform installed',(sdk/'platforms/android-36/android.jar').is_file())
        check('Android Gradle source installed',(ROOT/'android/build/build.gradle').is_file() or (ROOT/'android/build/build.gradle.kts').is_file())
        identity=preset['preset.1.options'].get('package/unique_name','').strip('"')
        check('Distribution package identity confirmed',bool(identity) and 'example' not in identity)
        check('Release signing injected locally',all(os.environ.get(x) for x in ['GODOT_ANDROID_KEYSTORE_RELEASE_PATH','GODOT_ANDROID_KEYSTORE_RELEASE_USER','GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD']))
    else:
        check('macOS host',platform.system()=='Darwin')
        check('Xcode available',bool(shutil.which('xcodebuild')))
        check('iOS templates installed',(templates/'ios.zip').is_file())
        options=preset['preset.2.options']
        check('Bundle identifier configured',bool(options.get('application/bundle_identifier','').strip('"')))
        check('Apple team configured',bool(options.get('application/app_store_team_id','').strip('"')))
    report={'platform':args.platform,'godot':version,'checks':checks,'ready':all(x['ok'] for x in checks),
            'scope':'Prerequisites only; does not certify signing, installation, device QA or store readiness.'}
    output=ROOT/'.godot'/('h12-preflight-'+args.platform+'.json')
    output.parent.mkdir(exist_ok=True)
    output.write_text(json.dumps(report,indent=2),encoding='utf-8')
    for row in checks: print(('OK ' if row['ok'] else 'MISSING ')+row['check'])
    raise SystemExit(0 if report['ready'] else 2)

if __name__=='__main__': main()
