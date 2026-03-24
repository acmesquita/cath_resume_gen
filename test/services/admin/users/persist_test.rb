# frozen_string_literal: true

require "test_helper"

module Admin
  module Users
    class PersistTest < ActiveSupport::TestCase
      test "creates user with guest role when role omitted" do
        user = User.new
        result = Persist.call(
          user: user,
          attributes: { email: "new@example.com", password: "password123", password_confirmation: "password123" }
        )

        assert result.success?
        assert_equal "new@example.com", result.payload.email
        assert_predicate result.payload, :guest?
      end

      test "returns failure with invalid attributes" do
        user = User.new
        result = Persist.call(user: user, attributes: { email: "" })

        assert result.failure?
        assert_not_empty result.error.to_s
      end
    end
  end
end
