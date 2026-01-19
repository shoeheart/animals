# Quick Start Guide

Get Things v2 running in 5 minutes!

## Prerequisites

- Docker Desktop installed and running
- Terminal access
- That's it!

## Step 1: Clone and Setup (2 minutes)

```bash
# Navigate to the project
cd things-v2

# Make setup script executable (if not already)
chmod +x setup.sh

# Run the setup (this will take a minute or two)
./setup.sh
```

The setup script will:
- ✅ Create .env file from template
- ✅ Build Docker images
- ✅ Start PostgreSQL and Redis
- ✅ Install Rails and all dependencies
- ✅ Initialize Sorbet, GraphQL, RSpec
- ✅ Setup Tailwind CSS

## Step 2: Start the Application (1 minute)

```bash
# Start all services
docker-compose up
```

You'll see logs from:
- PostgreSQL database
- Redis
- Rails web server (port 3000)
- Sidekiq background worker

Leave this running in your terminal.

## Step 3: Setup Database (1 minute)

Open a new terminal window and run:

```bash
# Create and setup database
docker-compose exec web rails db:create
docker-compose exec web rails db:migrate
docker-compose exec web rails db:seed
```

This will:
- Create development and test databases
- Run all migrations
- Seed initial data (species, toy types, sample animals)
- Start background jobs

## Step 4: Open the Application (1 minute)

Open your browser and visit:

### Web Interface (Hotwire)
http://localhost:3000

You should see:
- Dashboard with live statistics
- Animals list
- Adoption interface

### GraphQL Playground
http://localhost:3000/graphiql

Try this query:
```graphql
{
  animals {
    id
    name
    species {
      name
    }
    adopted
  }
}
```

### Sidekiq Dashboard
http://localhost:3000/sidekiq

Monitor background jobs and queues.

### REST API
http://localhost:3000/api/v1/animals

You should see JSON response with all animals.

## What's Running?

When you run `docker-compose up`, you get:

1. **PostgreSQL** (port 5432)
   - Development database
   - Persistent storage

2. **Redis** (port 6379)
   - Job queue for Sidekiq
   - ActionCable pub/sub
   - Cache store

3. **Rails Web Server** (port 3000)
   - Hotwire web interface
   - REST API at /api/v1
   - GraphQL at /graphql

4. **Sidekiq Worker**
   - Background job processing
   - Scheduled recurring jobs
   - Slack notifications

## Common Commands

### View Logs
```bash
# All services
docker-compose logs -f

# Just web server
docker-compose logs -f web

# Just Sidekiq
docker-compose logs -f sidekiq
```

### Rails Console
```bash
docker-compose exec web rails console
```

### Run Tests
```bash
docker-compose exec web rspec
```

### Type Check with Sorbet
```bash
docker-compose exec web srb tc
```

### Database Commands
```bash
# Run migrations
docker-compose exec web rails db:migrate

# Rollback last migration
docker-compose exec web rails db:rollback

# Reset database (WARNING: deletes all data!)
docker-compose exec web rails db:reset

# Seed data
docker-compose exec web rails db:seed
```

### Stop Everything
```bash
# Stop but keep data
docker-compose down

# Stop and delete all data
docker-compose down -v
```

### Restart After Code Changes
```bash
# Restart web server
docker-compose restart web

# Restart Sidekiq
docker-compose restart sidekiq

# Restart everything
docker-compose restart
```

## Troubleshooting

### Port 3000 Already in Use
```bash
# Find what's using port 3000
lsof -i :3000

# Kill the process
kill -9 <PID>

# Or use a different port
# Edit docker-compose.yml and change "3000:3000" to "3001:3000"
```

### Database Connection Error
```bash
# Make sure PostgreSQL is healthy
docker-compose ps

# Restart database
docker-compose restart db

# Check logs
docker-compose logs db
```

### Sidekiq Not Processing Jobs
```bash
# Check Sidekiq logs
docker-compose logs sidekiq

# Make sure Redis is running
docker-compose ps redis

# Restart Sidekiq
docker-compose restart sidekiq
```

### Bundle Install Errors
```bash
# Rebuild the Docker image
docker-compose down
docker-compose build --no-cache
docker-compose up
```

### Asset/CSS Not Loading
```bash
# Rebuild Tailwind CSS
docker-compose exec web rails tailwindcss:build

# Or watch for changes
docker-compose exec web rails tailwindcss:watch
```

## Next Steps

Now that you have it running:

1. **Explore the Web UI**
   - Visit http://localhost:3000
   - Create a new animal
   - Adopt an animal
   - Watch the dashboard update in real-time

2. **Test the APIs**
   - Try GraphQL queries at http://localhost:3000/graphiql
   - Test REST endpoints at http://localhost:3000/api/v1/animals
   - Use curl or Postman to test API endpoints

3. **Watch Background Jobs**
   - Visit http://localhost:3000/sidekiq
   - Watch new animals appear automatically
   - See adoptions process
   - Monitor job statistics

4. **Start Development**
   - Read PROJECT_STRUCTURE.md for architecture
   - Read CLAUDE_CODE_GUIDE.md for next steps
   - Start adding features with Claude Code!

## Development Workflow

Here's a typical development workflow:

```bash
# Morning: Start everything
docker-compose up

# In another terminal: Make changes to code
# Edit app/controllers/web/animals_controller.rb
# Save the file

# The change is automatically reflected (code is mounted as volume)
# Refresh browser to see changes

# Add a migration
docker-compose exec web rails generate migration AddColorToAnimals color:string
docker-compose exec web rails db:migrate

# Run tests
docker-compose exec web rspec

# Type check
docker-compose exec web srb tc

# Evening: Stop everything
docker-compose down
```

## Ready for Development!

You now have:
- ✅ Fully functional local development environment
- ✅ Database with seed data
- ✅ Background jobs running
- ✅ Web UI with Hotwire
- ✅ REST and GraphQL APIs
- ✅ Type checking with Sorbet
- ✅ Test suite ready to run

Start coding! Use Claude Code to build new features. 🚀

## Need Help?

- Check PROJECT_STRUCTURE.md for architecture details
- Read CLAUDE_CODE_GUIDE.md for development workflow
- Read RAILWAY_DEPLOYMENT.md for deployment
- Check docker-compose logs for errors
- Ask Claude Code for help!
