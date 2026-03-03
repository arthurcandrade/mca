require 'rails_helper'

RSpec.describe ContractPlan, type: :model do
  describe 'validations' do
    let(:valid_attributes) do
      {
        pca_code: '123', pca_year: '2026', object_name: 'Test Object',
        description: 'Test Demanda', justification: 'Test Justification',
        estimated_value: 1000.50, estimated_date: Date.tomorrow,
        contracting_area: build(:contracting_area),
        contract_model: 'contratacao',
        status: 'andamento',
        step: 'planejamento_diligencia',
        financial_resource_type: build(:financial_resource_type)
      }
    end

    it 'validates presence of object_name' do
      plan = build(:contract_plan, valid_attributes.merge(object_name: nil))
      expect(plan).not_to be_valid
      expect(plan.errors[:object_name]).to be_present
    end

    it 'validates length of object_name' do
      plan_short = build(:contract_plan, valid_attributes.merge(object_name: 'ab'))
      expect(plan_short).not_to be_valid

      plan_long = build(:contract_plan, valid_attributes.merge(object_name: 'a' * 201))
      expect(plan_long).not_to be_valid
    end

    it 'validates numericality of estimated_value' do
      plan = build(:contract_plan, valid_attributes.merge(estimated_value: 0))
      expect(plan).not_to be_valid

      plan.estimated_value = 10.5
      expect(plan).to be_valid
    end

    it 'allows valid pca_code and pca_year' do
      plan = build(:contract_plan, valid_attributes.merge(pca_code: '123', pca_year: '2026'))
      expect(plan).to be_valid
    end

    it 'rejects invalid pca_code' do
      plan = build(:contract_plan, valid_attributes.merge(pca_code: '123A'))
      expect(plan).not_to be_valid
    end

    it 'rejects invalid pca_year' do
      plan = build(:contract_plan, valid_attributes.merge(pca_year: '202A'))
      expect(plan).not_to be_valid
    end

    it 'requires new mandatory modal fields' do
      plan = ContractPlan.new
      expect(plan).not_to be_valid
      expect(plan.errors.attribute_names).to include(:pca_code, :pca_year, :description, :justification, :estimated_date, :estimated_value)
    end
  end

  describe '#title' do
    it 'returns the formatted title' do
      plan = build(:contract_plan, pca_code: '123', pca_year: '2026', process: '001', object_name: 'Test Object')
      expect(plan.title).to eq('123/2026 - 001 - Test Object')
    end
  end

  describe '.search' do
    let!(:plan_a) { create(:contract_plan, pca_code: '100', pca_year: '2025', process: 'PROC001', object_name: 'Computadores') }
    let!(:plan_b) { create(:contract_plan, pca_code: '200', pca_year: '2026', process: 'PROC002', object_name: 'Cadeiras') }

    it 'finds by pca_code' do
      expect(ContractPlan.search('100')).to include(plan_a)
      expect(ContractPlan.search('100')).not_to include(plan_b)
    end

    it 'finds by pca_year' do
      expect(ContractPlan.search('2026')).to include(plan_b)
      expect(ContractPlan.search('2026')).not_to include(plan_a)
    end

    it 'finds by process' do
      expect(ContractPlan.search('PROC001')).to include(plan_a)
      expect(ContractPlan.search('PROC001')).not_to include(plan_b)
    end

    it 'finds by object_name ignoring case' do
      expect(ContractPlan.search('comput')).to include(plan_a)
      expect(ContractPlan.search('comput')).not_to include(plan_b)
    end

    it 'returns all when query is blank' do
      expect(ContractPlan.search('')).to include(plan_a, plan_b)
      expect(ContractPlan.search(nil)).to include(plan_a, plan_b)
    end
  end
end
