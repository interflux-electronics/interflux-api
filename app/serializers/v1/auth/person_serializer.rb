module V1
  module Auth
    class PersonSerializer < ApplicationSerializer
      attributes :first_name,
                 :last_name,
                 :full_name
    end
  end
end
