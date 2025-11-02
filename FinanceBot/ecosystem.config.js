module.exports = {
  apps: [
    {
      name: 'inngest-server',
      script: './scripts/inngest.sh',
      cwd: './',
      instances: 1,
      autorestart: true,
      watch: false,
      max_memory_restart: '300M',
      env: {
        NODE_ENV: 'production',
      },
      error_file: './logs/inngest-error.log',
      out_file: './logs/inngest-out.log',
      log_date_format: 'YYYY-MM-DD HH:mm:ss Z',
      merge_logs: true,
    },
    {
      name: 'finance-bot',
      script: 'npm',
      args: 'run dev',
      cwd: './',
      instances: 1,
      autorestart: true,
      watch: false,
      max_memory_restart: '500M',
      env: {
        NODE_ENV: 'production',
      },
      error_file: './logs/finance-bot-error.log',
      out_file: './logs/finance-bot-out.log',
      log_date_format: 'YYYY-MM-DD HH:mm:ss Z',
      merge_logs: true,
      // Задержка запуска бота после Inngest
      wait_ready: true,
      listen_timeout: 10000,
    }
  ]
};
