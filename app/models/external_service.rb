# frozen_string_literal: true

class ExternalService < ApplicationRecord
  include Parameterizable

  attr_readonly :slug
  attr_accessor :allow_protected_changes

  enum :category, { hidden: 0, planning: 1, execution: 2, other: 3 }

  validates :name, length: { in: 3..16 }
  validates :url, presence: true, format: { with: URI::DEFAULT_PARSER.make_regexp(%w[http https]) }

  validate :prevent_name_change_on_integrated_services, on: :update

  private

  def prevent_name_change_on_integrated_services
    return unless slug.present? && name_changed? && allow_protected_changes != true

    errors.add(:name, :protected_name_change, message: "não pode ser alterado para serviços integrados")
  end
end
