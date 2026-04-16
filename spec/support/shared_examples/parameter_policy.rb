# frozen_string_literal: true

RSpec.shared_examples "a parameter policy" do
  subject(:policy) { described_class }

  let(:admin) { create(:user) }
  let(:manager) { create(:user) }
  let(:analyst) { create(:user) }
  let(:guest) { create(:user) }
  let(:factory_name) { described_class.to_s.gsub("Policy", "").underscore.to_sym }
  let(:record) do
    if FactoryBot.factories.registered?(factory_name)
      build_stubbed(factory_name)
    else
      :parameter
    end
  end

  before do
    admin.roles << (Role.find_by(slug: "admin") || create(:role, slug: "admin"))
    manager.roles << (Role.find_by(slug: "manager") || create(:role, slug: "manager"))
    analyst.roles << (Role.find_by(slug: "analyst") || create(:role, slug: "analyst"))
  end

  it "permits only admin to manage", :aggregate_failures do
    actions = %i[index? show? create? update? destroy? toggle_active? reactivate? deactivate?]

    actions.each do |action|
      expect(policy.new(admin, record).send(action)).to be true
      expect(policy.new(manager, record).send(action)).to be false
      expect(policy.new(analyst, record).send(action)).to be false
      expect(policy.new(guest, record).send(action)).to be false
    end
  end
end
