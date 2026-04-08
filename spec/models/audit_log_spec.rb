# frozen_string_literal: true

require "rails_helper"

RSpec.describe AuditLog, type: :model do
  describe "database triggers" do
    let(:user) { create(:user) }

    before do
      # Set app.current_user_id just like the application controller
      ActiveRecord::Base.connection.execute("SET app.current_user_id = '#{user.id}'")
    end

    after do
      ActiveRecord::Base.connection.execute("SET app.current_user_id = ''")
    end

    it "creates an AuditLog on INSERT", :aggregate_failures do
      expect do
        create(:department, name: "Engenharia")
      end.to change(described_class, :count).by(1)

      log = described_class.where(event: "INSERT", item_type: "departments").last
      expect(log.event).to eq("INSERT")
      expect(log.item_type).to eq("departments")
      expect(log.object_after["name"]).to eq("Engenharia")
      expect(log.object_before).to be_nil
      expect(log.metadata["user_id"]).to eq(user.id.to_s)
    end

    it "creates an AuditLog on UPDATE even with update_columns", :aggregate_failures do
      department = create(:department, name: "Engenharia")

      expect do
        # update_columns bypasses AR callbacks, so this tests the DB trigger directly
        # rubocop:disable Rails/SkipsModelValidations
        department.update_columns(name: "Tecnologia")
        # rubocop:enable Rails/SkipsModelValidations
      end.to change(described_class, :count).by(1)

      log = described_class.where(event: "UPDATE").last
      expect(log.event).to eq("UPDATE")
      expect(log.object_before["name"]).to eq("Engenharia")
      expect(log.object_after["name"]).to eq("Tecnologia")
      expect(log.metadata["user_id"]).to eq(user.id.to_s)
    end

    it "creates an AuditLog on DELETE", :aggregate_failures do
      department = create(:department)

      expect do
        department.destroy
      end.to change(described_class, :count).by(1)

      log = described_class.where(event: "DELETE").last
      expect(log.event).to eq("DELETE")
      expect(log.object_before["id"]).to eq(department.id)
      expect(log.object_after).to be_nil
    end

    it "filters secrets like encrypted_password" do
      # Creating user with a password
      expect do
        create(:user, password: "password123")
      end.to change(described_class, :count).by(1)

      log = described_class.last
      expect(log.item_type).to eq("users")
      expect(log.object_after.keys).not_to include("encrypted_password")
    end

    it "does not log updates that only touch ignored Devise fields" do
      user_to_update = create(:user)

      expect do
        user_to_update.update!(remember_created_at: Time.current)
      end.not_to change(described_class, :count)
    end

    it "logs updates to normal fields but strips Devise fields from the payload" do
      user_to_update = create(:user)

      expect do
        user_to_update.update!(name: "Novo Nome", remember_created_at: Time.current)
      end.to change(described_class, :count).by(1)

      log = described_class.where(item_type: "users", event: "UPDATE").last
      expect(log.object_after["name"]).to eq("Novo Nome")
      expect(log.object_after.keys).not_to include("remember_created_at", "updated_at")
    end
  end

  describe "instance methods" do
    let(:user) { create(:user) }
    let(:department) { create(:department) }
    let(:log) { create(:audit_log, item_id: department.id.to_s, item_type: "departments", event: "INSERT", metadata: { user_id: user.id }) }

    it "#readonly? returns true for persisted records" do
      expect(log.readonly?).to be true
    end

    it "#item returns the associated object" do
      expect(log.item).to eq(department)
    end

    it "#user returns the user from metadata" do
      expect(log.user).to eq(user)
    end

    it "#parent_resources (integration test)" do
      # Department has no belongs_to, so it should be empty
      expect(log.parent_resources).to eq([])
    end
  end

  describe "scopes" do
    let!(:old_log) { create(:audit_log, item_type: "users", event: "INSERT", created_at: 10.days.ago) }
    let!(:new_log) { create(:audit_log, item_type: "contracts", event: "UPDATE", created_at: 5.days.ago) }

    it ".by_item_type" do
      expect(described_class.by_item_type("users")).to include(old_log)
    end

    it ".by_event" do
      expect(described_class.by_event("INSERT")).to include(old_log)
      expect(described_class.by_event("INSERT")).not_to include(new_log)
    end

    it ".created_between" do
      expect(described_class.created_between(12.days.ago, 8.days.ago)).to include(old_log)
      expect(described_class.created_between(12.days.ago, 8.days.ago)).not_to include(new_log)
    end
  end
end
