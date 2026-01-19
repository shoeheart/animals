# frozen_string_literal: true

module Web
  class PeopleController < BaseController
    before_action :set_person, only: [:show, :edit, :update, :destroy]

    def index
      @people = Person.includes(animals: :species)
                      .order(created_at: :desc)
      @people = @people.with_adoptions if params[:has_adoptions] == "true"
    end

    def show
      @animals = @person.animals.includes(:species)
    end

    def new
      @person = Person.new
    end

    def edit
    end

    def create
      @person = Person.new(person_params)

      if @person.save
        respond_to do |format|
          format.html { redirect_to person_path(@person), notice: "#{@person.name} was successfully added." }
          format.turbo_stream { flash.now[:notice] = "#{@person.name} was successfully added." }
        end
      else
        render :new, status: :unprocessable_entity
      end
    end

    def update
      if @person.update(person_params)
        respond_to do |format|
          format.html { redirect_to person_path(@person), notice: "#{@person.name} was successfully updated." }
          format.turbo_stream { flash.now[:notice] = "#{@person.name} was successfully updated." }
        end
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      name = @person.name
      @person.discard

      respond_to do |format|
        format.html { redirect_to people_path, notice: "#{name} was removed." }
        format.turbo_stream { flash.now[:notice] = "#{name} was removed." }
      end
    end

    private

    def set_person
      @person = Person.find(params[:id])
    end

    def person_params
      params.require(:person).permit(:name, :email)
    end
  end
end
