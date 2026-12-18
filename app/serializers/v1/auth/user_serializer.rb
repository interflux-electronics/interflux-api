module V1
  module Auth
    class UserSerializer < ApplicationSerializer
      attributes :email,
                 :abilities

      belongs_to :person
    end
  end
end
