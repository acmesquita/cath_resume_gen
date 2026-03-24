# frozen_string_literal: true

require "test_helper"

module Public
  class ResumePolicyTest < ActiveSupport::TestCase
    test "guest visitor may show published resume with slug" do
      resume = resumes(:guest_resume)
      assert_predicate ResumePolicy.new(nil, resume), :show?
    end

    test "visitor may not show unpublished resume" do
      resume = resumes(:admin_draft)
      assert_not ResumePolicy.new(nil, resume).show?
    end

    test "owner may preview unpublished resume" do
      resume = resumes(:admin_draft)
      assert_predicate ResumePolicy.new(users(:two), resume), :show?
    end

    test "admin may preview any resume" do
      assert_predicate ResumePolicy.new(users(:two), resumes(:guest_resume)), :show?
      assert_predicate ResumePolicy.new(users(:two), resumes(:admin_draft)), :show?
    end
  end
end
