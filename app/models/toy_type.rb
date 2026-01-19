# frozen_string_literal: true
# typed: strict

class ToyType < ApplicationRecord
  extend T::Sig

  # Concerns
  include SoftDeletable

  # Associations
  has_many :toys, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true, uniqueness: true

  # Scopes
  scope :alphabetical, -> { order(:name) }

  # Methods
  sig { returns(Integer) }
  def toy_count
    toys.count
  end

  sig { returns(String) }
  def to_s
    name
  end
end
