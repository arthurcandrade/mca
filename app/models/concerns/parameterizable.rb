# frozen_string_literal: true

module Parameterizable
  extend ActiveSupport::Concern

  included do
    validates :name, presence: true, uniqueness: { case_sensitive: false }
    validates :active, inclusion: { in: [ true, false ] }

    scope :active, -> { where(active: true) }
    scope :inactive, -> { where(active: false) }
    scope :search, ->(q) { q.present? ? where("name ILIKE ?", "%#{q}%") : all }
  end
end
