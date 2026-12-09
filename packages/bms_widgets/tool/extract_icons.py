"""Re-extract BmsIcons from design/artifacts/*/*.dc.html (`const I = {...}`)."""
import glob, json, re, sys
icons = {}
for f in sorted(glob.glob('design/artifacts/*/*.dc.html')):
    s = open(f).read()
    for m in re.finditer(r'const I = \{(.*?)\n\s*\};', s, re.S):
        for k, v in re.findall(r"(\w+)\s*:\s*'([^']*)'", m.group(1)):
            icons.setdefault(k, v)
json.dump(icons, sys.stdout, indent=1)
