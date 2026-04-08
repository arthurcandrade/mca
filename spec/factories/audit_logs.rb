# frozen_string_literal: true

FactoryBot.define do
  factory :audit_log do
    id { SecureRandom.uuid }
    item_type { "suppliers" }
    item_id { "1" }
    event { "INSERT" }
    object_after { { name: "Test Item" } }
    metadata { { user_id: 1 } }
    created_at { Time.current }
  end
end
