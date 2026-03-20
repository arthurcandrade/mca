# frozen_string_literal: true

class Assignment < ApplicationRecord
  belongs_to :user
  belongs_to :role

  validates :user_id, uniqueness: { scope: :role_id, message: "has already been assigned to this role" }
end
