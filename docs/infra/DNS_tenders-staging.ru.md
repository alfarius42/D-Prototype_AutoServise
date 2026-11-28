# DNS: tenders-staging.ru

Текущее состояние (по скриншоту): **A** `@` → `90.156.205.28` — этого достаточно, чтобы домен указывал на VPS.

## Минимум для HTTPS и веб-админки

Добавить в DNS-редакторе (та же зона `tenders-staging.ru`):

| Имя (хост) | Тип | Значение | Зачем |
|------------|-----|----------|--------|
| `www` | **A** или **CNAME** | `90.156.205.28` или `tenders-staging.ru` | Редирект/зеркало корня |
| `api` | **A** | `90.156.205.28` | REST API для Flutter-клиентов |
| `admin` | **A** | `90.156.205.28` | Flutter Web — админка |

Все A-записи на один IP — нормально: маршрутизация по `Host` на reverse-proxy (Caddy/Nginx) на сервере.

## Сертификаты Let's Encrypt

HTTP-01 (Caddy/Certbot на сервере): достаточно A-записей выше, **дополнительные TXT не нужны**.

DNS-01 (если позже понадобится wildcard `*.tenders-staging.ru`):

| Имя | Тип | Значение |
|-----|-----|----------|
| `_acme-challenge` | TXT | выдаёт ACME-клиент при выпуске |

## Не обязательно на этапе прототипа

| Запись | Когда нужна |
|--------|-------------|
| **MX**, **TXT** (SPF/DMARC) | Корпоративная почта на домене |
| **CAA** | Ограничить CA для TLS (`0 issue "letsencrypt.org"`) — по желанию |
| **TXT** Firebase / Apple | Только если верифицируете домен для FCM/APNs через DNS (часто достаточно консолей без TXT) |

## Проверка после правок

```powershell
Resolve-DnsName tenders-staging.ru -Type A
Resolve-DnsName api.tenders-staging.ru -Type A
Resolve-DnsName admin.tenders-staging.ru -Type A
```

TTL 900 с — после смены записей подождать до 15 минут.

## План имён для приложения (согласовать с Caddy)

- `https://tenders-staging.ru` — лендинг / редирект в store / заглушка
- `https://admin.tenders-staging.ru` — админка (Flutter Web)
- `https://api.tenders-staging.ru` — бэкенд (MySQL за proxy, не в публичном DNS)

Пуш-уведомления и SMS-авторизация **не требуют** отдельных DNS-записей на этом домене (ключи — в Firebase/провайдере SMS).