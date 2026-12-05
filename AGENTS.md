# AGENTS.md

Документ описывает архитектуру репозитория для ИИ-ассистентов и последующих рефакторингов.

## Назначение

Репозиторий — NixOS flake для Lenovo ThinkPad E495 (AMD Ryzen) и VM в VMware.
Цель: простая сборка, минимальная нагрузка на SSD и отказоустойчивая desktop-среда.

## Архитектура

Корень содержит общую конфигурацию и flake. Host- и feature-модули строго разнесены по папкам.

- `flake.nix`: inputs, `nixosModules` и `nixosConfigurations`.
- `common.nix`: системные настройки для всех hosts.
- `modules/features/umbriel.nix`: включение Umbriel.
- `modules/features/noctalia.nix`: включение Noctalia и рекомендованных services.
- `modules/features/home.nix`: настройки Home Manager, Umbriel и Noctalia.
- `modules/features/stylix.nix`: системная тема Stylix и передача её Home Manager.
- `modules/features/desktop-apps.nix`: приложения, устанавливаемые только на ThinkPad.
- `assets/`: обои и ресурсы темы.
- `secrets/`: зашифрованные файлы Agenix; пустая папка не влияет на сборку.
- `hosts/thinkpad`: ThinkPad hardware и Disko.
- `hosts/vm`: VMware VM, hardware и Disko.

`flake.nix` регистрирует эти модули через `nixosModules` и подключает их в конфигурации `thinkpad` и `vm`.

## Desktop stack

Активный Wayland-композитор — Umbriel. Niri полностью удалён вместе с конфигурацией и legacy-пакетами.

Noctalia предоставляет панель, уведомления и лаунчер. Конфигурация Umbriel запускает Noctalia через `general.autostart`.

Пакеты старого стека не должны возвращаться в `common.nix`:

- `ironbar`
- `fuzzel`
- `mako`
- `swaybg`
- `swaylock`

Desktop ID для сессии: `umbriel`.

## Почему нет LUKS

LUKS удалён сознательно:

- быстрый и простой тест VM;
- меньше сложности восстановления;
- меньше области слияния и записи под шифрованием;
- приоритет простоты для dotfiles-конфигурации.

Если в будущем понадобится шифрование, оно должно быть отдельным профилем и явно задокументировано.

## Диски

ThinkPad использует `/dev/nvme0n1` и GPT:

- EFI: 512 МБ;
- root Btrfs;
- subvolumes `@`, `@home`, `@nix`;
- `compress=zstd:3`;
- `noatime`.

VM использует упрощённую разметку `/dev/sda` без шифрования.

Оба hosts используют zram. Disko больше не создаёт swapfile-сабволюмы.

## SSD и отказоустойчивость

- `zramSwap.enable = true`.
- `services.fstrim.enable = true`.
- `services.btrfs.autoScrub.enable = true`.
- `boot.loader.systemd-boot.enable = true`.
- disk Btrfs использует zstd compression и noatime.

Эти настройки снижают запись и упрощают откат системы, но не заменяют резервное копирование.

## Пользователи и Agenix

`users.mutableUsers = false`. Пароль по умолчанию не задаётся; не добавлять тестовые
пароли или незашифрованные секреты.

Agenix подключён, но `age.secrets` остаётся пустым до появления зашифрованных файлов.
Пути к отсутствующим секретам нельзя объявлять активными, иначе сборка будет от них
зависеть.

## VM

VM-конфигурация включает:

- VMware guest integration;
- драйверы `vmware`, `qxl`, `modesetting`;
- 2 CPU;
- 4 ГБ RAM;
- SSH для локальной отладки;
- без nixos-hardware профиля ThinkPad;
- без LUKS.

## ThinkPad

ThinkPad-модуль:

- AMD KVM: `kvm-amd`;
- AMD microcode;
- redistributable firmware;
- TLP;
- NVMe Disko;
- без VMware guest.

## Контейнеры

Используется Podman. Docker-группа не является стандартной частью общей конфигурации.

## Flake inputs

- `nixpkgs/nixos-unstable`
- `disko`
- `agenix`
- `home-manager`
- `stylix`
- `nixos-hardware`
- `umbriel`
- `noctalia`

Для скорости используются Cachix-подстановщики Umbriel и Noctalia.

## Проверка перед коммитом

```bash
nix flake check
nixos-rebuild build-vm --flake .#vm
nix-collect-garbage -d
```

Если Nix недоступен в Codespaces, сначала выполнить rebuild devcontainer с feature Nix. Не коммитить синтаксически непроверенный flake.
