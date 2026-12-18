# The purpose of this controller concern is to inject authentication logic into controllers.
# To prevent endpoints from being used except by logged in users with the right abilities, add this:
# before_action :authenticate_request!, :authorise_ability!
#
module AuthConcern
  extend ActiveSupport::Concern

  JWT_ALGORITHM = 'HS256'.freeze
  JWT_ISSUER = 'api.interflux.com'.freeze
  JWT_AUDIENCE = 'interflux-users'.freeze

  class AuthError < StandardError
    attr_reader :status, :code, :detail

    def initialize(status, code, detail = nil)
      @status = status
      @code = code
      @detail = detail
      super(detail || code)
    end
  end

  def self.jwt_secret
    Rails.application.credentials.jwt_secret!
  end

  included do
    rescue_from AuthError do |e|
      render_auth_error(e.status, e.code, e.detail)
    end
  end

  private

  # Verifies the access token (JWT) and loads the user through its AuthSession,
  # so a logged-out (revoked) session loses access immediately.
  def authenticate_request!
    # Mobile apps send the JWT via Authorization headers
    # Web apps send the JWT via HTTP-only cookies
    access_token = request.authorization || cookies[:access_token]
    jwt_token = access_token&.split&.last
    decoded = JWT.decode(
      jwt_token,
      AuthConcern.jwt_secret,
      true,
      algorithm: JWT_ALGORITHM,
      iss: JWT_ISSUER,
      verify_iss: true,
      aud: JWT_AUDIENCE,
      verify_aud: true
    )[0]
    @session = AuthSession.active.eager_load(:user).find(decoded['sid'])
    @user = @session.user
  rescue JWT::ExpiredSignature
    raise AuthError.new(401, 'access-token-expired')
  rescue JWT::DecodeError
    raise AuthError.new(401, 'invalid-access-token')
  rescue ActiveRecord::RecordNotFound
    raise AuthError.new(401, 'session-revoked')
  end

  def authorise_ability!
    return unless respond_to?(:model_class, true) && model_class.present?

    @user_is_able = @user.can?(implied_ability)
  rescue StandardError => e
    raise AuthError.new(403, 'ability-error', e.message)
  end

  # Checks the abilities on the user record to see if this action is permitted.
  # Set @user_is_able to override this behaviour locally.
  def user_has_ability?(action)
    resource = model_class.name.underscore.pluralize

    @user_is_able || @user.can?("#{action}_#{resource}")
  end

  # Same JSON:API error shape as JsonApiController#render_error
  def render_auth_error(status, code, detail = nil)
    render status: status, json: { errors: [{ status: status.to_s, code:, detail: }] }
  end

  def implied_ability
    resource = model_class.name.underscore.pluralize
    action = case request.method
             when 'GET'
               'read'
             when 'POST'
               'create'
             when 'PUT', 'PATCH'
               'update'
             when 'DELETE'
               'delete'
             end

    "#{action}_#{resource}"
  end
end
