# Getting Started with Things v2

Welcome! This is your complete guide to building a modern Rails application with Claude and Claude Code.

## What You're Building

A full-featured web application demonstrating:
- **Dual-mode architecture**: Hotwire web UI + REST/GraphQL APIs
- **Type safety**: Sorbet (Ruby) + TypeScript (JavaScript)
- **Real-time updates**: Turbo Streams + ActionCable
- **Background jobs**: Sidekiq with recurring tasks
- **Multi-platform ready**: Web interface + mobile-friendly APIs
- **Production ready**: Docker, Railway deployment, monitoring

## Your Development Tools

### 1. Claude Chat (claude.ai) - For Architecture & Planning
**Use for:**
- Architectural decisions
- Design discussions  
- Code reviews
- Debugging complex issues
- Learning new concepts

**Example questions:**
- "Should I use a service object or put this logic in the model?"
- "What's the best way to structure my GraphQL schema?"
- "How should I handle authentication for the API?"

### 2. Claude Code - For Implementation
**Use for:**
- Generating code files
- Running commands
- Running tests
- Database migrations
- Iterative development

**Example prompts:**
- "Generate the Animal model with Sorbet signatures"
- "Create the REST API controller for animals"
- "Run the test suite and fix any failures"

## Step-by-Step Setup

### Phase 0: Prerequisites (5 minutes)

**Install Docker Desktop for Mac:**
1. Download from https://www.docker.com/products/docker-desktop
2. Install and start Docker Desktop
3. Verify: `docker --version`

**Clone this repository:**
```bash
git clone <your-repo-url>
cd things-v2
```

### Phase 1: Initial Setup (10 minutes)

**Option A: Quick Start (Recommended)**
```bash
# Make setup script executable
chmod +x setup.sh

# Run the setup
./setup.sh
```

**Option B: Using Make**
```bash
make setup
```

**Option C: Manual Setup**
```bash
# Copy environment file
cp .env.example .env

# Build and start services
docker-compose up --build -d db redis

# Wait for services to be ready (about 30 seconds)
sleep 30

# Install Rails (if not present)
docker-compose run --rm web rails new . --force --database=postgresql

# Install dependencies
docker-compose run --rm web bundle install
```

### Phase 2: Start Development Environment (2 minutes)

```bash
# Start all services
make up
# or: docker-compose up

# In another terminal, setup database
make db-create migrate seed
# or: docker-compose exec web rails db:create db:migrate db:seed
```

You should see:
```
✓ PostgreSQL started
✓ Redis started  
✓ Rails server started on port 3000
✓ Sidekiq worker started
```

### Phase 3: Verify Everything Works (5 minutes)

**1. Check Web Interface:**
```bash
open http://localhost:3000
```

**2. Check GraphQL:**
```bash
open http://localhost:3000/graphiql
```

Try this query:
```graphql
{
  animals {
    id
    name
  }
}
```

**3. Check Sidekiq:**
```bash
open http://localhost:3000/sidekiq
```

**4. Check API:**
```bash
curl http://localhost:3000/api/v1/animals
```

If all four work, you're ready to develop! 🎉

## Development Workflow

### Morning Routine

```bash
# Start services
make up

# Check everything is running
make logs
```

### Making Changes

**Using Claude Chat (Here):**
1. Discuss what you want to build
2. Get architectural guidance
3. Review approach

**Using Claude Code:**
1. Generate the code
2. Run tests
3. Fix issues
4. Commit

**Example Flow:**

*In Claude Chat:*
> "I want to add a feature where people can leave reviews for animals. What's the best way to structure this?"

Claude suggests:
- Review model with rating and comment
- Association with Person and Animal
- Service object for validation
- API endpoint for mobile apps

*In Claude Code:*
> "Generate a Review model with person:references, animal:references, rating:integer (1-5), comment:text, and Sorbet signatures"

Claude Code creates the model, migration, tests, and runs them.

### Evening Routine

```bash
# Stop services (keeps data)
make down

# Or if you want to clean everything
make clean  # WARNING: deletes all data
```

## Key Files & Directories

### Documentation
- `README.md` - Project overview
- `QUICK_START.md` - Fast setup guide
- `PROJECT_STRUCTURE.md` - Architecture deep dive
- `CLAUDE_CODE_GUIDE.md` - Step-by-step development guide
- `RAILWAY_DEPLOYMENT.md` - Production deployment

### Configuration
- `docker-compose.yml` - Local development setup
- `Dockerfile` - Container configuration
- `Gemfile` - Ruby dependencies
- `package.json` - JavaScript dependencies
- `.env.example` - Environment variables template
- `Makefile` - Helpful commands

### Code Structure (once generated)
```
app/
├── controllers/
│   ├── web/          # Hotwire HTML controllers
│   └── api/v1/       # JSON API controllers
├── models/           # Database models (Sorbet typed)
├── services/         # Business logic
├── jobs/             # Background jobs
├── components/       # ViewComponents
├── graphql/          # GraphQL schema
├── javascript/       # TypeScript Stimulus controllers
└── views/web/        # Hotwire ERB templates
```

## Common Tasks

### Generate a New Model
```bash
# Using Claude Code (recommended)
"Generate a Review model with rating:integer, comment:text, 
person:references, animal:references, and Sorbet signatures"

# Or manually
make bash
rails generate model Review rating:integer comment:text person:references animal:references
rails db:migrate
```

### Run Tests
```bash
make test              # All tests
make test-models       # Just models
make test-api          # Just API
make coverage          # With coverage report
```

### Type Checking
```bash
make typecheck         # Run Sorbet
make lint              # Run RuboCop
make format            # Auto-fix RuboCop issues
```

### Database Operations
```bash
make migrate           # Run migrations
make seed              # Seed data
make db-reset          # Reset database (careful!)
make db-console        # PostgreSQL console
make console           # Rails console
```

### Debugging
```bash
make logs              # All logs
make logs-web          # Just web server
make logs-worker       # Just Sidekiq
make bash              # Shell access
```

## Learning Path

### Week 1: Core Features
1. **Day 1-2**: Complete setup, understand architecture
2. **Day 3-4**: Build CRUD for one model (Animals)
3. **Day 5**: Add API endpoints
4. **Day 6**: Add GraphQL queries
5. **Day 7**: Add background job

### Week 2: Advanced Features  
1. **Day 1-2**: Real-time updates with Turbo Streams
2. **Day 3**: ActionCable integration
3. **Day 4**: ViewComponents
4. **Day 5**: Service objects
5. **Day 6-7**: Testing suite

### Week 3: Polish & Deploy
1. **Day 1-2**: Slack integration
2. **Day 3-4**: API documentation
3. **Day 5**: Deploy to Railway
4. **Day 6**: Mobile API testing
5. **Day 7**: Documentation

## Recommended Reading Order

1. **Start here**: `QUICK_START.md` (you are here!)
2. **Understand structure**: `PROJECT_STRUCTURE.md`
3. **Start building**: `CLAUDE_CODE_GUIDE.md`
4. **Deploy**: `RAILWAY_DEPLOYMENT.md`
5. **Reference**: `README.md`

## Tips for Success

### 1. Use Make Commands
Instead of remembering Docker commands:
```bash
make help              # See all commands
make up                # Start
make console           # Rails console
make test              # Run tests
```

### 2. Keep Claude Chat Open
Use this chat for:
- "Why isn't my Turbo Stream working?"
- "How should I structure this API endpoint?"
- "Is this the right approach for background jobs?"

### 3. Use Claude Code for Implementation
Let Claude Code:
- Generate complete files
- Run commands
- Fix errors
- Run tests

### 4. Commit Often
```bash
git add .
git commit -m "Add animal CRUD"
git push
```

### 5. Test as You Go
```bash
# After each feature
make test
make typecheck
```

### 6. Read the Logs
```bash
make logs
# Logs tell you everything!
```

## Troubleshooting

### Docker not running
```bash
# Check Docker Desktop is running
docker ps

# If not, start Docker Desktop
```

### Port 3000 in use
```bash
# Find what's using it
lsof -i :3000

# Kill it
kill -9 <PID>

# Or change port in docker-compose.yml
```

### Database won't connect
```bash
# Restart database
make restart

# Check status
docker-compose ps

# View logs
make logs
```

### Bundle install errors
```bash
# Rebuild from scratch
make clean
make setup
```

### Tests failing
```bash
# Reset test database
docker-compose exec web rails db:test:prepare

# Run tests with output
make test
```

## Getting Help

### In This Chat (Claude)
Ask questions like:
- "How do I add authentication?"
- "What's the best way to structure this?"
- "Why is my Turbo Frame not working?"

### In Claude Code
Ask it to:
- "Debug this error"
- "Run the tests and fix failures"
- "Generate the missing migration"

### Documentation
- Rails Guides: https://guides.rubyonrails.org
- Hotwire: https://hotwired.dev
- Sorbet: https://sorbet.org
- Sidekiq: https://github.com/sidekiq/sidekiq

## What's Next?

You have three paths:

### Path 1: Follow the Guide (Recommended)
Open `CLAUDE_CODE_GUIDE.md` and work through Phase 1-8.

### Path 2: Build Something Specific
Tell me what you want to build and I'll guide you:
- "I want to add user authentication"
- "I want to build a review system"  
- "I want to add file uploads"

### Path 3: Explore on Your Own
Use `make console` and start experimenting!

## Ready to Build?

Here's your immediate next steps:

1. **Make sure everything is running:**
```bash
make up
make db-create migrate seed
```

2. **Verify it works:**
```bash
open http://localhost:3000
```

3. **Choose your path:**
   - Read `CLAUDE_CODE_GUIDE.md` for structured approach
   - Or ask me: "What should I build first?"

Let's build something awesome! 🚀

---

## Quick Reference

### Most Used Commands
```bash
make up               # Start everything
make down             # Stop everything  
make console          # Rails console
make test             # Run tests
make logs             # View logs
make migrate          # Run migrations
make typecheck        # Type check
```

### Important URLs
- Web: http://localhost:3000
- GraphQL: http://localhost:3000/graphiql
- Sidekiq: http://localhost:3000/sidekiq
- API: http://localhost:3000/api/v1

### Key Concepts
- **Hotwire**: HTML-over-the-wire, no JSON needed for web UI
- **Sorbet**: Type checker for Ruby (like TypeScript)
- **Turbo**: Updates page without full refresh
- **Stimulus**: JavaScript sprinkles on HTML
- **ViewComponent**: Reusable, testable UI components
- **Sidekiq**: Background jobs with Redis
