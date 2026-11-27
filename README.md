# NixOS Dotfiles

Flake-based конфигурация NixOS для Lenovo ThinkPad E495 с AMD Ryzen и тестовой VM в VMware.

## Система

- Wayland-композитор Umbriel.
- Desktop shell Noctalia для панели, лаунчера и уведомлений.
- Home Manager + Stylix.
- Fish, Kitty, Firefox и базовые Wayland-утилиты.
- Podman вместо Docker.
- Btrfs с `noatime` и `compress=zstd:3`.
- zram для снижения записи на SSD.
- TRIM и Btrfs scrub.
- systemd-boot.

LUKS намеренно не используется: приоритет — простота восстановления и минимальная нагрузка на SSD.

## Структура

```text
nixos-dotfiles/
├── flake.nix
├── common.nix
├── .sops.yaml
├── README.md
├── AGENTS.md
├── modules/features/
│   ├── home.nix
│   ├── umbriel.nix
│   ├── noctalia.nix
│   └── noctalia.json
└── hosts/
    ├── thinkpad/
    │   ├── default.nix
    │   ├── disko.nix
    │   └── hardware.nix
    └── vm/
        ├── default.nix
        ├── disko.nix
        └── hardware.nix
```

## Проверка и сборка

Проверить flake:

```bash
nix flake check
```

Собрать VM-конфигурацию:

```bash
nixos-rebuild build-vm --flake .#vm
```

Запустить VM в VMware:

```bash
sudo nixos-rebuild switch --flake .#vm
```

VM использует VMware Guest Tools, QXL/VMware-драйверы, 2 CPU и 4 ГБ RAM.

## ThinkPad

Конфигурация для ThinkPad E495 включает AMD KVM-модуль `kvm-amd`, профиль nixos-hardware и NVMe `/dev/nvme0n1`.

Разметить диск через Disko:

```bash
sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko \
  -- --mode disko ./hosts/thinkpad/disko.nix
```

Установить конфигурацию:

```bash
sudo nixos-rebuild switch --flake .#thinkpad
```

## Обновление

Обновить locked inputs и применить ThinkPad-конфигурацию:

```bash
nix flake update
sudo nixos-rebuild switch --flake .#thinkpad
```

После успешной сборки очистить старые поколения:

```bash
nix-collect-garbage -d
sudo nix-collect-garbage -d
```

## Пароль и SOPS

Для сборок без production-секретов система использует временный пароль `changeme`.
Это допустимо только для тестового окружения: смените пароль сразу после входа.

SOPS-файл при отсутствии не объявляется как обязательная зависимость сборки. Если он восстановлен, не коммитьте расшифрованные данные или приватные ключи.
