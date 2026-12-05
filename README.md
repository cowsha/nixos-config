# NixOS Dotfiles

## Что это?

Flake содержит конфигурации NixOS для Lenovo ThinkPad E495 и тестовой VM. Архитектура обеих систем — `x86_64-linux`, имя пользователя в `flake.nix` — `cowsha`.

| Профиль | Назначение | Диск | Особенности |
| --- | --- | --- | --- |
| `thinkpad` | Lenovo ThinkPad E495 | `/dev/nvme0n1` | AMD, `kvm-amd`, TLP и настольные приложения |
| `vm` | Установка в VMware или тестирование | `/dev/sda` | VMware guest tools, SSH; QEMU-вариант: 2 CPU и 4 ГиБ RAM |

Общие настройки находятся в [common.nix](common.nix), профили и Flake inputs — в [flake.nix](flake.nix), настройки дисков — в `hosts/<профиль>/disko.nix`. Home Manager настраивает домашние программы. Stylix задаёт Gruvbox Dark Hard, JetBrains Mono и обои; Noctalia использует палитру Stylix. Текущий `assets/wallpaper.png` — небольшой placeholder. Starship и Neovim имеют собственные настройки цветов.

Системные GUI-приложения и Thunar описаны в [modules/features/desktop-apps.nix](modules/features/desktop-apps.nix) и подключаются только к ThinkPad. Домашние программы, Fish, Starship, Neovim, Umbriel и Noctalia настроены в [modules/features/home.nix](modules/features/home.nix) для обоих профилей.

## Требования

Для VMware нужны Workstation или Player, NixOS Minimal ISO для `x86_64` и VM с UEFI, 4 ГБ RAM, 2 CPU, виртуальным диском 30 ГБ и сетевым адаптером NAT. Включите подключение ISO и сетевого адаптера при старте; для графики может понадобиться 3D-ускорение.

Подключите сеть и получите конфигурацию. Команда обновления lock-файла нужна, потому что `flake.nix` содержит Agenix, а текущий `flake.lock` может ещё содержать SOPS и не иметь записи Agenix.

```bash
git clone https://github.com/cowsha/nixos-config.git
cd nixos-config
nix --experimental-features "nix-command flakes" flake lock
nix --experimental-features "nix-command flakes" flake check
```

Сохраните проверенный `flake.lock`. Disko форматирует фиксированный диск профиля: `/dev/sda` для VM или `/dev/nvme0n1` для ThinkPad. До запуска проверьте имя и размер устройства.

## Установка в VMware (пошагово)

Все команды выполняйте в терминале Live-системы. Это инструкция для начинающего пользователя; для установки ThinkPad см. раздел «Для опытных пользователей».

### Шаг 1. Скачайте ISO

На [странице загрузки NixOS](https://nixos.org/download/#nixos-iso) выберите Minimal ISO для `x86_64`, не Graphical ISO. Сохраните путь к файлу.

### Шаг 2. Создайте VM

В мастере VMware выберите **Custom (Advanced)**, тип гостевой системы **Linux / Other Linux 64-bit**, прошивку UEFI и подключите ISO к CD/DVD. Задайте 4 ГБ RAM, 1 процессор с 2 ядрами, диск 30 ГБ и NAT с параметром **Connect at power on**.

В настройках **Display** включите **Accelerate 3D graphics**. Если хост не поддерживает 3D, сначала проверьте запуск без этого параметра, затем запустите VM.

### Шаг 3. Загрузитесь с ISO и подключите сеть

В меню выберите **NixOS Installer** и дождитесь текстовой консоли. В терминале запустите сетевую настройку:

```bash
nmtui
```

Выберите **Activate a connection**, включите проводное подключение VMware, обычно `Wired connection`, затем выберите **Back** и **Quit**. Проверьте соединение:

```bash
ping -c 3 github.com
```

Если сети нет, проверьте NAT, подключение адаптера и параметр **Connect at power on**.

### Шаг 4. Скачайте конфигурацию и проверьте Flake

Получите Git во временную оболочку и клонируйте репозиторий в `/tmp`:

```bash
nix-shell -p git
git clone https://github.com/cowsha/nixos-config.git /tmp/nixos-config
cd /tmp/nixos-config
```

Обновите lock-файл и проверьте конфигурацию перед установкой:

```bash
nix --experimental-features "nix-command flakes" flake lock
nix --experimental-features "nix-command flakes" flake check
```

### Шаг 5. Проверьте диск и установите NixOS

Профиль VM использует `/dev/sda`. Убедитесь, что это пустой 30-ГБ виртуальный диск, созданный для этой VM; если имя другое, сначала измените `hosts/vm/disko.nix`.

```bash
lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS
```

Запустите Disko. Он создаст EFI- и Btrfs-разделы и отформатирует выбранный диск.

```bash
sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko -- \
  --mode disko ./hosts/vm/disko.nix
sudo nixos-install --flake .#vm
```

Если Agenix настроен и установщик сообщает об ошибке расшифровки, проверьте recipient и identity до перезагрузки. Не задавайте пароль в общем модуле.

### Шаг 6. Перезагрузитесь

Перезагрузите VM и отключите ISO, если она снова запускает установщик.

```bash
sudo reboot
```

## Первый вход

На экране `tuigreet` войдите как `cowsha` с временным паролем `changeme`. Пароль открыт в репозитории и подходит только для локальной disposable VM за NAT: не пробрасывайте SSH-порт, не размещайте VM в недоверенной сети и не используйте пароль повторно.

После входа клонируйте конфигурацию в `~/.config` и примените профиль VM:

```bash
git clone https://github.com/cowsha/nixos-config.git ~/.config
cd ~/.config
sudo nixos-rebuild switch --flake .#vm
```

Применение конфигурации обновляет уже запущенную систему, но не запускает VM. На Linux-хосте тестовую VM QEMU можно собрать и запустить так:

```bash
nixos-rebuild build-vm --flake .#vm
find result/bin -maxdepth 1 -type f -executable -name 'run-*-vm' -print
./result/bin/run-nixos-vm
```

Профиль сочетает VMware guest tools и драйверы с QEMU/QXL-вариантом. Ограничения описаны в [AGENTS.md](AGENTS.md).

## Настройка безопасного пароля (Agenix)

В [common.nix](common.nix) включено `users.mutableUsers = false`, но общий модуль пароля не задаёт. Для VM локального тестирования можно оставить временный пароль; для ThinkPad настройте Agenix до установки. Не переносите пароль VM в общую конфигурацию.

### Шаг 1. Создайте age identity

Для VM создайте identity после первого входа. Для ThinkPad подготовьте identity до первой загрузки и безопасно перенесите приватный ключ в целевую систему. Не помещайте приватный ключ в Git.

```bash
install -d -m 0700 /etc/age
nix shell nixpkgs#age -c age-keygen -o /etc/age/identity.key
```

Добавьте выведенный публичный recipient `age1...` в `secrets.nix` и укажите identity в `common.nix`:

```nix
age.identityPaths = [ "/etc/age/identity.key" ];
```

### Шаг 2. Создайте хэш пароля

Если утилита создания хэша отсутствует, откройте временную оболочку с пакетом `whois`:

```bash
nix shell nixpkgs#whois
```

Создайте yescrypt-хэш пароля. Файл содержит хэш, а не исходный пароль; не добавляйте его в Git.

```bash
mkpasswd -m yescrypt > /tmp/hash.txt
```

### Шаг 3. Зашифруйте хэш

Создайте в корне репозитория `secrets.nix` с публичным recipient. Публичный recipient можно хранить в Git; приватный identity и открытый хэш — нельзя.

```nix
let
  thinkpad = "age1...";
in {
  "secrets/user_password.age".publicKeys = [ thinkpad ];
}
```

Если секрет нужен VM, добавьте её публичный recipient. Из корня рабочей копии запустите редактор Agenix, вставьте хэш из `/tmp/hash.txt` и сохраните зашифрованный файл `secrets/user_password.age`.

```bash
nix run github:ryantm/agenix -- -e secrets/user_password.age
```

Храните `.age` файл в репозитории. Не используйте абсолютный путь `/etc/nixos/...` вместо пути внутри рабочей копии.

### Шаг 4. Подключите секрет

В `common.nix` добавьте `config` к аргументам модуля и настройте чтение секрета до создания пользователей:

```nix
{ pkgs, user, inputs, config, ... }:
{
  age.identityPaths = [ "/etc/age/identity.key" ];
  age.secrets.user_password = {
    file = ./secrets/user_password.age;
    neededForUsers = true;
  };

  users.users.${user}.hashedPasswordFile = config.age.secrets.user_password.path;
}
```

Сохраните `secrets.nix`, зашифрованный файл и изменения конфигурации в Git. На целевой системе получите актуальную рабочую копию до сборки. Не коммитьте приватный ключ или открытый хэш.

### Шаг 5. Примените конфигурацию

Из корня актуальной рабочей копии примените нужный профиль. Для ThinkPad:

```bash
sudo nixos-rebuild switch --flake .#thinkpad
```

Для VM:

```bash
sudo nixos-rebuild switch --flake .#vm
```

При настройке из ISO войдите в смонтированную систему. После применения перезагрузите систему и войдите через `tuigreet` с настроенным паролем.

```bash
sudo nixos-enter --root /mnt
reboot
```

При `users.mutableUsers = false` локальная смена пароля не сохраняется после применения конфигурации. Создайте новый хэш, повторно зашифруйте секрет и примените профиль. Дополнительные правила приведены в [AGENTS.md](AGENTS.md).

## Для опытных пользователей

### Установка ThinkPad

Настройте Agenix до установки, загрузитесь с NixOS ISO в UEFI-режиме и подключитесь к сети. Профиль использует `/dev/nvme0n1`; проверьте устройство по модели и размеру.

```bash
lsblk -o NAME,SIZE,MODEL,TYPE,MOUNTPOINTS
```

Из корня репозитория запустите Disko и установщик:

```bash
sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko -- \
  --mode disko ./hosts/thinkpad/disko.nix
sudo nixos-install --flake .#thinkpad
```

После установки удалите ISO, перезагрузитесь и войдите с Agenix-паролем. Затем примените профиль из рабочей копии в `~/.config`:

```bash
git clone https://github.com/cowsha/nixos-config.git ~/.config
cd ~/.config
sudo nixos-rebuild switch --flake .#thinkpad
```

### Обслуживание темы и приложений

Список GUI-приложений ThinkPad находится в `modules/features/desktop-apps.nix`; общие сервисы остаются в `common.nix`. Базовая тема задаётся `stylix.base16Scheme` в `modules/features/stylix.nix`. Noctalia использует отображение Base16 из Stylix, а Starship и Neovim имеют отдельные настройки в `modules/features/home.nix`. Для обоев замените placeholder `assets/wallpaper.png`.

## Обновление системы

Из `~/.config` обновите inputs, проверьте конфигурацию и примените профиль ThinkPad. Для VM замените последнюю команду профилем `vm`.

```bash
nix flake update
nix flake check
sudo nixos-rebuild switch --flake .#thinkpad
```

Обновление меняет `flake.lock`, но не устанавливает систему. Просмотрите изменения lock-файла и проверьте сборку до применения. Проверка и сборка QEMU-варианта VM:

```bash
nix flake check
nixos-rebuild build-vm --flake .#vm
```

Очистка удаляет старые поколения и уменьшает доступность отката. Запускайте её только после проверки системы:

```bash
sudo nix-collect-garbage -d
nix-collect-garbage -d
```

## Откат

Вернитесь к предыдущему поколению работающей системы:

```bash
sudo nixos-rebuild switch --rollback
```

Просмотрите поколения и выберите нужное в меню systemd-boot при загрузке:

```bash
sudo nix-env --list-generations --profile /nix/var/nix/profiles/system
```

Очистка старых поколений удаляет точки отката.

## Траблшутинг

### Что делать, если что-то пошло не так

**Disko выбрал не тот диск.** Не запускайте разметку. Проверьте модель, размер и путь: ThinkPad использует `/dev/nvme0n1`, VM — `/dev/sda`.

```bash
lsblk -o NAME,SIZE,MODEL,TYPE,MOUNTPOINTS
```

**VMware показывает чёрный экран или устройства не работают.** Убедитесь, что система запущена в VMware, а не QEMU. Проверьте VMware guest tools, QXL, modesetting и VMware video driver; QEMU-вариант собирается отдельно.

**Не удаётся войти или запустить рабочий стол.** Перейдите на TTY сочетанием `Ctrl`+`Alt`+`F2` и проверьте журналы greetd и Noctalia. Для VM используйте `cowsha` / `changeme` только локально; для ThinkPad проверьте Agenix recipient, файл секрета и `age.identityPaths`.

```bash
sudo journalctl -b -u greetd.service
journalctl --user -b -u noctalia.service
```

Если вход недоступен, загрузитесь с ISO, смонтируйте систему и EFI-раздел в `/mnt` по схеме Disko нужного профиля, затем войдите в установленную систему. Не запускайте Disko повторно.

```bash
sudo nixos-enter --root /mnt
```

**Flake не загружает input или нет сети.** Проверьте NAT и подключение сетевого адаптера, затем обновите lock-файл и проверьте Flake. Если ошибка касается Agenix, проверьте его запись в `flake.lock`.

```bash
nix flake lock
nix flake check
```
