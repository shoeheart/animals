#!/bin/bash
set -e

echo "🚀 Initializing Things v2 Rails Application"
echo "=============================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}❌ Docker is not running. Please start Docker Desktop.${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Docker is running${NC}"

# Create .env from example if it doesn't exist
if [ ! -f .env ]; then
    echo -e "${YELLOW}Creating .env file from .env.example...${NC}"
    cp .env.example .env
    echo -e "${GREEN}✓ .env file created${NC}"
else
    echo -e "${GREEN}✓ .env file already exists${NC}"
fi

# Build Docker images
echo ""
echo -e "${YELLOW}Building Docker images...${NC}"
docker-compose build

# Start services
echo ""
echo -e "${YELLOW}Starting services...${NC}"
docker-compose up -d db redis

# Wait for database to be ready
echo ""
echo -e "${YELLOW}Waiting for PostgreSQL to be ready...${NC}"
sleep 5

# Install Rails if not already present
if [ ! -f "config/application.rb" ]; then
    echo ""
    echo -e "${YELLOW}Installing Rails application...${NC}"
    docker-compose run --rm web rails new . --force --database=postgresql --skip-bundle --skip-git --api --skip-test
    
    # Copy our custom Gemfile back
    echo -e "${YELLOW}Restoring custom Gemfile...${NC}"
    git checkout Gemfile
    
    docker-compose run --rm web bundle install
fi

# Create databases
echo ""
echo -e "${YELLOW}Creating databases...${NC}"
docker-compose run --rm web rails db:create

# Generate Sorbet configuration
echo ""
echo -e "${YELLOW}Setting up Sorbet...${NC}"
docker-compose run --rm web bundle exec tapioca init

# Setup Tailwind
echo ""
echo -e "${YELLOW}Setting up Tailwind CSS...${NC}"
docker-compose run --rm web rails tailwindcss:install

# Setup Devise
echo ""
echo -e "${YELLOW}Setting up Devise authentication...${NC}"
docker-compose run --rm web rails generate devise:install

# Setup RSpec
echo ""
echo -e "${YELLOW}Setting up RSpec...${NC}"
docker-compose run --rm web rails generate rspec:install

# Setup GraphQL
echo ""
echo -e "${YELLOW}Setting up GraphQL...${NC}"
docker-compose run --rm web rails generate graphql:install

# Setup Sidekiq
echo ""
echo -e "${YELLOW}Setting up Sidekiq...${NC}"
docker-compose run --rm web bundle exec sidekiq-scheduler install

echo ""
echo -e "${GREEN}=============================================="
echo "✅ Initialization complete!"
echo "===============================================${NC}"
echo ""
echo "Next steps:"
echo "1. Start the application:"
echo "   ${YELLOW}docker-compose up${NC}"
echo ""
echo "2. In another terminal, run migrations and seed:"
echo "   ${YELLOW}docker-compose exec web rails db:migrate db:seed${NC}"
echo ""
echo "3. Access the application:"
echo "   - Web UI: ${GREEN}http://localhost:3000${NC}"
echo "   - GraphQL: ${GREEN}http://localhost:3000/graphiql${NC}"
echo "   - Sidekiq: ${GREEN}http://localhost:3000/sidekiq${NC}"
echo ""
