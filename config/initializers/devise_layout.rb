Rails.application.config.to_prepare do
  Devise::SessionsController.layout "devise"
  Devise::PasswordsController.layout "devise"
end
