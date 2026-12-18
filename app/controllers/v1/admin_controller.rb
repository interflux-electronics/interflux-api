module V1
  class AdminController < ApplicationController
    include AuthConcern

    before_action :authorise_user!, :authorise_ability!
  end
end
