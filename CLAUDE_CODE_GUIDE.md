# Using Claude Code to Build Things v2

This guide explains how to use **Claude Code** to implement the Rails application after the initial setup.

## What We've Created So Far

You now have:
- ✅ Complete Docker Compose setup for local development
- ✅ Gemfile with all necessary gems
- ✅ package.json with TypeScript and Hotwire
- ✅ Project structure documentation
- ✅ Environment configuration
- ✅ Setup scripts

## Next Steps with Claude Code

### Phase 1: Initialize Rails Application (Claude Code)

Open your terminal and start Claude Code:

```bash
cd things-v2
claude-code
```

Then ask Claude Code to:

**Prompt 1: Initialize Rails**
```
Please run the setup.sh script to initialize the Rails application.
After that, update the config/database.yml to use the DATABASE_URL
environment variable, and create a basic routes.rb file with the 
dual-mode structure (web and API namespaces).
```

**Prompt 2: Generate Base Models**
```
Generate the following Rails models with Sorbet type signatures:
1. Species (name:string)
2. ToyType (name:string)
3. Person (name:string, email:string)
4. Animal (name:string, age:integer, species:references)
5. AnimalAdoption (animal:references, person:references, adopted_at:datetime)
6. Toy (name:string, toy_type:references, animal:references)

Add the SoftDeletable concern using the discard gem and 
Auditable concern using paper_trail to all models.
Run the migrations after creation.
```

**Prompt 3: Add Model Associations and Validations**
```
Update all models with:
- Proper associations (as documented in PROJECT_STRUCTURE.md)
- Validations (name presence, age >= 0, etc.)
- Sorbet type signatures for all public methods
- Scopes (kept, discarded, at_shelter, adopted, etc.)
- Helper methods like adopted?, available?, etc.
```

**Prompt 4: Create Controller Structure**
```
Create the dual-mode controller structure:

Web Controllers (app/controllers/web/):
- base_controller.rb
- dashboard_controller.rb
- animals_controller.rb
- people_controller.rb

API Controllers (app/controllers/api/v1/):
- base_controller.rb
- animals_controller.rb
- people_controller.rb
- graphql_controller.rb

Include proper Sorbet signatures and CRUD actions.
```

### Phase 2: Build Web UI with Hotwire (Claude Code)

**Prompt 5: Create ViewComponents**
```
Create ViewComponents for:
1. Animals::CardComponent - displays animal card
2. Animals::ListComponent - displays list of animals
3. Dashboard::StatsComponent - shows dashboard statistics
4. Shared::HeaderComponent - navigation header

Include both .rb and .html.erb files with Tailwind styling.
```

**Prompt 6: Create Hotwire Views**
```
Create views for the web namespace:
1. dashboard/index.html.erb - dashboard with live stats
2. animals/index.html.erb - animal list with Turbo Frames
3. animals/show.html.erb - animal details
4. animals/_form.html.erb - Turbo Frame form
5. people/index.html.erb - people list

Use Turbo Frames for inline editing and Tailwind for styling.
```

**Prompt 7: Add Stimulus Controllers**
```
Create TypeScript Stimulus controllers:
1. animal_controller.ts - handles animal interactions
2. dashboard_controller.ts - updates dashboard stats
3. adoption_controller.ts - adoption flow

Include proper TypeScript types and connect actions.
```

### Phase 3: Build API Layer (Claude Code)

**Prompt 8: Implement REST API**
```
Implement the REST API controllers in api/v1/:
- AnimalsController with full CRUD
- PeopleController with full CRUD
- Proper JSON serialization
- Error handling
- Pagination support

Add CORS configuration for mobile apps.
```

**Prompt 9: Setup GraphQL**
```
Create GraphQL schema:
1. Types for Animal, Person, Toy, Species, ToyType
2. Queries: animals, people, animal(id:), person(id:)
3. Mutations: createAnimal, adoptAnimal, createToy
4. Setup GraphiQL playground

Include proper type definitions and resolvers.
```

**Prompt 10: Add API Documentation**
```
Setup rswag for OpenAPI documentation:
1. Generate swagger docs for REST endpoints
2. Add request/response examples
3. Document authentication (prepare for future)
4. Enable Swagger UI at /api-docs
```

### Phase 4: Background Jobs (Claude Code)

**Prompt 11: Create Service Objects**
```
Create service objects with Sorbet:
1. Animals::IntakeService - new animal arrives
2. Animals::AdoptionService - adoption processing
3. Animals::LifecycleService - animal lifecycle events
4. Slack::NotificationService - send Slack notifications

Include proper error handling and return values.
```

**Prompt 12: Create Sidekiq Jobs**
```
Create Sidekiq jobs:
1. Animals::GenerateNewAnimalJob - creates random animals
2. Animals::ProcessAdoptionJob - processes adoptions
3. Animals::AssignToyJob - assigns toys to animals
4. Animals::LifecycleJob - handles animal deaths
5. Slack::SendStatsJob - sends stats to Slack

Configure sidekiq-scheduler for recurring jobs.
```

**Prompt 13: Setup ActionCable**
```
Create ActionCable channels:
1. DashboardChannel - broadcasts dashboard updates
2. AnimalsChannel - broadcasts animal updates

Update dashboard to receive live updates via Turbo Streams.
```

### Phase 5: Real-time Features (Claude Code)

**Prompt 14: Add Turbo Streams**
```
Implement Turbo Stream broadcasts:
1. When animal created -> prepend to animals list
2. When animal adopted -> update animal card
3. When dashboard stats change -> update stats component

Include both server-side broadcasts and ActionCable.
```

**Prompt 15: Create Live Dashboard**
```
Build interactive dashboard:
1. Live animal count (updates via Turbo Stream)
2. Live adoption count
3. Charts using Chart.js or D3
4. Auto-refresh every 5 seconds
5. WebSocket connection indicator

Make it production-ready with proper error handling.
```

### Phase 6: Database Seeding (Claude Code)

**Prompt 16: Create Seed Data**
```
Update db/seeds.rb to:
1. Create 5 species (Dog, Cat, Rabbit, Bird, Hamster)
2. Create 10 toy types
3. Create 20 people
4. Create 30 animals (mix of adopted and available)
5. Create random toys for animals
6. Schedule initial background jobs

Make it idempotent (can run multiple times).
```

### Phase 7: Testing (Claude Code)

**Prompt 17: Setup Test Suite**
```
Configure RSpec with:
1. FactoryBot factories for all models
2. Shoulda matchers setup
3. Database cleaner
4. SimpleCov for coverage
5. Helper methods and shared examples
```

**Prompt 18: Write Model Tests**
```
Create comprehensive model tests:
- Associations
- Validations
- Scopes
- Instance methods
- Class methods
Test coverage should be > 90%.
```

**Prompt 19: Write API Tests**
```
Create API request specs:
- All CRUD endpoints
- GraphQL queries and mutations
- Error cases (404, 422, etc.)
- Pagination
- Filtering
```

**Prompt 20: Write System Tests**
```
Create Capybara system tests:
1. User views dashboard
2. User creates new animal
3. User adopts animal (Turbo Frame flow)
4. Live updates appear on dashboard

Test the full Hotwire experience.
```

### Phase 8: Deployment Prep (Claude Code)

**Prompt 21: Railway Configuration**
```
Create Railway configuration:
1. railway.json with service definitions
2. Procfile for web and worker processes
3. Database and Redis service configs
4. Environment variable setup
5. Migration command

Test locally with railway CLI first.
```

**Prompt 22: Production Settings**
```
Configure production environment:
1. Update production.rb with proper settings
2. Setup credentials for production
3. Configure ActionCable for production
4. Setup CORS for production domains
5. Configure Sidekiq for production Redis
```

## Claude Code Best Practices

### 1. Iterative Development
Break large features into smaller prompts. Claude Code works best with:
- One feature at a time
- Clear, specific instructions
- Ability to test after each step

### 2. File Generation
Ask Claude Code to:
- Create complete files (not snippets)
- Include all necessary imports/requires
- Add proper Sorbet signatures
- Include inline documentation

### 3. Testing as You Go
After each major feature:
```
Run the test suite and fix any failures. Then run the type 
checker (srb tc) and fix any type errors.
```

### 4. Database Migrations
Always check migrations before running:
```
Show me the migration that was generated. After I review it,
run db:migrate and check that schema.rb looks correct.
```

### 5. Debugging
If something doesn't work:
```
The animal adoption feature isn't working. Check the logs, 
identify the issue, and fix it. Show me the error and your 
proposed solution before making changes.
```

## Example Full Session with Claude Code

Here's how a complete session might look:

```bash
$ cd things-v2
$ claude-code

You: Run the setup.sh script to initialize the Rails application.

Claude Code: [runs script, shows output]

You: Great! Now generate the Species model with name:string, add 
Sorbet signatures, and create the migration.

Claude Code: [generates model, migration, runs migration]

You: Perfect. Now create the Animal model with name:string, 
age:integer, and species:references. Include validations.

Claude Code: [generates model with validations]

You: Run the tests to make sure everything works.

Claude Code: [runs rspec, shows results]

You: Excellent. Now create the web/animals_controller.rb with 
index, show, new, create, edit, update actions. Use Turbo.

Claude Code: [generates controller with Turbo responses]

You: Create the corresponding views with Turbo Frames.

Claude Code: [generates views]

You: Start the server and let me test it.

Claude Code: [starts docker-compose up]
```

## Tips for Success

1. **Start Simple**: Get basic CRUD working before adding real-time features
2. **Test Frequently**: Run tests after each feature
3. **Type Check**: Run `srb tc` regularly to catch type errors early
4. **Commit Often**: Use git to save progress after each working feature
5. **Read Logs**: Always check logs when debugging
6. **Docker First**: Ensure Docker is running before starting Claude Code

## What to Build First

Recommended order:
1. ✅ Models and migrations (get database structure right)
2. ✅ Web CRUD for Animals (prove Hotwire works)
3. ✅ API endpoints (prove dual-mode works)
4. ✅ Background jobs (prove async works)
5. ✅ Real-time updates (prove Turbo Streams work)
6. ✅ GraphQL (add flexible querying)
7. ✅ Tests (ensure quality)
8. ✅ Deployment (ship it!)

## Ready to Start?

You now have everything you need! The suggested approach:

1. **Use this chat (claude.ai)** for:
   - Architectural decisions
   - Design discussions
   - Debugging complex issues
   - Code review

2. **Use Claude Code** for:
   - Generating code files
   - Running commands
   - Running tests
   - Debugging errors
   - Iterative development

Start with Phase 1, Prompt 1 in Claude Code and work your way through!
