class User < ApplicationRecord
  PASSWORD_RESET_EXPIRATION = 15.minutes

  has_secure_password
  has_many :sessions, dependent: :destroy
  belongs_to :mosque

  enum :role, {
    admin:   "admin",
    officer: "officer"
  }, validate: true

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :name, presence: true
  validates :email_address, presence: true, uniqueness: true
  validates :locale, inclusion: { in: ->(_) { I18n.available_locales.map(&:to_s) } }
end
