# frozen_string_literal: true

module Users
  class RegistrationsController < Devise::RegistrationsController
    layout "devise"

    protected

    def build_resource(*args)
      super
      resource.role = :guest
    end

    def sign_up_params
      params.require(:user).permit(:email, :password, :password_confirmation)
    end
  end
end
