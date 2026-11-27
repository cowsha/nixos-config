# NixOS Dotfiles Workshop

Репозиторий содержит flake-based конфигурацию NixOS для Lenovo ThinkPad E495 и тестовой VM.

## Что установлено

- Wayland-композитор Umbriel.
- Рабочая оболочка Noctalia для панели, уведомлений и лаунчера.
- Home Manager, Stylix, Fish и Kitty.
- Общие утилиты Wayland: wl-clipboard, grim и slurp.
- Вариант для ThinkPad с AMD firmware, TLP и LUKS через Disko.
- Отдельный вариант VM для QEMU с 2 CPU и 4 ГБ RAM.

## Быстрый старт

Перейдите в каталог репозитория и проверьте flake:

```bash
nix flake check
```

Сборка тестовой VM:

```bash
nixos-rebuild build-vm --flake .#vm
```

Применение конфигурации на текущей системе:

```bash
sudo nixos-rebuild switch --flake .#vm
# или
sudo nixos-rebuild switch --flake .#thinkpad
```

Обновить все locked inputs и применить конфигурацию:

```bash
nix flake update
sudo nixos-rebuild switch --flake .#thinkpad
```

После успешной сборки освободите старые поколения и неиспользуемые store-объекты:

```bash
nix-collect-garbage -d
sudo nix-collect-garbage -d
```

## Восстановление пароля из SOPS

Если файла `secrets/secrets.yaml` нет, сборка использует временный пароль `changeme`.
Это безопасно только для тестовой среды: смените пароль сразу после входа.

Для восстановленного production-пароля:

1. Убедитесь, что системный SSH-ключ доступен по `/etc/ssh/ssh_host_ed25519_key`.
2. Создайте `secrets/secrets.yaml` в формате SOPS с ключом `user_password`.
3. Зашифруйте файл ключами, указанными в `.sops.yaml`.
4. Соберите систему после восстановления файла:

```bash
nix flake check
sudo nixos-rebuild switch --flake .#thinkpad
```

Не коммитьте расшифрованные секреты и приватные ключи.
