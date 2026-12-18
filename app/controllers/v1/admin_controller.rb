module V1
  class AdminController < ApplicationController
    include AuthConcern

    before_action :authenticate_request!, :authorise_ability!
  end
end
