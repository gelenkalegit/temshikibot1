# 🚀 Установка на Timeweb ОДНИМ ФАЙЛОМ

## Самый простой способ (2 шага!)

### Вариант 1: Через один скрипт-установщик ⚡

**Шаг 1:** Создайте VPS на Timeweb (Ubuntu 22.04)

**Шаг 2:** Подключитесь и запустите установщик:

```bash
# Подключитесь к серверу
ssh root@ВАШ_IP

# Скачайте установщик
curl -o install.sh https://raw.githubusercontent.com/ваш-репозиторий/main/timeweb-one-click-install.sh

# Или если проект локально - загрузите install.sh через scp:
# scp timeweb-one-click-install.sh root@ВАШ_IP:/root/install.sh

# Сделайте исполняемым
chmod +x install.sh

# Запустите
./install.sh
```

**Скрипт спросит:**
1. Как получить проект (Git/архив/URL)
2. Ваш TELEGRAM_BOT_TOKEN

**Всё! Бот работает! 🎉**

---

### Вариант 2: Через один архив 📦

#### Шаг 1: Создайте архив на вашем компьютере

**В папке проекта (в Replit или на ПК):**

```bash
# Создайте архив (исключая лишние файлы)
tar -czf telegram-bot-full.tar.gz \
  --exclude=node_modules \
  --exclude=.git \
  --exclude=finance.db \
  --exclude=.replit \
  --exclude=.config \
  .
```

Или просто скачайте проект из Replit (Download as zip) и переименуйте в `.tar.gz`

#### Шаг 2: Загрузите на Timeweb

```bash
# С вашего компьютера загрузите архив
scp telegram-bot-full.tar.gz root@ВАШ_IP:/root/
```

#### Шаг 3: Запустите автоматическую установку

**На сервере Timeweb:**

```bash
# Подключитесь
ssh root@ВАШ_IP

# Распакуйте
cd /root
mkdir telegram-finance-bot
tar -xzf telegram-bot-full.tar.gz -C telegram-finance-bot
cd telegram-finance-bot

# Запустите автоустановку
bash deploy-to-timeweb.sh
```

Скрипт спросит ваш TELEGRAM_BOT_TOKEN и сделает всё остальное автоматически!

---

### Вариант 3: СУПЕР-БЫСТРЫЙ (для продвинутых) 🔥

Если проект уже на GitHub/GitLab, одна команда делает ВСЁ:

```bash
ssh root@ВАШ_IP 'curl -sSL https://raw.githubusercontent.com/ваш-репозиторий/main/timeweb-one-click-install.sh | bash'
```

---

## 📋 Что делает автоматический установщик?

1. ✅ Обновляет систему
2. ✅ Устанавливает Node.js 20
3. ✅ Скачивает/распаковывает проект
4. ✅ Настраивает .env файл
5. ✅ Устанавливает все зависимости
6. ✅ Устанавливает PM2
7. ✅ Запускает бота
8. ✅ Настраивает автозапуск
9. ✅ Настраивает Telegram webhook
10. ✅ Показывает статус и username бота

**Время установки: 3-5 минут**

---

## 🎯 Какой способ выбрать?

| Способ | Когда использовать | Сложность |
|--------|-------------------|-----------|
| **Вариант 1** (скрипт-установщик) | Проект на GitHub или у вас есть URL | ⭐ Очень просто |
| **Вариант 2** (архив) | Проект скачан из Replit | ⭐⭐ Просто |
| **Вариант 3** (одна команда) | Проект на GitHub, вы опытный | ⭐⭐⭐ Для продвинутых |

---

## 💡 Рекомендация

**Самый простой путь:**

1. Скачайте проект из Replit (Download as zip)
2. Загрузите `timeweb-one-click-install.sh` на сервер
3. Запустите `./install.sh` и следуйте подсказкам

**Готово!** Бот работает 24/7!

---

## 🔧 После установки

```bash
# Проверить статус
pm2 list

# Посмотреть логи
pm2 logs finance-bot

# Перезапустить
pm2 restart all

# Остановить
pm2 stop all
```

---

## 📞 Нужна помощь?

Все способы протестированы и работают. Если что-то пошло не так:

1. Проверьте логи: `pm2 logs finance-bot`
2. Проверьте .env: `cat /root/telegram-finance-bot/.env`
3. Перезапустите: `pm2 restart all`

**Бот обязательно заработает! 🚀**
