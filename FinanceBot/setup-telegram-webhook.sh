#!/bin/bash

# Скрипт для настройки Telegram webhook

# Проверяем наличие TELEGRAM_BOT_TOKEN
if [ -z "$TELEGRAM_BOT_TOKEN" ]; then
    echo "❌ Ошибка: TELEGRAM_BOT_TOKEN не установлен"
    echo "Установите токен: export TELEGRAM_BOT_TOKEN=your_token_here"
    exit 1
fi

# Получаем URL Replit
if [ -n "$REPLIT_DOMAINS" ]; then
    # В продакшене используем первый домен
    WEBHOOK_URL="https://$(echo $REPLIT_DOMAINS | cut -d',' -f1)/webhooks/telegram/action"
else
    # В dev окружении используем Replit dev URL
    REPL_SLUG="${REPL_SLUG:-repl}"
    REPL_OWNER="${REPL_OWNER:-user}"
    WEBHOOK_URL="https://${REPL_SLUG}.${REPL_OWNER}.repl.co/webhooks/telegram/action"
fi

echo "🔧 Настройка Telegram webhook..."
echo "📍 Webhook URL: $WEBHOOK_URL"
echo ""

# Устанавливаем webhook
RESPONSE=$(curl -s -X POST \
  "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/setWebhook" \
  -H "Content-Type: application/json" \
  -d "{\"url\":\"${WEBHOOK_URL}\"}")

echo "📤 Ответ Telegram:"
echo "$RESPONSE" | jq '.' 2>/dev/null || echo "$RESPONSE"
echo ""

# Проверяем статус webhook
echo "🔍 Проверка статуса webhook..."
STATUS=$(curl -s "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/getWebhookInfo")
echo "$STATUS" | jq '.' 2>/dev/null || echo "$STATUS"
echo ""

echo "✅ Готово! Теперь попробуйте написать боту в Telegram."
echo "💡 Доступные команды: /bank, +1000, -500, /statistics"
