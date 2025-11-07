require 'rails_helper'

RSpec.describe Payment, type: :model do
  subject { build(:payment) }

  describe 'associations' do
    it { should belong_to(:contract) }
    it { should have_many(:invoices).dependent(:destroy) }
    it { should belong_to(:commitment_note) }
  end

  describe '#invoices_total_paid_value' do
    let(:payment) { build(:payment) }
    let(:invoices_relation) { double('invoices_relation') }

    before do
      allow(payment).to receive(:invoices).and_return(invoices_relation)
      allow(invoices_relation).to receive(:sum).with(:paid_value).and_return(1500)
    end

    it 'returns sum of all invoices paid_value' do
      expect(payment.invoices_total_paid_value).to eq(1500)
    end
  end
end
