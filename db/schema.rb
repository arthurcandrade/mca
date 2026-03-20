# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_03_16_213047) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "assignments", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "role_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["role_id"], name: "index_assignments_on_role_id"
    t.index ["user_id"], name: "index_assignments_on_user_id"
  end

  create_table "commitment_notes", force: :cascade do |t|
    t.string "action_identifier"
    t.bigint "commited_value_cents", default: 0, null: false
    t.string "commited_value_currency", default: "BRL", null: false
    t.string "compressed_allocation"
    t.datetime "created_at", null: false
    t.string "document_number"
    t.string "expense_nature"
    t.bigint "financial_resource_type_id"
    t.string "nature_description"
    t.string "process"
    t.string "reference"
    t.string "source_number"
    t.datetime "updated_at", null: false
    t.index ["document_number"], name: "index_commitment_notes_on_document_number", unique: true
    t.index ["financial_resource_type_id"], name: "index_commitment_notes_on_financial_resource_type_id"
  end

  create_table "contract_management_roles", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "contract_plans", force: :cascade do |t|
    t.integer "contract_model", default: 0
    t.bigint "contract_type_id"
    t.datetime "created_at", null: false
    t.bigint "department_id"
    t.string "description"
    t.date "estimated_date"
    t.bigint "estimated_value_cents", default: 0, null: false
    t.string "estimated_value_currency", default: "BRL", null: false
    t.bigint "financial_resource_type_id", null: false
    t.string "justification"
    t.string "local_description"
    t.string "object_name"
    t.string "pca_code"
    t.string "pca_year"
    t.string "pendency_description"
    t.integer "priority_level", default: 0
    t.string "process"
    t.date "registration_date"
    t.integer "status", default: 0
    t.integer "step", default: 0
    t.datetime "updated_at", null: false
    t.index ["contract_type_id"], name: "index_contract_plans_on_contract_type_id"
    t.index ["department_id"], name: "index_contract_plans_on_department_id"
    t.index ["financial_resource_type_id"], name: "index_contract_plans_on_financial_resource_type_id"
  end

  create_table "contract_types", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "contracts", force: :cascade do |t|
    t.integer "additive_term_type"
    t.bigint "contract_plan_id"
    t.integer "contract_type", default: 1
    t.datetime "created_at", null: false
    t.text "description"
    t.date "end_date"
    t.date "limit_date"
    t.bigint "monthly_value_cents", default: 0, null: false
    t.string "monthly_value_currency", default: "BRL", null: false
    t.string "notice_number"
    t.string "object_name"
    t.string "process"
    t.date "start_date"
    t.bigint "supplier_id", null: false
    t.bigint "total_value_cents", default: 0, null: false
    t.string "total_value_currency", default: "BRL", null: false
    t.datetime "updated_at", null: false
    t.index ["contract_plan_id"], name: "index_contracts_on_contract_plan_id"
    t.index ["supplier_id"], name: "index_contracts_on_supplier_id"
  end

  create_table "departments", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "financial_resource_types", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "invoice_commitment_notes", force: :cascade do |t|
    t.bigint "commitment_note_id", null: false
    t.datetime "created_at", null: false
    t.bigint "invoice_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "used_value_cents", default: 0, null: false
    t.string "used_value_currency", default: "BRL", null: false
    t.index ["commitment_note_id"], name: "index_invoice_commitment_notes_on_commitment_note_id"
    t.index ["invoice_id"], name: "index_invoice_commitment_notes_on_invoice_id"
  end

  create_table "invoices", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "end_date"
    t.bigint "invoice_number"
    t.bigint "payment_id", null: false
    t.integer "reference_month"
    t.date "start_date"
    t.datetime "updated_at", null: false
    t.index ["invoice_number"], name: "index_invoices_on_invoice_number", unique: true
    t.index ["payment_id"], name: "index_invoices_on_payment_id"
  end

  create_table "job_titles", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "management_team_members", force: :cascade do |t|
    t.bigint "contract_id", null: false
    t.bigint "contract_management_role_id", null: false
    t.datetime "created_at", null: false
    t.bigint "team_member_id", null: false
    t.datetime "updated_at", null: false
    t.index ["contract_id"], name: "index_management_team_members_on_contract_id"
    t.index ["contract_management_role_id"], name: "index_management_team_members_on_contract_management_role_id"
    t.index ["team_member_id"], name: "index_management_team_members_on_team_member_id"
  end

  create_table "payments", force: :cascade do |t|
    t.bigint "contract_id", null: false
    t.datetime "created_at", null: false
    t.string "description", limit: 100
    t.datetime "updated_at", null: false
    t.index ["contract_id"], name: "index_payments_on_contract_id"
  end

  create_table "planning_team_members", force: :cascade do |t|
    t.bigint "contract_plan_id", null: false
    t.datetime "created_at", null: false
    t.integer "plan_role"
    t.bigint "team_member_id", null: false
    t.datetime "updated_at", null: false
    t.index ["contract_plan_id"], name: "index_planning_team_members_on_contract_plan_id"
    t.index ["team_member_id"], name: "index_planning_team_members_on_team_member_id"
  end

  create_table "roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_roles_on_slug", unique: true
  end

  create_table "supplier_addresses", force: :cascade do |t|
    t.string "city"
    t.string "complement"
    t.datetime "created_at", null: false
    t.string "district"
    t.string "postal_code"
    t.string "state"
    t.string "street_address"
    t.bigint "supplier_id", null: false
    t.datetime "updated_at", null: false
    t.index ["supplier_id"], name: "index_supplier_addresses_on_supplier_id"
  end

  create_table "supplier_contacts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email_address"
    t.string "name"
    t.string "phone_number"
    t.string "position"
    t.bigint "supplier_id", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_supplier_contacts_on_email_address"
    t.index ["supplier_id"], name: "index_supplier_contacts_on_supplier_id"
  end

  create_table "suppliers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "document_identifier"
    t.string "name"
    t.string "trade"
    t.datetime "updated_at", null: false
  end

  create_table "team_members", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.bigint "department_id", null: false
    t.string "email"
    t.bigint "job_title_id", null: false
    t.string "name"
    t.string "registration"
    t.datetime "updated_at", null: false
    t.index ["department_id"], name: "index_team_members_on_department_id"
    t.index ["job_title_id"], name: "index_team_members_on_job_title_id"
  end

  create_table "users", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "name", null: false
    t.string "provider"
    t.string "registration", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "uid"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["registration"], name: "index_users_on_registration", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "assignments", "roles"
  add_foreign_key "assignments", "users"
  add_foreign_key "commitment_notes", "financial_resource_types"
  add_foreign_key "contract_plans", "contract_types"
  add_foreign_key "contract_plans", "departments"
  add_foreign_key "contracts", "contract_plans"
  add_foreign_key "contracts", "suppliers"
  add_foreign_key "invoice_commitment_notes", "commitment_notes"
  add_foreign_key "invoice_commitment_notes", "invoices"
  add_foreign_key "invoices", "payments"
  add_foreign_key "management_team_members", "contract_management_roles"
  add_foreign_key "management_team_members", "contracts"
  add_foreign_key "management_team_members", "team_members"
  add_foreign_key "payments", "contracts"
  add_foreign_key "planning_team_members", "contract_plans"
  add_foreign_key "planning_team_members", "team_members"
  add_foreign_key "supplier_addresses", "suppliers"
  add_foreign_key "supplier_contacts", "suppliers"
  add_foreign_key "team_members", "departments"
  add_foreign_key "team_members", "job_titles"
end
