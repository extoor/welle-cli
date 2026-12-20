# Changelog

One entry per image release tag (`<welle.io-version>-sec[-r<n>]`, see upstream.env); the top one must match
upstream.env (checked by the checks workflow).

## 2.7-sec-r2

2026-12-20

- Fix: welle-cli crashed (SIGSEGV, exit 139) as soon as it received samples: musl gives new threads a 128 KiB stack,
  too small for the OFDM decoder. The binary now asks for 8 MiB thread stacks (`-z stack-size`, as glibc).
- Test: decode 15 s of an IQ noise file; the container must not crash.

## 2.7-sec

2026-12-20

- First build: welle-cli of welle.io 2.7 (AlbrechtL/welle.io, commit 512558d) on Alpine 3.25.1 (pinned by digest),
  inputs rtl_tcp and IQ files only, hardened compiler and linker flags; runs on
  `gcr.io/distroless/static-debian13:nonroot` (pinned by digest) with its shared libraries, as 65532:65532, no shell.
- `contrib/dab-scan.sh` (Band III scan through rtl_tcp, one container, mux.json and log per channel, exit state of
  a failed channel, optional channel list; retuning over the web interface hangs on a channel without signal) and `contrib/dab-summary.py`.
