"""Sintesis efek suara milik sendiri (tanpa lisensi pihak ketiga): ting sukses, tap, gembok."""
import math, struct, wave, sys, os

SR = 44100
out = sys.argv[1] if len(sys.argv) > 1 else 'assets/sounds'

def write(name, samples):
    with wave.open(os.path.join(out, name), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        peak = max(1e-9, max(abs(s) for s in samples))
        w.writeframes(b''.join(struct.pack('<h', int(s / peak * 0.8 * 32767)) for s in samples))

def bell(freq, dur, decay):
    n = int(SR * dur)
    return [sum(a * math.sin(2 * math.pi * freq * m * i / SR) for m, a in ((1, 1), (2.76, .35), (5.4, .12)))
            * math.exp(-i / SR * decay) * min(1, i / (SR * .004)) for i in range(n)]

def mix(*tracks):
    n = max(len(t) for t, _ in tracks)
    s = [0.0] * n
    for t, off in tracks:
        o = int(off * SR)
        for i, v in enumerate(t):
            if i + o < n: s[i + o] += v
    return s

# Sukses: dua nada naik (E6 → A6) seperti "ting-ting"
a = bell(1318.5, 1.1, 5.5); b = bell(1760.0, 1.3, 4.5)
write('success.wav', mix((a, 0), (b + [0] * int(SR * .12), .12)))
# Tap: klik pendek lembut
write('tap.wav', [math.sin(2 * math.pi * 1800 * i / SR) * math.exp(-i / SR * 90) for i in range(int(SR * .05))])
# Gembok terbuka: klik ganda mekanis
c1 = [math.sin(2 * math.pi * 2400 * i / SR) * math.exp(-i / SR * 120) for i in range(int(SR * .06))]
write('unlock.wav', mix((c1, 0), (c1, .07)))
print('ok')
