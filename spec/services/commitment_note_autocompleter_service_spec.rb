# frozen_string_literal: true

require "rails_helper"

RSpec.describe CommitmentNoteAutocompleterService do
  describe "#call" do
    let!(:note_matching) { create(:commitment_note, document_number: "123456") }
    let!(:note_different) { create(:commitment_note, document_number: "654321") }
    let!(:note_another) { create(:commitment_note, document_number: "789012") }

    context "when query is present" do
      subject(:autocompleter_result) { described_class.new("123").call }

      it "returns matching commitment notes" do
        expect(autocompleter_result).to include(note_matching)
        expect(autocompleter_result).not_to include(note_different)
      end

      it "limits results to 10" do
        create_list(:commitment_note, 10) { |note| note.update(document_number: "TEST#{note.id}") }
        results = described_class.new("TEST").call
        expect(results.count).to eq(10)
      end
    end

    context "when query is blank" do
      subject(:autocompleter_result) { described_class.new(nil).call }

      it "returns all commitment notes (limited)" do
        expect(autocompleter_result).to include(note_matching, note_different, note_another)
      end
    end
  end
end
