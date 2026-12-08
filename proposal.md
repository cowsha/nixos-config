# Предложение: переключение оформления через Noctalia

> Статус: предложение для обсуждения. Nix-конфигурация темы не изменена. Реализация любого пункта — только после явного согласия пользователя с его объёмом.

## Краткий вывод

Noctalia может дать одну кнопку для переключения собственной оболочки и приложений, которые реагируют на системную светлую/тёмную схему или имеют шаблон Noctalia. Но гарантировать переключение «всего» нельзя: часть приложений не поддерживает системную схему и требует отдельного шаблона, перезапуска или собственной настройки.

Для ручного переключения предлагается использовать `theme.mode = "dark"` / `"light"`, `shell_mode = "follow"` и `sync_color_scheme = true`. Режим выбирается через Control Center, widget или команду Noctalia. `auto` здесь не подходит как основной режим: он переключает палитру по расписанию рассвета/заката, а не только по нажатию.

## Текущее состояние репозитория

- [modules/features/stylix.nix](./modules/features/stylix.nix) включает Stylix с `autoEnable = true`, только тёмной полярностью и Gruvbox Dark Hard.
- [modules/features/home.nix](./modules/features/home.nix) передаёт Noctalia палитру `Stylix`, но объявляет только `dark`; режим Noctalia зафиксирован как `dark`.
- В том же Home Manager модуле Starship содержит ручные hex-цвета, а Neovim закреплён на `gruvbox-material` и `background=dark`.
- [common.nix](./common.nix) включает `dconf` и GTK/GNOME portal backends; [modules/features/home.nix](./modules/features/home.nix) устанавливает `GTK_USE_PORTAL=1`.
- Noctalia из текущего `flake.lock` закреплён на `9b13e702cbd22a13b3403ae29aa58ee92c2a5ca6`. В этой версии есть built-in шаблоны для GTK 3/4, Kitty, Qt, Umbriel и других приложений.

Следствие: сейчас переключатель режима может изменить состояние Noctalia, но светлой версии текущей пользовательской палитры нет, а цвета Starship и Neovim не следуют за Noctalia автоматически.

## Что реально переключать одной кнопкой

| Область | Возможность | Ограничение |
| --- | --- | --- |
| Noctalia shell | Менять палитру и следовать режиму приложений через `shell_mode = "follow"` | В обеих режимах нужна полноценная палитра |
| GTK / приложения, читающие portal preference | Синхронизировать `org.gnome.desktop.interface color-scheme` | Реакция зависит от приложения; некоторым нужен перезапуск |
| GTK 3/4 | Включить соответствующие built-in templates Noctalia | Следует убрать конфликтующую статическую тему; GTK-приложения иногда нужно перезапустить |
| Umbriel и Kitty | Включить built-in templates, присутствующие в закреплённой версии | Нужно сохранить ровно одного владельца конфигов и корректно подключить сгенерированный файл |
| Qt | Использовать Qt/KColorScheme template | Нужен `qt6ct` или совместимый механизм, настройка `QT_QPA_PLATFORMTHEME`; приложения нужно перезапустить |
| Starship и Neovim | Создать отдельные user templates или другой runtime-интеграционный механизм | Built-in templates для них нет; их текущие конфиги генерирует Home Manager |
| Обои | Выбрать режимозависимые каталоги обоев в Noctalia | Сейчас задан один путь к placeholder-изображению |
| Курсор, иконки, шрифты и остальные приложения | Возможно только при поддержке приложением/отдельном решении | Noctalia mode сам по себе не переключает все ресурсы темы |

### Палитры и выбор GTK4

Нужно добавить корректные варианты `dark` и `light` в палитру Noctalia либо выбрать встроенную палитру с обоими вариантами. Для сохранения текущего вида предпочтительнее подготовить пару Gruvbox Dark Hard / Gruvbox Light Hard и проверить контрастность, включая terminal colors. Простого изменения `mode` недостаточно, если палитра остаётся только тёмной.

Для динамической GTK-темы не следует фиксировать `gtk.gtk4.theme = config.gtk.theme`: это статичный выбор GTK-темы и он может мешать GTK4-приложениям следовать color-scheme. Предпочтительно оставить GTK4 theme unset и позволить выбранному шаблону Noctalia управлять динамическими стилями. Не добавлять `null` вслепую: сначала проверить тип опции Home Manager в закреплённой версии.

Noctalia описывает GTK-шаблоны с `adw-gtk3` и отдельно предупреждает, что принудительная GTK4-тема может блокировать применение схемы. Конкретный пакет и generated CSS нужно проверить на NixOS в VM.

### Владение конфигами

Ключевой риск — одновременная генерация одного файла Stylix/Home Manager и запись в него шаблоном Noctalia. HM часто создаёт ссылки в Nix store, а runtime-шаблону нужны writable пути и возможность изменять/подключать файлы.

Предлагаемое правило: у каждого динамически управляемого приложения один источник runtime-темы — Noctalia. Для соответствующих приложений нужно отключить конфликтующие Stylix targets и не генерировать те же файлы через Home Manager. Остальные части оформления могут остаться под Stylix. Конкретные target options и пути файлов проверять по закреплённым версиям перед реализацией.

Noctalia разделяет декларативную конфигурацию в `~/.config/noctalia/` и GUI overrides в `~/.local/state/noctalia/settings.toml`. Второй файл загружается последним, поэтому действие пользователя в GUI может сохраняться поверх базовых настроек Home Manager. Его следует считать runtime-состоянием Noctalia: не включать в Git, не генерировать поверх него и не удалять при обычном обновлении системы.

## Предлагаемый порядок реализации после согласия

1. **Зафиксировать охват.** Минимальная цель: Noctalia, GTK/приложения через color-scheme, Umbriel и Kitty. Решить отдельно, нужны ли Qt, Starship, Neovim и режимозависимые обои.
2. **Подготовить палитры.** Сохранить текущий тёмный Gruvbox и определить светлый вариант с достаточным контрастом. Проверить, что Noctalia version 2 palette schema принимает оба режима.
3. **Включить ручной переключатель.** Оставить Noctalia UI/IPC источником выбора mode, настроить `shell_mode = "follow"` и `sync_color_scheme = true`. Базовое значение в Nix не должно сбрасывать runtime override пользователя.
4. **Подключить GTK и нужные built-in templates.** Начать с GTK 3/4, Umbriel и Kitty только после проверки всех путей и конфликтов с Stylix/HM. Qt и браузерные/community templates добавлять только при реальной необходимости.
5. **Отдельно решить Starship и Neovim.** В Noctalia есть user templates, но потребуется определить writable output, подключение к Home Manager-конфигурации и способ обновления приложения. Не обещать их переключение до рабочего теста.
6. **Проверить сначала в VM**, затем на ThinkPad. После успешного теста обновить описание фактической конфигурации в README/AGENTS.

## Проверки и критерии готовности

- Убедиться, что `noctalia config validate` проходит и в **dark**, и в **light** режимах.
- В каждом режиме проверить Noctalia shell, Umbriel, Kitty, GTK 3/4 приложения и эффективное значение `org.gnome.desktop.interface color-scheme`.
- Проверить приложения после перезапуска, затем повторить переключение после перезапуска Noctalia и после Home Manager/NixOS activation.
- Проверить, что шаблоны не перезаписывают конфиги, которыми владеет Home Manager, а обновление системы не отменяет выбор, сохранённый в Noctalia UI.
- Для заявленных, но не поддерживаемых приложений явно зафиксировать, что они вне охвата, а не считать их автоматически тематизированными.
- Выполнить `nix flake check`, `nixos-rebuild build-vm --flake .#vm` и `git diff --check`.

## Практики из рассмотренных репозиториев

- **Один владелец темы на приложение.** Идея из конфигурации [khaneliman/khanelinix](https://github.com/khaneliman/khanelinix): отключать Stylix target там, где тема приложения задаётся отдельно. Это особенно важно для runtime-шаблонов Noctalia.
- **Палитра как данные.** В [librephoenix/nixos-config](https://github.com/librephoenix/nixos-config/tree/main/modules/themes) тема задаётся данными Base16 вместе с polarity и wallpaper. Полезно как каталог и формат метаданных, но выбранное там значение подключено к Stylix декларативно; это не замена runtime-переключателю Noctalia.
- **Проверки и форматирование.** Из [truelecter/infra](https://github.com/truelecter/infra) разумно заимствовать только лёгкую практику автоматического форматирования и проверки `flake check`. Переносить его инфраструктурный framework для этого репозитория не нужно.
- **Runtime state отдельно от декларативных файлов.** [oddlama/nix-config](https://github.com/oddlama/nix-config) подтверждает важность сохранения UI overrides Noctalia в `.local/state`; более подробное правило и приоритет источников сверены с документацией закреплённой версии.
- Текущее разделение `hosts/` и `modules/features/` уже соответствует полезным примерам multi-host конфигураций. Flake framework или новые уровни host registry сейчас не дают достаточной выгоды.

## Краткий обзор запрошенных репозиториев

| Репозиторий | Комментарий |
| --- | --- |
| [hercules-ci/flake-parts](https://github.com/hercules-ci/flake-parts) | Хорошая модульная организация flake, но для двух конфигураций добавит слой без существенной выгоды. |
| [MatthewCroughan/nixcfg](https://github.com/MatthewCroughan/nixcfg/tree/master) | Полезен как пример разделения hosts/profiles/mixins и age-секретов; масштаб и число сервисов существенно больше. |
| [hlissner/dotfiles](https://github.com/hlissner/dotfiles) | Большая экспериментальная личная конфигурация, не готовая основа для небольшого NixOS flake. |
| [divnix/digga](https://github.com/divnix/digga) | README предупреждает, что проект не поддерживается и не рекомендуется; не использовать. |
| [divnix/hive](https://github.com/divnix/hive) | Интересен как multi-host deployment framework, но избыточен для ThinkPad и одной VM. |
| [divnix/std](https://github.com/divnix/std) | Framework для командных/DevOps flake-проектов; не соответствует персональной desktop-конфигурации. |
| [rasendubi/dotfiles](https://github.com/rasendubi/dotfiles) | Literate Org-конфигурация для нескольких ОС и хостов; полезна автору, но не нужна текущему проекту. |
| [Misterio77/nix-starter-configs](https://github.com/Misterio77/nix-starter-configs/tree/main) | Хорошие простые шаблоны для обучения; существующая структура проекта уже решает те же задачи. |
| [Sly-Harvey/NixOS](https://github.com/Sly-Harvey/NixOS) | Персональная конфигурация с host/install scripts; специфична для собственного desktop setup. |
| [wimpysworld/nix-config](https://github.com/wimpysworld/nix-config) | Интересны host registry и self-gating modules, но эта сложность оправдана большим числом машин, не двумя профилями. |
| [raexera/yuki](https://github.com/raexera/yuki) | Компактнее крупных конфигураций, но завязан на Hyprland/Kitty и не предлагает нужного здесь преимущества над текущей структурой. |
| [khaneliman/khanelinix](https://github.com/khaneliman/khanelinix) | Большая multi-platform конфигурация; полезен принцип отключения Stylix targets для приложений с отдельным theme owner. |
| [yunfachi/denix](https://github.com/yunfachi/denix) | Масштабируемый meta-framework для NixOS/HM/nix-darwin; сейчас добавит лишнюю абстракцию. |
| [oddlama/nix-config](https://github.com/oddlama/nix-config) | Масштабный homelab; полезно наблюдение о приоритете Noctalia UI state, остальная архитектура не нужна. |
| [Andrey0189/nixos-config-reborn](https://github.com/Andrey0189/nixos-config-reborn) | Персональный desktop/host template; мало практик сверх уже имеющегося host-разделения. |
| [librephoenix/nixos-config](https://github.com/librephoenix/nixos-config) | Хороший каталог Base16-палитр и метаданных обоев; theme selector управляет декларативным Stylix, а не Noctalia runtime mode. |
| [truelecter/infra](https://github.com/truelecter/infra) | Полезны `treefmt` и автоматизированные проверки; весь flake-parts DevOps framework избыточен. |
| [hutzdog/dotfiles](https://man.sr.ht/~hutzdog/dotfiles/) | Literate Org/Nix подход; примеры опираются на старую версию NixOS и не подходят как современная основа. |

## Источники

- [Noctalia theme mode и color-scheme](https://github.com/noctalia-dev/noctalia/blob/9b13e702cbd22a13b3403ae29aa58ee92c2a5ca6/docs/user/theming/index.mdx)
- [Noctalia app theming и шаблоны](https://github.com/noctalia-dev/noctalia/blob/9b13e702cbd22a13b3403ae29aa58ee92c2a5ca6/docs/user/theming/app-theming.mdx)
- [Noctalia GTK/Qt guide](https://github.com/noctalia-dev/noctalia/blob/9b13e702cbd22a13b3403ae29aa58ee92c2a5ca6/docs/user/templates/official/gtk-qt.mdx)
- [Noctalia config precedence и UI overrides](https://github.com/noctalia-dev/noctalia/blob/9b13e702cbd22a13b3403ae29aa58ee92c2a5ca6/docs/user/configuration/index.mdx)
- [Каталог built-in templates в закреплённой версии](https://github.com/noctalia-dev/noctalia/blob/9b13e702cbd22a13b3403ae29aa58ee92c2a5ca6/assets/templates/builtin.toml)

## Предложение: интерактивное управление конфигурацией NixOS

> Статус: предложение, скрипт не реализован. Реализация потребует отдельного явного согласия.

Предлагается добавить декларативную команду, например `nixos-config-menu`, собранную как Home Manager package через `pkgs.writeShellApplication`. Сам скрипт и его команды будут частью Nix-конфигурации; установленную программу нельзя будет случайно «поправить» в обход flake. Рабочий каталог конфигурации — `~/nixos-config`, тот же путь, который используют Fish aliases.

### Меню и подтверждение

Меню использует уже установленный `fzf`: стрелки перемещают выбор, `Enter` выбирает пункт, `Esc` отменяет действие. После выбора скрипт печатает понятное описание, целевой профиль и точную команду, затем запрашивает подтверждение `y/N`. Отмена или закрытие меню ничего не меняет.

| Пункт меню | Команда/действие | Что делает |
| --- | --- | --- |
| Применить профиль VM | `sudo nixos-rebuild switch --flake ~/nixos-config#vm` | Собирает системную конфигурацию `vm` и сразу переключает текущую систему на неё. |
| Применить профиль ThinkPad | `sudo nixos-rebuild switch --flake ~/nixos-config#thinkpad` | Собирает и активирует профиль `thinkpad`; перед подтверждением явно показывает, что профиль должен соответствовать этой машине. |
| Применить Home Manager | `nix run home-manager -- switch --flake ~/nixos-config#cowsha` | Активирует standalone Home Manager-конфигурацию пользователя. Это отдельное действие, не замена NixOS rebuild для интегрированного Home Manager. |
| Получить изменения | `git pull --ff-only` из каталога flake | Получает обновления текущей ветки только если Git может применить их fast-forward; не делает merge и не перезаписывает незакоммиченные файлы. До выполнения проверяет чистое рабочее дерево и настроенный upstream. |
| Отправить изменения | `git push` для текущей ветки | Отправляет уже созданные локальные коммиты в upstream. До подтверждения показывает ветку и список отправляемых коммитов; не делает `git add`, commit или force-push. Если рабочее дерево грязное либо upstream не настроен, останавливается и объясняет, что нужно сделать вручную. |

Перед Pull/Push скрипт показывает текущую ветку и `git status`; Push дополнительно показывает исходящие коммиты. Любая Git-ошибка завершается видимым сообщением, а не имитацией успеха. Для коммита пользователь сначала вручную проверяет diff и создаёт коммит обычными Git-командами.

### Возможные дополнения

- Показать `git diff --stat` и интерактивно открыть полный diff перед Pull/Push.
- Выполнить `nixos-rebuild build` без активации как безопасную предварительную сборку.
- Показать список NixOS generations и предложить rollback с отдельным подтверждением.
- Добавить `nix flake update` отдельным пунктом с просмотром diff `flake.lock`; не объединять его с обычным Pull.
- Автоматически определять hostname и предлагать соответствующий профиль по умолчанию, но всегда оставлять явный выбор и подтверждение.

## Предложение: обработка GitHub API limits и токена Nix

> Статус: исследование и варианты, токен не создавался и конфигурация доступа не менялась.

### Насколько вероятен лимит

С GitHub REST API можно столкнуться при использовании удалённых `github:` flake references, например `nix run github:...`, особенно на общей IP Codespaces/CI или при частых запросах без авторизации. GitHub документирует базовый лимит для неавторизованных REST-запросов как **60 запросов в час на исходный IP**; для авторизованных пользовательских запросов — обычно **5000 в час**. Дополнительно действуют вторичные лимиты, поэтому PAT не является гарантией от любого throttling.

Обычный `git pull` из уже клонированного публичного репозитория не требует REST API для получения коммитов и не должен лечиться PAT от REST API rate limit. Локальный flake `~/nixos-config` также убирает удалённый GitHub reference для самого репозитория. Однако закреплённые `flake.lock` inputs всё ещё могут потребовать загрузки исходников с GitHub при первом построении или обновлении; полный обход всех GitHub endpoints этим не гарантируется. Если ошибка возникает снова, сначала зафиксировать, какая команда и какой endpoint её выдали.

### Рекомендуемый порядок

1. **Не добавлять токен заранее.** Для текущего публичного репозитория предпочтительны `git clone`/`git pull` и локальный flake-путь, а не `nix run github:...` при каждом действии. После разового 403 можно подождать сброса лимита и проверить `flake.lock`, вместо хранения долгоживущего credential.
2. **Если 403 повторяются**, создать отдельный GitHub fine-grained PAT с минимальными разрешениями и сроком действия. Для private repository нужен только read-only доступ к содержимому нужного репозитория; для получения публичных данных не выдавать write/admin scopes. Проверить, что PAT действительно устраняет нужную ошибку, до включения его на всех хостах.
3. **Для одного пользователя** Nix документирует `access-tokens = github.com=TOKEN` в `~/.config/nix/nix.conf`. Если использовать этот путь, файл должен быть исключён из Git и доступен только владельцу (`0600`). Команда через `sudo` может работать с конфигурацией root, а не обычного пользователя; проверить фактический Nix client context.
4. **Если токен нужен системному NixOS/Nix daemon**, отдельно спроектировать интеграцию Agenix: расшифровывать конфигурационный файл токена в `/run/agenix` с ограниченными правами и подключать его через Nix `!include`. Проверить порядок доступности секрета для Nix daemon и root/client-команд. Не помещать само значение токена в `nix.settings.access-tokens`, `flake.nix`, `flake.lock` или другие выражения, результат которых попадёт в Nix store.

GitHub token — не обычная настройка темы или пользователя: это credential с лимитами и сроком жизни. Если понадобится Agenix-вариант, сначала определить, кому он нужен (пользовательский Nix CLI, root-команда `nixos-rebuild` или daemon), затем выбрать отдельный read-only token, recipient для конкретной машины, права/владельца файла и процедуру ротации. Не пересылать открытый токен и не проверять его выводом в журнал.

Источники: [GitHub REST API rate limits](https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api), [Nix `access-tokens` setting](https://nix.dev/manual/nix/stable/command-ref/conf-file.html#conf-access-tokens), [XDG Base Directory Specification](https://specifications.freedesktop.org/basedir/latest/).
