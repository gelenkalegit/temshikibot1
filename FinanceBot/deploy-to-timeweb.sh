#!/bin/bash

# 🚀 Скрипт автоматического развертывания Telegram Finance Bot на TimeWeb VPS
# Просто запустите: bash deploy-to-timeweb.sh

set -e  # Остановка при ошибке

echo "🚀 Начинаем развертывание Telegram Finance Bot на TimeWeb..."
echo ""

# Цвета для вывода
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 1. Обновление системы
echo -e "${BLUE}📦 Шаг 1/8: Обновление системы...${NC}"
apt update && apt upgrade -y

# 2. Установка Node.js 20.x
echo -e "${BLUE}📦 Шаг 2/8: Установка Node.js 20.x...${NC}"
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt install -y nodejs

echo -e "${GREEN}✅ Node.js установлен:${NC}"
node -v
npm -v
echo ""

# 3. Установка Git
echo -e "${BLUE}📦 Шаг 3/8: Установка Git...${NC}"
apt install -y git

# 4. Создание директории проекта
echo -e "${BLUE}📦 Шаг 4/8: Создание директории проекта...${NC}"
mkdir -p /root/finance-bot
cd /root/finance-bot

# 5. Установка зависимостей проекта
echo -e "${BLUE}📦 Шаг 5/8: Установка зависимостей...${NC}"
npm install

# 6. Создание директории для логов
echo -e "${BLUE}📦 Шаг 6/8: Создание директории для логов...${NC}"
mkdir -p /root/finance-bot/logs

# 7. Установка PM2
echo -e "${BLUE}📦 Шаг 7/8: Установка PM2 (менеджер процессов)...${NC}"
npm install -g pm2

# 8. Запуск бота
echo -e "${BLUE}📦 Шаг 8/8: Запуск бота...${NC}"

# Проверка наличия .env файла
if [ ! -f .env ]; then
    echo -e "${RED}⚠️  Файл .env не найден!${NC}"
    echo -e "${BLUE}Создаю шаблон .env файла...${NC}"
    cat > .env << 'EOF'
# Telegram Bot Token (получите от @BotFather в Telegram)
TELEGRAM_BOT_TOKEN=your_telegram_bot_token_here

# Окружение
NODE_ENV=production

# Порт (по умолчанию 5000)
PORT=5000
EOF
    echo -e "${RED}❌ ВНИМАНИЕ: Заполните файл .env вашими данными!${NC}"
    echo -e "${BLUE}Отредактируйте файл: nano /root/finance-bot/.env${NC}"
    echo -e "${BLUE}После заполнения запустите бота: pm2 start ecosystem.config.js${NC}"
    exit 1
fi

# Запуск через PM2
pm2 start ecosystem.config.js

# Настройка автозапуска
pm2 startup
pm2 save

echo ""
echo -e "${GREEN}✅ Развертывание завершено!${NC}"
echo ""

# Получаем IP адрес сервера
SERVER_IP=$(hostname -I | awk '{print $1}')

echo -e "${BLUE}🔧 ВАЖНЫЙ ШАГ: Настройка Telegram webhook${NC}"
echo ""
echo "Для работы бота необходимо настроить webhook."
echo "Выполните команду:"
echo ""
echo -e "${GREEN}  bash scripts/setup-webhook-timeweb.sh ${SERVER_IP}${NC}"
echo ""
echo "Или вручную укажите IP адрес/домен вашего сервера:"
echo -e "${GREEN}  bash scripts/setup-webhook-timeweb.sh${NC}"
echo ""
echo -e "${BLUE}📊 Полезные команды:${NC}"
echo "  pm2 list              - список процессов"
echo "  pm2 logs finance-bot  - логи бота"
echo "  pm2 restart all       - перезапуск"
echo "  pm2 monit             - мониторинг"
echo ""
echo -e "${GREEN}🎉 Установка завершена!${NC}"
echo -e "${BLUE}📖 Полная инструкция: QUICK_START_TIMEWEB.md${NC}"
