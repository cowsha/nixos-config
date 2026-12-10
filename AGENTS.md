# AGENTS.md

## Temporary note from human
Мы отказываемся от stylix в пользу полного котроля через noctalia. 
Все упоминания stylix были убраны из flake.nix и home.nix
modules/features/terminal-sequences.nix был создан для обновления tty тем через noctalia
home manager upgrade to 26.11

Архитектурная карта и рабочие правила для разработчиков и AI-агентов. Документация описывает фактическое состояние файлов, включая известные ограничения; она не заменяет проверку Nix-модулей.

## Назначение

Flake поддерживает два профиля NixOS на `x86_64-linux`: ThinkPad E495 с AMD Ryzen и отдельный `vm` профиль для гостевой системы/тестирования. Общее находится в корневом `common.nix`, специфичное для хоста — в `hosts/`, а подключаемые функции — в `modules/features/`.

## Карта репозитория

- `.devcontainer/devcontainer.json` — Codespaces image, Nix и desktop-lite features, порт и расширения VS Code. Nix-feature объявлен, но его наличие в окружении нужно проверять командой `nix --version`.
- `.gitignore` — пользовательские runtime-конфиги, swap-файлы и `secrets/*.yaml`; последнее правило осталось от SOPS и не игнорирует зашифрованные `.age` файлы.
- `README.md` — установка, обслуживание, пароль, тема, откат и troubleshooting для пользователей.
- `AGENTS.md` — эта карта, ограничения, правила изменения архитектуры и проверки.
- `proposal.md` — статус runtime-переключения тем Noctalia, его проверок и ограничений; отдельные расширения сверх описанного охвата требуют согласия пользователя.
- `assets/wallpaper.png` — исходное изображение для Stylix и Noctalia. Текущий файл очень маленький placeholder, не полноценные обои.
- `secrets/.gitkeep` — сохраняет пустую папку секретов в Git. Реальных секретов сейчас нет.
- `flake.nix` — Flake inputs, публичные `nixosModules`, две `nixosConfigurations`, общая переменная `user = "cowsha"` и Home Manager конфигурация.
- `flake.lock` — закреплённые версии Flake inputs; содержит Agenix и синхронизирован с текущими inputs в `flake.nix`.
- `common.nix` — Agenix module import, загрузчик, сеть, локаль, PipeWire, Fish, Thunar с File Roller, плагинами, обработчиками миниатюр и GTK-темой `adw-gtk3`, порталы, Nix GC, учётная запись, Podman, DBus, GVFS, UDisks2, zram, TRIM, Btrfs scrub, greetd и системное состояние `24.11`.
- `hosts/thinkpad/default.nix` — redistributable firmware, AMD microcode, TLP (с отключённым power-profiles-daemon) и `GSK_RENDERER`.
- `hosts/thinkpad/disko.nix` — GPT-разметка `/dev/nvme0n1`: EFI 512 МБ и Btrfs root с `@`, `@home`, `@nix`.
- `hosts/thinkpad/hardware.nix` — модуль ядра `kvm-amd`.
- `hosts/vm/default.nix` — VMware guest support (устанавливает Open VM Tools), VMware video driver, SSH, порт 22 и программный Mesa renderer, заданный для проверки без VMware 3D acceleration.
- `hosts/vm/disko.nix` — GPT-разметка `/dev/sda`: EFI 256 МБ и Btrfs root с `@`, `@home`, `@nix`.
- `hosts/vm/hardware.nix` — redistributable firmware.
- `modules/features/desktop-apps.nix` — дополнительные ThinkPad-приложения; подключается только к `thinkpad`.
- `modules/features/home.nix` — общий Home Manager: Umbriel, Noctalia с запуском через Umbriel autostart, runtime-палитра Gruvbox и шаблоны GTK/Qt/Kitty/Umbriel/btop, Kitty с JetBrainsMono Nerd Font, Fish/plugins, Starship с ANSI-цветами, Neovim, bat, eza, fzf, zoxide и aliases.
- `modules/features/noctalia.nix` — Noctalia NixOS-модуль, recommended services и Qt6 `qt6ct` integration для runtime-шаблона.
- `modules/features/stylix.nix` — Stylix NixOS-модуль, общий Stylix Home Manager module и базовая Gruvbox Dark Hard палитра, шрифты, курсор и wallpaper; GTK, Kitty, Noctalia, Starship, Neovim, Qt, Fish, bat, btop и fzf targets выключены во избежание конфликтов.
- `modules/features/umbriel.nix` — Umbriel NixOS-модуль и его системное включение.

## Как связаны Flake и модули

`flake.nix` объявляет inputs для nixpkgs unstable, Disko, Agenix, Home Manager, Stylix, nixos-hardware, Umbriel и Noctalia. Disko и Home Manager следуют за корневым `nixpkgs`. Cachix substituters и их публичные ключи указаны в `nixConfig` для Umbriel и Noctalia.

Атрибут `nixosModules` присваивает локальным файлам понятные имена. В `nixosConfigurations.vm` подключаются common, Umbriel, Noctalia, VM Disko/hardware, system Stylix, Home Manager и `hosts/vm/default.nix`. В `thinkpad` подключены аналогичные общие модули, ThinkPad Disko/hardware, nixos-hardware профиль E495 и `desktop-apps`. Оба хоста передают `inputs` и `user` через `specialArgs`, а Home Manager получает `username` и `inputs` через `extraSpecialArgs`.

`modules/features/home.nix` является Home Manager-модулем, который импортируется внутрь `home-manager.users.${user}`; не подключать его как обычный system module. NixOS-модуль Stylix автоматически импортирует Home Manager-модуль через `stylix.homeManagerIntegration.autoImport`; не добавлять тот же Stylix-модуль вручную в `home-manager.sharedModules`. `config.lib.stylix.colors` доступен в Home Manager, но текущая палитра Noctalia выбрана встроенной Gruvbox, а не генерируется из Stylix.

`homeConfigurations.${user}` в `flake.nix` — отдельная конфигурация для standalone Home Manager. Она не является ни `thinkpad`, ни `vm` и не применяет системные настройки NixOS.

## Архитектурные решения

**Umbriel + Noctalia.** Umbriel — единственный compositor; Noctalia предоставляет desktop shell, панель, уведомления и launcher. NixOS-модули включены через `umbriel.nix` и `noctalia.nix`, пользовательские параметры находятся в `home.nix`. В Umbriel настроен `general.autostart = [ "noctalia" ]`; этот autostart — единственный способ запуска Noctalia. `Mod` не переопределён; binds используют стандартный модификатор Umbriel. Не включать одновременно Noctalia systemd service: в текущей связке Umbriel/Noctalia его ordering с `umbriel-session.target` и `graphical-session.target` создаёт systemd ordering cycle. Umbriel запускает autostart-команды после публикации окружения сессии.

**Stylix и runtime-темы.** Общая Base16 Gruvbox Dark Hard, шрифт и курсор объявлены в `stylix.nix`; Base16 остаётся активной для kernel console (TTY), которой Noctalia не управляет. Noctalia использует собственную встроенную палитру Gruvbox с dark/light вариантами; GUI overrides в `~/.local/state/noctalia/settings.toml` могут перекрывать базовые значения и не сбрасываются обычной активацией HM. Отключены конфликтующие Stylix targets для GTK, Kitty, Noctalia, Starship, Neovim, Qt, Fish, bat, btop и fzf. Noctalia templates управляют GTK 3/4, Qt, Kitty, Umbriel и btop; соответствующие generated files должны быть writable, а Kitty/Umbriel подключают их через include, не отдавая Noctalia редактировать symlink из Nix store. GTK-шаблонам нужен `adw-gtk3`; Qt6 использует `qt6ct`, `QT_QPA_PLATFORMTHEME=qt6ct` и однократный выбор схемы `noctalia` в qt6ct. Noctalia обновляет палитры в runtime, но приложения могут требовать перезапуска. Stylix остаётся владельцем установки шрифтов и курсора; значки GTK задаёт Home Manager (`gruvbox-plus-icons`), а Neovim использует статическую `gruvbox-material`. Starship, bat и fzf читают ANSI-палитру Kitty; не предполагать, что все приложения автоматически используют единый набор цветов.

**PipeWire JACK.** Не включать `services.pipewire.jack.enable`: он добавляет глобальный `LD_LIBRARY_PATH` и помечен deprecated. JACK-совместимость доступна через `pkgs.pipewire.jack`, который предоставляет `pw-jack`; запускай через него только приложения, которым нужен JACK.

**Fish aliases и каталог flake.** Fish aliases используют `~/nixos-config` как корень flake:

- `nix-build-vm` → `sudo nixos-rebuild switch --flake ~/nixos-config#vm`.
- `nix-build-tp` → `sudo nixos-rebuild switch --flake ~/nixos-config#thinkpad`.
- `nix-switch-home` → `nix run home-manager -- switch --flake ~/nixos-config#cowsha`.

Первые два применяют одноимённый NixOS-профиль; третий активирует standalone Home Manager-конфигурацию. При изменении этого пути синхронно обновить aliases и README, включая команды миграции существующего clone.

**Без LUKS.** Шифрование диска не включено: приоритетом были простая установка и восстановление, а также отсутствие дополнительной сложности. Это осознанное снижение защиты данных при физическом доступе к диску; если профиль шифрования появится, он должен быть отдельным и явно описанным.

**zram и Btrfs.** Оба установленных хоста включают zram, TRIM и Btrfs scrub. Btrfs использует `compress=zstd:3` и `noatime`; отдельного swapfile subvolume нет. Это настройки ресурса/накопителя, а не замена резервным копиям.

**Podman.** Включён `virtualisation.podman.enable`; пользователь добавлен в группу `podman`. Docker daemon и группа `docker` не настраиваются.

**Thunar.** Thunar и File Roller с archive, volume и VCS-плагинами включены в обоих профилях из `common.nix`. Там же стоят `ffmpegthumbnailer`, `poppler` и `libgsf` для видео-, PDF- и некоторых документных миниатюр через Tumbler; они дополняют файловый менеджер, но не обязательны для его запуска. GVFS, UDisks2 и Tumbler включены для интеграции с корзиной, съёмными носителями и миниатюрами.

**Документирование пакетов.** При добавлении, удалении или переносе явного пакета, Home Manager-программы или плагина обновлять каталог пакетов в README в том же изменении: описывать назначение, область установки (оба профиля/ThinkPad/Home Manager), способ использования и связанные сервисы/инструменты. Указывать транзитивные зависимости только если подтверждено, кто их устанавливает.

**Immutable users.** `users.mutableUsers = false` делает декларативную NixOS-конфигурацию источником истины для паролей и пользователей. `common.nix` задаёт открытый временный `initialPassword = "changeme"` для всех профилей, чтобы разрешить первый вход. При следующей активации он также заменит пароль существующей установки. Это публичный пароль только для установки и локальной проверки; заменить его через Agenix до постоянного или сетевого использования. При подключении `hashedPasswordFile` удалить `initialPassword`; `passwd` не является постоянной сменой пароля.

**Старый desktop stack.** Niri, ironbar, fuzzel, mako, swaybg и swaylock ранее использовались/обсуждались, но в текущих подключённых модулях отсутствуют. Это историческая справка, не рекомендация к изменению архитектуры.

## greetd и диагностика сессии

`common.nix` включает `services.greetd` и запускает `${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd 'start-umbriel'` от системного пользователя `greeter`. `tuigreet` запрашивает логин и пароль, затем штатный launcher запускает Umbriel от вошедшего пользователя и настраивает окружение сессии; это интерактивный вход, не auto-login. Не запускать compositor через несуществующий аргумент `umbriel --cmd`. Все профили получают временный пароль `changeme` из `common.nix`; после установки его нужно заменить через Agenix.

Если меняется greetd-команда или frontend, сохраните интерактивную аутентификацию и передачу управления Umbriel после входа. На новых хостах заменяйте общий временный пароль на индивидуальный секрет Agenix.

Диагностика: перейти на TTY через `Ctrl`+`Alt`+`F2`, проверить `systemctl status greetd` и `sudo journalctl -b -u greetd.service`; журналы запуска Umbriel смотреть через `journalctl --user -b -u umbriel.service`. Noctalia запускается как Umbriel autostart, отдельный `noctalia.service` в этой конфигурации не ожидается. Проверять фактический process user и environment, а не предполагать, что процесс greeter принадлежит `cowsha`.

## Пользователи, пароль и Agenix

Agenix подключён через `inputs.agenix.nixosModules.default` в `common.nix`. `age.secrets` сейчас пуст; заготовка закомментирована, поэтому сборка не зависит от отсутствующих файлов. `secrets.nix`, `.age` файлы и identity keys в репозитории отсутствуют. В `.gitignore` исключены `secrets/*.yaml`, но `.age` намеренно может быть tracked.

Нельзя коммитить открытые пароли, password hashes, приватные age/SSH keys, расшифрованные секреты, token-файлы и содержимое runtime-конфигов, если они содержат credentials. Единственное исключение — общий открытый `initialPassword = "changeme"` в `common.nix` для первичной установки всех профилей. Он делает все устройства уязвимыми до замены через Agenix; не использовать его в недоверенной сети или с реальными данными. Публичный age recipient допустим; приватный identity key — нет. Секреты, однажды попавшие в публичную историю, нужно считать раскрытыми и ротировать, даже если коммит переписан.

Первый секрет (пример — хэш пароля, а не пароль в открытом виде):

1. Получить/создать age identity вне репозитория и сохранить приватный ключ в защищённом месте. Добавить публичный recipient в новый `secrets.nix` по формату Agenix; включать только машины/администраторов, которым действительно нужно расшифрование.
2. Создать plaintext с хэшем пароля через `mkpasswd -m yescrypt`. Зашифровать файл из корня репозитория командой `nix run github:ryantm/agenix -- -e secrets/user_password.age`. Не выводить plaintext в shell history и не добавлять его в Git.
3. В `common.nix` объявить `age.secrets.user_password.file = ./secrets/user_password.age` и `neededForUsers = true`; настроить `users.users.${user}.hashedPasswordFile = config.age.secrets.user_password.path`. Для ссылки на `config` добавить аргумент `config` к функции модуля. Эта конфигурация сейчас отсутствует и не должна описываться как уже рабочая.
4. Убедиться, что целевой хост имеет приватную identity, соответствующую recipient, до активации секрета. Agenix не создаёт identity автоматически и не хранит приватный ключ.
5. Проверить новую конфигурацию `nix flake check`, применить её и проверить наличие/владельца расшифрованного файла в `/run/agenix` без чтения содержимого в логи.

Для настройки пароля пользователя используется `hashedPasswordFile = config.age.secrets.user_password.path;`. Файл `secrets/user_password.age` создается вручную с помощью `agenix -e` и содержит хеш пароля, сгенерированный `mkpasswd -m yescrypt`. Путь в NixOS-модуле — `./secrets/user_password.age`, относительно корня репозитория; для identity, сгенерированного в `/etc/age/identity.key`, также укажите `age.identityPaths = [ "/etc/age/identity.key" ];`.

`users.mutableUsers = false` означает, что после настройки пароля его нельзя будет изменить командой `passwd`; для смены пароля потребуется заново сгенерировать хеш и перешифровать файл. Публичные recipients можно коммитить, но приватные identity и открытые хэши — нельзя.

### Траблшутинг

Если после установки не удаётся войти, проверьте, что файл `secrets/user_password.age` существует и правильно зашифрован, а в `common.nix` корректно указан путь к нему. Также убедитесь, что приватная identity целевой системы соответствует recipient и перечислена в `age.identityPaths`.

## Карта хостов и известные ограничения

**ThinkPad.** `hosts/thinkpad/disko.nix` фиксирует `/dev/nvme0n1`, EFI 512 МБ и Btrfs subvolumes `@`, `@home`, `@nix`; `extraArgs = [ "-f" ]` делает Disko разрушительным для выбранного диска. `default.nix` включает AMD microcode, firmware и TLP, отключая конфликтующий power-profiles-daemon; `hardware.nix` добавляет `kvm-amd`. `desktop-apps.nix` подключён только здесь.

**VM.** `hosts/vm/disko.nix` фиксирует `/dev/sda`, EFI 256 МБ и аналогичные Btrfs subvolumes. `default.nix` включает `virtualisation.vmware.guest.enable` (официальная настройка устанавливает Open VM Tools) и VMware video driver; профиль предназначен только для запуска в VMware. При изменении настроек проверяй сборку NixOS-конфигурации и установку именно в VMware.

В VM SSH включён на TCP/22, `PermitRootLogin = "yes"` и `PasswordAuthentication = true`. В сочетании с известным `changeme` это допустимо только для disposable VM за NAT без проброса портов; не публиковать такую VM в недоверенную сеть. Перед реальным использованием отключить парольную SSH-аутентификацию и заменить временный пароль на Agenix-секрет.

**Общие параметры.** `common.nix` задаёт `networking.hostName = "tartarus"` для обоих профилей; две одновременно запущенные системы могут конфликтовать в сети. `system.stateVersion` и `home.stateVersion` — `24.11`; менять их только как отдельную миграцию после изучения документации NixOS/Home Manager.

`modules/features/home.nix` применяется к обоим профилям и устанавливает Kitty, которую Umbriel запускает по `Mod+Return`; Kitty использует JetBrainsMono Nerd Font. Домашние программы Home Manager устанавливаются для обоих профилей; VM не означает полностью минимальный Home Manager. `desktop-apps.nix` содержит только ThinkPad-only приложения, не включающие Kitty или Thunar.

`assets/wallpaper.png` является входом Stylix и Noctalia, но текущий бинарник очень маленький и визуально выглядит как placeholder. `flake.lock` синхронизирован с `flake.nix`: Agenix добавлен, неиспользуемые SOPS-записи удалены. Перед изменением inputs выполните `nix flake lock`, проверьте diff и запустите `nix flake check`.

## Добавление хоста или модуля

Новый feature-модуль размещать в `modules/features/`, а аппаратные, дисковые и host-specific настройки — в отдельном `hosts/<name>/`. Не смешивать Disko с аппаратной конфигурацией или приложениями.

1. Создать минимальный NixOS module с аргументами только для нужных `pkgs`, `lib`, `inputs`, `user` и т.д.
2. Зарегистрировать его в `nixosModules` в `flake.nix` и подключить только в нужной `nixosConfigurations.<name>.modules`.
3. Для нового хоста определить system architecture, `specialArgs`, Disko module и host default module. Проверить диск, boot firmware, hardware modules, пользовательский вход и security options.
4. Home Manager-модули подключать внутри `home-manager.users.${user}.imports`, не как NixOS system modules. Новые inputs добавлять в `flake.nix`, задавать `follows = "nixpkgs"` где требуется, затем обновлять `flake.lock`.
5. Обновить README/AGENTS и проверить `nix flake check`, а для VM — `nixos-rebuild build-vm --flake .#vm`.

Не дублировать общие опции в host-модулях без причины; избегать добавления тяжёлых desktop apps в `common.nix`, если они нужны только ThinkPad.

## Проверки

Из корня репозитория, после синхронизации Flake lock:

```bash
nix flake check
nixos-rebuild build-vm --flake .#vm
git diff --check
```

Не запускать `nix-collect-garbage -d` как тест сборки: команда удаляет старые поколения/неиспользуемые store paths и уменьшает доступность отката. Nix-конфигурацию не коммитить как проверенную, если Nix parser/evaluator недоступен; отметить непроверенный статус и причину.

В Codespaces не запускай `nix flake check`, `nix build`, `nixos-rebuild` или другие Nix evaluation/build команды: они расходуют ограниченное место, время и лимиты среды. Ограничивайся статической проверкой diff; команды Nix для проверки и активации передавай пользователю для запуска на целевой машине.

### Очистка диска в Codespaces

Периодически проверяй свободное место перед сборкой (`df -h /`), особенно после обновления Flake inputs или нескольких сборок. Сначала оценивай доступный для удаления объём: `nix --extra-experimental-features nix-command store gc --dry-run`. Если места не хватает, безопасно освобождай только неиспользуемые store paths командой `nix --extra-experimental-features nix-command store gc`; она сохраняет текущие активные профили и не удаляет старые поколения. Не запускай `nix-collect-garbage -d` автоматически: удаление поколений уменьшает возможность отката. Не удаляй вручную `/nix/store`, пользовательские кэши или файлы проекта ради освобождения места; сначала проверь их назначение и согласуй удаление, если данные могут быть нужны.

## Git workflow

После выполнения задачи проверь diff и запусти подходящие проверки, затем автоматически создай коммит и отправь текущую ветку в её upstream. Включай только изменения, относящиеся к задаче; не добавляй и не изменяй посторонние пользовательские изменения. Если upstream не настроен, push невозможен или в scope изменений есть неопределённость, остановись и сообщи об этом вместо догадок. Если пользователь явно попросил не коммитить или не пушить, следуй его указанию.
