# 🪟 Запуск бота на Windows (через CMD или PowerShell)

## ✅ Требования

1. **Node.js 20** или новее
2. **Git** (опционально, для скачивания проекта)

---

## Шаг 1: Установите Node.js

### Проверьте, установлен ли Node.js

Откройте **CMD** или **PowerShell** и выполните:

```cmd
node -v
```

Если видите версию (например `v20.x.x`) - переходите к Шагу 2.

### Если Node.js не установлен:

1. Скачайте с https://nodejs.org
2. Выберите **LTS версию** (20.x или новее)
3. Установите (нажимайте "Next" везде)
4. Перезапустите CMD/PowerShell
5. Проверьте снова: `node -v`

---

## Шаг 2: Скачайте проект

### Вариант A: Из Replit (проще)

1. В Replit: Меню (три точки) → **Download as zip**
2. Распакуйте архив в любую папку, например: `C:\Projects\telegram-bot`

### Вариант B: Через Git

```cmd
cd C:\Projects
git clone https://github.com/ваш-username/репозиторий.git telegram-bot
cd telegram-bot
```

---

## Шаг 3: Настройте .env файл

Откройте папку проекта и:

1. Скопируйте файл `.env.example` и переименуйте в `.env`
2. Откройте `.env` в блокноте
3. Замените `your_telegram_bot_token_here` на ваш настоящий токен от @BotFather

**Пример .env:**
```env
TELEGRAM_BOT_TOKEN=123456789:ABCdefGHIjklMNOpqrsTUVwxyz
NODE_ENV=development
PORT=5000
```

Сохраните файл.

---

## Шаг 4: Установите зависимости

Откройте **CMD** или **PowerShell** в папке проекта:

```cmd
cd C:\Projects\telegram-bot
npm install
```

**Ожидание:** 1-2 минуты

---

## Шаг 5: Запустите бота

### Вариант A: Простой запуск (для тестирования)

```cmd
npm run dev
```

Бот запустится и будет работать, пока не закроете окно.

### Вариант B: С автоматическим перезапуском

Установите PM2:
```cmd
npm install -g pm2
```

Запустите:
```cmd
pm2 start ecosystem.config.js
```

Полезные команды PM2:
```cmd
pm2 list              # Список процессов
pm2 logs finance-bot  # Логи бота
pm2 restart all       # Перезапуск
pm2 stop all          # Остановка
pm2 delete all        # Удалить все процессы
```

---

## Шаг 6: Настройте webhook

### Автоматически (рекомендуется):

**В CMD/PowerShell:**

```cmd
# Установите переменную окружения
set TELEGRAM_BOT_TOKEN=ваш_токен_здесь

# Или в PowerShell:
$env:TELEGRAM_BOT_TOKEN="ваш_токен_здесь"

# Запустите скрипт настройки
bash scripts/setup-webhook-windows.bat
```

### Вручную через PowerShell:

```powershell
# Замените YOUR_BOT_TOKEN и YOUR_PUBLIC_URL
$token = "YOUR_BOT_TOKEN"
$webhookUrl = "https://YOUR_NGROK_URL/webhooks/telegram/action"

Invoke-RestMethod -Uri "https://api.telegram.org/bot$token/setWebhook" `
  -Method Post `
  -ContentType "application/json" `
  -Body (@{url=$webhookUrl} | ConvertTo-Json)
```

---

## 🌐 Как сделать бота доступным из интернета

Бот работает на вашем компьютере (localhost:5000), но Telegram не может до него достучаться.

### Решение: Используйте ngrok (бесплатно)

1. **Скачайте ngrok:**
   - Перейдите на https://ngrok.com
   - Зарегистрируйтесь (бесплатно)
   - Скачайте ngrok для Windows
   - Распакуйте в любую папку

2. **Запустите ngrok:**
   ```cmd
   # В отдельном окне CMD
   cd C:\path\to\ngrok
   ngrok http 5000
   ```

3. **Скопируйте URL:**
   Вы увидите что-то вроде:
   ```
   Forwarding  https://abc123.ngrok.io -> http://localhost:5000
   ```

4. **Настройте webhook с этим URL:**
   ```cmd
   curl -X POST "https://api.telegram.org/bot{ваш_токен}/setWebhook" ^
     -d "url=https://abc123.ngrok.io/webhooks/telegram/action"
   ```

**⚠️ Важно:** При каждом перезапуске ngrok URL меняется, нужно заново настраивать webhook.

---

## 🧪 Проверьте работу

1. Откройте Telegram
2. Найдите вашего бота
3. Отправьте `/start`
4. Попробуйте команду `/bank 100000`
5. Добавьте доход: `+5000 тест`

**Если бот отвечает - всё работает! 🎉**

---

## 📋 Полезные команды

### CMD/PowerShell команды:

```cmd
# Проверить версию Node.js
node -v

# Проверить версию npm
npm -v

# Просмотреть логи бота (если запущен через npm run dev)
# Логи будут в самом окне CMD

# Остановить бота
# Нажмите Ctrl + C в окне где запущен бот
```

### Управление через PM2:

```cmd
pm2 list              # Статус
pm2 logs finance-bot  # Логи
pm2 restart all       # Перезапуск
pm2 stop all          # Остановка
pm2 delete all        # Удалить процессы
pm2 monit             # Мониторинг
```

---

## 🔧 Решение проблем

### "node не является внутренней командой"

- Node.js не установлен или не добавлен в PATH
- Решение: Переустановите Node.js, перезапустите CMD

### "Cannot find module"

```cmd
# Удалите node_modules и установите заново
rmdir /s node_modules
del package-lock.json
npm install
```

### Бот не отвечает в Telegram

1. Проверьте, запущен ли бот: `pm2 list`
2. Проверьте логи: `pm2 logs finance-bot`
3. Проверьте webhook:
   ```cmd
   curl "https://api.telegram.org/bot{токен}/getWebhookInfo"
   ```
4. Убедитесь, что ngrok запущен (если используете)

### Порт 5000 занят

Измените порт в `.env`:
```env
PORT=3000
```

Не забудьте перенастроить webhook с новым портом!

---

## ⚡ Быстрый старт (команды одной строкой)

### Для CMD:
```cmd
cd C:\Projects\telegram-bot && npm install && npm run dev
```

### Для PowerShell:
```powershell
cd C:\Projects\telegram-bot; npm install; npm run dev
```

---

## 💡 Рекомендации

### Для разработки/тестирования:
- Используйте `npm run dev`
- Используйте ngrok для доступа из интернета
- Бот работает, пока открыто окно CMD

### Для постоянной работы:
- Используйте PM2: `pm2 start ecosystem.config.js`
- Бот работает в фоне
- Автоматический перезапуск при ошибках
- Логи сохраняются в папку `logs/`

### Для продакшена (24/7):
- **НЕ используйте домашний ПК** (нестабильный интернет, отключения света)
- Лучше используйте VPS (Timeweb, DigitalOcean и др.)
- См. инструкцию: `QUICK_START_TIMEWEB.md`

---

## 🎉 Готово!

Ваш бот работает на вашем компьютере!

**Важно помнить:**
- Бот работает только когда компьютер включен
- При выключении/перезагрузке компьютера бот остановится
- Для 24/7 работы используйте VPS сервер

**Для 24/7 работы смотрите:** `QUICK_START_TIMEWEB.md`
