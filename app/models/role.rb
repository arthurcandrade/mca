# frozen_string_literal: true

class Role < ApplicationRecord
  has_many :assignments, dependent: :destroy
  has_many :users, through: :assignments

  validates :name, presence: true, length: { maximum: 20 }
  validates :slug, presence: true, uniqueness: true, length: { maximum: 20 }
end
