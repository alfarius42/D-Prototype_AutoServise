# GitHub и автодеплой (SSH)

Репозиторий: https://github.com/alfarius42/D-Prototype_AutoServise

## Ветки

1. `main` — по умолчанию на GitHub.
2. `develop` — при `push` запускается workflow [deploy-staging.yml](../../.github/workflows/deploy-staging.yml).

Создание `develop` локально (уже в remote после первого push):

```bash
git checkout -b develop
git push -u origin develop
```

Рекомендуемые настройки репозитория (вручную в GitHub → Settings → Branches):

- Защита `main`: PR, минимум 0–1 approve по желанию.
- `develop` — без жёсткой защиты на этапе прототипа.

## Секреты репозитория (Settings → Secrets and variables → Actions)

| Секрет | Значение |
|--------|----------|
| `STAGING_SSH_KEY` | Содержимое `~/.ssh/slobodyan-tenders-staging-vps` |
| `STAGING_HOST` | `90.156.205.28` или `vm757128.vps.masterhost.tech` |
| `STAGING_USER` | `root` |
| `STAGING_SSH_HOST_KEY` | Одна строка из `ssh-keyscan` (пин known_hosts), когда SSH стабильно отвечает |
| `STAGING_DEPLOY_PATH` | `/opt/autoservice-staging` (опционально; иначе дефолт в workflow) |

Установка из PowerShell (после того как SSH с ключом заработал):

```powershell
gh secret set STAGING_SSH_KEY -R alfarius42/D-Prototype_AutoServise < "$env:USERPROFILE\.ssh\slobodyan-tenders-staging-vps"
gh secret set STAGING_HOST -R alfarius42/D-Prototype_AutoServise -b "90.156.205.28"
gh secret set STAGING_USER -R alfarius42/D-Prototype_AutoServise -b "root"
ssh-keyscan -t ed25519 90.156.205.28 2>$null | gh secret set STAGING_SSH_HOST_KEY -R alfarius42/D-Prototype_AutoServise
```

## Что делает деплой

1. Checkout репозитория в раннере.
2. Пакует каталог `deploy/staging` и скрипт `deploy/staging/deploy.sh`.
3. По SSH копирует на сервер в `/opt/autoservice-staging`.
4. `rsync` артефакта ветки `develop` на сервер (приватный репозиторий — без `git clone` на VPS), затем `deploy.sh`.

Сервер должен иметь: `git`, Docker (для следующих этапов), каталог с правами для `root`.

## Проверка после создания VPS

```powershell
ssh -i "$env:USERPROFILE\.ssh\slobodyan-tenders-staging-vps" root@90.156.205.28 "hostname; id"
```

Если «Connection timed out» / «Connection closed» — проверить в Masterhost: выбран ли ключ `slobodyan-tenders-staging-vps`, завершена ли переустановка/создание ВМ, открыт ли порт 22.

## Environment (опционально)

Можно завести GitHub Environment `staging` с required reviewers; workflow уже ссылается на `environment: staging`.