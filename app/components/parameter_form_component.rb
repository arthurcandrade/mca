# frozen_string_literal: true

class ParameterFormComponent < ViewComponent::Base
  def initialize(record:, url: nil, custom_id: nil)
    @record = record
    @url = url
    @custom_id = custom_id
  end
end
