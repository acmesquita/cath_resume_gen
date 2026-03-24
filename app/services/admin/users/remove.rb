# frozen_string_literal: true

module Admin
  module Users
    class Remove < ApplicationService
      def initialize(user:, operator:)
        @user = user
        @operator = operator
      end

      def call
        return failure(:cannot_delete_self) if @user == @operator
        return failure(:cannot_delete_last_admin) if last_admin?(@user)

        @user.destroy
        return failure(:destroy_failed) unless @user.destroyed?

        success(@user)
      end

      private

      def last_admin?(target)
        target.admin? && User.where(role: :admin).where.not(id: target.id).none?
      end
    end
  end
end
