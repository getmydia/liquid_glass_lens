import sys, json
sys.path.insert(0, '.')
from pngload import load
w, h, P = load(sys.argv[1])
S = 2
def get(x, y):
    return P(x, y)
out = []
for i in range(54):
    cx = ((i % 6) * 70 + 35) * S; cy = (40 + (i // 6) * 74 + 37) * S
    ground = get(cx - 32*S, cy)  # cell edge region
    # body: mean over 9x9 at centre
    acc = [0, 0, 0]
    for dy in range(-4, 5):
        for dx in range(-4, 5):
            p = get(cx + dx, cy + dy)
            for k in range(3): acc[k] += p[k]
    body = [round(a / 81, 1) for a in acc]
    # vertical profile through centre, luminance (mean rgb)
    vprof = [round(sum(get(cx, cy + d)) / 3) for d in range(-34*S//1, 34*S//1 + 1, 1)]
    out.append(dict(i=i, ground=list(ground), body=body, vprof=vprof))
json.dump(out, open(sys.argv[2], 'w'))
for o in out[:24]: print(o['ground'], o['body'])
