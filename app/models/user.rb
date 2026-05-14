# frozen_string_literal: true

class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :assignments, dependent: :destroy
  has_many :roles, through: :assignments

  validates :name, presence: true, length: { maximum: 100 }
  validates :registration, presence: true, uniqueness: true, length: { maximum: 16 }
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP, message: :invalid_email }

  def role?(role_slug)
    roles.exists?(slug: role_slug)
  end

  def active_for_authentication?
    super && active?
  end

  def inactive_message
    active? ? super : :account_inactive
  end
  scope :search, lambda { |query|
    return all if query.blank?

    where("name ILIKE :q OR email ILIKE :q OR registration ILIKE :q", q: "%#{query}%")
  }
  scope :active, -> { where(active: true) }
  scope :inactive, -> { where(active: false) }

  scope :ordered_by_active_and_name, lambda {
    order(active: :desc, name: :asc)
  }
end
