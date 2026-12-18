# Removes expired refresh tokens and stale auth sessions.
# Run weekly via `bin/rails auth:cleanup` (e.g. cron or a systemd timer).
class CleanupAuthSessionsJob < ApplicationJob
  queue_as :default

  STALE_SESSION_RETENTION = 30.days

  def perform
    cutoff = STALE_SESSION_RETENTION.ago

    deleted_tokens = RefreshToken.where('expires_at < ?', Time.current).delete_all

    stale_sessions = AuthSession
                     .where('revoked_at < ?', cutoff)
                     .or(AuthSession.where(revoked_at: nil).where('COALESCE(last_used_at, created_at) < ?', cutoff))

    deleted_sessions = stale_sessions.destroy_all.size

    Rails.logger.info(
      "CleanupAuthSessionsJob removed #{deleted_tokens} expired refresh tokens and #{deleted_sessions} stale auth sessions"
    )
  end
end
