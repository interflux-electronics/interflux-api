module V1
  module Auth
    class SessionsController < ApplicationController
      include AuthConcern

      ACCESS_TOKEN_TTL = 10.minutes
      REFRESH_TOKEN_TTL = 7.days

      # POST /v1/auth/sessions
      def create
        return verify_password if strategy == 'password' && email && password

        # TODO: verify_email_code if strategy == 'email-code'
        # TODO: verify_passkey if strategy == 'passkey'

        head 401
      end

      # POST /v1/auth/sessions/refresh
      def refresh
        record = RefreshToken.find_by(token_digest: RefreshToken.digest(params[:refresh_token].to_s))

        return render_error(401, 'invalid-refresh-token') if record.nil?

        auth_session = nil
        refresh_token = nil
        error_code = nil

        # Lock the row so two simultaneous refreshes can't both use the same token.
        record.with_lock do
          auth_session = record.auth_session

          if auth_session.revoked?
            error_code = 'session-revoked'
            next
          end

          if record.rotated?
            # Reuse of a rotated token: assume it was stolen and log out this device
            auth_session.revoke!
            error_code = 'refresh-token-reused'
            next
          end

          if record.expired?
            error_code = 'refresh-token-expired'
            next
          end

          record.update!(rotated_at: Time.current)
          auth_session.record_usage!(ip: request.remote_ip)
          refresh_token = create_refresh_token(auth_session)
        end

        return render_error(401, error_code) if error_code

        render status: 200, json: token_payload(auth_session, refresh_token)
      end

      # DELETE /v1/auth/sessions/current
      def destroy_current
        authorise_user

        @session.revoke!

        head :no_content
      end

      private

      def create_params
        params.permit(:strategy, :email, :password)
      end

      def strategy
        create_params['strategy']
      end

      def email
        create_params['email']
      end

      def password
        create_params['password']
      end

      def verify_password
        user = User.authenticate_by(email:, password:)

        return render_error(401, 'invalid-credentials') unless user

        session = nil
        refresh_token = nil

        ActiveRecord::Base.transaction do
          session = AuthSession.create!(
            user:,
            user_agent: request.user_agent,
            ip: request.remote_ip,
            last_used_at: Time.current
          )
          refresh_token = create_refresh_token(session)
        end

        render status: 201, json: token_payload(session, refresh_token)
      end

      def token_payload(session, refresh_token)
        {
          rt: refresh_token,
          at: create_access_token(session),
          rt_expires_at: REFRESH_TOKEN_TTL.from_now.iso8601,
          at_expires_at: ACCESS_TOKEN_TTL.from_now.iso8601
        }
      end

      # Persist only the digest of the RT and return the raw token to the client once
      def create_refresh_token(session)
        token = SecureRandom.hex(32)
        session.refresh_tokens.create!(
          token_digest: RefreshToken.digest(token),
          expires_at: REFRESH_TOKEN_TTL.from_now
        )
        token
      end

      def create_access_token(session)
        now = Time.current.to_i

        payload = {
          sub: session.user_id,
          sid: session.id,
          iat: now,
          exp: now + ACCESS_TOKEN_TTL.to_i,
          iss: AuthConcern::JWT_ISSUER,
          aud: AuthConcern::JWT_AUDIENCE
        }

        JWT.encode(
          payload,
          AuthConcern.jwt_secret,
          AuthConcern::JWT_ALGORITHM
        )
      end

      def not_implemented
        render_error(501, 'not-implemented', 'This login method is not available yet.')
      end
    end
  end
end
