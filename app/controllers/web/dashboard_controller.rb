# frozen_string_literal: true

module Web
  class DashboardController < BaseController
    def index
      @total_animals = Animal.count
      @at_shelter = Animal.at_shelter.count
      @adopted = Animal.adopted.count
      @recent_adoptions = AnimalAdoption.includes(animal: :species, person: [])
                                        .recent
                                        .limit(5)
      @recent_animals = Animal.includes(:species)
                              .order(created_at: :desc)
                              .limit(5)
    end
  end
end
