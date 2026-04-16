# frozen_string_literal: true

require "rails_helper"

RSpec.describe AuditLogPolicy do
  subject(:policy) { described_class }

  let(:admin) { create(:user) }
  let(:manager) { create(:user) }
  let(:analyst) { create(:user) }
  let(:guest) { create(:user) }
  let(:record) { AuditLog }

  before do
    create(:assignment, user: admin, role: create(:role, slug: "admin"))
    create(:assignment, user: manager, role: create(:role, slug: "manager"))
    create(:assignment, user: analyst, role: create(:role, slug: "analyst"))
  end

  describe "Access rules" do
    it "permits only admin", :aggregate_failures do
      %i[index? show? purge?].each do |action|
        expect(policy.new(admin, record).send(action)).to be true
        expect(policy.new(manager, record).send(action)).to be false
        expect(policy.new(analyst, record).send(action)).to be false
        expect(policy.new(guest, record).send(action)).to be false
      end
    end
  end
end
