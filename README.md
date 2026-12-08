# NixOS E495

Flake с конфигурациями ThinkPad E495 и тестовой VM. Сначала проверь конфигурацию; команды Disko форматируют целевой диск.

## Содержание

- [Подготовка](#подготовка)
- [Установка в VMware](#установка-в-vmware)
- [Установка ThinkPad](#установка-thinkpad)
- [Первый вход и пароль](#первый-вход-и-пароль)
- [Порог зарядки батареи](#порог-зарядки-батареи)
- [Обновление и откат](#обновление-и-откат)
- [Приложения и пакеты](#приложения-и-пакеты)
- [Диагностика](#диагностика)
- [Справка](#справка)

| Профиль | Назначение | Диск |
| --- | --- | --- |
| `thinkpad` | Lenovo ThinkPad E495 | NVMe |
| `vm` | Тестовая установка VMware | `/dev/sda` |

## Подготовка

Нужны NixOS Minimal ISO для `x86_64` и сеть. Flake inputs уже закреплены в `flake.lock`; перед установкой проверь конфигурацию:

```bash
nix --experimental-features "nix-command flakes" flake check
```

Если менял `flake.nix`, сначала синхронизируй lock-файл, затем проверь его diff и повтори `flake check`:

```bash
nix --experimental-features "nix-command flakes" flake lock
```

## Установка в VMware

Создай VM с UEFI, 8 ГБ RAM, 2 CPU, диском 30 ГБ и сетевым адаптером NAT. Подключи Minimal ISO и включи **Connect at power on**. После установки профиль `vm` настроен для проверки программного рендеринга Mesa (`LIBGL_ALWAYS_SOFTWARE=1` и `WLR_RENDERER_ALLOW_SOFTWARE=1`), поэтому для этого теста отключи **Accelerate 3D graphics**. Эти переменные не влияют на live ISO; `LIBGL_ALWAYS_SOFTWARE` также переводит другие Mesa-приложения VM на программный рендеринг. Он может быть заметно медленнее; чтобы сравнить с аппаратным режимом, включи 3D acceleration и убери эти переменные из `hosts/vm/default.nix`. Сборка конфигурации внутри установщика может исчерпать память при 4 ГБ RAM; в таком случае ядро завершит процесс сборки с `Killed`/`Out of memory`.

Не отключай **Side Channel Mitigations** только ради установки: эта настройка VMware меняет компромисс между защитой от атак через побочные каналы и производительностью, но не устраняет нехватку RAM. Оставь её включённой, если нет отдельной причины предпочесть производительность риску; см. [VMware KB 79832](https://kb.vmware.com/s/article/79832). В данном случае после OOM увеличение памяти VM до 8 ГБ позволило продолжить установку, но поскольку одновременно менялись обе настройки, нельзя утверждать, что отключение mitigations тоже повлияло.

Загрузи **NixOS Installer**, подключи сеть через `nmtui`, затем проверь доступ к GitHub:

```bash
nmtui
ping -c 3 github.com
```

Склонируй конфигурацию:

```bash
nix-shell -p git
git clone https://github.com/cowsha/nixos-config.git /tmp/nixos-config
cd /tmp/nixos-config
nix --experimental-features "nix-command flakes" flake check
```

Профиль VM использует `/dev/sda`. Сверь диск и убедись, что это пустой диск этой VM:

```bash
lsblk -o NAME,SIZE,MODEL,TYPE,MOUNTPOINTS
```

**Disko форматирует целевой диск.** Запускай команды только после проверки устройства:

```bash
sudo nix --experimental-features "nix-command flakes" run nixpkgs#disko -- --mode disko ./hosts/vm/disko.nix
sudo nixos-install --flake .#vm
sudo reboot
```

После перезагрузки отключи ISO. Войди через `tuigreet` как `cowsha`, пароль — `changeme`. Он общий для VM и ThinkPad; замени его через Agenix до постоянного или сетевого использования.

## Установка ThinkPad

Загрузи Minimal ISO в UEFI-режиме, подключи сеть и скачай конфигурацию. Проверь модель и размер NVMe:

```bash
lsblk -o NAME,SIZE,MODEL,TYPE,MOUNTPOINTS
ls -l /dev/disk/by-id/
```

Disko не определяет «нужный» диск автоматически: это небезопасно, если подключено несколько накопителей. Для устойчивого имени найди ссылку `/dev/disk/by-id/`, ведущую к проверенному NVMe, и пропиши её полностью вместо `/dev/nvme0n1` в `hosts/thinkpad/disko.nix`. Не используй маску или выбор первого совпадения. Перед запуском сохрани нужные данные.

После проверки конфигурации запусти Disko. Эта команда форматирует выбранный диск:

```bash
sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko -- \
  --mode disko ./hosts/thinkpad/disko.nix
```

Установи систему и перезагрузи устройство:

```bash
sudo nixos-install --flake .#thinkpad
sudo reboot
```

На первом входе используй `cowsha` / `changeme`, затем сразу настрой Agenix по следующему разделу. В конфигурации используется TLP; пороги зарядки описаны ниже.

## Первый вход и пароль

Временный пароль `changeme` задан в `common.nix` для обоих профилей. Для создания ThinkPad-секрета VM будет использовать только публичный recipient; приватный age-ключ останется на Windows.

После первого входа клонируй рабочую копию в `~/nixos-config`, который используют Fish aliases:

```bash
git clone https://github.com/cowsha/nixos-config.git ~/nixos-config
cd ~/nixos-config
```

### Домашние команды Fish

После активации конфигурации и повторного входа Fish предоставляет aliases из `modules/features/home.nix`:

| Alias | Команда | Действие |
| --- | --- | --- |
| `nix-build-vm` | `sudo nixos-rebuild switch --flake ~/nixos-config#vm` | Собирает и активирует системный профиль VMware `vm`. |
| `nix-build-tp` | `sudo nixos-rebuild switch --flake ~/nixos-config#thinkpad` | Собирает и активирует системный профиль ThinkPad `thinkpad`. |
| `nix-switch-home` | `nix run home-manager -- switch --flake ~/nixos-config#cowsha` | Активирует standalone Home Manager-конфигурацию пользователя `cowsha`. Для обычного применения настроек в профилях NixOS Home Manager запускается вместе с `nixos-rebuild`. |

Все три команды используют flake в `~/nixos-config`. Пример: `nix-build-vm` применяет изменения к текущей VM; запускай только тот профиль, который соответствует этой машине.

В конфигурации Umbriel `Mod` не переопределён; `Mod+Return` запускает Kitty, `Mod+R` открывает launcher Noctalia. Starship выводит символы, но не выбирает шрифт: их отображает терминал. В конфигурации Kitty явно использует `JetBrainsMono Nerd Font`; набор шрифтов также задаётся Stylix. Nerd Font glyphs могут отсутствовать в TTY или в терминале с другим шрифтом.

### 1. Создай ключ на Windows

Скачай Windows x64 архив с [официальной страницы релизов age](https://github.com/FiloSottile/age/releases/latest), распакуй его и открой PowerShell в папке с `age-keygen.exe`. Создай ключ вне Git-репозитория:

```powershell
New-Item -ItemType Directory -Force "$HOME\.age" | Out-Null
.\age-keygen.exe -o "$HOME\.age\thinkpad.key"
```

Сохрани строку `Public key: age1...`: это публичный recipient. Файл `thinkpad.key` — приватный ключ; не отправляй его в VM и не добавляй в Git.

### 2. Зашифруй пароль в VM

В VM войди как `cowsha` с паролем `changeme`. В `~/nixos-config` создай файл `secrets.nix`:

```bash
nano secrets.nix
```

Вставь recipient, полученный на Windows:

```nix
let
  thinkpad = "age1...";
in {
  "secrets/user_password.age".publicKeys = [ thinkpad ];
}
```

Установи временно утилиту `mkpasswd` и создай хэш выбранного пароля:

```bash
nix shell nixpkgs#whois
mkpasswd -m yescrypt > /tmp/hash.txt
```

Зашифруй хэш Agenix. В открывшемся редакторе вставь содержимое `/tmp/hash.txt` и сохрани файл:

```bash
nix run github:ryantm/agenix -- -e secrets/user_password.age
```

После проверки удали временный хэш:

```bash
rm -f /tmp/hash.txt
```

### 3. Скопируй файлы из VM в Windows

В VM узнай её NAT-адрес:

```bash
ip -4 -br address
```

В Windows PowerShell замени пример IP на адрес VM и скопируй два файла из `~/nixos-config`. При первом подключении подтверди ключ SSH словом `yes`, затем введи пароль VM `changeme`:

```powershell
$vmIp = "192.168.1.123"
$exportDir = "$env:USERPROFILE\Documents\ThinkPad-secrets"
New-Item -ItemType Directory -Force $exportDir | Out-Null
scp "cowsha@${vmIp}:/home/cowsha/nixos-config/secrets.nix" $exportDir
scp "cowsha@${vmIp}:/home/cowsha/nixos-config/secrets/user_password.age" $exportDir
```

Если `scp` не найден, добавь компонент **OpenSSH Client** в Windows через **Settings > Apps > Optional Features**. Приватный ключ уже находится в `$HOME\.age\thinkpad.key` на Windows; положи его в надёжное место вне репозитория. `.age` и `secrets.nix` можно добавить в Git, приватный ключ — нельзя.

Скопируй экспортированные файлы в Windows-клон репозитория: `secrets.nix` — в корень, `user_password.age` — в папку `secrets`.

```powershell
$repo = "$env:USERPROFILE\source\nixos-config"
Copy-Item "$exportDir\secrets.nix" "$repo\secrets.nix"
Copy-Item "$exportDir\user_password.age" "$repo\secrets\user_password.age"
```

### 4. Подключи секрет только к ThinkPad

Не добавляй ThinkPad-секрет в `common.nix`: VM не имеет приватного ключа ThinkPad и не сможет его расшифровать. После первого входа на ThinkPad скопируй приватный ключ с защищённого носителя:

```bash
sudo install -D -m 0600 /путь/к/thinkpad.key /etc/age/identity.key
```

В `hosts/thinkpad/default.nix` добавь `config` и `user` к аргументам модуля. Следующие параметры добавь внутрь существующего набора настроек; не заменяй ими весь файл, чтобы сохранить firmware и TLP:

```nix
age.identityPaths = [ "/etc/age/identity.key" ];
age.secrets.user_password = {
  file = ../../secrets/user_password.age;
  neededForUsers = true;
};
users.users.${user}.hashedPasswordFile = config.age.secrets.user_password.path;
}
```

Перед применением удали общий `initialPassword = "changeme"` из `common.nix`. Если VM по-прежнему нужна с временным паролем, оставь его только в `hosts/vm/default.nix`. Затем на ThinkPad примени профиль:

```bash
sudo nixos-rebuild switch --flake .#thinkpad
```

## Порог зарядки батареи

Проверь, что контроллер E495 поддерживает пороги:

```bash
sudo tlp-stat -b
```

Если батарея отображается как `BAT0` и поддерживает thresholds, добавь в `hosts/thinkpad/default.nix`:

```nix
services.tlp.settings = {
  START_CHARGE_THRESH_BAT0 = 75;
  STOP_CHARGE_THRESH_BAT0 = 80;
};
```

Это ограничивает заряд при постоянной работе от сети, но уменьшает доступный запас батареи. После изменения примени конфигурацию и снова проверь `tlp-stat -b`.

## Обновление и откат

Чтобы получить и применить последнюю опубликованную конфигурацию, синхронизируй код без слияния расходящихся изменений, проверь flake и активируй профиль:

```bash
cd ~/nixos-config
git pull --ff-only origin main
nix flake check
sudo nixos-rebuild switch --flake ~/nixos-config#thinkpad
```

Для VMware вместо `thinkpad` укажи `vm`. Если используешь Fish aliases, `nix-build-tp` и `nix-build-vm` выполняют соответствующую команду активации из этого каталога. `git pull` получает именно закоммиченную версию репозитория; отдельная команда `nix flake update` меняет версии входов и не нужна для получения обычного обновления конфигурации. Перед `git pull` сохрани или закоммить локальные изменения.

Для отдельного обновления Flake inputs сначала изучи изменения lock-файла, затем проверь и примени систему:

```bash
nix flake update
nix flake check
sudo nixos-rebuild switch --flake ~/nixos-config#thinkpad
```

Вернуться на предыдущее активированное поколение:

```bash
sudo nixos-rebuild switch --rollback
```

## Приложения и пакеты

Ниже перечислены явно выбранные приложения, пакеты и плагины репозитория, а не все транзитивные библиотеки из Nix store. `common.nix` действует на `vm` и `thinkpad`; `desktop-apps.nix` подключён только к ThinkPad; `home.nix` задаёт пользовательские приложения для обоих профилей.

### Общие приложения и интеграции

| Пакет/модуль | Назначение, использование и связи |
| --- | --- |
| Thunar (`programs.thunar`) | Файловый менеджер; открыть из меню приложений или командой `thunar`. Плагины добавляют действия к нему. |
| `thunar-archive-plugin` + File Roller (`file-roller`) | В меню файлов Thunar добавляют создание и распаковку архивов; File Roller также можно открыть отдельно командой `file-roller`. |
| `thunar-volman` + GVFS + UDisks2 | Обработка и монтирование съёмных носителей. GVFS также добавляет корзину и интеграцию файловых систем. |
| `thunar-vcs-plugin` | Показывает действия и состояние поддерживаемых систем контроля версий в каталогах; используется из контекстного меню Thunar. |
| Tumbler (`services.tumbler.enable`) | Служба миниатюр, используемая Thunar. Вместе с ней установлены обработчики/библиотеки: `ffmpegthumbnailer` для видео, `poppler` для PDF и `libgsf` для некоторых структурированных документов. Доступные форматы зависят от зарегистрированных Tumbler thumbnailers. |
| `adw-gtk3` | GTK-тема, которую Noctalia выбирает и перекрашивает при переключении dark/light; нужна GTK 3/4-шаблонам Noctalia. Самостоятельно запускать её не нужно. |
| `qt6ct` | Qt6 platform-theme plugin и GUI для его настройки. Noctalia записывает палитру в `~/.config/qt6ct/colors/noctalia.conf`; один раз выбери `noctalia` в `qt6ct` → Appearance → Color scheme. После переключения темы Qt-приложения нужно перезапустить. Сейчас настроен только Qt6; Qt5 и KDE-приложения требуют отдельной интеграции/проверки. |
| `pipewire.jack` | Предоставляет `pw-jack`, который запускает JACK-приложение с совместимостью PipeWire: `pw-jack <имя-приложения>`. Это не JACK-сервер и не означает, что текущий desktop уже использует JACK. |
| `xdg-desktop-portal-gtk`, `gsettings-desktop-schemas`, `dconf` | Интеграция GTK-приложений с порталами, системными настройками и схемами настроек; используются приложениями, а не запускаются вручную. Portal также важен для корректной интеграции Wayland-приложений. |
| `tuigreet` | Текстовый экран входа greetd; запускается автоматически при входе в систему, отдельно пользователю запускать его не нужно. |
| Fish, Git, zoxide, Podman | Fish — основной shell; `git` используется командами репозитория; zoxide добавляет в Fish команду `z` для быстрого перехода по каталогам; Podman предоставляет `podman` для контейнеров без Docker daemon. |

### ThinkPad-only программы

| Пакет | Назначение и использование |
| --- | --- |
| Firefox | Браузер; запуск из меню приложений или командой `firefox`. |
| Legcord | Неофициальный desktop-клиент Discord; запуск из меню приложений или командой `legcord`. |
| `btop` | Монитор CPU, памяти, дисков и процессов в терминале; команда `btop`. |
| `ripgrep` | Быстрый рекурсивный поиск текста; команда `rg "строка" каталог`. |
| `fd` | Быстрый поиск файлов по имени; команда `fd имя каталог`. |

### Пользовательские приложения и плагины (оба профиля)

| Пакет/модуль | Назначение, использование и связи |
| --- | --- |
| Umbriel | Wayland-композитор; запускается greetd через `start-umbriel`. Noctalia запускается через Umbriel autostart. Noctalia создаёт динамические цвета в отдельном файле, который подключён через `include.optional.files` в HM-конфигурации. |
| Noctalia | Desktop shell: панель, launcher, уведомления и системные панели. Выбрана встроенная палитра Gruvbox с dark/light вариантами; режим и палитра меняются через UI без rebuild. Встроенные шаблоны применяют цвета к GTK, Qt, Kitty, Umbriel и btop (btop установлен только на ThinkPad). GUI overrides хранятся отдельно в `~/.local/state/noctalia/settings.toml`. |
| Kitty | Терминал, который Umbriel открывает по `Mod+Return`; команда запуска — `kitty`. Использует JetBrainsMono Nerd Font. Его конфиг HM включает `themes/noctalia.conf`, который Noctalia обновляет при смене палитры; запущенные Kitty перезагружают цвета. |
| Fish и плагины `bass`, `fzf-fish`, `done` | `bass` помогает использовать Bash-функции/окружение в Fish; `fzf-fish` связывает Fish с fuzzy finder `fzf`; `done` уведомляет о завершении долгих команд. |
| `fish-gruvbox`, `base16-fish` | Fish-плагины с цветовыми темами. Они установлены, но сама установка плагина не выбирает автоматически тему GTK или Noctalia. |
| Starship | Формирует prompt Fish; включён через `programs.starship.enableFishIntegration`. Использует стандартные ANSI-цвета терминала вместо hex-цветов, поэтому в Kitty следует за Noctalia-шаблоном Kitty. TTY2 не использует Kitty-палитру, и динамическое оформление Starship там не обещается. |
| Neovim, `gruvbox-material`, NERDTree | Редактор `nvim`; `gruvbox-material` задаёт его цвета, NERDTree добавляет дерево файлов (`:NERDTreeToggle`). Цветовая схема остаётся статической: у Noctalia нет встроенного Neovim-шаблона. Ruby/Python-провайдеры не включены, поскольку текущие плагины их не используют. |
| `bat`, `eza`, `fzf`, zoxide | Улучшенные терминальные инструменты: `bat` для просмотра файлов, `eza` для списков каталогов, `fzf` для нечёткого выбора, `z` от zoxide — для частых каталогов. `bat` настроен на ANSI-тему, а `fzf` использует цвета терминала, поэтому оба следуют палитре Kitty. Fish-плагин `fzf-fish` дополняет `fzf`. |

### Пакеты оформления и кто задаёт тему сейчас

| Пакет/модуль | Назначение и текущий владелец |
| --- | --- |
| Stylix | Декларативно устанавливает шрифты и курсор и хранит Base16 Gruvbox Dark Hard как базовую палитру. Targets GTK, Kitty, Noctalia, Starship, Neovim, Qt, Fish, bat, btop и fzf отключены: эти приложения тематизирует Noctalia, используют цвета терминала либо собственную тему. Kernel console остаётся под Stylix. |
| `base16-schemes` | Содержит Gruvbox Dark Hard, выбранную как базовая палитра Stylix. Это не палитра Noctalia по умолчанию; в текущей конфигурации она остаётся активной только для kernel console. |
| Kernel console (TTY) | Цвета виртуальных консолей задаёт Stylix через Base16 Gruvbox Dark Hard. Это не графическая сессия; Noctalia не управляет TTY2. |
| `capitaine-cursors` | Пакет курсора, выбранный Stylix; Home Manager применяет его в GTK и X11-настройках указателя. |
| JetBrainsMono Nerd Font | Stylix устанавливает шрифт в систему; настройки GTK, Kitty и Noctalia выбирают его для отображения текста. Аналогия: Stylix устанавливает гарнитуру, а приложение выбирает её для своих надписей. |
| `gruvbox-plus-icons` | Включён как GTK-набор значков `Gruvbox-Plus-Dark` для файлового менеджера и других GTK-приложений. Это оформление, а не техническая зависимость Thunar; Noctalia сейчас не переключает системный набор значков. |
| `qt6ct` | Устанавливается общим Noctalia-модулем вместе с включением Qt plugin paths и `QT_QPA_PLATFORMTHEME=qt6ct`. Noctalia `qt` template обновляет color scheme; GUI нужен для однократного выбора этой схемы. |
| Kvantum / Kvantum Manager | Не объявляются напрямую и больше не нужны текущей схеме: раньше их подтягивал Stylix Qt target, выбирая Kvantum. Noctalia с `qt6ct` теперь задаёт Qt-палитру через runtime template. |

**Кто за что отвечает.** Noctalia меняет свою оболочку, GTK 3/4, Qt6-приложения, Kitty, Umbriel и btop без пересборки; для Qt и некоторых GTK-приложений требуется перезапуск. Starship, bat и fzf используют ANSI-цвета терминала и потому следуют палитре Kitty. Neovim остаётся на статической `gruvbox-material`: в закреплённой версии Noctalia нет встроенного Neovim-шаблона. Stylix по-прежнему устанавливает шрифты и задаёт курсор, а также цвета TTY; GTK-значки `gruvbox-plus-icons` задаёт Home Manager. Эти ресурсы Noctalia сейчас не переключает. Выбор режима Noctalia синхронизирует стандартную системную `color-scheme`, но сам по себе не заставляет каждое приложение менять палитру.

Для переключения открой Control Center Noctalia и выбери режим темы либо зайди в Settings → Appearance → Theme. Список шаблонов виден в Settings → Templates; их включённый набор задан декларативно. Не отключай Kitty/Umbriel-шаблоны только через UI: HM управляет их include, поэтому для отключения нужно согласованно изменить `builtin_ids` и соответствующий include в `home.nix`. Сохранённая палитра/режим хранятся в `~/.local/state/noctalia/settings.toml`, поэтому обычная активация NixOS/Home Manager не должна их сбрасывать.

История буфера Noctalia работает через Wayland и не требует `wl-copy`/`wl-paste`. `wl-clipboard` не установлен; он нужен отдельно, если shell-скрипт должен читать/записывать буфер командами `wl-copy` или `wl-paste`.

**Простые примеры терминальных настроек.** `set -g fish_transient_prompt 1` просит Fish сворачивать старые приглашения после нажатия Enter: длинная история команд занимает меньше места, но текущий prompt не меняется. Группа `libvirtd` даёт доступ к сокету libvirt для управления QEMU/KVM-виртуальными машинами; она не устанавливает и не включает libvirt, а сервис libvirt сейчас не настроен, поэтому группа здесь фактически не используется. `pipewire.jack` предоставляет команду `pw-jack`: если установлено JACK-приложение Reaper, `pw-jack reaper` запустит его через PipeWire; для обычных приложений PipeWire это не нужно. Виртуальная консоль TTY2 — не Kitty: у неё нет Kitty-конфига/палитры и Nerd Font glyphs могут отсутствовать, поэтому отсутствие там такого же prompt не означает поломку Kitty.

`virtualisation.vmware.guest.enable` в VM-профиле включает VMware guest tools; их отдельно в `environment.systemPackages` добавлять не нужно.

## Диагностика

**Не удаётся войти.** До настройки Agenix попробуй `cowsha` / `changeme`. После перехода на Agenix проверь recipient, identity в `/etc/age/identity.key` и наличие `secrets/user_password.age`.

**Не запускается экран или рабочий стол.** Перейди на TTY через `Ctrl`+`Alt`+`F2` и проверь службы:

```bash
systemctl --user status umbriel.service --no-pager
pgrep -a -u "$USER" -f 'umbriel|noctalia|kitty'
sudo journalctl -b -u greetd.service --no-pager -n 100
journalctl --user -b -u umbriel.service --no-pager -n 100
journalctl --user -b --no-pager | grep -Ei 'noctalia|umbriel|wayland|drm|gbm|error' | tail -n 100
tail -n 100 ~/.cache/umbriel/umbriel.log
tail -n 100 ~/.cache/umbriel/umbriel-stderr.log
```

Noctalia запускается через Umbriel autostart; отдельный `noctalia.service` в этой конфигурации не ожидается. Если панель не появляется, проверь журналы Umbriel и наличие `general.autostart = [ "noctalia" ]` в `~/.config/umbriel/config.toml`.

Если после успешного входа снова появляется `tuigreet`, убедись, что greetd запускает штатный `start-umbriel`. У бинарника Umbriel нет аргумента `--cmd`; вызов с ним завершается показом справки и сразу возвращает к greeter.

**VM показывает чёрный экран.** Текущий `vm` профиль задаёт программный рендеринг Mesa, поэтому сначала проверь с отключённым **Accelerate 3D graphics** и проверь журналы greetd и Umbriel командами выше. Убедись, что новая конфигурация действительно активирована (`nixos-rebuild switch` завершился без ошибки); при неудачной сборке VM продолжит загружать предыдущее поколение. VMware Tools устанавливаются параметром `virtualisation.vmware.guest.enable` в конфигурации VM. Если экран остаётся чёрным, приложи журналы текущей загрузки и версию VMware. Для сравнения аппаратного режима включи 3D acceleration и удали обе переменные программного рендеринга из `hosts/vm/default.nix`.

## Справка

### Безопасность и ограничения

- ThinkPad Disko фиксирует целевой NVMe; `extraArgs = [ "-f" ]` принудительно форматирует его.
- Шифрование диска не включено. Agenix защищает секрет в Git, но не данные на украденном незашифрованном диске.
- VM открывает SSH на порту 22 с парольной аутентификацией. Используй её только в NAT без проброса портов.
- Оба профиля сейчас используют hostname `tartarus`; при одновременной работе задай им разные имена в `common.nix` и host-модулях.
- `common.nix` содержит общие службы, Thunar с File Roller и плагинами. ThinkPad-only приложения находятся в `modules/features/desktop-apps.nix`; домашние программы и тему см. в `modules/features/home.nix` и `modules/features/stylix.nix`.
