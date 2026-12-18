namespace :auth do
  desc 'Remove expired refresh tokens and stale auth sessions'
  task cleanup: :environment do
    CleanupAuthSessionsJob.perform_now
  end
end
