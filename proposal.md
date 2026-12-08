# Предложение: переключение оформления через Noctalia

> Статус: базовая runtime-интеграция настроена в конфигурации по согласованному охвату; Nix evaluation запрещён в Codespaces, поэтому требуется сборка и визуальная проверка на целевой VM.

## Краткий вывод

Noctalia переключает собственную оболочку и подключённые приложения без rebuild. В качестве базы выбрана встроенная Gruvbox-палитра Noctalia с dark/light вариантами; её можно менять через UI. Одной кнопкой нельзя перекрасить абсолютно все приложения: часть остаётся под статичной темой Stylix или собственными настройками.

Для ручного переключения используются `theme.mode = "dark"` / `"light"`, `shell_mode = "follow"` и `sync_color_scheme = true`. Режим выбирается через Control Center, widget или команду Noctalia. `auto` здесь не подходит как основной режим: он переключает палитру по расписанию рассвета/заката, а не только по нажатию.

## Текущее состояние репозитория

- [modules/features/stylix.nix](./modules/features/stylix.nix) включает Stylix с `autoEnable = true`, тёмной полярностью и Gruvbox Dark Hard; GTK, Kitty, Noctalia, Starship, Neovim, Qt, Fish, bat, btop и fzf targets выключены.
- [modules/features/home.nix](./modules/features/home.nix) задаёт Noctalia `source = "builtin"`, `builtin = "Gruvbox"`, `shell_mode = "follow"`, синхронизацию color-scheme и built-in шаблоны GTK 3/4, Qt, Kitty, Umbriel и btop.
- Kitty и Umbriel конфиги продолжают генерироваться Home Manager; Noctalia-файлы подключены декларативными include. GTK4 больше не закреплён за темой Stylix. Starship использует обычные ANSI-цвета Kitty, а Neovim остаётся на `gruvbox-material`.
- [common.nix](./common.nix) включает `adw-gtk3`, требуемую Noctalia GTK templates, а также `dconf` и GTK/GNOME portal backends; [modules/features/noctalia.nix](./modules/features/noctalia.nix) включает Qt integration, `qt6ct` и `QT_QPA_PLATFORMTHEME=qt6ct`; [modules/features/home.nix](./modules/features/home.nix) устанавливает `GTK_USE_PORTAL=1`.
- Noctalia в `flake.lock` закреплён на `e0a4374110154eda3c0d012f70a4e375f0f33a27`; в этой версии присутствуют built-in шаблоны GTK 3/4, Kitty, Qt, Umbriel и других приложений.

GUI overrides Noctalia хранятся в `~/.local/state/noctalia/settings.toml` и перекрывают значения по умолчанию из Home Manager; пользовательский выбор режима не должен сбрасываться обычной активацией. Конфигурация ещё не проверена сборкой и сменой палитры в запущенной VM.

## Что реально переключать одной кнопкой

| Область | Возможность | Ограничение |
| --- | --- | --- |
| Noctalia shell | Менять палитру и следовать режиму приложений через `shell_mode = "follow"` | В обеих режимах нужна полноценная палитра |
| GTK / приложения, читающие portal preference | Синхронизировать `org.gnome.desktop.interface color-scheme` | Реакция зависит от приложения; некоторым нужен перезапуск |
| GTK 3/4 | Включить соответствующие built-in templates Noctalia | Следует убрать конфликтующую статическую тему; GTK-приложения иногда нужно перезапустить |
| Umbriel и Kitty | Включить built-in templates, присутствующие в закреплённой версии | Нужно сохранить ровно одного владельца конфигов и корректно подключить сгенерированный файл |
| Qt6 | Qt6ct + Noctalia `qt` template | Один раз выбрать `noctalia` в qt6ct → Appearance → Color scheme; Qt-приложения нужно перезапустить после смены палитры. Qt5 сейчас не настроен; KDE-приложения требуют отдельной интеграции |
| btop на ThinkPad | Noctalia built-in template | Требует перезапуска, если уже запущен |
| Starship | Следует за Kitty через стандартные ANSI-цвета | Не имеет собственного built-in template; вне Kitty палитра зависит от используемого терминала |
| bat и fzf | Используют ANSI-цвета текущего терминала | Это непрямое наследование палитры; отдельного built-in template нет |
| Neovim | Остаётся на `gruvbox-material` | Built-in template нет; для runtime-переключения потребуется отдельный механизм |
| Обои | Выбрать режимозависимые каталоги обоев в Noctalia | Сейчас задан один путь к placeholder-изображению |
| Курсор, иконки и шрифты | Остаются за Stylix/Home Manager | Noctalia mode не переключает эти ресурсы |
| TTY2 / kernel console | Остаётся на Base16 Gruvbox Dark Hard от Stylix | Noctalia работает только в графической сессии |

### Палитры и выбор GTK4

Выбрана встроенная палитра Noctalia Gruvbox, так как она предоставляет dark и light варианты. Это близкая, но не точная копия Stylix Gruvbox Dark Hard. Qt6 получает палитру Noctalia через свой template; базовая палитра Stylix остаётся статичной для kernel console (TTY). `mode` переключается в Noctalia UI; `shell_mode = "follow"` синхронно меняет shell, а `sync_color_scheme = true` сообщает системную схему приложениям, которые её читают.

Динамическую GTK-тему применяет встроенный Noctalia hook: он переключает `adw-gtk3` / `adw-gtk3-dark`, записывает CSS и обновляет color-scheme. GTK Stylix target выключен, а `gtk.gtk4.theme` не фиксируется Home Manager.

Noctalia Kitty template записывает `~/.config/kitty/themes/noctalia.conf`; Home Manager config заранее включает `themes/noctalia.conf`, поэтому Noctalia не должен пытаться переписать Nix-store symlink. Для Umbriel `include.optional.files = [ "noctalia.toml" ]` задан в конфиге Home Manager и совпадает с форматом, который распознаёт Noctalia hook.

### Владение конфигами

Ключевой риск — одновременная генерация одного файла Stylix/Home Manager и запись в него шаблоном Noctalia. HM часто создаёт ссылки в Nix store, а runtime-шаблону нужны writable пути и возможность изменять/подключать файлы.

Правило: у каждого динамически управляемого приложения один источник runtime-темы — Noctalia. Для GTK, Kitty, Noctalia, Qt, Fish, bat, btop, fzf, Starship и Neovim отключены конфликтующие Stylix targets. Qt6 получает Noctalia palette через qt6ct; приложения могут требовать перезапуска. Шрифты и курсор остаются у Stylix, набор GTK-значков задаёт Home Manager, Neovim пока использует статическую `gruvbox-material`. Перед добавлением новых шаблонов проверять pinned версии и не генерировать один конфиг одновременно через Stylix, Home Manager и Noctalia.

Noctalia разделяет декларативную конфигурацию в `~/.config/noctalia/` и GUI overrides в `~/.local/state/noctalia/settings.toml`. Второй файл загружается последним, поэтому действие пользователя в GUI может сохраняться поверх базовых настроек Home Manager. Его следует считать runtime-состоянием Noctalia: не включать в Git, не генерировать поверх него и не удалять при обычном обновлении системы.

## Дальнейшая проверка и завершение

1. **Проверить в VMware VM:** сборку, вход, GTK 3/4, Kitty, Umbriel, переключение dark/light и сохранение GUI override после повторного применения конфигурации.
2. Проверить Starship в Kitty после переключения палитры; TTY2 намеренно не входит в эту проверку.
3. Убедиться, что Qt6ct получает палитру Noctalia в обоих режимах после перезапуска Qt-приложений; отдельно проверить Neovim, который пока остаётся на статической `gruvbox-material`.
4. После успешной VM-проверки повторить на ThinkPad и синхронизировать этот документ с фактическим поведением.

## Проверки и критерии готовности

- Убедиться, что `noctalia config validate` проходит и в **dark**, и в **light** режимах.
- В каждом режиме проверить Noctalia shell, Umbriel, Kitty, GTK 3/4 приложения и эффективное значение `org.gnome.desktop.interface color-scheme`.
- Проверить приложения после перезапуска, затем повторить переключение после перезапуска Noctalia и после Home Manager/NixOS activation.
- Проверить, что шаблоны не перезаписывают конфиги, которыми владеет Home Manager, а обновление системы не отменяет выбор, сохранённый в Noctalia UI.
- Для заявленных, но не поддерживаемых приложений явно зафиксировать, что они вне охвата, а не считать их автоматически тематизированными.
- На целевой машине выполнить `nix flake check`, `nixos-rebuild build-vm --flake .#vm` и `git diff --check`. В Codespaces Nix evaluation/build запрещены; там допустима только статическая проверка diff.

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

- [Noctalia theme mode и color-scheme](https://github.com/noctalia-dev/noctalia/blob/e0a4374110154eda3c0d012f70a4e375f0f33a27/docs/user/theming/index.mdx)
- [Noctalia app theming и шаблоны](https://github.com/noctalia-dev/noctalia/blob/e0a4374110154eda3c0d012f70a4e375f0f33a27/docs/user/theming/app-theming.mdx)
- [Noctalia GTK/Qt guide](https://github.com/noctalia-dev/noctalia/blob/e0a4374110154eda3c0d012f70a4e375f0f33a27/docs/user/templates/official/gtk-qt.mdx)
- [Noctalia config precedence и UI overrides](https://github.com/noctalia-dev/noctalia/blob/e0a4374110154eda3c0d012f70a4e375f0f33a27/docs/user/configuration/index.mdx)
- [Каталог built-in templates в закреплённой версии](https://github.com/noctalia-dev/noctalia/blob/e0a4374110154eda3c0d012f70a4e375f0f33a27/assets/templates/builtin.toml)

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
