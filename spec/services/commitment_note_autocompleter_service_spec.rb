# frozen_string_literal: true

require "rails_helper"

RSpec.describe CommitmentNoteAutocompleterService do
  describe "#call" do
    let!(:note1) { create(:commitment_note, document_number: "123456") }
    let!(:note2) { create(:commitment_note, document_number: "654321") }
    let!(:note3) { create(:commitment_note, document_number: "789012") }

    context "when query is present" do
      subject { described_class.new("123").call }

      it "returns matching commitment notes" do
        expect(subject).to include(note1)
        expect(subject).not_to include(note2)
      end

      it "limits results to 10" do
        create_list(:commitment_note, 15) { |note| note.update(document_number: "TEST#{note.id}") }
        results = described_class.new("TEST").call
        expect(results.count).to eq(10)
      end
    end

    context "when query is blank" do
      subject { described_class.new(nil).call }

      it "returns all commitment notes (limited)" do
        expect(subject).to include(note1, note2, note3)
      end
    end
  end
end
