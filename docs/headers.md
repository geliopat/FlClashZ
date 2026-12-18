# HTTP-заголовки подписки FlClashZ

Справочник для Remnawave и других панелей. Заголовки передаются в HTTP-ответе при скачивании подписки, не внутри YAML. Имена регистронезависимы. При повторении одноимённого HTTP-заголовка клиент хранит первое значение.

## Совместимость

Основной префикс — `flclashz-`. Все 13 унаследованных заголовков принимаются также с `flclashx-`. При наличии обоих имён новый имеет приоритет целиком, включая пустое или ошибочное значение; списки не объединяются. Старые сохранённые профили читаются без миграции. `flclashz-zapret` не имеет старого аналога. Стандартные заголовки, YAML-ключи и протоколы ссылок этим изменением не переименовываются.

Единый разделитель списков и пар «значение;дополнение» во всех заголовках — точка с запятой `;`. Запятая разделителем не является: она остаётся частью значения (например, внутри URL) и никогда не разрывает список. Панелям, раньше отправлявшим списки через запятую, нужно перевести их на `;`.

## Все заголовки приложения

| Заголовок | Формат |
|---|---|
| `flclashz-view` | `ключ:значение;ключ:значение`, см. ниже |
| `flclashz-widgets` | Имена карточек через точку с запятой в нужном порядке |
| `flclashz-background` | URL изображения, опционально `;видимость` (1–100) |
| `flclashz-settings` | Флаги переключателей через точку с запятой |
| `flclashz-testurl` | URL для теста задержки |
| `flclashz-special` | Особые флаги через точку с запятой |
| `flclashz-update` | HTTPS URL манифеста стабильного обновления приложения |
| `flclashz-update-pre` | HTTPS URL манифеста предварительного обновления |
| `flclashz-update-core` | HTTPS URL подписанного манифеста независимого ядра Windows |
| `flclashz-servicename` | Название сервиса, текст или Base64 |
| `flclashz-servicelogo` | URL логотипа, текст или Base64 |
| `flclashz-serverinfo` | Имя серверной группы, текст или Base64 |
| `flclashz-buyplan` | URL продления, необязательно `;число дней` |
| `flclashz-buytraffic` | URL покупки трафика, необязательно `;процент остатка` |
| `flclashz-newdomain` | До 5 резервных хостов через точку с запятой; хост, хост:порт или origin |
| `flclashz-zapret` | Четыре флага и два параметра через точку с запятой (Windows) |

## flclashz-view

| Ключ | Допустимые значения |
|---|---|
| `proxies.type` | `list`, `tab` |
| `proxies.sort` | `none`, `delay`, `name` |
| `proxies.card-columns` | `auto`, 1–6 |
| `proxies.group-columns` | `auto`, 1–6 |
| `proxies.icon` | `filled`, `plain`, `hidden` |
| `proxies.card` | `compact`, `normal`, `row` |
| `proxies.hidetimeout` | `true`, `false` |
| `app.theme` | `auto`, `light`, `dark` |
| `app.navbar` | `floating`, `docked` |
| `app.tabs` | `slide`, `fade` |
| `app.color` | HEX `RRGGBB` или `AARRGGBB`, необязательный # |
| `app.style` | `vivid`, `tinted`, `soft`, `monochrome` |
| `app.black` | `true`, `false` |
| `app.dashboard-columns` | `auto`, 1–3 |

Для логических ключей также принимаются yes/no и 1/0. Неизвестные значения игнорируются. Неуказанные ключи не навязывают настройку.

```http
flclashz-view: proxies.type:tab;proxies.sort:delay;proxies.card-columns:2;app.theme:dark
```

## flclashz-widgets

Имена карточек (регистронезависимы, неизвестные и повторы игнорируются):

| Имя | Карточка |
|---|---|
| currentOutbound | Текущий исходящий прокси |
| announcement | Объявление |
| networkSpeed | Скорость сети |
| outboundMode | Режим маршрутизации |
| networkTakeover | Перехват сети (десктоп) |
| serviceStatus | Статус сервиса |
| profiles | Профили |
| proxyGroups | Группы прокси |
| connectionStats | Статистика соединений |
| intranetIp | Локальный IP |
| memoryInfo | Память |
| zapret | Zapret (Windows) |
| vpnSpeedtest | Тест скорости ВПН (Windows) |

```http
flclashz-widgets: profiles;networkSpeed;networkTakeover;zapret
```

Флаг `denywidgets` в special закрепляет набор карточек, когда он задан.

## flclashz-settings

В непустом заголовке присутствующий флаг включает соответствующий переключатель, отсутствующий выключает (с учётом пользовательского владения настройкой). Без заголовка либо при пустом значении личные настройки не навязываются панелью.

| Флаг | Действие |
|---|---|
| minimize | Сворачивать вместо выхода |
| shadowstart | Тихий запуск |
| autoupdate | Автоматическая проверка обновления приложения |
| openlogs | Открывать логи |
| closeconnections | Закрывать соединения при смене прокси |
| `bootvpn:off` / `bootvpn:logon` / `bootvpn:boot` | Когда VPN поднимается сам: до входа в систему (`boot`, служба Helper), вместе с приложением после входа (`logon`) или выключен (`off`) |

Прежние флаги `autorun` и `autostart` больше не действуют: режим автозапуска VPN задаёт парой `bootvpn`, а запуск приложения при входе он включает сам. Значения пары нечувствительны к регистру; неизвестное значение игнорируется; при повторении применяется последнее корректное значение.

```http
flclashz-settings: minimize;autoupdate;bootvpn:logon
```

## flclashz-testurl

URL, которым клиент измеряет задержку узлов, пока заголовок присутствует: значение должно быть адресом `http(s)` с хостом, без учётных данных и фрагмента. Неверное значение игнорируется, как и в остальных заголовках. Строка «Общие → URL для теста» блокируется, пока панель задаёт цель; без заголовка возвращается личный выбор пользователя.

```http
flclashz-testurl: https://panel.example/generate_204
```

## flclashz-special

| Флаг | Действие |
|---|---|
| androidsecure | Защита экрана Android |
| denywidgets | Запрет изменения набора карточек |
| noglobal | Скрыть глобальный режим |
| onlytun | Только TUN, системный прокси недоступен |
| hideip | Скрыть IP |
| novibrate | Отключить вибрацию |
| onegroup | Показывать прокси только серверной группы без заголовков групп и тестов задержки |
| nologo | Скрыть логотип в режиме провайдера |
| noservice | Скрыть строку сервиса в режиме провайдера |
| `clientmode:full` / `clientmode:simple` | Задать форму клиента, см. ниже |

```http
flclashz-special: denywidgets;noglobal
```

### Пара `clientmode`

Форма клиента задаётся парой `clientmode` внутри `flclashz-special`; отдельного заголовка `flclashz-clientmode` больше нет, прежний заголовок игнорируется.

```http
flclashz-special: clientmode:full
```

| Значение | Действие |
|---|---|
| full | Полный клиент: режим провайдера включён, переключатель «Общие → Режим провайдера» заблокирован во включённом состоянии |
| simple | Простой клиент: минимальный интерфейс, переключатель заблокирован в выключенном состоянии |

Значения нечувствительны к регистру; неизвестное значение игнорируется; при повторении пары применяется последнее корректное значение. simple — это ровно выключенный режим провайдера: без пары настройка «Общие → Режим провайдера» доступна пользователю (по умолчанию выключена — простой интерфейс). Долгое нажатие на «О себе» открывает полный клиент до перезапуска приложения. Прежние флаги `providermodeon`/`providermodeoff` и `simple` как отдельный флаг больше не действуют.

## flclashz-zapret (Windows)

```http
flclashz-zapret: autostart;mode:fullbypass;autofallback;autotune;tunemode:fast;tuneonfail
```

| Ключ | Значения / действие |
|---|---|
| autostart | Флаг, запуск с Mihomo |
| autofallback | Флаг, смена на подтверждённую стратегию |
| autotune | Флаг, первоначальный подбор при отсутствии подтверждённой стратегии и неудачных проверках |
| tuneonfail | Флаг, повторный подбор при сбое |
| mode | `mode:strictsplit`, `mode:fullbypass`, `mode:game` |
| tunemode | `tunemode:veryfast`, `tunemode:fast`, `tunemode:full` |

Наличие флага означает включение, отсутствие — выключение, если сам заголовок присутствует. Без заголовка сохраняются личные настройки. Без mode используется личный режим, без tunemode — fast. Полное описание, условия проверок, ограничения и примеры: [flclashz-zapret-headers.md](flclashz-zapret-headers.md).

## Остальные заголовки: примеры

```http
flclashz-background: https://example.com/bg.png;35
flclashz-servicename: My VPN
flclashz-servicelogo: https://example.com/logo.svg
flclashz-serverinfo: Auto
flclashz-buyplan: https://example.com/renew;3
flclashz-buytraffic: https://example.com/traffic;10
flclashz-newdomain: backup.example.com;https://backup2.example.com:8443
flclashz-update: https://example.com/stable.json
flclashz-update-pre: https://example.com/pre.json
flclashz-update-core: https://example.com/core-manifest.json
```

- `flclashz-update-core` используется при ручной и автоматической проверке ядра независимо от канала приложения. Без действительного заголовка используется GitHub FlClashZ (`geliopat/Clash.Meta`). Подпись проверяется тем же доверенным ключом; заголовок меняет только источник манифеста, а не правила установки.

- buyplan с порогом показывает продление, когда целое число оставшихся дней не превышает порог; buytraffic — когда процент остатка не превышает порог. Без порога кнопка показывается всегда при наличии действительного URL.
- Резервные адреса заменяют origin исходного URL при сбое скачивания, сохраняя путь, query и учётные данные. Используйте только доверенные адреса панели.
- Текстовые Base64-значения поддерживают префикс `base64:`. Для кириллицы в HTTP используйте UTF-8, закодированный в Base64.

## Стандартные HTTP-заголовки подписки

| Заголовок | Назначение / формат |
|---|---|
| profile-title | Имя профиля, обычный текст или Base64 |
| profile-update-interval | Интервал обновления, целые часы 1–8784 |
| profile-web-page-url | URL страницы подписки |
| support-url | Ссылка поддержки |
| announce | Объявление, обычный текст или Base64; краткое отображение до 200 символов |
| subscription-userinfo | `upload=0; download=0; total=1073741824; expire=1795680000` — байты и Unix-время в секундах |
| content-disposition | Имя скачиваемого файла |
| x-hwid-max-devices-reached | `true` — достигнут лимит устройств |
| x-hwid-not-supported | `true` — панель не поддерживает HWID |

При разрешённой отправке идентификаторов клиент посылает `x-hwid`, `x-device-os`, `x-ver-os`, `x-device-model` в запросе.

## Применение

Заголовки сохраняются вместе с профилем. Управляемые настройки применяются при обновлении или выборе подписки. Унаследованные настройки сохраняют прежнюю логику пользовательского владения и восстановления. Zapret применяет отдельную политику только на Windows.

Секция `dns` внутри YAML подписки — управляемая настройка целиком: пока она есть в файле, строка DNS в дополнительных настройках закрыта замком, а резолверы файла формируют слой переопределений; пользователь может забрать секцию себе через подтверждение.

Пример полной конфигурации заголовков:

```http
profile-title: My VPN
profile-update-interval: 12
flclashz-view: app.theme:dark
flclashz-widgets: profiles;networkSpeed;networkTakeover;zapret
flclashz-settings: minimize;bootvpn:logon
flclashz-special: clientmode:full
flclashz-zapret: autostart;mode:fullbypass;autofallback;autotune;tunemode:fast;tuneonfail
```
