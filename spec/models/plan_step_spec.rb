require 'rails_helper'

RSpec.describe PlanStep, type: :model do
  describe 'validations' do
    it 'is valid with a name' do
      expect(build(:plan_step, name: 'Etapa 1')).to be_valid
    end

    it 'is invalid without a name' do
      expect(build(:plan_step, name: nil)).not_to be_valid
    end
  end
end
