# 🚀 Быстрый перенос на Timeweb (5 минут)

## Шаг 1: Подготовка проекта (на вашем компьютере)

### 1.1 Скачайте проект из Replit

В Replit:
- Нажмите на меню (три точки вверху)
- Выберите **"Download as zip"**
- Сохраните файл `project.zip` на компьютер

### 1.2 Распакуйте архив

```bash
# Найдите скачанный файл и распакуйте
unzip project.zip -d telegram-finance-bot
cd telegram-finance-bot
```

---

## Шаг 2: Создайте VPS на Timeweb

1. Откройте https://timeweb.cloud
2. Войдите в аккаунт
3. Нажмите **"Создать сервер"**
4. Выберите:
   - **ОС:** Ubuntu 22.04 LTS
   - **Тариф:** Cloud-40 (рекомендуется) или Cloud-15 (минимум)
   - **Локация:** любая
5. **Сохраните:**
   - 📍 IP адрес (например: `185.xxx.xxx.xxx`)
   - 🔑 Пароль root

---

## Шаг 3: Загрузите проект на сервер

### Вариант A: Через архив (проще)

**На вашем компьютере:**
```bash
# Создайте архив проекта
tar -czf bot.tar.gz \
  --exclude=node_modules \
  --exclude=.git \
  --exclude=finance.db \
  telegram-finance-bot/

# Загрузите на сервер (замените IP адрес)
scp bot.tar.gz root@ВАШ_IP:/root/
```

**На сервере Timeweb:**
```bash
# Подключитесь к серверу
ssh root@ВАШ_IP

# Распакуйте проект
cd /root
tar -xzf bot.tar.gz
cd telegram-finance-bot
```

### Вариант B: Через Git

Если ваш проект на GitHub:
```bash
ssh root@ВАШ_IP
cd /root
git clone https://github.com/ваш-username/репозиторий.git telegram-finance-bot
cd telegram-finance-bot
```

---

## Шаг 4: Настройте .env файл

```bash
# Создайте .env из примера
cp .env.example .env

# Отредактируйте файл
nano .env
```

**Замените `your_telegram_bot_token_here` на ваш настоящий токен:**

```env
TELEGRAM_BOT_TOKEN=123456789:ABCdefGHIjklMNOpqrsTUVwxyz
NODE_ENV=production
PORT=5000
```

**Сохраните:** `Ctrl + X` → `Y` → `Enter`

---

## Шаг 5: Запустите автоматическую установку

```bash
# Сделайте скрипт исполняемым
chmod +x deploy-to-timeweb.sh

# Запустите установку (всё автоматически!)
bash deploy-to-timeweb.sh
```

Скрипт автоматически установит:
- ✅ Node.js 20
- ✅ Все зависимости
- ✅ PM2 менеджер процессов
- ✅ Автозапуск при перезагрузке

**Ожидание: 2-3 минуты**

---

## Шаг 6: Настройте webhook

```bash
# Сделайте скрипт исполняемым
chmod +x scripts/setup-webhook-timeweb.sh

# Запустите настройку webhook
bash scripts/setup-webhook-timeweb.sh ВАШ_IP
```

Например:
```bash
bash scripts/setup-webhook-timeweb.sh 185.123.45.67
```

---

## Шаг 7: Проверьте работу

```bash
# Проверьте статус
pm2 list

# Посмотрите логи
pm2 logs finance-bot
```

**Должно быть:**
```
✅ finance-bot    │ online │
✅ inngest-server │ online │
```

---

## Шаг 8: Протестируйте бота

1. Откройте Telegram
2. Найдите вашего бота по username (получили при настройке webhook)
3. Отправьте `/start`
4. Попробуйте команду `/bank 100000`
5. Добавьте доход: `+5000 тестовая прибыль`

**Готово! 🎉**

---

## 📋 Полезные команды

### Управление ботом
```bash
pm2 list              # Список процессов
pm2 logs finance-bot  # Логи бота
pm2 restart all       # Перезапуск
pm2 stop finance-bot  # Остановка
pm2 monit             # Мониторинг в реальном времени
```

### Обновление бота (после изменений кода)
```bash
ssh root@ВАШ_IP
cd /root/telegram-finance-bot

# Если используете Git
git pull

# Если загружаете новый архив через scp
# scp bot.tar.gz root@ВАШ_IP:/root/
# tar -xzf /root/bot.tar.gz -C /root/telegram-finance-bot

# Установите новые зависимости (если есть)
npm install

# Перезапустите
pm2 restart all

# Проверьте логи
pm2 logs finance-bot --lines 50
```

### Резервное копирование базы данных
```bash
# Создать бэкап
cp finance.db finance.db.backup-$(date +%Y%m%d-%H%M%S)

# Скачать на компьютер
scp root@ВАШ_IP:/root/telegram-finance-bot/finance.db ./finance-backup.db
```

---

## 🔧 Решение проблем

### Бот не отвечает
```bash
# 1. Проверьте процессы
pm2 list

# 2. Смотрите ошибки в логах
pm2 logs finance-bot --err

# 3. Перезапустите
pm2 restart all

# 4. Проверьте .env
cat .env
```

### Webhook не настраивается
```bash
# Проверьте статус webhook
curl "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/getWebhookInfo"

# Попробуйте настроить снова
bash scripts/setup-webhook-timeweb.sh ВАШ_IP
```

### Порт 5000 не доступен
```bash
# Проверьте, что сервер слушает на порту 5000
netstat -tulpn | grep 5000

# Проверьте firewall (если настроен)
ufw status
```

---

## 💰 Стоимость

**Timeweb VPS тарифы:**
- Cloud-15: ~300₽/месяц (минимум)
- Cloud-40: ~600₽/месяц (рекомендуется)

**Бот работает 24/7 без дополнительных затрат!**

---

## 📞 Поддержка

**Timeweb:**
- 24/7 чат в панели управления
- Telegram: @timeweb_ru
- Email: support@timeweb.ru

---

## ✅ Чеклист

- [ ] Проект скачан из Replit
- [ ] VPS создан на Timeweb
- [ ] SSH доступ работает
- [ ] Проект загружен на сервер
- [ ] .env файл создан и заполнен
- [ ] deploy-to-timeweb.sh выполнен
- [ ] Webhook настроен
- [ ] PM2 показывает статус "online"
- [ ] Бот отвечает в Telegram

**🎉 Поздравляем! Ваш бот работает на собственном сервере!**
