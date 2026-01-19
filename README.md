# Things v2 - Modern Rails Application

A modern Rails 8 application demonstrating:
- **Dual-mode architecture**: Hotwire web UI + REST/GraphQL APIs
- **Type safety**: Sorbet for Ruby, TypeScript for frontend
- **Real-time updates**: Turbo Streams + ActionCable
- **Background jobs**: Sidekiq
- **Multi-platform**: Web (Hotwire) + Mobile APIs (REST/GraphQL)
- **Audit trails**: PaperTrail with soft deletes
- **Integrations**: Slack webhooks

## Architecture Overview

```
┌─────────────────────────────────────────────────────┐
│                 Rails 8 Application                 │
├─────────────────────────────────────────────────────┤
│  Web (Hotwire)          │     API (REST/GraphQL)    │
│  - Turbo Frames         │     - REST endpoints      │
│  - Turbo Streams        │     - GraphQL schema      │
│  - Stimulus (TS)        │     - OpenAPI docs        │
│  - ViewComponents       │     - Mobile-friendly     │
└─────────────────────────────────────────────────────┘
                       ↓
        ┌──────────────┼──────────────┐
        ↓              ↓              ↓
   PostgreSQL       Redis          Sidekiq
```

## Tech Stack

### Backend
- Rails 8.x
- Ruby 3.3+
- PostgreSQL 16
- Redis 7
- Sorbet (type checking)
- Sidekiq (background jobs)

### Frontend (Web)
- Hotwire (Turbo + Stimulus)
- TypeScript
- Tailwind CSS
- ViewComponent

### APIs
- REST API with OpenAPI documentation
- GraphQL with GraphiQL playground
- ActionCable for WebSockets

### DevOps
- Docker Compose for local development
- Railway for deployment
- GitHub Actions for CI/CD

## Quick Start (Local Development)

### Prerequisites
- Docker Desktop for Mac
- Git

### Setup

1. **Clone and enter directory**
```bash
git clone <your-repo>
cd things-v2
```

2. **Copy environment file**
```bash
cp .env.example .env
```

3. **Build and start services**
```bash
docker-compose up --build
```

4. **Setup database** (in another terminal)
```bash
docker-compose exec web rails db:create db:migrate db:seed
```

5. **Access the application**
- Web UI: http://localhost:3000
- API: http://localhost:3000/api/v1
- GraphQL: http://localhost:3000/graphql
- Sidekiq: http://localhost:3000/sidekiq

### Development Workflow

**Start services:**
```bash
docker-compose up
```

**Run rails console:**
```bash
docker-compose exec web rails console
```

**Run tests:**
```bash
docker-compose exec web rspec
```

**Type check with Sorbet:**
```bash
docker-compose exec web srb tc
```

**View logs:**
```bash
docker-compose logs -f web
docker-compose logs -f sidekiq
```

**Restart after Gemfile changes:**
```bash
docker-compose down
docker-compose up --build
```

## Project Structure

```
things-v2/
├── app/
│   ├── controllers/
│   │   ├── web/              # Hotwire HTML controllers
│   │   │   ├── animals_controller.rb
│   │   │   ├── dashboard_controller.rb
│   │   │   └── people_controller.rb
│   │   └── api/              # API controllers
│   │       └── v1/
│   │           ├── animals_controller.rb
│   │           ├── people_controller.rb
│   │           └── graphql_controller.rb
│   ├── models/               # Sorbet-typed models
│   ├── services/             # Business logic
│   ├── components/           # ViewComponents
│   ├── graphql/              # GraphQL schema
│   ├── jobs/                 # Sidekiq jobs
│   └── views/
│       └── web/              # Hotwire views
├── config/
│   ├── routes.rb             # Dual routing (web + API)
│   └── sorbet/               # Type definitions
├── docker/
│   ├── Dockerfile
│   └── docker-compose.yml
├── spec/                     # RSpec tests
├── sorbet/                   # Sorbet configuration
└── frontend/                 # TypeScript for Stimulus
```

## Domain Models

### Core Models
- **Person** - Can adopt up to 2 animals
- **Animal** - Can be at shelter or adopted, owns toys
- **AnimalAdoption** - Tracks adoption history
- **Toy** - Belongs to animal or is lost
- **Species** - Animal types (Dog, Cat, etc.)
- **ToyType** - Toy categories

### Features
- Soft deletes (never actually delete records)
- Full audit trail via PaperTrail
- Background jobs for:
  - New animals arriving at shelter
  - Adoption processing
  - Random toy assignments
  - Animal lifecycle events

## API Documentation

### REST API
- Base URL: `http://localhost:3000/api/v1`
- Documentation: `http://localhost:3000/api-docs`
- Format: JSON
- Authentication: API keys (coming soon)

**Example endpoints:**
```
GET    /api/v1/animals
POST   /api/v1/animals
GET    /api/v1/animals/:id
PATCH  /api/v1/animals/:id
DELETE /api/v1/animals/:id
```

### GraphQL API
- Endpoint: `http://localhost:3000/graphql`
- Playground: `http://localhost:3000/graphiql`

**Example query:**
```graphql
{
  animals {
    id
    name
    species {
      name
    }
    adoption {
      adoptedAt
      person {
        name
      }
    }
  }
}
```

## Type Safety

### Sorbet (Ruby)
All models and controllers have type signatures:

```ruby
# typed: strict

class Animal < ApplicationRecord
  extend T::Sig

  sig { returns(String) }
  def full_description
    "#{name} the #{species.name}"
  end
end
```

Run type checker:
```bash
docker-compose exec web srb tc
```

### TypeScript (Frontend)
All Stimulus controllers are TypeScript:

```typescript
// app/javascript/controllers/animal_controller.ts
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["name", "species"]
  
  declare readonly nameTarget: HTMLInputElement
  declare readonly speciesTarget: HTMLSelectElement
  
  connect() {
    console.log("Animal controller connected")
  }
}
```

## Deployment

### Railway

1. **Install Railway CLI:**
```bash
npm install -g @railway/cli
```

2. **Login and link project:**
```bash
railway login
railway link
```

3. **Add services:**
```bash
railway add --plugin postgresql
railway add --plugin redis
```

4. **Deploy:**
```bash
railway up
```

5. **Run migrations:**
```bash
railway run rails db:migrate
```

### Environment Variables
Required environment variables for production (set in Railway dashboard):
```
RAILS_MASTER_KEY=<your-master-key>
DATABASE_URL=<auto-set-by-railway>
REDIS_URL=<auto-set-by-railway>
SLACK_WEBHOOK_URL=<your-webhook>
```

## Testing

### Run all tests
```bash
docker-compose exec web rspec
```

### Run specific test file
```bash
docker-compose exec web rspec spec/models/animal_spec.rb
```

### Run with coverage
```bash
docker-compose exec web rspec --format documentation
```

## Integrations

### Slack
Configure Slack webhook in `.env`:
```
SLACK_WEBHOOK_URL=https://hooks.slack.com/services/YOUR/WEBHOOK/URL
```

Dashboard statistics are posted to Slack every hour via Sidekiq.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes with tests
4. Run type checker: `srb tc`
5. Run tests: `rspec`
6. Submit pull request

## License

MIT
