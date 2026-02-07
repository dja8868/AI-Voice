module.exports = {
  apps: [
    {
      name: 'servicedesk-ai-backend',
      script: './server.js',
      cwd: './backend-server',
      instances: 'max',
      exec_mode: 'cluster',
      env: {
        NODE_ENV: 'production',
        PORT: 3001
      },
      env_production: {
        NODE_ENV: 'production',
        PORT: 3001
      },
      error_file: './logs/err.log',
      out_file: './logs/out.log',
      log_file: './logs/combined.log',
      time: true,
      max_memory_restart: '1G',
      watch: false,
      ignore_watch: ['node_modules', 'logs'],
      max_restarts: 10,
      min_uptime: '10s',
      listen_timeout: 5000,
      kill_timeout: 5000,
      autorestart: true,
      cron_restart: '0 2 * * *', // Restart at 2 AM daily
      vizion: false,
      post_update: ['npm install'],
      
      // Advanced features
      merge_logs: true,
      log_date_format: 'YYYY-MM-DD HH:mm:ss Z',
      
      // Graceful shutdown
      shutdown_with_message: true,
      wait_ready: true,
      
      // Monitoring
      instance_var: 'INSTANCE_ID',
      
      // Environment-specific settings
      env_development: {
        NODE_ENV: 'development',
        PORT: 3001,
        watch: true,
        watch_options: {
          followSymlinks: false
        }
      },
      env_staging: {
        NODE_ENV: 'staging',
        PORT: 3001
      }
    }
  ],

  deploy: {
    production: {
      user: 'deploy',
      host: 'your-production-server.com',
      ref: 'origin/main',
      repo: 'git@github.com:your-org/servicedesk-ai.git',
      path: '/var/www/servicedesk-ai',
      'post-deploy': 'npm install && pm2 reload ecosystem.config.js --env production',
      'pre-deploy-local': "echo 'Deploying to production'",
      'post-deploy-local': "echo 'Deployment complete'"
    },
    staging: {
      user: 'deploy',
      host: 'your-staging-server.com',
      ref: 'origin/develop',
      repo: 'git@github.com:your-org/servicedesk-ai.git',
      path: '/var/www/servicedesk-ai-staging',
      'post-deploy': 'npm install && pm2 reload ecosystem.config.js --env staging'
    }
  }
};
