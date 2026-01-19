# frozen_string_literal: true
# typed: strict

class AnimalAdoption < ApplicationRecord
  extend T::Sig

  # Concerns
  include SoftDeletable

  # Associations
  belongs_to :animal
  belongs_to :person

  # Validations
  validates :adopted_at, presence: true
  validates :animal_id, uniqueness: { message: "has already been adopted" }
  validate :person_can_adopt, on: :create

  # Scopes
  scope :recent, -> { order(adopted_at: :desc) }
  scope :today, -> { where(adopted_at: Time.current.beginning_of_day..Time.current.end_of_day) }
  scope :this_week, -> { where(adopted_at: 1.week.ago..Time.current) }
  scope :this_month, -> { where(adopted_at: 1.month.ago..Time.current) }

  # Callbacks
  before_validation :set_adopted_at, on: :create

  # Methods
  sig { returns(Integer) }
  def days_since_adoption
    return 0 unless adopted_at

    (Time.current.to_date - adopted_at.to_date).to_i
  end

  private

  sig { void }
  def set_adopted_at
    self.adopted_at ||= Time.current
  end

  sig { void }
  def person_can_adopt
    return unless person

    unless person.can_adopt?
      errors.add(:person, "has reached the maximum number of adoptions (#{Person::MAX_ADOPTIONS})")
    end
  end
end
