# frozen_string_literal: true

class CommitmentNoteAutocompleterService
  def initialize(query = nil)
    @query = query
  end

  def call
    CommitmentNote.includes(:financial_resource_type, payments: { contract: :supplier }).search(@query).limit(10)
  end
end
