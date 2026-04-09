# frozen_string_literal: true

class CommitmentNoteAutocompleterService
  def initialize(query = nil, contract_id: nil)
    @query = query
    @contract_id = contract_id
  end

  def call
    scope = CommitmentNote.includes(:financial_resource_type, :contract)
    scope = scope.where(contract_id: @contract_id) if @contract_id.present?

    scope.search(@query).limit(10)
  end
end
