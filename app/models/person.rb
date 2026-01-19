# frozen_string_literal: true
# typed: strict

class Person < ApplicationRecord
  extend T::Sig

  # Constants
  MAX_ADOPTIONS = 2

  # Concerns
  include SoftDeletable

  # Associations
  has_many :animal_adoptions, dependent: :destroy
  has_many :animals, through: :animal_adoptions

  # Validations
  validates :name, presence: true
  validates :email, presence: true,
                    uniqueness: true,
                    format: { with: URI::MailTo::EMAIL_REGEXP }

  # Scopes
  scope :alphabetical, -> { order(:name) }
  scope :with_adoptions, -> { joins(:animal_adoptions).distinct }
  scope :can_adopt, -> {
    left_joins(:animal_adoptions)
      .group(:id)
      .having("COUNT(animal_adoptions.id) < ?", MAX_ADOPTIONS)
  }

  # Methods
  sig { returns(T::Boolean) }
  def can_adopt?
    animals.count < MAX_ADOPTIONS
  end

  sig { returns(Integer) }
  def adoption_count
    animals.count
  end

  sig { returns(Integer) }
  def remaining_adoptions
    MAX_ADOPTIONS - animals.count
  end

  sig { returns(String) }
  def to_s
    name
  end
end
