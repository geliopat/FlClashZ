<div align="center">

<img src="assets/images/icon.png" alt="FlClashZ" width="100">

# FlClashZ

**Прокси-клиент для Windows с собственным ядром на базе Mihomo и Zapret2**

**Русский** · [English](README_EN.md) · [中文](README_ZH.md)

[![Release](https://img.shields.io/github/v/release/geliopat/FlClashZ?style=flat-square)](https://github.com/geliopat/FlClashZ/releases) ![Downloads](https://img.shields.io/github/downloads/geliopat/FlClashZ/total?style=flat-square) [![License](https://img.shields.io/github/license/geliopat/FlClashZ?style=flat-square)](LICENSE)

[Установщик (EXE)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64-setup.exe) · [Portable (ZIP)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64.zip) · [Ядро Clash.Meta](https://github.com/geliopat/Clash.Meta/releases/latest)

</div>

FlClashZ — независимый форк FlClashX для Windows 10/11 x64 с поддержкой Remnawave, прокси-маршрутизацией и встроенным управлением Zapret2/Flowseal.

## Возможности

- TUN, системный прокси, DNS, правила маршрутизации и группы прокси.
- Подписки и локальные профили, YAML, переопределения, скрипты и резервные копии.
- Адаптивный дашборд, статистика трафика, проверки задержки и скорости.
- Управление Zapret2/Flowseal, стратегии Lua/BAT, автоподбор и восстановление.
- Независимое подписанное ядро Clash.Meta с обновлением без переустановки клиента при сохранении совместимости.

## Обновления

Клиент и ядро имеют отдельные версии. Обновления проверяются по подписанным манифестам. Предварительные релизы клиента имеют суффикс `-dev`; стабильный релиз выпускается после отдельного подтверждения.

Для встроенного обновления рекомендуется установщик. Portable обновляется вручную. При переходе с 1.0.0 требуется ручная установка новой версии поверх старой.

## Документация

[Заголовки подписок](docs/headers.md) · [Управление Zapret](docs/flclashz-zapret-headers.md) · [Синхронизация исходников](docs/upstream-sync.md)

## Исходные проекты

[FlClashX](https://github.com/pluralplay/FlClashX) · [FlClash](https://github.com/chen08209/FlClash) · [Mihomo](https://github.com/MetaCubeX/mihomo) · [Zapret2](https://github.com/bol-van/zapret2) · [Flowseal](https://github.com/Flowseal/zapret-discord-youtube) · [zapret2-gui](https://github.com/mqclass/zapret2-gui) ([форк стратегий](https://github.com/geliopat/zapret2-gui))

FlClashZ не является официальным клиентом этих проектов. Сторонние компоненты сохраняют собственные лицензии.
