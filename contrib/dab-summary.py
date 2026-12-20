#!/usr/bin/env python3
"""Plain-text summary of a dab-scan.sh result directory (<channel>.json = welle-cli mux.json per channel).

Usage: python3 -I dab-summary.py <scan dir>
"""
import json
import sys
from pathlib import Path

ORDER = ("5A 5B 5C 5D 6A 6B 6C 6D 7A 7B 7C 7D 8A 8B 8C 8D 9A 9B 9C 9D 10A 10N 10B 10C 10D "
         "11A 11N 11B 11C 11D 12A 12N 12B 12C 12D 13A 13B 13C 13D 13E 13F").split()


def label(v):
    if isinstance(v, dict):
        return (v.get("label") or "").strip()
    return (v or "").strip() if isinstance(v, str) else ""


def main(scan_dir: Path) -> None:
    empty = []
    for ch in ORDER:
        f = scan_dir / f"{ch}.json"
        if not f.is_file():
            empty.append(f"{ch}(no file)")
            continue
        mux = json.loads(f.read_text(encoding="utf-8", errors="replace"))
        ens = mux.get("ensemble") or {}
        services = mux.get("services") or []
        if not services and not label(ens.get("label")):
            empty.append(ch)
            continue
        demod = mux.get("demodulator") or {}
        hw = (mux.get("receiver") or {}).get("hardware") or {}
        print(f"{ch}: ensemble '{label(ens.get('label'))}' EId {ens.get('id')} ECC {ens.get('ecc')}, "
              f"SNR {demod.get('snr')}, gain {hw.get('gain')}, FIC CRC errors "
              f"{(demod.get('fic') or {}).get('numcrcerrors')}, {len(services)} services")
        for s in sorted(services, key=lambda s: label(s.get("label")).lower()):
            audio = [c for c in s.get("components") or [] if c.get("transportmode") == "audio"]
            sub = (audio[0].get("subchannel") or {}) if audio else {}
            dls = label((s.get("dls") or {}).get("label"))
            mot = ((s.get("mot") or {}).get("time") or 0) > 0
            print(f"  - '{label(s.get('label'))}' SId {s.get('sid')}: "
                  f"{audio[0].get('ascty') if audio else 'data'}, {sub.get('bitrate')} kbit/s, "
                  f"protection {sub.get('protection')}, mode {s.get('mode') or '?'}, "
                  f"channels {s.get('channels') or '?'}, {s.get('samplerate') or '?'} Hz, "
                  f"DLS {'yes: ' + repr(dls[:60]) if dls else 'not seen'}, slideshow {'yes' if mot else 'not seen'}, "
                  f"errors {s.get('errorcounters')}")
    print("no ensemble:", " ".join(empty) if empty else "none")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(Path(sys.argv[1]))
