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
| `vm` | Тестовая установка VMware или QEMU | `/dev/sda` |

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

Создай VM с UEFI, 4 ГБ RAM, 2 CPU, диском 30 ГБ и сетевым адаптером NAT. Подключи Minimal ISO и включи **Connect at power on**; для графики может потребоваться **Accelerate 3D graphics**.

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
sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko -- \
  --mode disko ./hosts/vm/disko.nix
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

Временный пароль `changeme` задан в `common.nix` для обоих профилей и открыт в конфигурации. При `users.mutableUsers = false` он применяется при каждой активации, пока не заменён. Не подключай систему с этим паролем к недоверенной сети.

Для постоянного пароля создай age identity на доверенном компьютере, вне репозитория:

```bash
install -d -m 0700 ~/.age
nix shell nixpkgs#age -c age-keygen -o ~/.age/thinkpad.key
```

Добавь напечатанный публичный recipient в `secrets.nix`, затем создай хэш. Если `mkpasswd` отсутствует, открой оболочку с `whois`:

```nix
let
  thinkpad = "age1...";
in {
  "secrets/user_password.age".publicKeys = [ thinkpad ];
}
```

```bash
nix shell nixpkgs#whois
mkpasswd -m yescrypt > /tmp/hash.txt
```

Зашифруй хэш в корне репозитория. В редакторе Agenix вставь содержимое `/tmp/hash.txt` и сохрани файл:

```bash
nix run github:ryantm/agenix -- -e secrets/user_password.age
```

В `common.nix` добавь `config` к аргументам модуля и настрой секрет. Удали строку `initialPassword = "changeme"`:

```nix
age.identityPaths = [ "/etc/age/identity.key" ];
age.secrets.user_password = {
  file = ./secrets/user_password.age;
  neededForUsers = true;
};
users.users.${user}.hashedPasswordFile = config.age.secrets.user_password.path;
```

Приватный ключ нельзя коммитить. Скопируй его на устройство с правами `0600`:

```bash
sudo install -D -m 0600 ~/.age/thinkpad.key /etc/age/identity.key
```

Затем примени профиль:

```bash
sudo nixos-rebuild switch --flake .#thinkpad
```

Открытый хэш и приватный identity не добавляй в Git. После успешного входа удали временный `/tmp/hash.txt`.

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

Из каталога конфигурации проверь систему и примени профиль:

```bash
nix flake update
nix flake check
sudo nixos-rebuild switch --flake .#thinkpad
```

Для VM укажи `.#vm`. `nix flake update` меняет lock-файл, но не устанавливает систему; просматривай diff перед применением.

Вернуться на предыдущее активированное поколение:

```bash
sudo nixos-rebuild switch --rollback
```

## Диагностика

**Не удаётся войти.** До настройки Agenix попробуй `cowsha` / `changeme`. После перехода на Agenix проверь recipient, identity в `/etc/age/identity.key` и наличие `secrets/user_password.age`.

**Не запускается экран или рабочий стол.** Перейди на TTY через `Ctrl`+`Alt`+`F2` и проверь службы:

```bash
sudo journalctl -b -u greetd.service
journalctl --user -b -u noctalia.service
```

**VM показывает чёрный экран.** Проверь 3D-ускорение VMware. `nixos-rebuild build-vm` создаёт QEMU-вариант и не проверяет VMware-драйверы.

## Справка

### QEMU-тест

На Linux-хосте собери VM и запусти напечатанный исполняемый файл:

```bash
nixos-rebuild build-vm --flake .#vm
find result/bin -maxdepth 1 -type f -executable -name 'run-*-vm' -print
```

### Безопасность и ограничения

- ThinkPad Disko фиксирует целевой NVMe; `extraArgs = [ "-f" ]` принудительно форматирует его.
- Шифрование диска не включено. Agenix защищает секрет в Git, но не данные на украденном незашифрованном диске.
- VM открывает SSH на порту 22 с парольной аутентификацией. Используй её только в NAT без проброса портов.
- Оба профиля сейчас используют hostname `tartarus`; при одновременной работе задай им разные имена в `common.nix` и host-модулях.
- `common.nix` содержит общие службы и настройки. ThinkPad-приложения находятся в `modules/features/desktop-apps.nix`; домашние программы и тему см. в `modules/features/home.nix` и `modules/features/stylix.nix`.
