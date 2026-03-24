# frozen_string_literal: true

require "test_helper"

module Admin
  module Users
    class RemoveTest < ActiveSupport::TestCase
      test "cannot delete self" do
        operator = users(:one)
        result = Remove.call(user: operator, operator: operator)

        assert result.failure?
        assert_equal :cannot_delete_self, result.error
      end

      test "cannot delete last admin" do
        User.destroy_all
        admin = User.create!(email: "solo_admin@example.com", password: "password123", password_confirmation: "password123", role: :admin)
        guest = User.create!(email: "operator_guest@example.com", password: "password123", password_confirmation: "password123", role: :guest)
        result = Remove.call(user: admin, operator: guest)

        assert result.failure?
        assert_equal :cannot_delete_last_admin, result.error
      end

      test "removes guest user" do
        guest = users(:one)
        admin = users(:two)
        result = Remove.call(user: guest, operator: admin)

        assert result.success?
        assert guest.destroyed?
      end
    end
  end
end
