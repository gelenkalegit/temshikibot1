# 🚀 Развертывание Telegram Finance Bot на TimeWeb VPS

## ⚡ Быстрый старт (5 минут)

### Шаг 1: Создайте VPS на TimeWeb

1. Зайдите на https://timeweb.cloud
2. Войдите в аккаунт (или зарегистрируйтесь)
3. Создайте VPS со следующими параметрами:
   - **ОС:** Ubuntu 22.04 LTS
   - **Тариф:** Cloud-40 (рекомендуется) или Cloud-15 (минимум)
   - **Локация:** на ваш выбор
4. **Сохраните:**
   - IP-адрес сервера (например, `185.xxx.xxx.xxx`)
   - Пароль root

### Шаг 2: Подключитесь к серверу

Откройте терминал на вашем компьютере и выполните:

```bash
ssh root@ВАШ_IP_АДРЕС
```

Введите пароль когда попросит.

### Шаг 3: Загрузите проект на сервер

**Вариант A: Через Git (если проект на GitHub/GitLab)**

```bash
cd /root
git clone https://github.com/ваш-username/ваш-репозиторий.git finance-bot
cd finance-bot
```

**Вариант B: Через архив (проще)**

На вашем локальном компьютере создайте архив:

```bash
# Перейдите в папку проекта
cd /путь/к/проекту

# Создайте архив (исключая ненужные файлы)
tar -czf telegram-finance-bot.tar.gz \
  --exclude=node_modules \
  --exclude=.git \
  --exclude=finance.db \
  --exclude=.replit \
  --exclude=.config \
  .
```

Загрузите на сервер:

```bash
# На вашем компьютере
scp telegram-finance-bot.tar.gz root@ВАШ_IP:/root/
```

На сервере распакуйте:

```bash
# На сервере
cd /root
mkdir finance-bot
tar -xzf telegram-finance-bot.tar.gz -C finance-bot
cd finance-bot
```

### Шаг 4: Создайте файл .env

```bash
# Создайте .env из примера
cp .env.example .env

# Отредактируйте файл
nano .env
```

**Замените значение TELEGRAM_BOT_TOKEN:**

```env
TELEGRAM_BOT_TOKEN=ваш_реальный_токен_от_BotFather
NODE_ENV=production
PORT=5000
```

**Сохраните:** `Ctrl + X`, затем `Y`, затем `Enter`

### Шаг 5: Запустите автоматическую установку

```bash
# Сделайте скрипт исполняемым
chmod +x deploy-to-timeweb.sh

# Запустите установку
bash deploy-to-timeweb.sh
```

Скрипт автоматически:
- ✅ Обновит систему
- ✅ Установит Node.js 20.x
- ✅ Установит зависимости проекта
- ✅ Установит PM2
- ✅ Запустит бота
- ✅ Настроит автозапуск при перезагрузке

### Шаг 6: Проверьте работу бота

```bash
# Проверьте статус
pm2 list

# Посмотрите логи
pm2 logs finance-bot

# Если все ОК, вы увидите:
# ✅ SQLite database tables ensured
# ✅ Telegram webhook успешно настроен!
# 🤖 Бот: @ваш_бот_username
```

**Проверьте в Telegram:**
1. Найдите вашего бота по username
2. Отправьте `/start`
3. Попробуйте команду `/bank 100000`

---

## 📊 Управление ботом

### Основные команды PM2

```bash
# Посмотреть статус всех процессов
pm2 list

# Просмотр логов бота
pm2 logs finance-bot

# Просмотр логов Inngest
pm2 logs inngest-server

# Перезапуск бота
pm2 restart finance-bot

# Перезапуск всех процессов
pm2 restart all

# Остановка бота
pm2 stop finance-bot

# Мониторинг в реальном времени
pm2 monit

# Очистка логов
pm2 flush
```

### Обновление бота (после изменений кода)

```bash
# Подключитесь к серверу
ssh root@ВАШ_IP

cd /root/finance-bot

# Если используете Git
git pull origin main

# Если загружаете новый архив
# (сначала загрузите через scp)
tar -xzf ~/telegram-finance-bot.tar.gz -C /root/finance-bot

# Установите новые зависимости (если добавились)
npm install

# Перезапустите бота
pm2 restart all

# Проверьте логи
pm2 logs finance-bot --lines 50
```

---

## 🔍 Диагностика проблем

### Бот не отвечает

```bash
# 1. Проверьте, запущен ли процесс
pm2 list

# 2. Посмотрите логи на ошибки
pm2 logs finance-bot --lines 100

# 3. Перезапустите
pm2 restart finance-bot

# 4. Проверьте файл .env
cat .env
```

### Ошибка "Cannot find module"

```bash
cd /root/finance-bot
rm -rf node_modules package-lock.json
npm install
pm2 restart all
```

### Проблемы с памятью

```bash
# Проверьте использование памяти
free -h
pm2 monit

# Если не хватает - увеличьте тариф VPS в панели TimeWeb
```

### База данных не создается

```bash
cd /root/finance-bot

# Проверьте наличие файла базы данных
ls -la finance.db

# Проверьте права доступа
chmod 664 finance.db

# Перезапустите
pm2 restart finance-bot
```

---

## 🔐 Безопасность (рекомендуется)

### Настройка файрвола

```bash
# Установка UFW
apt install -y ufw

# Разрешение SSH
ufw allow 22/tcp

# Включение
ufw enable

# Проверка
ufw status
```

### Создание отдельного пользователя

```bash
# Создайте пользователя для бота (не root)
adduser botuser
usermod -aG sudo botuser

# Переместите проект
mv /root/finance-bot /home/botuser/
chown -R botuser:botuser /home/botuser/finance-bot

# Войдите под новым пользователем
su - botuser
cd /home/botuser/finance-bot
pm2 start ecosystem.config.js
pm2 startup
pm2 save
```

---

## 📈 Мониторинг

### Системные ресурсы

```bash
# CPU и память
htop

# Место на диске
df -h

# Размер базы данных
du -h finance.db

# Размер логов
du -sh logs/
```

### Автоматическая очистка логов

Добавьте в crontab:

```bash
# Откройте crontab
crontab -e

# Добавьте строку (очистка логов каждую неделю)
0 0 * * 0 pm2 flush

# Сохраните и выйдите
```

---

## ✅ Чеклист развертывания

- [ ] VPS создан на TimeWeb
- [ ] Ubuntu 22.04 установлена
- [ ] SSH доступ работает
- [ ] Проект загружен на сервер
- [ ] Файл .env создан и заполнен
- [ ] Node.js 20.x установлен
- [ ] Зависимости установлены
- [ ] PM2 установлен и настроен
- [ ] Бот запущен и работает
- [ ] Автозапуск настроен
- [ ] Бот отвечает в Telegram

---

## 📞 Поддержка

### TimeWeb Support
- **24/7 чат:** в панели управления
- **Telegram:** @timeweb_ru
- **Email:** support@timeweb.ru

### Документация
- **TimeWeb:** https://timeweb.cloud/tutorials/nodejs
- **PM2:** https://pm2.keymetrics.io/docs/
- **Node.js:** https://nodejs.org/docs/

---

## 💡 Советы

1. **Регулярно делайте бэкапы базы данных:**
   ```bash
   cp finance.db finance.db.backup-$(date +%Y%m%d)
   ```

2. **Мониторьте логи на ошибки:**
   ```bash
   pm2 logs --err
   ```

3. **Следите за размером базы данных:**
   ```bash
   watch -n 60 'du -h finance.db'
   ```

4. **Настройте алерты в PM2:**
   ```bash
   pm2 install pm2-logrotate
   ```

---

**🎉 Готово! Ваш бот работает 24/7 на TimeWeb VPS!**
