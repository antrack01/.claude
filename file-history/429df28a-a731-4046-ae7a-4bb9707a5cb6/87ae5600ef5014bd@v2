import json, glob, os

files = glob.glob(r'C:\Users\spect\.omniroute\backups\claude\settings_*.json')
for f in sorted(files):
    if f.endswith('.meta.json'):
        continue
    try:
        d = json.load(open(f, encoding='utf-8'))
        env = d.get('env', {})
        print(f'--- {os.path.basename(f)} ---')
        print('  MODEL:', env.get('ANTHROPIC_MODEL'))
        print('  BASE_URL:', env.get('ANTHROPIC_BASE_URL'))
        print('  OPUS:', env.get('ANTHROPIC_DEFAULT_OPUS_MODEL'))
        print('  SONNET:', env.get('ANTHROPIC_DEFAULT_SONNET_MODEL'))
        print('  HAIKU:', env.get('ANTHROPIC_DEFAULT_HAIKU_MODEL'))
        print('  SMALL:', env.get('ANTHROPIC_SMALL_FAST_MODEL'))
        print('  AUTH_TOKEN:', (env.get('ANTHROPIC_AUTH_TOKEN') or '')[:12] + '...')
    except Exception as e:
        print(f'--- {os.path.basename(f)} --- ERROR: {e}')
