# NixOS Dotfiles

Flake для Lenovo ThinkPad E495 (AMD Ryzen) и отдельного профиля NixOS для виртуальной машины. Конфигурация рассчитана на `x86_64-linux`; пользователь в `flake.nix` сейчас задан как `cowsha`.

## Профили

| Профиль | Для чего | Диск Disko | Особенности |
| --- | --- | --- | --- |
| `thinkpad` | Lenovo ThinkPad E495 | `/dev/nvme0n1` | AMD, `kvm-amd`, TLP и пакет настольных приложений |
| `vm` | Установка в гостевую систему или тестовая VM | `/dev/sda` | VMware guest-поддержка, SSH, параметры QEMU-варианта: 2 CPU и 4 ГиБ RAM |

Общие настройки находятся в [common.nix](common.nix), состав конфигураций и Flake inputs — в [flake.nix](flake.nix), настройки дисков — в `hosts/<профиль>/disko.nix`.

## Важно перед установкой

Disko форматирует указанный диск. В текущих файлах заданы фиксированные устройства, а Btrfs создаётся с `extraArgs = [ "-f" ]`. Проверьте диск по модели и размеру перед запуском: неверный выбор уничтожит данные.

Сейчас обычный первый вход **не настроен**: `users.mutableUsers = false`, у `cowsha` не задан пароль, а greetd запускает Umbriel от `greeter` вместо интерактивного экрана входа. До установки добавьте способ аутентификации и настройте интерактивный greeter; не рассчитывайте на вход с пустым паролем. Детали и примеры — в разделах «Первый вход и пароль» и «Траблшутинг».

`flake.nix` уже содержит Agenix, но на момент аудита `flake.lock` ещё хранит узел SOPS и не содержит Agenix. Перед установкой синхронизируйте lock-файл командой `nix flake lock`, проверьте результат и сохраните обновлённый `flake.lock`.

## Подготовка

Загрузитесь с установочного носителя NixOS, подключите сеть и получите репозиторий:

```bash
git clone https://github.com/cowsha/nixos-config.git
cd nixos-config
nix --experimental-features "nix-command flakes" flake lock
nix --experimental-features "nix-command flakes" flake check
```

Если вы устанавливаете через NixOS ISO, команды Nix должны выполняться с включёнными `nix-command` и `flakes`, как в примере выше. Проверьте и сохраните обновлённый `flake.lock`. Перед установкой настройте пароль и greetd в своей копии конфигурации, затем повторно проверьте flake.

## Установка на ThinkPad

1. Загрузитесь с NixOS ISO в UEFI-режиме и подключитесь к сети.
2. Проверьте устройство назначения, например `lsblk -o NAME,SIZE,MODEL,TYPE,MOUNTPOINTS`. Disko-файл использует `/dev/nvme0n1`.
3. Из корня репозитория запустите Disko:

```bash
sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko -- \
  --mode disko ./hosts/thinkpad/disko.nix
```

4. Установите профиль:

```bash
sudo nixos-install --flake .#thinkpad
```

5. Перезагрузитесь, удалите ISO и войдите способом, настроенным до установки. После первого входа разместите рабочую копию репозитория в `~/.config`, откуда Home Manager aliases ожидают Flake:

```bash
git clone https://github.com/cowsha/nixos-config.git ~/.config
cd ~/.config
sudo nixos-rebuild switch --flake .#thinkpad
```

## Установка в VMware

Для установки отдельной системы создайте VM с UEFI и виртуальным диском, который внутри гостевой системы виден как `/dev/sda`. Загрузите NixOS ISO в VM, подключите сеть, клонируйте репозиторий и проверьте диск через `lsblk`. Затем примените Disko и установите профиль:

```bash
sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko -- \
  --mode disko ./hosts/vm/disko.nix
sudo nixos-install --flake .#vm
```

После перезагрузки установите репозиторий в `~/.config` и применяйте конфигурацию внутри гостевой системы:

```bash
git clone https://github.com/cowsha/nixos-config.git ~/.config
cd ~/.config
sudo nixos-rebuild switch --flake .#vm
```

Отдельно собрать тестовую QEMU VM можно на Linux-хосте:

```bash
nixos-rebuild build-vm --flake .#vm
find result/bin -maxdepth 1 -type f -executable -name 'run-*-vm' -print
```

Запустите напечатанный `find` путь, например `./result/bin/run-nixos-vm`.

`switch --flake .#vm` применяет конфигурацию к текущей установленной системе; эта команда сама по себе не запускает VM. В коде одновременно включены `virtualisation.vmVariant` с QEMU/QXL и VMware guest tools/драйверы. Смотрите «Известные ограничения» в [AGENTS.md](AGENTS.md), если цель — именно VMware.

## Первый вход и пароль

В [common.nix](common.nix) установлено `users.mutableUsers = false`, и пароль пользователя не задан. Это запрещает считать ручное изменение `/etc/shadow` постоянным способом управления паролем. В текущем виде обычная учётная запись не имеет настроенных реквизитов входа.

Для одноразовой установки можно локально, не коммитя результат, задать пользователю хэш пароля в `users.users.${user}.hashedPassword`. Хэш создаётся, например, командой `mkpasswd -m yescrypt`; не храните исходный пароль или хэш в публичном репозитории. Для постоянной конфигурации используйте Agenix: зашифрованный файл должен содержать хэш пароля, а `users.users.${user}.hashedPasswordFile` должен ссылаться на расшифрованный secret. В текущем репозитории такой secret не включён.

Перед развёртыванием также замените текущий `services.greetd.settings.default_session.command = "umbriel --cmd umbriel"` на конфигурацию интерактивного greeter, например `tuigreet`, который после аутентификации запускает Umbriel. Сейчас команда выполняется от пользователя `greeter` и сама по себе не предоставляет экран для ввода логина и пароля. Не включайте автологин, если устройство должно требовать аутентификацию.

Чтобы сменить пароль при `mutableUsers = false`, обновите настроенный хэш или зашифрованный файл Agenix и примените соответствующую NixOS-конфигурацию. Обычный `passwd` без обновления декларативной конфигурации может быть отменён следующим переключением поколения. Процедура создания первого секрета описана в [AGENTS.md](AGENTS.md).

## Приложения

Системные GUI-приложения и Thunar объявлены в [modules/features/desktop-apps.nix](modules/features/desktop-apps.nix) и подключаются только в конфигурацию `thinkpad` через [flake.nix](flake.nix). Чтобы добавить или убрать приложение для ThinkPad, меняйте список `environment.systemPackages` в этом модуле. Общие сервисы и настройки остаются в [common.nix](common.nix); не переносите туда тяжёлые настольные приложения, если они не нужны в VM.

Домашние программы, Fish, Starship, Neovim и настройки Umbriel/Noctalia находятся в [modules/features/home.nix](modules/features/home.nix) и применяются к обоим хостам через Home Manager.

## Тема

Системный Stylix настроен в [modules/features/stylix.nix](modules/features/stylix.nix): тёмная схема Gruvbox Dark Hard, шрифт JetBrains Mono и обои `assets/wallpaper.png`. Палитра Noctalia формируется в `modules/features/home.nix` из цветов Stylix.

Чтобы сменить базовую палитру, укажите другой YAML-файл из `pkgs.base16-schemes` в `stylix.base16Scheme` в `modules/features/stylix.nix`, затем пересоберите нужный профиль. Noctalia использует заданное отображение Base16-цветов, поэтому отдельную встроенную тему менять не нужно. Текущий `assets/wallpaper.png` — крошечный placeholder; замените его полноценным изображением, если нужны реальные обои.

Некоторые цвета задаются отдельно: Starship и Neovim имеют собственные настройки в `modules/features/home.nix`. Изменение Stylix не обязательно меняет их явные цвета и схему.

## Обновление

Из каталога `~/.config` обновите inputs и примените профиль соответствующего компьютера:

```bash
nix flake update
nix flake check
sudo nixos-rebuild switch --flake .#thinkpad
```

В установленной VM замените последнюю команду на `sudo nixos-rebuild switch --flake .#vm`. `nix flake update` обновляет lock-файл, но не устанавливает систему. Просмотрите изменения `flake.lock` и проверьте сборку до применения.

Проверка и сборка VM:

```bash
nix flake check
nixos-rebuild build-vm --flake .#vm
```

После успешной проверки можно удалить старые поколения и неиспользуемые store paths. Очистка уменьшает возможности отката:

```bash
sudo nix-collect-garbage -d
nix-collect-garbage -d
```

## Откат системы

Вернуться на предыдущее поколение из работающей системы:

```bash
sudo nixos-rebuild switch --rollback
```

Посмотреть поколения системного профиля:

```bash
sudo nix-env --list-generations --profile /nix/var/nix/profiles/system
```

Номер поколения можно выбрать из меню systemd-boot при загрузке. Не запускайте `nix-collect-garbage -d`, пока хотите сохранить старые поколения для отката.

## Траблшутинг

**Disko выбрал не тот диск.** Остановитесь и не запускайте форматирование. Сверьте модель, размер и имя устройства через `lsblk`. Имена в конфигурации фиксированы: ThinkPad — `/dev/nvme0n1`, VM — `/dev/sda`; Disko форматирует выбранный диск.

**VMware показывает чёрный экран или устройства не работают.** Проверьте, что гостевая система действительно установлена в VMware, а не запущена скриптом `build-vm` под QEMU. В `hosts/vm/default.nix` включены VMware guest tools, QXL, modesetting и VMware video driver; сочетание с QEMU-вариантом может требовать разделения профилей.

**Нет экрана входа или сессия greetd перезапускается.** Текущая конфигурация напрямую запускает Umbriel от `greeter`, не `tuigreet`; логин и пароль не запрашиваются. Перейдите на текстовый TTY (`Ctrl`+`Alt`+`F2`) и посмотрите журнал:

```bash
sudo journalctl -b -u greetd.service
```

Настройте интерактивный greeter и реквизиты пользователя в Nix-конфигурации, затем пересоберите систему. Журнал пользовательского сервиса Noctalia можно посмотреть из сессии пользователя:

```bash
journalctl --user -b -u noctalia.service
```

**Flake сообщает о незакреплённом или отсутствующем input.** Выполните `nix flake lock`, проверьте изменения `flake.lock`, затем запустите `nix flake check`. В текущем lock есть остаток SOPS и нет записи Agenix.
