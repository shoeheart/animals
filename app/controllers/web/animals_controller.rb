# frozen_string_literal: true

module Web
  class AnimalsController < BaseController
    before_action :set_animal, only: [:show, :edit, :update, :destroy, :adopt]
    before_action :set_form_collections, only: [:new, :edit, :create, :update]

    def index
      @animals = Animal.includes(:species, :adopter)
                       .order(created_at: :desc)
      @animals = filter_animals(@animals)
    end

    def show
      @toys = @animal.toys.includes(:toy_type)
    end

    def new
      @animal = Animal.new
    end

    def edit
    end

    def create
      @animal = Animal.new(animal_params)

      if @animal.save
        respond_to do |format|
          format.html { redirect_to animal_path(@animal), notice: "#{@animal.name} was successfully created." }
          format.turbo_stream { flash.now[:notice] = "#{@animal.name} was successfully created." }
        end
      else
        render :new, status: :unprocessable_entity
      end
    end

    def update
      if @animal.update(animal_params)
        respond_to do |format|
          format.html { redirect_to animal_path(@animal), notice: "#{@animal.name} was successfully updated." }
          format.turbo_stream { flash.now[:notice] = "#{@animal.name} was successfully updated." }
        end
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      name = @animal.name
      @animal.discard

      respond_to do |format|
        format.html { redirect_to animals_path, notice: "#{name} was removed from the shelter." }
        format.turbo_stream { flash.now[:notice] = "#{name} was removed from the shelter." }
      end
    end

    def adopt
      @people = Person.can_adopt.alphabetical
    end

    private

    def set_animal
      @animal = Animal.find(params[:id])
    end

    def set_form_collections
      @species = Species.alphabetical
    end

    def animal_params
      params.require(:animal).permit(:name, :age, :species_id)
    end

    def filter_animals(animals)
      animals = animals.by_species(params[:species_id]) if params[:species_id].present?
      animals = animals.at_shelter if params[:status] == "available"
      animals = animals.adopted if params[:status] == "adopted"
      animals
    end
  end
end
