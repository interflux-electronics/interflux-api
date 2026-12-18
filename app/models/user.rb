# == Schema Information
#
# Table name: users
#
#  id              :uuid             not null, primary key
#  abilities       :string
#  email           :string
#  password_digest :string
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  person_id       :uuid
#
# Indexes
#
#  index_users_on_email  (email) UNIQUE
#
class User < ApplicationRecord
  has_secure_password

  belongs_to :person, optional: true

  has_many :auth_sessions, dependent: :destroy
  has_many :refresh_tokens, through: :auth_sessions

  validates :email, presence: true, uniqueness: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8 }, if: -> { new_record? || !password.nil? }

  has_many :email_codes, dependent: :destroy
  has_many :refresh_tokens, dependent: :destroy

  def can?(ability)
    abilities.split(',').include?(ability)
  end
end
