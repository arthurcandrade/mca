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

ActiveRecord::Schema[8.1].define(version: 2026_03_02_192942) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "commitment_notes", force: :cascade do |t|
    t.string "action_identifier"
    t.decimal "commited_value"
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
    t.index ["financial_resource_type_id"], name: "index_commitment_notes_on_financial_resource_type_id"
  end

  create_table "contract_management_roles", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "contract_models", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "contract_plans", force: :cascade do |t|
    t.bigint "contract_model_id", null: false
    t.bigint "contract_status_id"
    t.bigint "contract_type_id"
    t.bigint "contracting_area_id"
    t.datetime "created_at", null: false
    t.string "description"
    t.date "estimated_date"
    t.decimal "estimated_value"
    t.bigint "financial_resource_type_id", null: false
    t.string "justification"
    t.string "local_description"
    t.string "object_name"
    t.string "pca_code"
    t.string "pca_year"
    t.string "pendency_description"
    t.bigint "plan_step_id"
    t.integer "priority_level", default: 0
    t.string "process"
    t.date "registration_date"
    t.datetime "updated_at", null: false
    t.index ["contract_model_id"], name: "index_contract_plans_on_contract_model_id"
    t.index ["contract_status_id"], name: "index_contract_plans_on_contract_status_id"
    t.index ["contract_type_id"], name: "index_contract_plans_on_contract_type_id"
    t.index ["contracting_area_id"], name: "index_contract_plans_on_contracting_area_id"
    t.index ["financial_resource_type_id"], name: "index_contract_plans_on_financial_resource_type_id"
    t.index ["plan_step_id"], name: "index_contract_plans_on_plan_step_id"
  end

  create_table "contract_statuses", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "contract_types", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "contracting_areas", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "contracts", force: :cascade do |t|
    t.string "contract_type"
    t.datetime "created_at", null: false
    t.text "description"
    t.date "end_date"
    t.date "limit_date"
    t.decimal "monthly_value"
    t.string "notice_number"
    t.string "object_name"
    t.string "process"
    t.date "start_date"
    t.bigint "supplier_id", null: false
    t.decimal "total_value"
    t.datetime "updated_at", null: false
    t.index ["supplier_id"], name: "index_contracts_on_supplier_id"
  end

  create_table "financial_resource_types", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "invoices", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "end_date"
    t.bigint "invoice_number"
    t.decimal "paid_value"
    t.bigint "payment_id", null: false
    t.string "reference_month"
    t.date "start_date"
    t.datetime "updated_at", null: false
    t.index ["payment_id"], name: "index_invoices_on_payment_id"
  end

  create_table "job_titles", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "payments", force: :cascade do |t|
    t.bigint "commitment_note_id"
    t.bigint "contract_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["contract_id"], name: "index_payments_on_contract_id"
  end

  create_table "plan_steps", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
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

  add_foreign_key "commitment_notes", "financial_resource_types"
  add_foreign_key "contract_plans", "contract_models"
  add_foreign_key "contract_plans", "contract_statuses"
  add_foreign_key "contract_plans", "contract_types"
  add_foreign_key "contract_plans", "contracting_areas"
  add_foreign_key "contract_plans", "plan_steps"
  add_foreign_key "contracts", "suppliers"
  add_foreign_key "invoices", "payments"
  add_foreign_key "payments", "contracts"
  add_foreign_key "supplier_contacts", "suppliers"
end
