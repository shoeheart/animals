# Things v2 - Project Structure Guide

This document explains the dual-mode architecture and how to organize code.

## Directory Structure

```
things-v2/
├── app/
│   ├── controllers/
│   │   ├── application_controller.rb
│   │   ├── web/                          # Hotwire HTML controllers
│   │   │   ├── base_controller.rb
│   │   │   ├── dashboard_controller.rb
│   │   │   ├── animals_controller.rb
│   │   │   ├── people_controller.rb
│   │   │   └── toys_controller.rb
│   │   └── api/                          # API controllers
│   │       ├── base_controller.rb
│   │       └── v1/
│   │           ├── animals_controller.rb
│   │           ├── people_controller.rb
│   │           ├── toys_controller.rb
│   │           └── graphql_controller.rb
│   │
│   ├── models/
│   │   ├── concerns/
│   │   │   ├── soft_deletable.rb        # Discard concern
│   │   │   └── auditable.rb             # PaperTrail concern
│   │   ├── animal.rb
│   │   ├── person.rb
│   │   ├── animal_adoption.rb
│   │   ├── toy.rb
│   │   ├── toy_type.rb
│   │   └── species.rb
│   │
│   ├── services/                         # Business logic
│   │   ├── animals/
│   │   │   ├── adoption_service.rb
│   │   │   ├── intake_service.rb
│   │   │   └── lifecycle_service.rb
│   │   └── slack/
│   │       └── notification_service.rb
│   │
│   ├── jobs/
│   │   ├── animals/
│   │   │   ├── generate_new_animal_job.rb
│   │   │   ├── process_adoption_job.rb
│   │   │   ├── assign_toy_job.rb
│   │   │   └── lifecycle_job.rb
│   │   └── slack/
│   │       └── send_stats_job.rb
│   │
│   ├── components/                       # ViewComponents
│   │   ├── animals/
│   │   │   ├── card_component.rb
│   │   │   ├── card_component.html.erb
│   │   │   ├── list_component.rb
│   │   │   └── list_component.html.erb
│   │   ├── dashboard/
│   │   │   ├── stats_component.rb
│   │   │   └── stats_component.html.erb
│   │   └── shared/
│   │       ├── header_component.rb
│   │       └── header_component.html.erb
│   │
│   ├── graphql/
│   │   ├── types/
│   │   │   ├── query_type.rb
│   │   │   ├── mutation_type.rb
│   │   │   ├── animal_type.rb
│   │   │   ├── person_type.rb
│   │   │   └── toy_type.rb
│   │   ├── mutations/
│   │   │   ├── create_animal.rb
│   │   │   └── adopt_animal.rb
│   │   └── things_schema.rb
│   │
│   ├── views/
│   │   ├── layouts/
│   │   │   ├── application.html.erb     # Web layout
│   │   │   └── web.html.erb             # Web-specific layout
│   │   └── web/                          # Hotwire views
│   │       ├── dashboard/
│   │       │   └── index.html.erb
│   │       ├── animals/
│   │       │   ├── index.html.erb
│   │       │   ├── show.html.erb
│   │       │   ├── new.html.erb
│   │       │   ├── edit.html.erb
│   │       │   └── _form.html.erb
│   │       └── people/
│   │           ├── index.html.erb
│   │           └── show.html.erb
│   │
│   ├── javascript/
│   │   ├── controllers/                  # Stimulus controllers (TypeScript)
│   │   │   ├── application.ts
│   │   │   ├── animal_controller.ts
│   │   │   ├── dashboard_controller.ts
│   │   │   └── adoption_controller.ts
│   │   └── channels/                     # ActionCable channels
│   │       └── dashboard_channel.ts
│   │
│   └── assets/
│       ├── stylesheets/
│       │   ├── application.tailwind.css
│       │   └── components/
│       └── images/
│
├── config/
│   ├── routes.rb                         # Dual routing
│   ├── database.yml
│   ├── cable.yml                         # ActionCable config
│   ├── sidekiq.yml                       # Sidekiq config
│   ├── initializers/
│   │   ├── cors.rb
│   │   ├── graphql.rb
│   │   └── sorbet.rb
│   └── sorbet/
│       └── config
│
├── db/
│   ├── migrate/
│   ├── seeds.rb
│   └── schema.rb
│
├── spec/
│   ├── models/
│   ├── requests/
│   │   ├── web/                          # Hotwire request specs
│   │   └── api/
│   │       └── v1/                       # API request specs
│   ├── services/
│   ├── jobs/
│   ├── components/
│   └── system/                           # Capybara system tests
│
├── sorbet/
│   ├── config
│   ├── rbi/
│   │   ├── gems/
│   │   └── hidden-definitions/
│   └── tapioca/
│
├── docker-compose.yml
├── Dockerfile
├── Gemfile
├── package.json
└── README.md
```

## Routing Strategy

### Web Routes (Hotwire)
```ruby
# config/routes.rb
Rails.application.routes.draw do
  # Web UI with Hotwire
  scope module: :web do
    root "dashboard#index"
    
    resources :animals
    resources :people
    resources :toys
    
    get "dashboard", to: "dashboard#index"
  end
  
  # API routes
  namespace :api do
    namespace :v1 do
      resources :animals
      resources :people
      resources :toys
    end
  end
  
  # GraphQL
  post "/graphql", to: "api/v1/graphql#execute"
  mount GraphiQL::Rails::Engine, at: "/graphiql" if Rails.env.development?
  
  # Sidekiq
  require 'sidekiq/web'
  mount Sidekiq::Web => '/sidekiq'
end
```

## Controller Inheritance

### Web Controllers
```ruby
# app/controllers/web/base_controller.rb
module Web
  class BaseController < ApplicationController
    layout "application"
    
    # Hotwire-specific concerns
    # Authentication via Devise
    # Flash messages with Turbo
  end
end

# app/controllers/web/animals_controller.rb
module Web
  class AnimalsController < BaseController
    def index
      @animals = Animal.includes(:species).kept
    end
    
    def create
      @animal = Animal.new(animal_params)
      
      if @animal.save
        respond_to do |format|
          format.html { redirect_to animals_path }
          format.turbo_stream
        end
      else
        render :new, status: :unprocessable_entity
      end
    end
  end
end
```

### API Controllers
```ruby
# app/controllers/api/base_controller.rb
module Api
  class BaseController < ApplicationController
    skip_before_action :verify_authenticity_token
    
    # API-specific concerns
    # JSON responses
    # API authentication
    # Error handling
    
    rescue_from ActiveRecord::RecordNotFound, with: :not_found
    
    private
    
    def not_found
      render json: { error: 'Not found' }, status: :not_found
    end
  end
end

# app/controllers/api/v1/animals_controller.rb
module Api
  module V1
    class AnimalsController < Api::BaseController
      def index
        @animals = Animal.includes(:species).kept
        render json: @animals
      end
      
      def create
        @animal = Animal.new(animal_params)
        
        if @animal.save
          render json: @animal, status: :created
        else
          render json: { errors: @animal.errors }, status: :unprocessable_entity
        end
      end
    end
  end
end
```

## Model Organization with Sorbet

```ruby
# typed: strict

class Animal < ApplicationRecord
  extend T::Sig
  
  # Concerns
  include SoftDeletable
  include Auditable
  
  # Associations
  belongs_to :species
  has_one :animal_adoption
  has_one :person, through: :animal_adoption
  has_many :toys, dependent: :destroy
  
  # Validations
  validates :name, presence: true
  validates :age, numericality: { greater_than_or_equal_to: 0 }
  
  # Scopes
  scope :at_shelter, -> { where.missing(:animal_adoption) }
  scope :adopted, -> { joins(:animal_adoption) }
  
  # Type signatures
  sig { returns(T::Boolean) }
  def adopted?
    animal_adoption.present?
  end
  
  sig { returns(String) }
  def display_name
    "#{name} (#{species.name})"
  end
end
```

## Service Objects

```ruby
# typed: strict

module Animals
  class AdoptionService
    extend T::Sig
    
    sig { params(animal: Animal, person: Person).void }
    def initialize(animal:, person:)
      @animal = animal
      @person = person
    end
    
    sig { returns(T::Boolean) }
    def call
      return false if @person.animals.count >= 2
      return false if @animal.adopted?
      
      AnimalAdoption.create!(
        animal: @animal,
        person: @person,
        adopted_at: Time.current
      )
      
      # Notify via Slack
      Slack::NotificationService.new.adoption_completed(@animal, @person)
      
      true
    rescue ActiveRecord::RecordInvalid
      false
    end
  end
end
```

## GraphQL Types

```ruby
# typed: strict

module Types
  class AnimalType < Types::BaseObject
    field :id, ID, null: false
    field :name, String, null: false
    field :age, Integer, null: false
    field :species, Types::SpeciesType, null: false
    field :toys, [Types::ToyType], null: false
    field :adopted, Boolean, null: false
    field :person, Types::PersonType, null: true
    
    def adopted
      object.adopted?
    end
  end
end
```

## Background Jobs

```ruby
# typed: strict

module Animals
  class GenerateNewAnimalJob < ApplicationJob
    extend T::Sig
    
    queue_as :default
    
    sig { void }
    def perform
      animal = Animal.create!(
        name: Faker::Creature::Dog.name,
        age: rand(0..15),
        species: Species.all.sample
      )
      
      # Broadcast via Turbo Stream
      Turbo::StreamsChannel.broadcast_prepend_to(
        "animals",
        target: "animals",
        partial: "animals/animal",
        locals: { animal: animal }
      )
    end
  end
end
```

## ViewComponents

```ruby
# typed: strict

module Animals
  class CardComponent < ViewComponent::Base
    extend T::Sig
    
    sig { params(animal: Animal).void }
    def initialize(animal:)
      @animal = animal
    end
    
    sig { returns(String) }
    def status_class
      @animal.adopted? ? "bg-green-100" : "bg-yellow-100"
    end
  end
end
```

```erb
<!-- app/components/animals/card_component.html.erb -->
<div class="<%= status_class %> rounded-lg p-4 shadow">
  <h3 class="text-lg font-bold"><%= @animal.name %></h3>
  <p class="text-sm text-gray-600"><%= @animal.species.name %></p>
  <p class="text-sm"><%= @animal.age %> years old</p>
  
  <% if @animal.adopted? %>
    <p class="text-green-700 font-medium">
      Adopted by <%= @animal.person.name %>
    </p>
  <% else %>
    <p class="text-yellow-700 font-medium">Available for adoption</p>
  <% end %>
</div>
```

## Testing Structure

### Model Tests
```ruby
# typed: strict

require 'rails_helper'

RSpec.describe Animal, type: :model do
  describe 'associations' do
    it { should belong_to(:species) }
    it { should have_many(:toys) }
  end
  
  describe 'validations' do
    it { should validate_presence_of(:name) }
  end
  
  describe '#adopted?' do
    it 'returns false when not adopted' do
      animal = create(:animal)
      expect(animal.adopted?).to be false
    end
    
    it 'returns true when adopted' do
      animal = create(:animal, :adopted)
      expect(animal.adopted?).to be true
    end
  end
end
```

### API Request Tests
```ruby
# typed: strict

require 'rails_helper'

RSpec.describe 'Api::V1::Animals', type: :request do
  describe 'GET /api/v1/animals' do
    it 'returns all animals' do
      create_list(:animal, 3)
      
      get '/api/v1/animals'
      
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).size).to eq(3)
    end
  end
end
```

## Key Patterns

### 1. Separation of Concerns
- Web controllers handle HTML/Turbo
- API controllers handle JSON
- Services contain business logic
- Jobs handle async work

### 2. Type Safety
- Sorbet signatures on all public methods
- TypeScript for all frontend code
- GraphQL provides API contract

### 3. Real-time Updates
- Turbo Streams for web UI
- ActionCable for live data
- WebSockets for mobile apps

### 4. Testing
- Unit tests for models/services
- Request tests for APIs
- System tests for user flows

This structure allows you to:
- Share business logic between web and API
- Maintain type safety throughout
- Scale each interface independently
- Test thoroughly at every layer
