# frozen_string_literal: true

module Web
  class AdoptionsController < BaseController
    before_action :set_animal
    before_action :set_people, only: [:new]

    def new
      @adoption = AnimalAdoption.new(animal: @animal)
    end

    def create
      @adoption = AnimalAdoption.new(adoption_params)
      @adoption.animal = @animal

      if @adoption.save
        respond_to do |format|
          format.html { redirect_to animal_path(@animal), notice: "#{@animal.name} was adopted by #{@adoption.person.name}!" }
          format.turbo_stream { flash.now[:notice] = "#{@animal.name} was adopted by #{@adoption.person.name}!" }
        end
      else
        set_people
        render :new, status: :unprocessable_entity
      end
    end

    def destroy
      @adoption = @animal.animal_adoption
      person_name = @adoption.person.name
      @adoption.destroy

      respond_to do |format|
        format.html { redirect_to animal_path(@animal), notice: "Adoption by #{person_name} was cancelled." }
        format.turbo_stream { flash.now[:notice] = "Adoption by #{person_name} was cancelled." }
      end
    end

    private

    def set_animal
      @animal = Animal.find(params[:animal_id])
    end

    def set_people
      @people = Person.can_adopt.alphabetical
    end

    def adoption_params
      params.require(:animal_adoption).permit(:person_id)
    end
  end
end
