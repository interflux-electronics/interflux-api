module V1
  module Auth
    class PasswordController < ApplicationController
      def check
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

      private

      def email
        user_params[:email]
      end

      def password
        user_params[:password]
      end

      def user_params
        params.require(:user).permit(:email, :password)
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
