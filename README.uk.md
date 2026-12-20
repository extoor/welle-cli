[English](README.md) | **Українська** | [Русский](README.ru.md)

# welle-cli

[![image](https://github.com/extoor/welle-cli/actions/workflows/image.yml/badge.svg)](https://github.com/extoor/welle-cli/actions/workflows/image.yml)
[![image scan](https://github.com/extoor/welle-cli/actions/workflows/scan.yml/badge.svg)](https://github.com/extoor/welle-cli/actions/workflows/scan.yml)
[![checks](https://github.com/extoor/welle-cli/actions/workflows/checks.yml/badge.svg)](https://github.com/extoor/welle-cli/actions/workflows/checks.yml)
[![upstream](https://github.com/extoor/welle-cli/actions/workflows/upstream.yml/badge.svg)](https://github.com/extoor/welle-cli/actions/workflows/upstream.yml)
[![license](https://img.shields.io/github/license/extoor/welle-cli)](LICENSE)

[welle-cli](https://github.com/AlbrechtL/welle.io) (приймач DAB / DAB+: командний рядок і веб-інтерфейс), зібраний з
релізу upstream, без shell, від непривілейованого користувача. Входи: сервер `rtl_tcp` або IQ-файл, тож контейнеру
не потрібен USB-пристрій.

Образ: `ghcr.io/extoor/welle-cli`, linux/amd64 і linux/arm64.

## Навіщо

Upstream дає лише Dockerfile, який клонує гілку за замовчуванням на незакріпленій Ubuntu і працює від root. Тут реліз
закріплений за комітом, trivy перевіряє образ при кожній збірці та щодня, а контейнер працює з кореневою ФС лише для
читання і без capabilities.

## Використання

```sh
docker run --rm --read-only --cap-drop ALL --security-opt no-new-privileges --memory 512m --pids-limit 128 \
  -p 127.0.0.1:7979:7979 ghcr.io/extoor/welle-cli:2.7-sec-r2@sha256:<digest> \
  -F rtl_tcp,<host>:1234 -c 12C -w 7979 -T
```

Веб-інтерфейс (`/`, `/mux.json`, `/mp3/<SId>`) не має автентифікації: публікуйте його лише на `127.0.0.1`.
rtl_tcp обслуговує одного клієнта за раз.

## Скан Band III

[contrib/dab-scan.sh](contrib/dab-scan.sh) запускає окремий короткий контейнер на кожен канал 5A–13F (перебудова
через веб-інтерфейс у 2.7 зависає на каналі без сигналу), зберігаючи `mux.json` і лог для кожного; [contrib/dab-summary.py](contrib/dab-summary.py) друкує ансамблі,
SNR, підсилення і станції (SId, бітрейт, кодек, DLS, слайд-шоу):

```sh
contrib/dab-scan.sh ghcr.io/extoor/welle-cli:2.7-sec-r2@sha256:<digest> <host>:1234 scan 20
python3 -I contrib/dab-summary.py scan
```

## Теги

- `<version>-sec` (наприклад `2.7-sec`), `<version>-sec-r<n>` — перезбірка тієї самої версії welle.io зі змінами тут
  (див. [CHANGELOG.md](CHANGELOG.md)); закріплюйте разом із digest;
- `latest` і `sha-<commit>` з `main`; `weekly-<date>` — щотижнева перезбірка (свіжі базові образи).

## Як збирається та перевіряється

- `upstream.env` закріплює реліз і його коміт; `fetch-upstream.sh` клонує його в `./src`, перевіряє коміт і
  зупиняється, якщо змінилися ліцензія або Dockerfile upstream (копії в `upstream/`).
- `test.yml`: збірка, trivy (будь-яка HIGH / CRITICAL — помилка), не root, без shell, запуск `-v` лише для читання з
  версією з `upstream.env`, веб-інтерфейс без приймача.
- `image.yml`: на `main` публікує образ з атестацією походження та SBOM і створює git-тег нового релізу; щотижнева
  перезбірка; pull request-и Dependabot зливаються, коли зелені (мажорні оновлення залишаються людині).
- `scan.yml`: щоденне сканування `latest` trivy; `upstream.yml`: щоденна перевірка нового релізу welle.io.

## Ліцензія

Файли цього репозиторію: MIT ([LICENSE](LICENSE)). welle.io: GPL-2.0-or-later ([upstream/COPYING](upstream/COPYING)),
в образі в `/usr/share/doc/welle.io/`; відповідні вихідні коди — коміт upstream, закріплений в
[upstream.env](upstream.env), зібраний [Dockerfile](Dockerfile) без змін.
