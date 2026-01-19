# frozen_string_literal: true
# typed: strict

class Species < ApplicationRecord
  extend T::Sig

  # Concerns
  include SoftDeletable

  # Associations
  has_many :animals, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true, uniqueness: true

  # Scopes
  scope :alphabetical, -> { order(:name) }
  scope :with_animals, -> { joins(:animals).distinct }

  # Methods
  sig { returns(Integer) }
  def animal_count
    animals.count
  end

  sig { returns(String) }
  def to_s
    name
  end
end
