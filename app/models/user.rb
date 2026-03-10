class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :invitable, :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :assignments, dependent: :destroy
  has_many :roles, through: :assignments

  validates :name, presence: true
  validates :registration, presence: true, uniqueness: true
  validates :email, format: { with: /\A[\w+\-.]+@tjgo\.jus\.br\z/i, message: "deve terminar com @tjgo.jus.br" }

  def has_role?(role_slug)
    roles.exists?(slug: role_slug)
  end

  def active_for_authentication?
    super && active?
  end

  def inactive_message
    active? ? super : :account_inactive
  end
end
