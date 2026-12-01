<div align="center">

<img src="assets/images/icon.png" alt="FlClashZ" width="100">

# FlClashZ

**Прокси-клиент для Windows с собственным ядром на базе Mihomo и Zapret2**

**Русский** · [English](README_EN.md) · [中文](README_ZH.md)

[![Release](https://img.shields.io/github/v/release/geliopat/FlClashZ?style=flat-square)](https://github.com/geliopat/FlClashZ/releases) ![Downloads](https://img.shields.io/github/downloads/geliopat/FlClashZ/total?style=flat-square) [![License](https://img.shields.io/github/license/geliopat/FlClashZ?style=flat-square)](LICENSE)

[Установщик (EXE)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64-setup.exe) · [Portable (ZIP)](https://github.com/geliopat/FlClashZ/releases/latest/download/FlClashZ-windows-amd64.zip) · [Ядро Clash.Meta](https://github.com/geliopat/Clash.Meta/releases/latest)

</div>

FlClashZ — независимый форк FlClashX для Windows 10/11 x64 с поддержкой Remnawave, прокси-маршрутизацией и встроенным управлением Zapret2/Flowseal.

## Быстрый старт

1. Установите приложение или распакуйте Portable в отдельный каталог и запустите `FlClashZ.exe`.
2. Добавьте подписку или локальный YAML-профиль, выберите группу и сервер.
3. Включите системный прокси или TUN в зависимости от необходимого режима перехвата трафика.

## Возможности

- TUN, системный прокси, DNS, правила маршрутизации и группы прокси.
- Подписки и локальные профили, YAML, переопределения, скрипты и резервные копии.
- Адаптивный дашборд, статистика трафика, проверки задержки и скорости.
- Управление Zapret2/Flowseal, стратегии Lua/BAT, автоподбор и восстановление.
- Независимое подписанное ядро Clash.Meta с обновлением без переустановки клиента при сохранении совместимости.

### Сеть и диагностика

- Протоколы ядра: VLESS, VMess, Shadowsocks, Trojan, Snell, TUIC и Hysteria.
- Автоматический выбор серверов, балансировка, резервные группы, просмотр соединений и журналов.
- Проверка задержки выполняется HTTP(S) URL-тестом, а не ICMP; доступны отдельные измерения скорости.

### Zapret2 / Flowseal

Zapret управляется отдельно или запускается вместе с ядром. Доступны режимы STRICT SPLIT и FULL BYPASS, импорт стратегий, ручной и автоматический подбор, история проверок и восстановление при сбоях. Результат зависит от сети и выбранной стратегии.

## Обновления

Клиент и ядро имеют отдельные версии. Обновления проверяются по подписанным манифестам. Предварительные релизы клиента имеют суффикс `-dev`; стабильный релиз выпускается после отдельного подтверждения.

Для встроенного обновления рекомендуется установщик. Portable обновляется вручную. При переходе с 1.0.0 требуется ручная установка новой версии поверх старой.

## Для провайдеров

Remnawave и другие панели с совместимыми подписками могут передавать название профиля, остаток трафика, срок действия, объявления, ссылку поддержки и интервал обновления. При разрешённой отправке идентификаторов клиент передаёт HWID и сведения об устройстве; поддерживаются ответы панели о лимите устройств.

| Задача | HTTP-заголовки |
| --- | --- |
| Оформление, карточки и режим провайдера | `flclashz-view`, `flclashz-widgets`, `flclashz-background`, `flclashz-special` |
| Брендинг и сведения о группе | `flclashz-servicename`, `flclashz-servicelogo`, `flclashz-serverinfo` |
| Продление, покупка трафика, резервные адреса | `flclashz-buyplan`, `flclashz-buytraffic`, `flclashz-newdomain` |
| Настройки и управление Zapret | `flclashz-settings`, `flclashz-zapret` |
| Источники обновлений клиента | `flclashz-update`, `flclashz-update-pre` |

Пример HTTP-ответа при загрузке подписки:

```http
profile-title: My VPN
flclashz-view: app.theme:dark;app.glass:standard
flclashz-widgets: profiles,networkSpeed,networkTakeover,zapret
flclashz-special: providermode
```

Заголовки передаются в HTTP-ответе, а не внутри YAML. Префикс `flclashz-` имеет приоритет над совместимыми унаследованными `flclashx-*`. Настройки применяются к выбранной подписке с учётом правил владения настройками.

Для импорта подписки в установленный клиент используйте `flclashz://install-config?url=<URL-кодированная ссылка>`. Дополнительно поддерживаются поля YAML `serverDescription`, `server-description`, `groupDescription`, если панель их передаёт.

## Документация

[Заголовки подписок](docs/headers.md) · [Управление Zapret](docs/flclashz-zapret-headers.md) · [Синхронизация исходников](docs/upstream-sync.md)

## Исходные проекты

[FlClashX](https://github.com/pluralplay/FlClashX) · [FlClash](https://github.com/chen08209/FlClash) · [Mihomo](https://github.com/MetaCubeX/mihomo) · [Zapret2](https://github.com/bol-van/zapret2) · [Flowseal](https://github.com/Flowseal/zapret-discord-youtube) · [zapret2-gui](https://github.com/mqclass/zapret2-gui) ([форк стратегий](https://github.com/geliopat/zapret2-gui))

FlClashZ не является официальным клиентом этих проектов. Сторонние компоненты сохраняют собственные лицензии.
