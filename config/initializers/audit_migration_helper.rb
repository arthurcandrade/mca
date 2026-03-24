# frozen_string_literal: true

module AuditMigrationHelper
  def add_audit_trigger(table_name)
    execute <<-SQL.squish
      CREATE TRIGGER audit_trigger_#{table_name}
      AFTER INSERT OR UPDATE OR DELETE ON #{table_name}
      FOR EACH ROW EXECUTE FUNCTION fn_audit_record_change();
    SQL
  end

  def remove_audit_trigger(table_name)
    execute "DROP TRIGGER IF EXISTS audit_trigger_#{table_name} ON #{table_name};"
  end
end

ActiveSupport.on_load(:active_record) do
  ActiveRecord::Migration.include(AuditMigrationHelper)
end
