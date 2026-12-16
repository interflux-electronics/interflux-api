module V1
  module Auth
    class RefreshTokenController < ApplicationController
      # Returns a refresh token if valid user email and password combo is provided (log in)
      def create
        return head 401 if email.nil?
        return head 401 if password.nil?

        user = User.find_by(email: email)

        return head 401 if user.nil?

        user = user.authenticate(password)

        return 401 if user.nil?

        rt = generate_refresh_token(user)

        render status: 200, json: {
          refresh_token: rt
        }
      end

      # Destroys refresh token (log out)
      def destroy
        record = RefreshToken.find_by(token: refresh_token)
        record.destroy

        render status: :ok
      end

      private

      def email
        create_params[:email]
      end

      def password
        create_params[:password]
      end

      def refresh_token
        destroy_params[:refresh_token]
      end

      def create_params
        params.require(:user).permit(:email, :password)
      end

      def destroy_params
        params.permit(:refresh_token)
      end

      # Generate, persist and return a refresh token
      def generate_refresh_token(user)
        token = SecureRandom.hex(32)
        RefreshToken.create!(
          user:,
          token:,
          expires_at: 7.days.from_now
        )
        token
      end
    end
  end
end
