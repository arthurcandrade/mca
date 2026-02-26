class CommitmentNoteAutocompleterService
  def initialize(query = nil)
    @query = query
  end

  def call
    CommitmentNote.includes(:payment_type, payments: { contract: :supplier }).search(@query).limit(10)
  end
end
