# == Schema Information
#
# Table name: refresh_tokens
#
#  id              :uuid             not null, primary key
#  expires_at      :datetime         not null
#  token_digest    :string           not null
#  rotated_at      :datetime
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  auth_session_id :uuid             not null
#
# Indexes
#
#  index_refresh_tokens_on_auth_session_id  (auth_session_id)
#  index_refresh_tokens_on_token_digest     (token_digest) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (auth_session_id => auth_sessions.id)
#
class RefreshToken < ApplicationRecord
  belongs_to :auth_session
  validates :token_digest, :expires_at, presence: true

  def self.digest(token)
    Digest::SHA256.hexdigest(token)
  end

  def self.find_by_token(token)
    find_by(token_digest: digest(token))
  end

  def expired?
    expires_at < Time.current
  end

  def rotated?
    rotated_at.present?
  end
end
