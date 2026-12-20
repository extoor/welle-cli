**English** | [Українська](README.uk.md) | [Русский](README.ru.md)

# welle-cli

[![image](https://github.com/extoor/welle-cli/actions/workflows/image.yml/badge.svg)](https://github.com/extoor/welle-cli/actions/workflows/image.yml)
[![image scan](https://github.com/extoor/welle-cli/actions/workflows/scan.yml/badge.svg)](https://github.com/extoor/welle-cli/actions/workflows/scan.yml)
[![checks](https://github.com/extoor/welle-cli/actions/workflows/checks.yml/badge.svg)](https://github.com/extoor/welle-cli/actions/workflows/checks.yml)
[![upstream](https://github.com/extoor/welle-cli/actions/workflows/upstream.yml/badge.svg)](https://github.com/extoor/welle-cli/actions/workflows/upstream.yml)
[![license](https://img.shields.io/github/license/extoor/welle-cli)](LICENSE)

[welle-cli](https://github.com/AlbrechtL/welle.io) (DAB / DAB+ receiver: command line and web interface) built from
the upstream release, without a shell, as a non-root user. Inputs: an `rtl_tcp` server or an IQ file, so the
container needs no USB device.

Image: `ghcr.io/extoor/welle-cli`, linux/amd64 and linux/arm64.

## Why

Upstream ships only a Dockerfile that clones the default branch on an unpinned Ubuntu and runs as root. This image
pins the release by commit, is checked by trivy on every build and daily, and runs with a read-only root file system
and no capabilities.

## Usage

```sh
docker run --rm --read-only --cap-drop ALL --security-opt no-new-privileges --memory 512m --pids-limit 128 \
  -p 127.0.0.1:7979:7979 ghcr.io/extoor/welle-cli:2.7-sec-r2@sha256:<digest> \
  -F rtl_tcp,<host>:1234 -c 12C -w 7979 -T
```

The web interface (`/`, `/mux.json`, `/mp3/<SId>`) has no authentication: publish it on `127.0.0.1` only.
rtl_tcp serves one client at a time.

## Band III scan

[contrib/dab-scan.sh](contrib/dab-scan.sh) runs a short-lived container per channel 5A–13F (retuning
over the web interface hangs in 2.7 on a channel without signal), saving `mux.json` and the log per channel; [contrib/dab-summary.py](contrib/dab-summary.py) prints ensembles,
SNR, gain and services (SId, bitrate, codec, DLS, slideshow):

```sh
contrib/dab-scan.sh ghcr.io/extoor/welle-cli:2.7-sec-r2@sha256:<digest> <host>:1234 scan 20
python3 -I contrib/dab-summary.py scan
```

## Tags

- `<version>-sec` (e.g. `2.7-sec`), `<version>-sec-r<n>` for a rebuild of the same welle.io version with changes here
  (see [CHANGELOG.md](CHANGELOG.md)); pin it with its digest;
- `latest` and `sha-<commit>` from `main`; `weekly-<date>` from the weekly rebuild (current base images).

## How it is built and checked

- `upstream.env` pins the release and its commit; `fetch-upstream.sh` clones it into `./src`, checks the commit and
  stops when the license or the upstream Dockerfile changed (copies in `upstream/`).
- `test.yml`: build, trivy (any HIGH / CRITICAL fails), not root, no shell, a read-only `-v` run with the version of
  `upstream.env`, the web interface without a receiver.
- `image.yml`: on `main` publishes the image with provenance attestation and SBOM and creates the git tag of a new
  release; weekly rebuild; Dependabot pull requests are merged when green (major updates are left for a person).
- `scan.yml`: daily trivy scan of `latest`; `upstream.yml`: daily check for a new welle.io release.

## License

The files of this repository: MIT ([LICENSE](LICENSE)). welle.io: GPL-2.0-or-later ([upstream/COPYING](upstream/COPYING)),
in the image under `/usr/share/doc/welle.io/`; the corresponding source is the upstream commit pinned in
[upstream.env](upstream.env), built by the [Dockerfile](Dockerfile) unchanged.
