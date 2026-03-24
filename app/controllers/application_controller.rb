class ApplicationController < ActionController::Base
  include Pundit::Authorization

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  after_action :verify_authorized, unless: :devise_controller?

  private

  def user_not_authorized
    respond_to do |format|
      format.html { render "errors/forbidden", status: :forbidden, layout: "application" }
      format.any { head :forbidden }
    end
  end
end
