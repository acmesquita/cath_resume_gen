# frozen_string_literal: true

module Admin
  class UsersController < ApplicationController
    before_action :authenticate_user!
    before_action :set_user, only: %i[show edit update destroy]
    layout "dashboard"

    def index
      authorize User
      @users = policy_scope(User).order(created_at: :desc)
    end

    def show
      authorize @user
    end

    def new
      authorize User
      @user = User.new
    end

    def create
      authorize User
      @user = User.new
      result = Admin::Users::Persist.call(user: @user, attributes: admin_user_params)
      if result.success?
        redirect_to admin_user_path(result.payload), notice: t("admin.users.flash.created")
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      authorize @user
    end

    def update
      authorize @user
      result = Admin::Users::Persist.call(user: @user, attributes: admin_user_params)
      if result.success?
        redirect_to admin_user_path(result.payload), notice: t("admin.users.flash.updated")
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      authorize @user
      result = Admin::Users::Remove.call(user: @user, operator: current_user)
      if result.success?
        redirect_to admin_users_path, notice: t("admin.users.flash.destroyed")
      else
        redirect_to admin_users_path, alert: destroy_alert(result.error)
      end
    end

    private

    def set_user
      @user = User.find(params[:id])
    end

    def admin_user_params
      permitted = params.require(:user).permit(:email, :role, :password, :password_confirmation)
      if permitted[:password].blank?
        permitted.delete(:password)
        permitted.delete(:password_confirmation)
      end
      permitted
    end

    def destroy_alert(error)
      key = "admin.users.flash.#{error}"
      t(key, default: error.to_s.humanize)
    end
  end
end
