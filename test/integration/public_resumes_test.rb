# frozen_string_literal: true

require "test_helper"

class PublicResumesTest < ActionDispatch::IntegrationTest
  test "BR-2: public HTML shows only visible field labels and values" do
    get public_resume_path("guest-one")
    assert_response :success
    assert_match(/Public Label/, response.body)
    assert_match(/hello/, response.body)
    assert_no_match(/Secret Label/, response.body)
    assert_no_match(/confidential/, response.body)
  end

  test "anonymous cannot view unpublished resume by slug" do
    get public_resume_path("admin-draft")
    assert_response :forbidden
  end

  test "ResumeView increments on public HTML load for strangers only" do
    assert_difference("ResumeView.count", 1) do
      get public_resume_path("guest-one")
      assert_response :success
    end

    assert_no_difference("ResumeView.count") do
      get public_resume_path("guest-one", format: :pdf)
      assert_response :success
    end
  end

  test "owner does not increment ResumeView on HTML preview" do
    sign_in users(:one)

    assert_no_difference("ResumeView.count") do
      get public_resume_path("guest-one")
      assert_response :success
    end
  end

  test "admin does not increment ResumeView on HTML preview" do
    sign_in users(:two)

    assert_no_difference("ResumeView.count") do
      get public_resume_path("guest-one")
      assert_response :success
    end
  end
end
