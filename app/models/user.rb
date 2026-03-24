class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, { guest: 0, admin: 1 }, default: :guest

  has_one :resume, dependent: :destroy

  before_validation :assign_default_role, on: :create

  private

  def assign_default_role
    self.role ||= :guest
  end
end
