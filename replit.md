# Overview

This is a Telegram-based financial management bot built with TypeScript. It tracks income, expenses, employee spending, disputes, and bank balances for team financial management. The bot uses a custom command parser (NOT OpenAI) for processing user commands and supports multi-user chat functionality.

The system is designed to run on any VPS with PostgreSQL and Node.js, with specific deployment documentation for platforms like Timeweb and Replit.

# User Preferences

Preferred communication style: Simple, everyday language.

# System Architecture

## Core Framework
- **Framework**: Mastra (TypeScript agent framework) - provides workflow orchestration, agents, and tools
- **Runtime**: Node.js 20+ with ES2022 modules
- **Language**: TypeScript with strict mode enabled

## Command Processing
- **Parser**: Custom command parser (`src/mastra/utils/commandParser.ts`) - NO AI/LLM dependency
- **Pattern**: Direct text pattern matching for financial commands
- Commands include: `/bank`, `/start`, `/help`, `+amount` (income), `-amount` (expense), `-Z/-M/-A` (employee expenses), `/dispute`, `/statistics*`

## Database Layer
- **ORM**: Drizzle ORM with dual-database support
- **Primary Storage**: PostgreSQL (for production)
- **Fallback**: LibSQL/SQLite (for development when DATABASE_URL not set)
- **Schema Strategy**: Conditional schema definition based on database type (pg-core vs sqlite-core)
- **Tables**:
  - `transactions`: Financial records with chat_id, type, amount, employee, note, user_name
  - `bank_balance`: Per-chat balance tracking
  - `user_states`: User interaction state management for multi-step flows

## Bot Interface
- **Platform**: Telegram Bot API
- **Integration**: Webhook-based (not polling)
- **Webhook Path**: `/webhooks/telegram/action`
- **Interaction Modes**:
  - Text commands (via custom parser)
  - Interactive buttons (inline keyboards for menus)
  - Callback queries for button interactions
  - Multi-step conversations with state management

## Workflow Engine
- **Engine**: Inngest workflows via Mastra
- **Purpose**: Process financial operations as typed, validated workflows
- **Features**: 
  - Step-based execution with suspend/resume capability
  - Input/output validation with Zod schemas
  - State persistence for human-in-the-loop operations
- **Key Workflow**: `financeWorkflow` - handles all bot commands

## State Management
- **Pattern**: Database-backed user state tracking
- **Storage**: `user_states` table
- **Use Cases**: Multi-step operations (expense entry, employee management)
- **State Clearing**: Automatic cleanup after operation completion

## Application Structure
- **Entry Point**: `src/mastra/index.ts` - Mastra configuration and initialization
- **Agents**: Finance agent defined but NOT actively used (agent exists for framework compatibility)
- **Tools**: 
  - `financeTool`: Database operations (add transactions, get balance, statistics)
- **Triggers**: Telegram webhook handler in `src/triggers/telegramTriggers.ts`
- **Utilities**:
  - Command parser for text-based commands
  - Button builders for Telegram inline keyboards
  - State manager for conversation flows

## Data Validation
- **Library**: Zod for runtime type checking
- **Scope**: Workflow inputs/outputs, command parameters, database schemas

## Logging
- **Library**: Pino logger via Mastra
- **Configuration**: Production-optimized JSON logging with ISO timestamps
- **Levels**: Debug, Info, Error

## Deployment Strategy
- **Bundler**: Mastra build system (uses esbuild internally)
- **Commands**:
  - `npm run dev`: Development server with hot reload
  - `npm run build`: Production bundle generation
- **Process Management**: PM2 recommended for production (24/7 uptime)
- **Environment**: Requires `TELEGRAM_BOT_TOKEN` and optional `DATABASE_URL`

# External Dependencies

## Third-Party Services

### Telegram Bot API
- **Purpose**: Primary user interface
- **Authentication**: Bot token from @BotFather
- **Configuration**: `TELEGRAM_BOT_TOKEN` environment variable
- **Setup**: Webhook must be configured pointing to `/webhooks/telegram/action`
- **API Calls**: sendMessage

### PostgreSQL Database
- **Purpose**: Primary data persistence
- **Version**: 14+
- **Connection**: Via `DATABASE_URL` environment variable
- **Driver**: node-postgres (pg) package
- **Fallback**: If DATABASE_URL not set, uses local SQLite file (`finance.db`)

### LibSQL/SQLite
- **Purpose**: Development/fallback database
- **Client**: `@libsql/client`
- **Storage**: File-based (`file:./finance.db`)
- **Use Case**: Local development when PostgreSQL unavailable

## NPM Packages

### Core Framework
- `@mastra/core`: Agent and workflow framework
- `@mastra/inngest`: Inngest workflow integration
- `@mastra/pg`: PostgreSQL integration for Mastra
- `@mastra/libsql`: LibSQL/SQLite integration
- `@mastra/loggers`: Logging infrastructure
- `inngest`: Background workflow execution engine

### Database & Validation
- `drizzle-orm`: Type-safe ORM
- `drizzle-kit`: Schema migrations
- `pg`: PostgreSQL client
- `@libsql/client`: SQLite client
- `zod`: Schema validation

### Utilities
- `dotenv`: Environment variable management
- `form-data`: Multipart form handling
- `tsx`: TypeScript execution
- `typescript`: TypeScript compiler

### Development Tools
- `mastra`: CLI for development server
- `prettier`: Code formatting
- `ts-node`: TypeScript execution (dev)

## Optional/Unused Dependencies
- **OpenAI SDK** (`@ai-sdk/openai`, `ai`): Installed but NOT required - agent exists for compatibility only
- **Slack integration** (`@slack/web-api`): Present in package.json but not actively used
- **Exa search** (`exa-js`): Not utilized in current implementation
- **MCP** (`@mastra/mcp`, `@mastra/memory`): Memory/context features not actively used
- **PDF Generation** (`pdfkit`, `@types/pdfkit`, `form-data`): PDF export functionality removed - no longer used