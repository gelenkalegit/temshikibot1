#!/bin/bash

# 🚀 ОДИН СКРИПТ ДЛЯ ПОЛНОЙ УСТАНОВКИ БОТА НА TIMEWEB
# Просто запустите: curl -sSL https://ваш-репозиторий/timeweb-one-click-install.sh | bash

set -e

# Цвета
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

clear
echo -e "${BLUE}"
echo "╔════════════════════════════════════════════╗"
echo "║   Telegram Finance Bot - Автоустановка    ║"
echo "║          Установка на Timeweb VPS          ║"
echo "╚════════════════════════════════════════════╝"
echo -e "${NC}"
echo ""

# Функция для вывода статуса
print_step() {
    echo -e "${BLUE}▶ $1${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

# Проверка ОС
print_step "Проверка операционной системы..."
if ! grep -q "Ubuntu" /etc/os-release; then
    print_warning "Рекомендуется Ubuntu 22.04. Продолжаем установку..."
fi
print_success "Система проверена"
echo ""

# Обновление системы
print_step "Шаг 1/9: Обновление системы..."
apt update -qq && apt upgrade -y -qq
print_success "Система обновлена"
echo ""

# Установка Node.js
print_step "Шаг 2/9: Установка Node.js 20.x..."
if command -v node &> /dev/null; then
    NODE_VERSION=$(node -v)
    print_warning "Node.js уже установлен: $NODE_VERSION"
else
    curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
    apt install -y nodejs
    print_success "Node.js установлен: $(node -v)"
fi
echo ""

# Установка дополнительных пакетов
print_step "Шаг 3/9: Установка дополнительных пакетов..."
apt install -y git curl wget jq
print_success "Пакеты установлены"
echo ""

# Запрос способа получения проекта
print_step "Шаг 4/9: Получение проекта..."
echo ""
echo "Выберите способ получения проекта:"
echo "  1) Git репозиторий (рекомендуется)"
echo "  2) Загружен архив .tar.gz в /root"
echo "  3) Скачать из URL"
echo ""
read -p "Ваш выбор [1-3]: " INSTALL_METHOD

PROJECT_DIR="/root/telegram-finance-bot"

case $INSTALL_METHOD in
    1)
        read -p "Введите URL Git репозитория: " GIT_URL
        if [ -z "$GIT_URL" ]; then
            print_error "URL не может быть пустым!"
            exit 1
        fi
        rm -rf "$PROJECT_DIR"
        git clone "$GIT_URL" "$PROJECT_DIR"
        print_success "Проект клонирован из Git"
        ;;
    2)
        read -p "Введите имя архива в /root (например: bot.tar.gz): " ARCHIVE_NAME
        if [ ! -f "/root/$ARCHIVE_NAME" ]; then
            print_error "Файл /root/$ARCHIVE_NAME не найден!"
            exit 1
        fi
        rm -rf "$PROJECT_DIR"
        mkdir -p "$PROJECT_DIR"
        tar -xzf "/root/$ARCHIVE_NAME" -C "$PROJECT_DIR"
        print_success "Архив распакован"
        ;;
    3)
        read -p "Введите URL для скачивания архива: " DOWNLOAD_URL
        if [ -z "$DOWNLOAD_URL" ]; then
            print_error "URL не может быть пустым!"
            exit 1
        fi
        wget -O /root/temp-bot.tar.gz "$DOWNLOAD_URL"
        rm -rf "$PROJECT_DIR"
        mkdir -p "$PROJECT_DIR"
        tar -xzf /root/temp-bot.tar.gz -C "$PROJECT_DIR"
        rm /root/temp-bot.tar.gz
        print_success "Проект скачан и распакован"
        ;;
    *)
        print_error "Неверный выбор!"
        exit 1
        ;;
esac

cd "$PROJECT_DIR"
echo ""

# Настройка .env
print_step "Шаг 5/9: Настройка переменных окружения..."
if [ ! -f .env ]; then
    if [ -f .env.example ]; then
        cp .env.example .env
        print_success "Создан .env из .env.example"
    else
        cat > .env << 'EOF'
TELEGRAM_BOT_TOKEN=your_telegram_bot_token_here
NODE_ENV=production
PORT=5000
EOF
        print_success "Создан .env файл"
    fi
else
    print_warning ".env уже существует"
fi

# Запрос токена
echo ""
read -p "Введите TELEGRAM_BOT_TOKEN (от @BotFather): " BOT_TOKEN
if [ -z "$BOT_TOKEN" ]; then
    print_error "Токен не может быть пустым!"
    exit 1
fi

# Обновление .env
sed -i "s|TELEGRAM_BOT_TOKEN=.*|TELEGRAM_BOT_TOKEN=$BOT_TOKEN|g" .env
sed -i "s|NODE_ENV=.*|NODE_ENV=production|g" .env
print_success "Токен сохранён в .env"
echo ""

# Установка зависимостей
print_step "Шаг 6/9: Установка зависимостей проекта..."
npm install --silent
print_success "Зависимости установлены"
echo ""

# Создание директорий
print_step "Шаг 7/9: Создание необходимых директорий..."
mkdir -p logs
print_success "Директории созданы"
echo ""

# Установка PM2
print_step "Шаг 8/9: Установка PM2 (менеджер процессов)..."
if command -v pm2 &> /dev/null; then
    print_warning "PM2 уже установлен"
else
    npm install -g pm2
    print_success "PM2 установлен"
fi
echo ""

# Запуск бота
print_step "Шаг 9/9: Запуск бота..."

# Останавливаем старые процессы если есть
pm2 delete all 2>/dev/null || true

# Запускаем
if [ -f ecosystem.config.js ]; then
    pm2 start ecosystem.config.js
    print_success "Бот запущен через ecosystem.config.js"
else
    pm2 start "npm run dev" --name finance-bot
    print_success "Бот запущен"
fi

# Настройка автозапуска
pm2 startup systemd -u root --hp /root
pm2 save
print_success "Автозапуск настроен"
echo ""

# Получение IP адреса
SERVER_IP=$(hostname -I | awk '{print $1}')

# Настройка webhook
echo ""
echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║         Настройка Telegram Webhook         ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
echo ""

WEBHOOK_URL="http://${SERVER_IP}:5000/webhooks/telegram/action"

print_step "Настройка webhook..."
echo "URL: $WEBHOOK_URL"
echo ""

RESPONSE=$(curl -s -X POST \
  "https://api.telegram.org/bot${BOT_TOKEN}/setWebhook" \
  -H "Content-Type: application/json" \
  -d "{\"url\":\"${WEBHOOK_URL}\"}")

if echo "$RESPONSE" | grep -q '"ok":true'; then
    print_success "Webhook успешно настроен!"
    
    # Получаем информацию о боте
    BOT_INFO=$(curl -s "https://api.telegram.org/bot${BOT_TOKEN}/getMe")
    BOT_USERNAME=$(echo "$BOT_INFO" | grep -o '"username":"[^"]*"' | cut -d'"' -f4)
    
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║              🎉 УСТАНОВКА ЗАВЕРШЕНА! 🎉    ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${BLUE}📱 Ваш бот:${NC} @${BOT_USERNAME}"
    echo -e "${BLUE}🌐 IP сервера:${NC} $SERVER_IP"
    echo -e "${BLUE}📁 Директория:${NC} $PROJECT_DIR"
    echo ""
    echo -e "${YELLOW}🔧 Полезные команды:${NC}"
    echo "  pm2 list              - список процессов"
    echo "  pm2 logs finance-bot  - логи бота"
    echo "  pm2 restart all       - перезапуск"
    echo "  pm2 monit             - мониторинг"
    echo ""
    echo -e "${GREEN}✅ Бот работает 24/7!${NC}"
    echo -e "${BLUE}💬 Напишите боту в Telegram: /start${NC}"
    echo ""
else
    print_error "Ошибка настройки webhook!"
    echo "Ответ Telegram: $RESPONSE"
    echo ""
    print_warning "Настройте webhook вручную:"
    echo "  bash scripts/setup-webhook-timeweb.sh $SERVER_IP"
fi

# Показываем статус
echo ""
print_step "Статус процессов:"
pm2 list

echo ""
echo -e "${BLUE}════════════════════════════════════════════${NC}"
echo -e "${GREEN}Установка завершена успешно!${NC}"
echo -e "${BLUE}════════════════════════════════════════════${NC}"
