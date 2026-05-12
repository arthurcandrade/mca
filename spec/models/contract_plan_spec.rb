# frozen_string_literal: true

require "rails_helper"

RSpec.describe ContractPlan, type: :model do
  describe "validations" do
    let(:valid_attributes) do
      {
        pca_code: "123", pca_year: "2026", object_name: "Test Object",
        description: "Test Demanda", justification: "Test Justification",
        loa_reference: "Lei Orçamentária Anual № 24.019, de 06 de janeiro de 2026.",
        estimated_value: 1000.50, estimated_date: Date.tomorrow,
        department: build(:department),
        contract_model: "contratacao",
        status: "andamento",
        step: "planejamento_diligencia",
        financial_resource_type: "custeio"
      }
    end

    it "validates presence of object_name" do
      plan = build(:contract_plan, valid_attributes.merge(object_name: nil))
      expect(plan).not_to be_valid
      expect(plan.errors[:object_name]).to be_present
    end

    it "validates presence of description" do
      plan = build(:contract_plan, valid_attributes.merge(description: nil))
      expect(plan).not_to be_valid
      expect(plan.errors[:description]).to be_present
    end

    it "validates length of object_name" do
      plan_short = build(:contract_plan, valid_attributes.merge(object_name: "a"))
      expect(plan_short).to be_valid

      plan_long = build(:contract_plan, valid_attributes.merge(object_name: "a" * 81))
      expect(plan_long).not_to be_valid
    end

    it "validates numericality of estimated_value" do
      plan = build(:contract_plan, valid_attributes.merge(estimated_value: 0))
      expect(plan).not_to be_valid

      plan.estimated_value = 10.5
      expect(plan).to be_valid
    end

    it "allows valid pca_code and pca_year" do
      plan = build(:contract_plan, valid_attributes.merge(pca_code: "123", pca_year: "2026"))
      expect(plan).to be_valid
    end

    it "rejects invalid pca_code" do
      plan = build(:contract_plan, valid_attributes.merge(pca_code: "123A"))
      expect(plan).not_to be_valid
    end

    it "rejects invalid pca_year" do
      plan = build(:contract_plan, valid_attributes.merge(pca_year: "202A"))
      expect(plan).not_to be_valid
    end

    it "validates format of process" do
      plan_valid = build(:contract_plan, valid_attributes.merge(process: "123456"))
      expect(plan_valid).to be_valid

      plan_invalid = build(:contract_plan, valid_attributes.merge(process: "123-456"))
      expect(plan_invalid).not_to be_valid

      plan_alpha = build(:contract_plan, valid_attributes.merge(process: "abc"))
      expect(plan_alpha).not_to be_valid
    end

    it "requires new mandatory modal fields" do
      plan = described_class.new
      expect(plan).not_to be_valid
      expect(plan.errors.attribute_names).to include(:pca_code, :pca_year, :justification,
                                                     :estimated_date, :estimated_value)
    end
  end

  describe "#title" do
    it "returns the formatted title" do
      plan = build(:contract_plan, pca_code: "123", pca_year: "2026", process: "001", object_name: "Test Object")
      expect(plan.title).to eq("123/2026 - 001 - Test Object")
    end
  end

  describe ".search" do
    let!(:plan_a) do
      create(:contract_plan, pca_code: "100", pca_year: "2025", process: "001", object_name: "Computadores")
    end
    let!(:plan_b) do
      create(:contract_plan, pca_code: "200", pca_year: "2026", process: "002", object_name: "Cadeiras")
    end

    it "finds by pca_code" do
      expect(described_class.search("100")).to include(plan_a)
      expect(described_class.search("100")).not_to include(plan_b)
    end

    it "finds by pca_year" do
      expect(described_class.search("2026")).to include(plan_b)
      expect(described_class.search("2026")).not_to include(plan_a)
    end

    it "finds by process" do
      expect(described_class.search("001")).to include(plan_a)
      expect(described_class.search("001")).not_to include(plan_b)
    end

    it "finds by object_name ignoring case" do
      expect(described_class.search("comput")).to include(plan_a)
      expect(described_class.search("comput")).not_to include(plan_b)
    end

    it "returns all when query is blank" do
      expect(described_class.search("")).to include(plan_a, plan_b)
      expect(described_class.search(nil)).to include(plan_a, plan_b)
    end
  end

  describe "step_updated_at tracking" do
    let(:contract_plan) { create(:contract_plan, step: :indefinido) }

    it "sets step_updated_at on creation if step is present" do
      expect(contract_plan.step_updated_at).to be_present
    end

    it "updates step_updated_at when step changes" do
      initial_time = contract_plan.step_updated_at
      travel_to 1.day.from_now do
        contract_plan.update!(step: :planejamento_diligencia)
        expect(contract_plan.step_updated_at).to be > initial_time
      end
    end

    it "does not update step_updated_at when other fields change" do
      initial_time = contract_plan.step_updated_at
      travel_to 1.day.from_now do
        contract_plan.update!(object_name: "New Name")
        expect(contract_plan.step_updated_at).to eq(initial_time)
      end
    end
  end

  describe "#days_since_last_step_update" do
    it "returns 0 when step_updated_at is nil" do
      contract_plan = build(:contract_plan, step_updated_at: nil)
      expect(contract_plan.days_since_last_step_update).to eq(0)
    end

    it "returns the correct number of days" do
      contract_plan = build(:contract_plan, step_updated_at: 5.days.ago)
      expect(contract_plan.days_since_last_step_update).to eq(5)
    end
  end

  describe "#departments" do
    let(:dept_a) { create(:department, name: "Dept A") }
    let(:dept_b) { create(:department, name: "Dept B") }
    let(:contract_plan) { create(:contract_plan) }
    let(:member_a) { create(:team_member, department: dept_a) }
    let(:member_b) { create(:team_member, department: dept_b) }
    let(:member_c) { create(:team_member, department: dept_a) }

    before do
      create(:planning_team_member, contract_plan: contract_plan, team_member: member_a)
      create(:planning_team_member, contract_plan: contract_plan, team_member: member_b)
      create(:planning_team_member, contract_plan: contract_plan, team_member: member_c)
    end

    it "returns unique departments from planning team members" do
      expect(contract_plan.departments).to contain_exactly(dept_a, dept_b)
    end
  end

  describe "#department_names" do
    let(:dept_a) { create(:department, name: "Financeiro") }
    let(:dept_b) { create(:department, name: "Jurídico") }
    let(:contract_plan) { create(:contract_plan) }
    let(:member_a) { create(:team_member, department: dept_a) }
    let(:member_b) { create(:team_member, department: dept_b) }

    before do
      create(:planning_team_member, contract_plan: contract_plan, team_member: member_a)
      create(:planning_team_member, contract_plan: contract_plan, team_member: member_b)
    end

    it "returns only the names of the departments" do
      expect(contract_plan.department_names).to contain_exactly("Financeiro", "Jurídico")
    end
  end
end
