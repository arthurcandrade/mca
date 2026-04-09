# frozen_string_literal: true

class CreateAuditLogs < ActiveRecord::Migration[8.1]
  def up
    # Create the partitioned table
    execute <<-SQL.squish
      CREATE TABLE audit_logs (
        id bigserial NOT NULL,
        item_type varchar NOT NULL,
        item_id bigint NOT NULL,
        event varchar NOT NULL,
        object_before jsonb,
        object_after jsonb,
        metadata jsonb DEFAULT '{}',
        created_at timestamp(6) without time zone NOT NULL,
        PRIMARY KEY (id, created_at)
      ) PARTITION BY RANGE (created_at);
    SQL

    # Create partitions for the current and next year for safe window
    current_year = Date.current.year
    execute <<-SQL.squish
      CREATE TABLE audit_logs_#{current_year} PARTITION OF audit_logs
      FOR VALUES FROM ('#{current_year}-01-01') TO ('#{current_year + 1}-01-01');
    SQL

    execute <<-SQL.squish
      CREATE TABLE audit_logs_#{current_year + 1} PARTITION OF audit_logs
      FOR VALUES FROM ('#{current_year + 1}-01-01') TO ('#{current_year + 2}-01-01');
    SQL

    # Add indices for performance
    execute "CREATE INDEX index_audit_logs_on_item ON audit_logs (item_type, item_id);"
    execute "CREATE INDEX index_audit_logs_on_created_at ON audit_logs (created_at DESC);"
    execute "CREATE INDEX index_audit_logs_on_user_id ON audit_logs ((metadata->>'user_id'));"

    # Create the generic PL/pgSQL audit trigger function
    execute <<-SQL
      CREATE OR REPLACE FUNCTION fn_audit_record_change() RETURNS trigger AS $$
      DECLARE
        excluded_fields text[] := ARRAY[
          'encrypted_password', 'reset_password_token', 'remember_created_at',
          'sign_in_count', 'current_sign_in_at', 'last_sign_in_at',
          'current_sign_in_ip', 'last_sign_in_ip', 'updated_at', 'created_at',
          'reset_password_sent_at', 'uid', 'provider'
        ];
        k text;
        obj_before jsonb;
        obj_after jsonb;
      BEGIN
        IF TG_OP = 'INSERT' THEN
          obj_after := to_jsonb(NEW.*) - excluded_fields;
          obj_before := NULL;
        ELSIF TG_OP = 'UPDATE' THEN
          obj_after := to_jsonb(NEW.*) - excluded_fields;
          obj_before := to_jsonb(OLD.*) - excluded_fields;
        ELSIF TG_OP = 'DELETE' THEN
          obj_after := NULL;
          obj_before := to_jsonb(OLD.*) - excluded_fields;
        END IF;

        IF obj_after IS NOT NULL THEN
          -- Remove secrets
          FOR k IN SELECT jsonb_object_keys(obj_after) LOOP
            IF k LIKE '%secret%' OR k LIKE '%key%' THEN
              obj_after := obj_after - k;
            END IF;
          END LOOP;
        END IF;

        IF obj_before IS NOT NULL THEN
          -- Remove secrets
          FOR k IN SELECT jsonb_object_keys(obj_before) LOOP
            IF k LIKE '%secret%' OR k LIKE '%key%' THEN
              obj_before := obj_before - k;
            END IF;
          END LOOP;
        END IF;

        -- Only insert if there is a difference or it's not an UPDATE
        IF TG_OP != 'UPDATE' OR obj_before IS DISTINCT FROM obj_after THEN
          INSERT INTO audit_logs (item_type, item_id, event, object_before, object_after, metadata, created_at)
          VALUES (
            TG_TABLE_NAME,
            COALESCE(NEW.id, OLD.id),
            TG_OP,
            obj_before,
            obj_after,
            jsonb_build_object(
              'user_id', current_setting('app.current_user_id', true),
              'request_id', current_setting('app.request_id', true)
            ),
            CURRENT_TIMESTAMP
          );
        END IF;

        IF TG_OP = 'DELETE' THEN
          RETURN OLD;
        ELSE
          RETURN NEW;
        END IF;
      END;
      $$ LANGUAGE plpgsql;
    SQL

    # Apply trigger to all tables
    tables = ActiveRecord::Base.connection.tables.reject { |t| t.start_with?("audit_logs") || t == "schema_migrations" || t == "ar_internal_metadata" }
    tables.each do |table|
      execute <<-SQL.squish
        CREATE TRIGGER audit_trigger_#{table}
        AFTER INSERT OR UPDATE OR DELETE ON #{table}
        FOR EACH ROW EXECUTE FUNCTION fn_audit_record_change();
      SQL
    end
  end

  def down
    execute "DROP FUNCTION IF EXISTS fn_audit_record_change() CASCADE;"
    execute "DROP TABLE IF EXISTS audit_logs;"
  end
end
