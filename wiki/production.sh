# ---------

# DATABASE

# Sync dev database with prod

fp sync

# Seed production database

export RAILS_ENV=production
bin/rails db:seed
bin/rails db:seed:products

# ---------

# CDN

# Sync up CdnFile in database with the actual files in the CDN

bin/rails cdn:sync

# ---------

# PUMA

# After server reboot

ssh bot@server.interflux.com -i ~/.ssh/bot@server.interflux.com
cd /var/www/api.interflux.com/builds/production/latest
bin/puma -e production
# which should do the same as:
# bin/puma --environment production
# bin/puma --config config/puma/production.rb

# Control Puma

bin/pumactl -F config/puma/production.rb -T '12345' start
bin/pumactl -F config/puma/production.rb -T '12345' stop
bin/pumactl -F config/puma/production.rb -T '12345' phased-restart

# Access production console

bin/rails console production

# ---------

# SANITY CHECKS

# From local
curl https://api.interflux.com/sanity-check -H "Content-Type: application/vnd.api+json"

# On server
curl --unix-socket /var/www/api.interflux.com/sockets/puma.sock https://api.interflux.com/sanity-check -H "Content-Type: application/vnd.api+json"

# ---------

# USERS

# First set the production environment flag
export RAILS_ENV=production

# Create user
bin/rails user:create email=foo@bar password=1234 first_name=John last_name=Doe

# Update password
bin/rails user:password email=foo@bar email=12345

# Delete user
bin/rails user:delete email=foo@bar

# ---------

# JOBS

# Currently Rails does not yet have a queueing system for jobs.
# Recurring jobs are at present run by crontab.

# First run the job manually to verify it works.
sudo -u bot bash -lc 'cd /var/www/api.interflux.com && RAILS_ENV=production /home/bot/.rbenv/shims/bundle exec rails auth:cleanup'

# Then schedule the routine
sudo crontab -u bot -e
0 3 * * 0 cd /var/www/api.interflux.com && RAILS_ENV=production /home/bot/.rbenv/shims/bundle exec rails auth:cleanup >> /var/log/api.interflux.com/auth-cleanup.log 2>&1
sudo crontab -u bot -l