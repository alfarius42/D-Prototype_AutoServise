# SSH-ключи (локально)

## Пара к публичному ключу на VPS

Публичный ключ в панели Masterhost (`slobodyan-tenders-staging-vps`) соответствует **приватному** файлу:

| Файл | Назначение |
|------|------------|
| `%USERPROFILE%\.ssh\slobodyan-tenders-staging-vps` | Приватный ключ (не коммитить, не слать в чат) |
| (`.pub` может отсутствовать) | Публичная часть: `ssh-keygen -y -f ...` |

Отпечаток публичной части (для сверки с панелью):

```
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIECB8LTl6+L4LFCel0w8DmatEK/32pcxzXfaaujMnro9 slobodyan-tenders-staging-vps@31.130.154.189
```

## Подключение

```powershell
ssh -i "$env:USERPROFILE\.ssh\slobodyan-tenders-staging-vps" root@90.156.205.28
```

Опционально в `%USERPROFILE%\.ssh\config`:

```
Host autoservice-staging
  HostName 90.156.205.28
  User root
  IdentityFile ~/.ssh/slobodyan-tenders-staging-vps
  KexAlgorithms curve25519-sha256
```

## GitHub Actions

В секрет репозитория `STAGING_SSH_KEY` кладётся **полное содержимое** приватного файла (включая строки `BEGIN` / `END`).

Отдельный deploy-only ключ на будущее: `ssh-keygen -t ed25519 -f ~/.ssh/autoservice-github-deploy -C "github-actions-autoservice-staging"`, публичную часть добавить в `authorized_keys` на VPS, приватную — только в GitHub.