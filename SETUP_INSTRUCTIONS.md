# Инструкция по настройке Telegram финансового бота

## Шаг 1: Получите токен бота от Telegram

1. Откройте Telegram и найдите **@BotFather**
2. Отправьте команду `/newbot`
3. Введите имя бота (например: "Мой Финансовый Бот")
4. Введите username бота (должен заканчиваться на `bot`, например: `my_finance_bot`)
5. BotFather отправит вам токен - **скопируйте его**

Токен выглядит примерно так:
```
123456789:ABCdefGHIjklMNOpqrsTUVwxyz1234567890
```

## Шаг 2: Добавьте токен в Replit Secrets

1. В Replit откройте панель **Secrets** (замок слева)
2. Нажмите "New Secret"
3. Введите:
   - **Key**: `TELEGRAM_BOT_TOKEN`
   - **Value**: ваш токен от BotFather
4. Нажмите "Add Secret"

## Шаг 3: Получите API ключ OpenAI

Бот использует GPT-4o для обработки команд.

1. Зарегистрируйтесь на https://platform.openai.com/
2. Перейдите в раздел API Keys
3. Создайте новый ключ
4. Добавьте его в Replit Secrets:
   - **Key**: `OPENAI_API_KEY`
   - **Value**: ваш API ключ OpenAI

## Шаг 4: Запустите приложение

1. В Replit нажмите кнопку **"Run"** или выполните workflow "Start application"
2. Дождитесь сообщения о том что сервер запущен на порту 5000
3. Скопируйте URL вашего Replit проекта (например: `https://your-project.repl.co`)

## Шаг 5: Настройте webhook для бота

Откройте новую вкладку терминала и выполните команду (замените значения в скобках):

```bash
curl -X POST "https://api.telegram.org/bot<YOUR_BOT_TOKEN>/setWebhook" \
  -H "Content-Type: "application/json" \
  -d '{"url": "https://<YOUR_REPLIT_DOMAIN>/webhooks/telegram/action"}'
```

**Замените:**
- `<YOUR_BOT_TOKEN>` - ваш токен от BotFather
- `<YOUR_REPLIT_DOMAIN>` - домен вашего Replit проекта (без `https://`)

**Пример:**
```bash
curl -X POST "https://api.telegram.org/bot123456789:ABCdefGHIjklMNOpqrsTUVwxyz/setWebhook" \
  -H "Content-Type: application/json" \
  -d '{"url": "https://my-finance-bot.repl.co/webhooks/telegram/action"}'
```

Вы должны получить ответ:
```json
{"ok":true,"result":true,"description":"Webhook was set"}
```

## Шаг 6: Проверьте что webhook установлен

Выполните команду:
```bash
curl "https://api.telegram.org/bot<YOUR_BOT_TOKEN>/getWebhookInfo"
```

Вы должны увидеть ваш webhook URL в ответе.

## Шаг 7: Начните использовать бота!

1. Найдите вашего бота в Telegram по username
2. Нажмите **Start**
3. Отправьте команду `/bank 100000` чтобы установить начальный баланс
4. Бот ответит подтверждением!

## Основные команды для начала:

```
/bank 500000           - Установить баланс 500,000
+100000 оплата         - Добавить прибыль
-25000 расходы         - Добавить общий расход
-Z10000 аванс          - Личный расход ZY
/stats                 - Посмотреть статистику
```

## Устранение проблем

### Бот не отвечает?

1. **Проверьте что сервер запущен**:
   - В Replit должен быть статус "Running"
   - Проверьте логи на наличие ошибок

2. **Проверьте что токен правильный**:
   ```bash
   curl "https://api.telegram.org/bot<YOUR_BOT_TOKEN>/getMe"
   ```
   Должен вернуть информацию о боте

3. **Проверьте webhook**:
   ```bash
   curl "https://api.telegram.org/bot<YOUR_BOT_TOKEN>/getWebhookInfo"
   ```
   - `url` должен быть вашим Replit доменом
   - `has_custom_certificate` должен быть `false`
   - `pending_update_count` должен быть `0`

4. **Проверьте логи**:
   - Откройте вкладку Logs в Replit
   - Отправьте сообщение боту
   - Должны появиться логи с эмодзи 💬, 🚀, ✅

5. **Перезапустите сервер**:
   - Остановите workflow "Start application"
   - Запустите его снова
   - Подождите пока сервер полностью загрузится

### Ошибка "OPENAI_API_KEY not found"?

Убедитесь что вы добавили `OPENAI_API_KEY` в Replit Secrets (см. Шаг 3).

### Webhook не устанавливается?

- Убедитесь что ваш Replit проект доступен публично
- URL должен начинаться с `https://`
- Проверьте что нет опечаток в команде

## Готово!

Теперь ваш бот полностью настроен и готов к использованию. Смотрите `README_TELEGRAM_BOT.md` для полного списка команд.
