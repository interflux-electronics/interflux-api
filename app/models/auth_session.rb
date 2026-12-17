# == Schema Information
#
# Table name: auth_sessions
#
#  id           :uuid             not null, primary key
#  ip           :inet
#  last_used_at :datetime
#  revoked_at   :datetime
#  user_agent   :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  user_id      :uuid             not null
#
# Indexes
#
#  index_auth_sessions_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
class AuthSession < ApplicationRecord
  belongs_to :user
  has_many :refresh_tokens, dependent: :delete_all

  scope :active, -> { where(revoked_at: nil) }

  def revoked?
    revoked_at.present?
  end

  def revoke!
    update!(revoked_at: Time.current)
  end

  def record_usage!(ip:)
    update_columns(last_used_at: Time.current, ip:)
  end
end
