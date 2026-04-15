# frozen_string_literal: true

class ExternalServicesController < ParametersController
  private

  def parameter_params
    params.expect(external_service: %i[name url category active])
  end
end
