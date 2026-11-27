# AGENTS.md

Этот документ описывает архитектуру репозитория и принятые решения для последующих изменений ИИ-ассистентом.

## Назначение

Это flake-based dotfiles-репозиторий NixOS. Основная цель — стабильная минимальная рабочая среда на Lenovo ThinkPad E495 и воспроизводимая VM-сборка для тестов.

## Файлы и ответственность

- `flake.nix`: flake inputs, Cachix-конфигурация, конфигурации `vm` и `thinkpad`, Home Manager wiring.
- `common.nix`: общая система: boot, сеть, locale, pipewire, Umbriel, Noctalia, шрифты, пакеты, пользователи, SOPS и greetd.
- `configuration-thinkpad.nix`: hardware-specific настройки ThinkPad.
- `configuration-vm.nix`: VM-only настройки QEMU/QXL и параметры VM.
- `disko-thinkpad.nix`: GPT, EFI и зашифрованный Btrfs под ThinkPad.
- `disko-vm.nix`: упрощённая non-LUKS разметка для VM.
- `hardware-configuration.nix`: аппаратная конфигурация ThinkPad/установленной системы.
- `home.nix`: Home Manager, Stylix, Umbriel, Noctalia, Fish и инструменты пользователя.
- `secrets/secrets.yaml`: необязательный SOPS-файл; отсутствует намеренно для сборок без production-секретов.

## Desktop stack

- `Umbriel` заменил Niri как Wayland-композитор.
- Системный модуль Umbriel подключён через `inputs.umbriel.nixosModules.default`.
- Пользовательский модуль Umbriel подключён через `inputs.umbriel.homeModules.default`.
- Umbriel запускается greetd командой `start-umbriel`.
- `Noctalia` заменяет legacy ironbar/mako/fuzzel/swaybg stack.
- Системный модуль Noctalia подключён через `inputs.noctalia.nixosModules.default`.
- Пользовательский модуль Noctalia подключён через `inputs.noctalia.homeModules.default`.
- Noctalia запускается через Umbriel autostart и systemd user service.

## Flake inputs

- `nixpkgs/nixos-unstable`: основной channel.
- `disko`: declarative partitioning.
- `sops-nix`: опциональный пароль пользователя.
- `home-manager`: пользовательские dotfiles.
- `stylix`: общая темизация.
- `nixos-hardware`: профиль Lenovo ThinkPad E495.
- `umbriel`: upstream Umbriel, tracked через Cachix-ветку.
- `noctalia`: upstream Noctalia, tracked через Cachix-ветку.

Используются публичные Cachix substituters:

- `https://noctalia.cachix.org`
- `https://umbriel.cachix.org`

Не удаляйте Cachix-подстановщики ради минимальных изменений: они экономят локальную компиляцию и место.

## SOPS и пользователи

`users.mutableUsers = false`.

Когда `secrets/secrets.yaml` отсутствует:

- SOPS default secret и `user_password` secret не объявляются.
- Пользователь получает временный `initialPassword = "changeme"`.

Когда файл существует:

- Он добавляется как `defaultSopsFile`.
- `secrets.user_password.neededForUsers = true`.
- Пользователь получает `hashedPasswordFile = config.sops.secrets.user_password.path`.

Не заменяйте эту ветвь постоянным production-паролем в репозитории.

## ThinkPad

ThinkPad-сборка импортирует `nixos-hardware.nixosModules.lenovo-thinkpad-e495`.

- AMD microcode и firmware включаются общим hardware-профилем и конфигурацией.
- TLP включён для энергосбережения.
- systemd-boot включён в `common.nix`.
- EFI partition: 512 МБ.
- Корень и `/home` находятся в зашифрованном Btrfs через LUKS.
- `noatime` и zstd используются для снижения износа SSD.
- `fstrim.enable = true` включён в `common.nix`.

## VM

VM-сборка не использует профиль nixos-hardware или ThinkPad Disko/LUKS.

- RAM: 4 ГБ.
- CPU: 2 cores.
- Драйверы: QXL/modesetting/VMware compatibility.
- VM Disko остаётся без шифрования для удобства тестов.
- VM может включать SSH для локальной отладки.

## Проверки перед коммитом

Обязательная проверка:

```bash
nix flake check
```

Визуальная/QEMU-проверка VM:

```bash
nixos-rebuild build-vm --flake .#vm
```

После успешной сборки:

```bash
nix-collect-garbage -d
sudo nix-collect-garbage -d
```

Не добавляйте тяжелые графические или редакторские пакеты ради одного теста. При изменении desktop stack проверяйте, что legacy Niri-пакеты не возвращаются в `common.nix` и `home.nix`.
