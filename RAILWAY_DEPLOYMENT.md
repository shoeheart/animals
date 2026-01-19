# Railway Deployment Guide

This guide covers deploying Things v2 to Railway.

## Prerequisites

1. Railway account: https://railway.app
2. Railway CLI installed: `npm install -g @railway/cli`
3. Git repository with your code

## Initial Setup

### 1. Login to Railway

```bash
railway login
```

### 2. Create New Project

```bash
railway init
```

Choose a name like "things-v2"

### 3. Add PostgreSQL

```bash
railway add --plugin postgresql
```

Railway will automatically:
- Create a PostgreSQL database
- Set `DATABASE_URL` environment variable
- Connect it to your service

### 4. Add Redis

```bash
railway add --plugin redis
```

Railway will automatically:
- Create a Redis instance
- Set `REDIS_URL` environment variable
- Connect it to your service

### 5. Set Environment Variables

```bash
# Generate a new Rails master key
railway run rails secret

# Set it in Railway
railway variables set RAILS_MASTER_KEY=<generated-key>

# Set other required variables
railway variables set RAILS_ENV=production
railway variables set RACK_ENV=production
railway variables set RAILS_SERVE_STATIC_FILES=true
railway variables set RAILS_LOG_TO_STDOUT=true
```

### 6. Optional: Set Slack Webhook

```bash
railway variables set SLACK_WEBHOOK_URL=https://hooks.slack.com/services/YOUR/WEBHOOK/URL
```

## Deployment Configuration

### Create railway.json

This is already in your project root:

```json
{
  "$schema": "https://railway.app/railway.schema.json",
  "build": {
    "builder": "DOCKERFILE",
    "dockerfilePath": "Dockerfile"
  },
  "deploy": {
    "numReplicas": 1,
    "startCommand": "bundle exec puma -C config/puma.rb",
    "healthcheckPath": "/up",
    "healthcheckTimeout": 100,
    "restartPolicyType": "ON_FAILURE",
    "restartPolicyMaxRetries": 10
  }
}
```

### Create Procfile for Multiple Services

Railway needs separate services for web and worker:

**Procfile.web:**
```
web: bundle exec puma -C config/puma.rb
release: bundle exec rails db:migrate
```

**Procfile.worker:**
```
worker: bundle exec sidekiq -C config/sidekiq.yml
```

### Update Dockerfile for Production

The Dockerfile in your project is already production-ready.

## Deploy

### First Deployment

```bash
# Deploy from current directory
railway up

# Railway will:
# 1. Build your Docker image
# 2. Push to Railway
# 3. Start the web service
# 4. Run migrations (from release command)
```

### Add Worker Service

1. Go to Railway dashboard
2. Click on your project
3. Click "New Service"
4. Select "GitHub Repo" (same repo)
5. Configure:
   - Name: "things-v2-worker"
   - Start Command: `bundle exec sidekiq -C config/sidekiq.yml`
   - Environment: Link to same PostgreSQL and Redis

### Verify Deployment

```bash
# Check logs
railway logs

# Check web service is running
curl https://your-app.railway.app/up

# Should return "ok"
```

## Database Setup

### Run Migrations

```bash
railway run rails db:migrate
```

### Seed Database

```bash
railway run rails db:seed
```

### Access Rails Console

```bash
railway run rails console
```

## Monitoring

### View Logs

```bash
# Web service logs
railway logs --service=things-v2

# Worker logs
railway logs --service=things-v2-worker

# Follow logs in real-time
railway logs --follow
```

### Check Metrics

Visit your Railway dashboard to see:
- CPU usage
- Memory usage
- Request metrics
- Database connections

### Sidekiq Dashboard

Access Sidekiq web UI at:
```
https://your-app.railway.app/sidekiq
```

**Security Note**: In production, protect this route with authentication!

Update `config/routes.rb`:
```ruby
# Protect Sidekiq in production
if Rails.env.production?
  Sidekiq::Web.use Rack::Auth::Basic do |username, password|
    ActiveSupport::SecurityUtils.secure_compare(
      username, ENV['SIDEKIQ_USERNAME']
    ) &&
    ActiveSupport::SecurityUtils.secure_compare(
      password, ENV['SIDEKIQ_PASSWORD']
    )
  end
end

mount Sidekiq::Web => '/sidekiq'
```

Then set environment variables:
```bash
railway variables set SIDEKIQ_USERNAME=admin
railway variables set SIDEKIQ_PASSWORD=<strong-password>
```

## Custom Domain (Optional)

### Add Custom Domain

1. Go to Railway dashboard
2. Click on your service
3. Go to "Settings" tab
4. Under "Domains", click "Add Domain"
5. Enter your domain: `things.yourdomain.com`
6. Add CNAME record to your DNS:
   ```
   things.yourdomain.com -> <your-app>.railway.app
   ```

### SSL Certificate

Railway automatically provisions SSL certificates for custom domains.

## Environment-Specific Config

### Production Environment Variables

```bash
# Required
railway variables set RAILS_MASTER_KEY=<key>
railway variables set DATABASE_URL=<auto-set>
railway variables set REDIS_URL=<auto-set>

# Recommended
railway variables set RAILS_ENV=production
railway variables set RACK_ENV=production
railway variables set RAILS_SERVE_STATIC_FILES=true
railway variables set RAILS_LOG_TO_STDOUT=true
railway variables set WEB_CONCURRENCY=2
railway variables set RAILS_MAX_THREADS=5

# Optional
railway variables set SLACK_WEBHOOK_URL=<url>
railway variables set SIDEKIQ_CONCURRENCY=5
```

### Update config/environments/production.rb

Key settings for Railway:

```ruby
Rails.application.configure do
  # Serve static files from public/
  config.public_file_server.enabled = ENV['RAILS_SERVE_STATIC_FILES'].present?

  # Use Railway's DATABASE_URL
  # (already configured in database.yml)

  # Use Railway's REDIS_URL for ActionCable
  config.action_cable.url = ENV.fetch("CABLE_URL") { "wss://#{ENV['RAILWAY_PUBLIC_DOMAIN']}/cable" }
  config.action_cable.allowed_request_origins = [
    "https://#{ENV['RAILWAY_PUBLIC_DOMAIN']}",
    /https:\/\/.*\.railway\.app/
  ]

  # Use Redis for cache
  config.cache_store = :redis_cache_store, {
    url: ENV['REDIS_URL'],
    namespace: 'things-cache'
  }

  # Use Redis for sessions
  config.session_store :redis_store, {
    servers: [ENV['REDIS_URL']],
    expire_after: 90.days,
    key: '_things_session'
  }
end
```

## Scaling

### Vertical Scaling (More Resources)

1. Go to Railway dashboard
2. Click on your service
3. Click "Settings"
4. Under "Resources", upgrade to a higher tier

### Horizontal Scaling (More Replicas)

Update `railway.json`:
```json
{
  "deploy": {
    "numReplicas": 3
  }
}
```

Then deploy:
```bash
railway up
```

### Worker Scaling

Add more Sidekiq worker services:
1. Create new service
2. Same codebase
3. Start command: `bundle exec sidekiq -C config/sidekiq.yml -c 10`

## Troubleshooting

### View Recent Logs

```bash
railway logs --recent
```

### Connect to Database

```bash
# Get database connection string
railway variables get DATABASE_URL

# Connect with psql
railway run psql $DATABASE_URL
```

### Check Running Processes

```bash
railway run ps aux
```

### Restart Service

```bash
railway restart
```

### Rollback Deployment

```bash
railway rollback
```

## Cost Estimation

Railway pricing (as of 2024):
- **Hobby Plan**: $5/month
  - Includes $5 of usage
  - ~500 hours of service runtime
  - Good for small projects

- **Pro Plan**: $20/month
  - Includes $20 of usage
  - Everything in Hobby
  - Priority support

For Things v2, you'll need:
- 1 web service (~$5/mo)
- 1 worker service (~$5/mo)
- PostgreSQL (~free tier or $5/mo)
- Redis (~free tier or $5/mo)

**Total: ~$10-15/month**

Much cheaper than AWS! 🎉

## CI/CD with GitHub Actions

### Create .github/workflows/deploy.yml

```yaml
name: Deploy to Railway

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Install Railway CLI
        run: npm install -g @railway/cli
      
      - name: Deploy to Railway
        run: railway up --service=things-v2
        env:
          RAILWAY_TOKEN: ${{ secrets.RAILWAY_TOKEN }}
```

### Get Railway Token

```bash
railway token
```

Then add it to GitHub Secrets as `RAILWAY_TOKEN`.

## Backup Strategy

### Database Backups

Railway automatically backs up PostgreSQL databases.

To create manual backup:
```bash
railway run pg_dump $DATABASE_URL > backup.sql
```

To restore:
```bash
railway run psql $DATABASE_URL < backup.sql
```

### Scheduled Backups

Add a Sidekiq job to create backups:

```ruby
class DatabaseBackupJob < ApplicationJob
  def perform
    # Use Railway's backup API or pg_dump
    # Store in S3 or similar
  end
end
```

## Production Checklist

Before going live:

- [ ] Set RAILS_MASTER_KEY
- [ ] Run migrations
- [ ] Seed initial data
- [ ] Configure CORS for production domain
- [ ] Protect /sidekiq with authentication
- [ ] Test API endpoints
- [ ] Test Hotwire features
- [ ] Test background jobs
- [ ] Setup monitoring/alerts
- [ ] Configure custom domain
- [ ] Test SSL certificate
- [ ] Load test with realistic data
- [ ] Setup error tracking (Sentry, Rollbar, etc.)
- [ ] Configure SMTP for emails
- [ ] Test Slack integration

## Support

- Railway Docs: https://docs.railway.app
- Railway Discord: https://discord.gg/railway
- Railway Status: https://status.railway.app

## Alternative: Self-Host Migration to AWS Later

If you outgrow Railway, you can migrate to AWS:
1. Export database: `pg_dump`
2. Setup RDS PostgreSQL
3. Setup ElastiCache Redis
4. Deploy via ECS/Fargate or EC2
5. Use ALB for load balancing

But start with Railway - it's much simpler! 🚀
