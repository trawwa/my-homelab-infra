# Infrastructure Reliability Kit — демонстрация для Linux

Воспроизводимый стек мониторинга Linux-хостов с переносимым базовым набором, который также запускается через Docker Desktop в Windows и macOS.

## Что входит

- **Prometheus** — сбор метрик, локальное хранение за 15 дней и правила оповещений.
- **Alertmanager** — группировка оповещений, подавление повторов и доставка уведомлений в Telegram.
- **Blackbox Exporter** — HTTP-проверка доступности демонстрационного сервиса.
- **Grafana** — автоматически настраиваемый источник Prometheus и две панели мониторинга.
- **Uptime Kuma** — интерфейс для простых проверок доступности.
- **Nginx demo endpoint** — безопасный тестовый сервис, за которым ведётся наблюдение.
- **node_exporter** — системные метрики Linux-хоста (CPU, память, файловая система и сеть); включается профилем `linux-host-metrics`.
- **cAdvisor** — дополнительные метрики контейнеров на совместимом Linux Docker Engine; включается отдельно профилем `container-metrics`.

## Требования

- Для полного демонстрационного сценария с метриками хоста: Linux, Docker Engine и Docker Compose v2.
- Не менее 4 ГБ оперативной памяти, доступной Docker; 6 ГБ будет комфортнее.
- Подключение к интернету при первом запуске для загрузки образов.
- Уникальный пароль администратора Grafana в файле `.env`.

## Быстрый запуск — Linux (рекомендуется)

1. Клонируйте репозиторий и перейдите в его каталог.
2. Скопируйте `.env.example` в `.env` и задайте уникальный длинный случайный пароль в `GRAFANA_PASSWORD`.
3. Подготовьте локальную конфигурацию Alertmanager и файл токена (это обязательно для запуска стека; токен можно пока оставить пустым, если Telegram ещё не подключён):

   ```sh
   mkdir -p alertmanager secrets
   cp alertmanager/alertmanager.example.yml alertmanager/alertmanager.yml
   : > secrets/telegram_bot_token
   ```

4. Чтобы включить Telegram:
   - создайте бота через BotFather;
   - получите токен бота;
   - начните диалог с ботом и получите числовой Chat ID;
   - поместите только исходный токен в одну строку файла `secrets/telegram_bot_token`;
   - в `alertmanager/alertmanager.yml` замените `chat_id: 123456789` на свой числовой Chat ID.

   Не добавляйте эти локальные файлы в Git.

5. Проверьте конфигурацию и запустите полный стек мониторинга Linux:

   ```sh
   docker compose config --quiet
   docker compose --profile linux-host-metrics up -d
   docker compose ps
   ```

6. Дождитесь прохождения health checks и откройте:

   | Сервис | Адрес |
   |---|---|
   | Тестовый сервис | http://localhost:8080 |
   | Prometheus | http://localhost:9090 |
   | Alertmanager | http://localhost:9093 |
   | Grafana | http://localhost:3000 |
   | Uptime Kuma | http://localhost:3001 |

Для входа в Grafana используйте `GRAFANA_USER` и `GRAFANA_PASSWORD` из файла `.env`.

Две панели Grafana создаются автоматически:

- **Linux Host Overview** — загрузка CPU, память, использование файловой системы и сетевой трафик.
- **Service Health** — доступность целей мониторинга, результат и длительность HTTP-проверок.

В Prometheus откройте **Status → Targets**. Цели `blackbox-demo-web` и `linux-node` должны перейти в состояние `UP`.

Полезные PromQL-запросы:

- `probe_success`
- `probe_duration_seconds`
- `node_memory_MemAvailable_bytes`

## Правила оповещений и доставка уведомлений

В стек включены следующие правила:

| Правило | Условие | Уровень |
|---|---|---|
| `DemoWebProbeFailed` | HTTP-проверка тестового сервиса не проходит 1 минуту | Critical |
| `PrometheusTargetMissing` | Цель сбора метрик (кроме самого Prometheus) недоступна 2 минуты | Warning |
| `LinuxHostHighCPU` | Использование CPU выше 90% в течение 5 минут | Warning |
| `LinuxHostLowMemory` | Использование памяти выше 90% в течение 5 минут | Warning |
| `LinuxHostLowDiskSpace` | Использование файловой системы выше 90% в течение 5 минут | Critical |

Правила CPU, RAM и диска требуют профиля `linux-host-metrics`. В Docker Desktop они неактивны: запущенный там node_exporter описывал бы Linux-VM, которой управляет Docker, а не собственный хост Windows/macOS.

Alertmanager группирует оповещения по имени правила и экземпляру. Перед первой отправкой ждёт 30 секунд, затем группирует изменения каждые 5 минут и повторяет активные оповещения каждые 4 часа. Уведомления о снятии оповещения также отправляются.

Без корректного Telegram-токена и Chat ID стек мониторинга и вычисление правил продолжают работать, но доставка уведомлений в Telegram завершится ошибкой. Проверить журнал можно командой:

```sh
docker compose logs alertmanager
```

Файл токена и локальная конфигурация Alertmanager исключены из Git через `.gitignore`. Никогда не публикуйте токены бота в Git, комментариях к задачам, скриншотах или сообщениях. Если токен стал доступен посторонним, отзовите его и создайте новый через BotFather.

## Дополнительные метрики контейнеров

Только для совместимого Linux Docker Engine:

```sh
docker compose --profile linux-host-metrics --profile container-metrics up -d
```

Для работы cAdvisor требуется привилегированный доступ к хосту. Поэтому он намеренно не включён по умолчанию. Не запускайте его на общих или недоверенных хостах, не проверив предварительно необходимые разрешения.

## Windows и macOS

Переносимая базовая часть стека работает через Docker Desktop. Сначала подготовьте локальные файлы для Alertmanager.

### Windows PowerShell

```powershell
Copy-Item .env.example .env
New-Item -ItemType Directory -Force alertmanager, secrets | Out-Null
Copy-Item alertmanager/alertmanager.example.yml alertmanager/alertmanager.yml
New-Item -ItemType File -Force secrets/telegram_bot_token | Out-Null
# Отредактируйте .env и задайте GRAFANA_PASSWORD
# Для Telegram добавьте токен в secrets/telegram_bot_token
# и укажите chat_id в alertmanager/alertmanager.yml
docker compose config --quiet
docker compose up -d
```

### macOS

```sh
cp .env.example .env
mkdir -p alertmanager secrets
cp alertmanager/alertmanager.example.yml alertmanager/alertmanager.yml
: > secrets/telegram_bot_token
# Отредактируйте .env и задайте GRAFANA_PASSWORD
# Для Telegram добавьте токен в secrets/telegram_bot_token
# и укажите chat_id в alertmanager/alertmanager.yml
docker compose config --quiet
docker compose up -d
```

В Docker Desktop не включайте профили `linux-host-metrics` и `container-metrics`: node_exporter и cAdvisor будут показывать Linux-VM, которой управляет Docker, а не нативный хост Windows/macOS. Базовая панель состояния сервисов и HTTP-оповещение при этом остаются полезными.

## Проверка состояния и обслуживание

Health checks настроены для demo-web, Prometheus, Alertmanager, Grafana и Uptime Kuma. Grafana ожидает, пока Prometheus станет доступен, прежде чем запускаться.

Полезные команды:

```sh
# Состояние контейнеров
docker compose ps

# Логи всех сервисов
docker compose logs -f

# Логи Alertmanager
docker compose logs -f alertmanager

# Перезапуск
docker compose restart

# Остановка
docker compose down
```

Команда `docker compose down` сохраняет именованные тома. Команда `docker compose down -v` удаляет их и является разрушительной: вместе с томами будут удалены сохранённые данные мониторинга.

## Резервное копирование и тестовое восстановление demo

Скрипты создают проверяемый архив демонстрационного сайта и безопасных конфигурационных файлов. Секреты и Docker volumes намеренно не включаются.

### Создать backup

На Linux/macOS с установленными `tar` и `sha256sum` (или `shasum`):

```sh
mkdir -p backups
sh scripts/backup-demo.sh
```

По умолчанию архив сохраняется в `backups/`. Можно указать другой каталог:

```sh
sh scripts/backup-demo.sh /путь/к/backup
```

Рядом с архивом создаётся файл `.sha256`. Скрипт завершится с ошибкой, если отсутствует обязательный файл конфигурации.

### Проверить restore без изменения работающего стенда

```sh
sh scripts/restore-demo.sh backups/irk-demo-YYYYMMDDTHHMMSSZ.tar.gz ./restore-check
```

Restore проверяет SHA-256, состав архива и наличие обязательных файлов, затем извлекает данные в новый каталог. Существующий каталог назначения не перезаписывается. Работающий Compose-стек не останавливается и не изменяется.

Сравните восстановленные файлы с исходными и проверьте конфигурацию из каталога восстановления отдельно. Скрипт не выполняет автоматическую замену production/demo-файлов.

### Smoke test backup/restore

```sh
sh scripts/test-backup-restore.sh
```

Тест создаёт временную копию demo-структуры, делает backup, восстанавливает его в отдельный каталог и сравнивает содержимое. Временные файлы удаляются после завершения.

### Границы этого сценария

- В архив входят `demo-site/`, `docker-compose.yml`, конфигурации Prometheus и Blackbox Exporter, а также шаблон Alertmanager.
- Не входят `.env`, `alertmanager/alertmanager.yml`, `secrets/telegram_bot_token`, Grafana/Uptime Kuma state и именованные Docker volumes.
- Это демонстрация backup/restore файлов и конфигурации, а не полноценная стратегия резервного копирования клиентской БД или Docker volumes.
- Перед применением к клиенту необходимо отдельно согласовать состав данных, место хранения, шифрование, retention, RPO/RTO и процедуру восстановления.

## Безопасные настройки по умолчанию

- Опубликованные порты привязаны только к `127.0.0.1`.
- Не требуются изменения настроек роутера, публичный входящий доступ, облачные аккаунты, клиентские данные или внешние адресаты уведомлений.
- Файлы `.env`, `alertmanager/alertmanager.yml` и `secrets/telegram_bot_token` исключены из Git. Не добавляйте в репозиторий учётные данные и секреты.
- Стек не изменяет файловую систему хоста за пределами каталога проекта и томов, которыми управляет Docker. node_exporter подключает пути хоста только для чтения.

## Назначение и ограничения

Это демонстрационный инкремент мониторинга (MAIN-807/MAIN-843), а не готовый production-сервис мониторинга.

В текущей реализации нет:

- высокой доступности;
- внешнего постоянного хранилища метрик;
- гарантии круглосуточной эксплуатации и поддержки (24/7 SLA).

Доставку уведомлений в Telegram необходимо отдельно настроить с помощью локальных учётных данных и проверить в целевом окружении.

Сценарий резервного копирования и восстановления разрабатывается отдельно (MAIN-808). **Именованные тома Docker сами по себе не являются резервными копиями.**

## Устранение неполадок

- **Порт занят.** Измените его значение в `.env`.
- **Grafana не подключается к Prometheus.** Проверьте `docker compose ps`, затем выполните `docker compose logs prometheus grafana`.
- **Не приходят уведомления Telegram.** Убедитесь, что файл содержит исходный токен бота без дополнительных символов, `chat_id` является числом, а бот уже запущен в нужном чате. Затем проверьте `docker compose logs alertmanager`.
- **Blackbox показывает DOWN.** Проверьте `docker compose logs blackbox demo-web` и доступность http://localhost:8080.
- **Цель linux-node показывает DOWN.** Убедитесь, что включён профиль `linux-host-metrics`, а Docker Engine разрешает подключение путей хоста только для чтения и использование пространства процессов хоста.
- **Grafana сразу завершается с ошибкой.** Проверьте наличие файла `.env` и заданное значение `GRAFANA_PASSWORD`.
