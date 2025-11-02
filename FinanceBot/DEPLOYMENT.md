# Развертывание финансового бота на своем сервере

## ✅ Что важно знать

**Этот бот работает БЕЗ OpenAI API!**
- Использует только чистый парсер команд (см. `src/mastra/utils/commandParser.ts`)
- Все операции выполняются локально
- Агент в коде присутствует только для технической совместимости, но НЕ используется
- НЕ нужен API ключ OpenAI

## 📋 Требования на сервере

1. **Node.js** версия 20 или выше
2. **PostgreSQL** база данных (версия 14+)
3. **npm** или **yarn**
4. **Linux/Ubuntu** сервер (рекомендуется)

## 🚀 Шаги по развертыванию

### 1. Скачать код

Из Replit:
1. Откройте меню (три точки)
2. Выберите "Download as zip"
3. Загрузите zip файл на ваш сервер
4. Распакуйте: `unzip project.zip`

### 2. Установить зависимости

```bash
cd your-project-folder
npm install
```

### 3. Настроить PostgreSQL

Создайте базу данных:

```sql
CREATE DATABASE finance_bot;
CREATE USER finance_user WITH PASSWORD 'your_secure_password';
GRANT ALL PRIVILEGES ON DATABASE finance_bot TO finance_user;
```

### 4. Настроить переменные окружения

Создайте файл `.env`:

```bash
# Telegram Bot Token (получите у @BotFather в Telegram)
TELEGRAM_BOT_TOKEN=your_telegram_bot_token_here

# PostgreSQL подключение
DATABASE_URL=postgresql://finance_user:your_secure_password@localhost:5432/finance_bot

# Или укажите отдельно:
PGHOST=localhost
PGPORT=5432
PGUSER=finance_user
PGPASSWORD=your_secure_password
PGDATABASE=finance_bot

# Node окружение
NODE_ENV=production
```

### 5. Применить миграции базы данных

Mastra автоматически создаст нужные таблицы при первом запуске.

### 6. Собрать проект

```bash
npm run build
```

### 7. Запустить бота

**Вариант 1: Простой запуск**
```bash
npm start
# или
mastra dev
```

**Вариант 2: С PM2 (рекомендуется для production)**
```bash
# Установить PM2
npm install -g pm2

# Запустить бота
pm2 start "mastra dev" --name finance-bot

# Настроить автозапуск
pm2 startup
pm2 save
```

**Вариант 3: Systemd service**

Создайте файл `/etc/systemd/system/finance-bot.service`:

```ini
[Unit]
Description=Finance Bot
After=network.target postgresql.service

[Service]
Type=simple
User=your_user
WorkingDirectory=/path/to/your/project
Environment="NODE_ENV=production"
EnvironmentFile=/path/to/your/project/.env
ExecStart=/usr/bin/npm start
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

Затем:
```bash
sudo systemctl daemon-reload
sudo systemctl enable finance-bot
sudo systemctl start finance-bot
```

### 8. Настроить Telegram webhook (важно!)

Вам нужно настроить webhook для получения сообщений от Telegram.

Если используете интеграцию Telegram из Replit, webhook уже настроен.

Если нет, настройте вручную:
```bash
curl -X POST \
  "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/setWebhook" \
  -d "url=https://your-domain.com/api/telegram/webhook"
```

## 🔍 Проверка работы

После запуска:
1. Проверьте логи: `pm2 logs finance-bot` или `journalctl -u finance-bot -f`
2. Сервер должен слушать на порту 5000
3. Отправьте `/bank` в Telegram боту
4. Бот должен ответить текущим балансом

## 📊 Доступные команды бота

💰 **Управление банком:**
- `/bank [сумма]` - установить баланс
- `/bank` - показать баланс

💵 **Операции:**
- `+[сумма] [заметка]` - добавить прибыль
- `-[сумма] [заметка]` - общий расход
- `-Z[сумма] [заметка]` - расход сотрудника ZY
- `-M[сумма] [заметка]` - расход сотрудника MIO
- `-A[сумма] [заметка]` - расход сотрудника AO
- `/dispute [сумма] [заметка]` - закрыть спор

📊 **Статистика:**
- `/statistics` - общая статистика
- `/statistics_income` - статистика прибыли
- `/statistics_expense` - статистика расходов
- `/statistics_disputes` - статистика споров
- `/statistics_employees` - расходы сотрудников

## 🛠️ Файловая структура проекта

```
src/
├── mastra/
│   ├── agents/
│   │   └── financeAgent.ts      # Агент (не используется, только для совместимости)
│   ├── tools/
│   │   └── financeTool.ts       # Логика работы с финансами
│   ├── workflows/
│   │   └── financeWorkflow.ts   # Основной workflow (парсер + tool)
│   ├── utils/
│   │   └── commandParser.ts     # ОСНОВНОЙ ПАРСЕР КОМАНД (без AI!)
│   └── index.ts                 # Регистрация компонентов
└── triggers/
    └── financeBotTrigger.ts     # Обработчик сообщений из Telegram
```

## 🔒 Безопасность

1. **Используйте firewall**: Разрешите только нужные порты
2. **HTTPS**: Используйте nginx/caddy для SSL
3. **Не храните секреты в коде**: Используйте `.env` файл
4. **Резервное копирование БД**: Настройте регулярные бэкапы PostgreSQL

## 📝 Логи

Все логи содержат эмодзи-маркеры для легкого поиска:
- 💬 - Обработка сообщения
- ⚡ - Парсинг команды
- 💰 - Выполнение финансовой операции
- ✅ - Успешное выполнение
- ❌ - Ошибка

## ❓ Проблемы и решения

**Бот не отвечает**
- Проверьте webhook: `curl https://api.telegram.org/bot${TOKEN}/getWebhookInfo`
- Проверьте логи приложения
- Убедитесь что PostgreSQL запущен

**Ошибки базы данных**
- Проверьте `DATABASE_URL`
- Убедитесь что база данных существует
- Проверьте права пользователя БД

**Порт уже занят**
- Измените порт в `src/mastra/index.ts` (server.port)
- Или остановите другое приложение на порту 5000

## 🎉 Готово!

Ваш финансовый бот работает полностью автономно, без AI API, как калькулятор финансов!
