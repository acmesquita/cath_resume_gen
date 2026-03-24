# frozen_string_literal: true

module Admin
  module Users
    class Persist < ApplicationService
      def initialize(user:, attributes:)
        @user = user
        @attributes = attributes
      end

      def call
        @user.assign_attributes(@attributes)
        @user.role ||= :guest if @user.new_record?

        if @user.save
          success(@user)
        else
          failure(@user.errors.full_messages.to_sentence.presence || :invalid)
        end
      end
    end
  end
end
