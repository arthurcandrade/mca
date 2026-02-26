require 'rails_helper'

RSpec.describe Invoice, type: :model do
  describe 'validations' do
    subject { build(:invoice) }

    it { is_expected.to validate_presence_of(:paid_value) }
    it { is_expected.to validate_numericality_of(:paid_value).is_greater_than(0) }
  end

  describe 'associations' do
    it { is_expected.to belong_to(:payment) }

    it { is_expected.to have_one(:contract).through(:payment) }
    it { is_expected.to have_one(:commitment_note).through(:payment) }
  end

  describe 'custom validations' do
    let(:commitment_note) { create(:commitment_note, commited_value: 1000) }
    let(:payment) { create(:payment, commitment_note: commitment_note) }

    it 'allows creation when paid_value is less than or equal to remaining_value' do
      invoice = build(:invoice, payment: payment, paid_value: 1000)
      expect(invoice).to be_valid
    end

    it 'adds error when paid_value is greater than remaining_value on creation' do
      invoice = build(:invoice, payment: payment, paid_value: 1001)
      expect(invoice).not_to be_valid
      expect(invoice.errors[:paid_value]).to include("deve ser menor ou igual ao restante da Nota de Empenho")
    end

    it 'allows update when the difference keeps the new total within the remaining limit' do
      invoice = create(:invoice, payment: payment, paid_value: 500)
      invoice.paid_value = 800 # 300 increase, perfectly within the remaining 500
      expect(invoice).to be_valid
    end

    it 'adds error when the new updated paid_value exceeds the old paid limit + remaining' do
      invoice = create(:invoice, payment: payment, paid_value: 500)
      invoice.paid_value = 1001 # Remaining when edit opens is 500, but 1001 > (500 + 500)
      expect(invoice).not_to be_valid
      expect(invoice.errors[:paid_value]).to include("deve ser menor ou igual ao restante da Nota de Empenho")
    end
  end
end
