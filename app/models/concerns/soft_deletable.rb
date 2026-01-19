# frozen_string_literal: true

module SoftDeletable
  extend ActiveSupport::Concern

  included do
    include Discard::Model

    # Default scope to exclude discarded records
    default_scope -> { kept }

    # Scopes for querying
    scope :with_discarded, -> { unscope(where: :discarded_at) }
    scope :only_discarded, -> { with_discarded.discarded }
  end
end
