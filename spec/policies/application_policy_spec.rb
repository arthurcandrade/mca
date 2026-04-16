# frozen_string_literal: true

require "rails_helper"

RSpec.describe ApplicationPolicy do
  subject(:policy) { described_class }

  let(:admin) { create(:user) }
  let(:manager) { create(:user) }
  let(:analyst) { create(:user) }
  let(:guest) { create(:user) }
  let(:record) { instance_double(Object) }

  before do
    create(:assignment, user: admin, role: create(:role, slug: "admin"))
    create(:assignment, user: manager, role: create(:role, slug: "manager"))
    create(:assignment, user: analyst, role: create(:role, slug: "analyst"))
  end

  describe "General access (index, show)" do
    it "permits everyone", :aggregate_failures do
      [ admin, manager, analyst, guest ].each do |user|
        expect(policy.new(user, record).index?).to be true
        expect(policy.new(user, record).show?).to be true
      end
    end
  end

  describe "Mutations (create, update)" do
    it "permits any user with a role", :aggregate_failures do
      [ admin, manager, analyst ].each do |user|
        expect(policy.new(user, record).create?).to be true
        expect(policy.new(user, record).update?).to be true
      end
    end

    it "denies guest" do
      expect(policy.new(guest, record).create?).to be false
      expect(policy.new(guest, record).update?).to be false
    end
  end

  describe "Destruction" do
    it "permits only admin", :aggregate_failures do
      expect(policy.new(admin, record).destroy?).to be true
      expect(policy.new(manager, record).destroy?).to be false
      expect(policy.new(analyst, record).destroy?).to be false
      expect(policy.new(guest, record).destroy?).to be false
    end
  end
end
