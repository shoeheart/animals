# frozen_string_literal: true
# typed: strict

class Toy < ApplicationRecord
  extend T::Sig

  # Concerns
  include SoftDeletable

  # Associations
  belongs_to :toy_type
  belongs_to :animal

  # Validations
  validates :name, presence: true

  # Scopes
  scope :alphabetical, -> { order(:name) }
  scope :by_type, ->(toy_type) { where(toy_type: toy_type) }

  # Methods
  sig { returns(String) }
  def display_name
    "#{name} (#{toy_type.name})"
  end

  sig { returns(String) }
  def to_s
    name
  end
end
