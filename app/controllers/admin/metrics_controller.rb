# frozen_string_literal: true

module Admin
  class MetricsController < ApplicationController
    before_action :authenticate_user!
    layout "dashboard"

    def index
      authorize User, :manage_metrics?
      @users_total = User.count
      @users_guest = User.where(role: :guest).count
      @views_total = ResumeView.count
      @views_last_30_days = ResumeView.where(created_at: 30.days.ago..Time.current).count
    end
  end
end
