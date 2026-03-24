# frozen_string_literal: true

require "rails_helper"

RSpec.describe AuditLogPolicy do
  subject(:policy) { described_class }

  let(:admin_user) { create(:user) }
  let(:regular_user) { create(:user) }
  let(:admin_role) { create(:role, :admin) }
  let(:regular_role) { create(:role, :analyst) }

  before do
    admin_user.roles << admin_role
    regular_user.roles << regular_role
  end

  describe "authorization rules" do
    it "grants index?, show? and purge? to admin users" do
      expect(policy.new(admin_user, AuditLog).index?).to be true
      expect(policy.new(admin_user, AuditLog).show?).to be true
      expect(policy.new(admin_user, AuditLog).purge?).to be true
    end

    it "denies access if user is not an admin" do
      expect(policy.new(regular_user, AuditLog).index?).to be false
      expect(policy.new(regular_user, AuditLog).show?).to be false
      expect(policy.new(regular_user, AuditLog).purge?).to be false
    end
  end
end
