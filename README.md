# NixOS E495

Flake с конфигурациями ThinkPad E495 и тестовой VM. Сначала проверь конфигурацию; команды Disko форматируют целевой диск.

## Содержание

- [Подготовка](#подготовка)
- [Установка в VMware](#установка-в-vmware)
- [Установка ThinkPad](#установка-thinkpad)
- [Первый вход и пароль](#первый-вход-и-пароль)
- [Порог зарядки батареи](#порог-зарядки-батареи)
- [Обновление и откат](#обновление-и-откат)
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
