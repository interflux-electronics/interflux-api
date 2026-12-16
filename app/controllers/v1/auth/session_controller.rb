module V1
  module Auth
    class AccessTokenController < ApplicationController
      def create
        return render json: { error: 'refresh token not found' }, status: 401 if record.nil?
        return render json: { error: 'refresh token expired' }, status: 401 if !record.valid_token?

        render status: 200, json: { access_token: access_token_for(record.user) }
      end

      private

      def record
        @record ||= RefreshToken.find_by(token: refresh_token)
      end

      def refresh_token
        create_params[:refresh_token]
      end

      def create_params
        params.permit(:refresh_token)
      end

      def access_token_for(user)
        payload = { 
          user_id: user.id, 
          exp: 1.hour.from_now.to_i 
        }
        
        JWT.encode(payload, Rails.application.secret_key_base)
      end
    end
  end
end
