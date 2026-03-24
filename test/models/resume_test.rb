# frozen_string_literal: true

require "test_helper"

class ResumeTest < ActiveSupport::TestCase
  test "BR-1: at most one resume row per user (database enforces uniqueness)" do
    user = users(:one)
    assert_equal 1, Resume.where(user_id: user.id).count

    assert_raises(ActiveRecord::RecordNotUnique) do
      Resume.create!(
        user: user,
        resume_layout: resume_layouts(:default),
        slug: "other-slug",
        published: false,
        field_values: {},
        field_visibility: {}
      )
    end
  end

  test "BR-2: visible_field? reflects field_visibility for stored keys" do
    resume = resumes(:guest_resume)
    assert resume.visible_field?("public_field")
    assert_not resume.visible_field?("secret_field")
  end
end
