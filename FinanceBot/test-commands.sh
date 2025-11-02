#!/bin/bash

# Скрипт для тестирования всех команд финансового бота

BASE_URL="http://localhost:5000"
WEBHOOK_URL="$BASE_URL/webhooks/telegram/action"
CHAT_ID="12345678"
USER_ID="87654321"
USERNAME="testuser"

# Цвета для вывода
GREEN='\033[0:32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Функция для отправки команды
send_command() {
  local command=$1
  local description=$2
  
  echo -e "\n${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  echo -e "${YELLOW}Тест: $description${NC}"
  echo -e "${YELLOW}Команда: $command${NC}"
  echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  
  response=$(curl -s -X POST "$WEBHOOK_URL" \
    -H "Content-Type: application/json" \
    -d "{
      \"message\": {
        \"message_id\": $RANDOM,
        \"from\": {
          \"id\": $USER_ID,
          \"username\": \"$USERNAME\"
        },
        \"chat\": {
          \"id\": $CHAT_ID,
          \"type\": \"private\"
        },
        \"text\": \"$command\"
      }
    }")
  
  echo -e "${GREEN}Ответ: $response${NC}"
  sleep 2
}

echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  ЗАПУСК ТЕСТОВ ФИНАНСОВОГО БОТА${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"

# 1. Команды помощи
echo -e "\n${YELLOW}▶ РАЗДЕЛ 1: Команды помощи${NC}"
send_command "/start" "Команда /start"
send_command "/help" "Команда /help"

# 2. Команды управления банком
echo -e "\n${YELLOW}▶ РАЗДЕЛ 2: Управление банком${NC}"
send_command "/bank 1000000" "Установить баланс: 1,000,000"
send_command "/bank" "Показать текущий баланс"
send_command "/bank 500000.50" "Обновить баланс: 500,000.50"
send_command "/bank" "Показать обновленный баланс"

# 3. Операции с прибылью
echo -e "\n${YELLOW}▶ РАЗДЕЛ 3: Операции с прибылью${NC}"
send_command "+50000" "Добавить прибыль: 50,000 (без заметки)"
send_command "+75000 оплата от клиента" "Добавить прибыль: 75,000 с заметкой"
send_command "+100000.75 большой заказ" "Добавить прибыль: 100,000.75 с заметкой"
send_command "/bank" "Проверить баланс после прибыли"

# 4. Общие расходы
echo -e "\n${YELLOW}▶ РАЗДЕЛ 4: Общие расходы${NC}"
send_command "-10000" "Расход: 10,000 (без заметки)"
send_command "-15000 аренда офиса" "Расход: 15,000 - аренда"
send_command "-5000.50 канцтовары" "Расход: 5,000.50 - канцтовары"
send_command "/bank" "Проверить баланс после расходов"

# 5. Расходы сотрудников
echo -e "\n${YELLOW}▶ РАЗДЕЛ 5: Расходы сотрудников${NC}"
send_command "-Z5000" "Расход ZY: 5,000 (без заметки)"
send_command "-Z3000 аванс" "Расход ZY: 3,000 - аванс"
send_command "-M7000 зарплата" "Расход MIO: 7,000 - зарплата"
send_command "-M2500.50 премия" "Расход MIO: 2,500.50 - премия"
send_command "-A4000 командировка" "Расход AO: 4,000 - командировка"
send_command "-A1500.25 расходы" "Расход AO: 1,500.25 - расходы"

# 6. Закрытие споров
echo -e "\n${YELLOW}▶ РАЗДЕЛ 6: Закрытие споров${NC}"
send_command "/dispute 20000" "Закрыть спор: 20,000 (без заметки)"
send_command "/dispute 15000 возврат клиенту" "Закрыть спор: 15,000 с заметкой"
send_command "/dispute 10000.50 ошибка в заказе" "Закрыть спор: 10,000.50 с заметкой"

# 7. Статистика
echo -e "\n${YELLOW}▶ РАЗДЕЛ 7: Команды статистики${NC}"
send_command "/statistics" "Общая статистика"
send_command "/statistics_income" "Статистика прибыли"
send_command "/statistics_expense" "Статистика расходов"
send_command "/statistics_disputes" "Статистика споров"
send_command "/statistics_employees" "Расходы сотрудников"

# 8. Тестирование неверных команд
echo -e "\n${YELLOW}▶ РАЗДЕЛ 8: Тестирование ошибок${NC}"
send_command "/bank неверноечисло" "Неверный формат суммы в /bank"
send_command "+abc" "Неверный формат суммы в прибыли"
send_command "-xyz" "Неверный формат суммы в расходе"
send_command "/dispute" "Команда /dispute без суммы"
send_command "неизвестнаякоманда" "Неизвестная команда"

echo -e "\n${GREEN}═══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  ВСЕ ТЕСТЫ ЗАВЕРШЕНЫ!${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}\n"
