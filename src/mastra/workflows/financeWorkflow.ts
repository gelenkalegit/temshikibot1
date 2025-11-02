import { createStep, createWorkflow } from "../inngest";
import { z } from "zod";
import { RuntimeContext } from "@mastra/core/runtime-context";
import { parseFinanceCommand } from "../utils/commandParser";
import { financeTool } from "../tools/financeTool";
import { broadcastNotification, type TransactionNotification } from "../utils/notifications";

const processFinanceMessageInputSchema = z.object({
  message: z.string().describe("Сообщение от пользователя"),
  chatId: z.string().describe("ID чата Telegram"),
  userId: z.string().optional().describe("ID пользователя Telegram"),
  userName: z.string().optional().describe("Имя пользователя Telegram"),
});

const processFinanceMessageOutputSchema = z.object({
  response: z.string().describe("Ответ бота"),
  success: z.boolean().describe("Успешно ли выполнена команда"),
});

const processFinanceMessage = createStep({
  id: "process-finance-message",
  description: "Обрабатывает финансовую команду от пользователя",
  
  inputSchema: processFinanceMessageInputSchema,
  outputSchema: processFinanceMessageOutputSchema,
  
  execute: async ({ inputData, mastra }) => {
    const logger = mastra?.getLogger();
    logger?.info('💬 [FinanceWorkflow] Processing message', { 
      message: inputData.message,
      chatId: inputData.chatId 
    });

    try {
      logger?.info('⚡ [FinanceWorkflow] Parsing command');
      
      // Парсим команду
      const parsedCommand = parseFinanceCommand(inputData.message);
      
      logger?.info('✅ [FinanceWorkflow] Command parsed', { 
        action: parsedCommand.action,
        amount: parsedCommand.amount,
        employee: parsedCommand.employee
      });
      
      // Если команда неизвестна, возвращаем ошибку
      if (parsedCommand.action === 'unknown') {
        return {
          response: parsedCommand.error || "Неизвестная команда",
          success: false,
        };
      }
      
      // Выполняем команду через financeTool
      logger?.info('💰 [FinanceWorkflow] Executing finance tool');
      
      const result = await financeTool.execute({
        context: {
          action: parsedCommand.action as any,
          chatId: inputData.chatId,
          amount: parsedCommand.amount,
          employee: parsedCommand.employee,
          note: parsedCommand.note,
          userName: inputData.userName || "Пользователь",
        },
        mastra,
        runtimeContext: new RuntimeContext(),
      });
      
      logger?.info('✅ [FinanceWorkflow] Finance tool executed', { 
        success: result.success 
      });
      
      // Отправляем уведомления если нужно
      if (result.success && result.notificationData?.shouldNotify) {
        logger?.info('📢 [FinanceWorkflow] Broadcasting notification', {
          chatId: inputData.chatId,
          userId: inputData.userId
        });
        
        const notification: TransactionNotification = {
          type: result.notificationData.type as any,
          amount: result.notificationData.amount!,
          employee: result.notificationData.employee,
          note: result.notificationData.note,
          userName: result.notificationData.userName!,
          newBalance: result.notificationData.newBalance,
        };
        
        await broadcastNotification(
          notification, 
          inputData.userId || '', 
          inputData.chatId
        );
        logger?.info('✅ [FinanceWorkflow] Notification sent to chat', {
          chatId: inputData.chatId
        });
      }
      
      return {
        response: result.message,
        success: result.success,
      };
    } catch (error) {
      logger?.error('❌ [FinanceWorkflow] Error processing message', { 
        error: String(error) 
      });
      
      return {
        response: "Произошла ошибка при обработке команды. Попробуйте еще раз.",
        success: false,
      };
    }
  },
});

export const financeWorkflow = createWorkflow({
  id: "finance-workflow",
  inputSchema: processFinanceMessageInputSchema,
  outputSchema: processFinanceMessageOutputSchema,
})
  // @ts-expect-error - Step schema types mismatch but runtime works correctly
  .then(processFinanceMessage)
  .commit();
