# frozen_string_literal: true

module Web
  class BaseController < ApplicationController
    # Web controllers use Hotwire (Turbo + Stimulus)
    # They render HTML views and Turbo Streams

    layout "application"

    private

    def set_turbo_frame_request_variant
      request.variant = :turbo_frame if turbo_frame_request?
    end
  end
end
