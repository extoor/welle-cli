[English](README.md) | [Українська](README.uk.md) | **Русский**

# welle-cli

[![image](https://github.com/extoor/welle-cli/actions/workflows/image.yml/badge.svg)](https://github.com/extoor/welle-cli/actions/workflows/image.yml)
[![image scan](https://github.com/extoor/welle-cli/actions/workflows/scan.yml/badge.svg)](https://github.com/extoor/welle-cli/actions/workflows/scan.yml)
[![checks](https://github.com/extoor/welle-cli/actions/workflows/checks.yml/badge.svg)](https://github.com/extoor/welle-cli/actions/workflows/checks.yml)
[![upstream](https://github.com/extoor/welle-cli/actions/workflows/upstream.yml/badge.svg)](https://github.com/extoor/welle-cli/actions/workflows/upstream.yml)
[![license](https://img.shields.io/github/license/extoor/welle-cli)](LICENSE)

[welle-cli](https://github.com/AlbrechtL/welle.io) (приёмник DAB / DAB+: командная строка и веб-интерфейс), собранный
из релиза upstream, без shell, от непривилегированного пользователя. Входы: сервер `rtl_tcp` или IQ-файл, так что
контейнеру не нужно USB-устройство.

Образ: `ghcr.io/extoor/welle-cli`, linux/amd64 и linux/arm64.

## Зачем

Upstream даёт только Dockerfile, который клонирует ветку по умолчанию на незакреплённой Ubuntu и работает от root.
Здесь релиз закреплён по коммиту, trivy проверяет образ при каждой сборке и ежедневно, а контейнер работает с
корневой ФС только для чтения и без capabilities.

## Использование

```sh
docker run --rm --read-only --cap-drop ALL --security-opt no-new-privileges --memory 512m --pids-limit 128 \
  -p 127.0.0.1:7979:7979 ghcr.io/extoor/welle-cli:2.7-sec-r2@sha256:<digest> \
  -F rtl_tcp,<host>:1234 -c 12C -w 7979 -T
```

У веб-интерфейса (`/`, `/mux.json`, `/mp3/<SId>`) нет аутентификации: публикуйте его только на `127.0.0.1`.
rtl_tcp обслуживает одного клиента за раз.

## Скан Band III

[contrib/dab-scan.sh](contrib/dab-scan.sh) запускает отдельный короткий контейнер на каждый канал 5A–13F (перестройка
через веб-интерфейс в 2.7 зависает на канале без сигнала), сохраняя `mux.json` и лог для каждого; [contrib/dab-summary.py](contrib/dab-summary.py) печатает ансамбли,
SNR, усиление и станции (SId, битрейт, кодек, DLS, слайд-шоу):

```sh
contrib/dab-scan.sh ghcr.io/extoor/welle-cli:2.7-sec-r2@sha256:<digest> <host>:1234 scan 20
python3 -I contrib/dab-summary.py scan
```

## Теги

- `<version>-sec` (например `2.7-sec`), `<version>-sec-r<n>` — пересборка той же версии welle.io с изменениями здесь
  (см. [CHANGELOG.md](CHANGELOG.md)); закрепляйте вместе с digest;
- `latest` и `sha-<commit>` из `main`; `weekly-<date>` — еженедельная пересборка (свежие базовые образы).

## Как собирается и проверяется

- `upstream.env` закрепляет релиз и его коммит; `fetch-upstream.sh` клонирует его в `./src`, проверяет коммит и
  останавливается, если изменились лицензия или Dockerfile upstream (копии в `upstream/`).
- `test.yml`: сборка, trivy (любая HIGH / CRITICAL — ошибка), не root, без shell, запуск `-v` только для чтения с
  версией из `upstream.env`, веб-интерфейс без приёмника.
- `image.yml`: на `main` публикует образ с аттестацией происхождения и SBOM и создаёт git-тег нового релиза;
  еженедельная пересборка; pull request-ы Dependabot сливаются, когда зелёные (мажорные обновления остаются человеку).
- `scan.yml`: ежедневный скан `latest` trivy; `upstream.yml`: ежедневная проверка нового релиза welle.io.

## Лицензия

Файлы этого репозитория: MIT ([LICENSE](LICENSE)). welle.io: GPL-2.0-or-later ([upstream/COPYING](upstream/COPYING)),
в образе в `/usr/share/doc/welle.io/`; соответствующие исходники — коммит upstream, закреплённый в
[upstream.env](upstream.env), собранный [Dockerfile](Dockerfile) без изменений.
