module V1
  module Auth
    class UserController < ApplicationController
      include AuthConcern

      def index
        forbidden
      end

      def show
        authenticate_request!
        authorise_ability!

        # This end point returns the User record that matches the ID of authenticated @user.
        @record_id = @session.user.id

        # The user does not need the "read_users" ability to retrieve their own User.
        @user_is_able = true

        allow_show
      end

      def create
        forbidden
      end

      def update
        # TODO: review
        # @record_id = @session.user.id
        # allow_update

        forbidden
      end

      def destroy
        forbidden
      end

      private

      def model_class
        User
      end

      def serializer_class
        V1::Auth::UserSerializer
      end

      def permitted_includes
        %i[
          person
        ]
      end

      def creatable_attributes
        %i[
          email
          password
        ]
      end

      def creatable_relationships
        %i[
          person
        ]
      end
    end
  end
end
