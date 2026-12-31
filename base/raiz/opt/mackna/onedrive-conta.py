"""Guarda o login do OneDrive na configuracao do rclone, com o disco principal da conta."""
import configparser, json, os, re, sys, urllib.request
bruto = open(sys.argv[1]).read()
m = re.search(r'\{.*"access_token".*\}', bruto)
if not m: sys.exit('A Microsoft nao devolveu o login. Tente de novo.')
token = json.loads(m.group(0))
base = os.environ.get('MACKNA_GRAPH', 'https://graph.microsoft.com')
req = urllib.request.Request(base + '/v1.0/me/drive', headers={'Authorization': 'Bearer ' + token['access_token']})
try: disco = json.load(urllib.request.urlopen(req, timeout=40))
except Exception as e: sys.exit('Entrou na conta, mas nao achei o OneDrive dela: %s' % e)
arq = os.path.expanduser('~/.config/rclone/rclone.conf'); os.makedirs(os.path.dirname(arq), mode=0o700, exist_ok=True)
c = configparser.RawConfigParser(); c.optionxform = str; c.read(arq)
if c.has_section('onedrive'): c.remove_section('onedrive')
c.add_section('onedrive')
for k, v in (('type', 'onedrive'), ('token', json.dumps(token)), ('drive_id', disco['id']), ('drive_type', disco['driveType'])): c.set('onedrive', k, v)
tmp = arq + '.novo'
with os.fdopen(os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600), 'w') as f: c.write(f)
os.replace(tmp, arq)
q = disco.get('quota') or {}
if q.get('total'): print('Conta ligada: %.1f GB usados de %.0f GB.' % (q.get('used', 0) / 1024**3, q['total'] / 1024**3))
