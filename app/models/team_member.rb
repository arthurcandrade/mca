# frozen_string_literal: true

class TeamMember < ApplicationRecord
  belongs_to :job_title
  belongs_to :department

  has_many :management_team_members, dependent: :destroy
  has_many :planning_team_members, dependent: :destroy

  validates :name, presence: true
  validates :registration, presence: true, uniqueness: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP, message: "deve ser um e-mail válido" }
  scope :search, lambda { |query|
    return all if query.blank?

    where("name ILIKE :q OR registration ILIKE :q OR email ILIKE :q", q: "%#{query}%")
  }
  scope :active, -> { where(active: true) }
  scope :inactive, -> { where(active: false) }

  scope :ordered_by_active_and_name, lambda {
    order(active: :desc, name: :asc)
  }
end
