# frozen_string_literal: true
# typed: strict

class Animal < ApplicationRecord
  extend T::Sig

  # Concerns
  include SoftDeletable

  # Associations
  belongs_to :species
  has_one :animal_adoption, dependent: :destroy
  has_one :adopter, through: :animal_adoption, source: :person
  has_many :toys, dependent: :destroy

  # Validations
  validates :name, presence: true
  validates :age, presence: true,
                  numericality: { greater_than_or_equal_to: 0, only_integer: true }

  # Scopes
  scope :alphabetical, -> { order(:name) }
  scope :by_age, -> { order(:age) }
  scope :at_shelter, -> { left_joins(:animal_adoption).where(animal_adoptions: { id: nil }) }
  scope :adopted, -> { joins(:animal_adoption) }
  scope :by_species, ->(species) { where(species: species) }
  scope :young, -> { where(age: 0..2) }
  scope :adult, -> { where(age: 3..7) }
  scope :senior, -> { where(age: 8..) }

  # Callbacks
  after_create_commit :broadcast_created
  after_update_commit :broadcast_updated
  after_destroy_commit :broadcast_destroyed

  # Methods
  sig { returns(T::Boolean) }
  def adopted?
    animal_adoption.present?
  end

  sig { returns(T::Boolean) }
  def available?
    !adopted?
  end

  sig { returns(T.nilable(Person)) }
  def person
    adopter
  end

  sig { returns(String) }
  def display_name
    "#{name} (#{species.name})"
  end

  sig { returns(String) }
  def status
    adopted? ? "Adopted" : "Available"
  end

  sig { returns(String) }
  def age_category
    case age
    when 0..2 then "Young"
    when 3..7 then "Adult"
    else "Senior"
    end
  end

  sig { returns(String) }
  def to_s
    name
  end

  private

  sig { void }
  def broadcast_created
    broadcast_prepend_to "animals", target: "animals", partial: "web/animals/animal"
  end

  sig { void }
  def broadcast_updated
    broadcast_replace_to "animals", partial: "web/animals/animal"
  end

  sig { void }
  def broadcast_destroyed
    broadcast_remove_to "animals"
  end
end
