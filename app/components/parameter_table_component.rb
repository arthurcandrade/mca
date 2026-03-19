# frozen_string_literal: true

class ParameterTableComponent < ViewComponent::Base
  def initialize(title:, model_name:, records:, inactive_records:)
    @title = title
    @model_name = model_name
    @records = records
    @inactive_records = inactive_records
    @model_class = model_name.classify.constantize
  end
end
