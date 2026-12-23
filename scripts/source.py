"""Check the IPA, add it to source.json and print its version."""
import datetime, hashlib, json, os, pathlib, plistlib, re, sys, zipfile

REPO = os.environ.get('GITHUB_REPOSITORY', 'Blulyk/sidestore-salud')
APP = 'Payload/SideStore.app/'
KEEP = 6  # versions kept, to be able to go back

ipa = pathlib.Path(sys.argv[1])
with zipfile.ZipFile(ipa) as z:
    assert z.testzip() is None, 'corrupt IPA'
    names = z.namelist()
    info = plistlib.loads(z.read(APP + 'Info.plist'))
    exe = z.read(APP + info['CFBundleExecutable'])
assert info['CFBundleIdentifier'] == 'com.SideStore.SideStore', info['CFBundleIdentifier']
assert exe[:8] == bytes.fromhex('cffaedfe0c000001'), 'expected an arm64 iPhone app'
assert not any(n.endswith('embedded.mobileprovision') for n in names), 'signed with a personal profile'
for text in (b'com.apple.security.application-groups', b'keychain-access-groups', b'raw.githubusercontent.com/' + REPO.encode()):
    assert text in exe, f'missing in the app: {text.decode()}'

version = info['CFBundleShortVersionString']
assert re.fullmatch(r'\d+\.\d+\.\d+', version), version
number = lambda v: tuple(map(int, v.split('.')))

path = pathlib.Path('source.json')
source = json.loads(path.read_text('utf-8'))
app = source['apps'][0]
assert all(number(v['version']) < number(version) for v in app['versions']), 'the version must grow'
data = ipa.read_bytes()
app['versions'] = [{
    'version': version,
    'date': datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ'),
    'localizedDescription': f"SideStore {os.environ['UPSTREAM'][:8]} con Salud, Tailscale y arreglos de inicio de sesión.",
    'downloadURL': f'https://github.com/{REPO}/releases/download/v{version}/SideStore.ipa',
    'size': len(data),
    'sha256': hashlib.sha256(data).hexdigest(),
    'minOSVersion': info['MinimumOSVersion'],
}] + app['versions'][:KEEP - 1]
path.write_text(json.dumps(source, indent=2, ensure_ascii=False) + '\n', 'utf-8')
print(version)