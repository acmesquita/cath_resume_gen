# frozen_string_literal: true

require "test_helper"

# BR-3: same partial drives public HTML and PDF body; only visible fields appear.
class VitrinePartialTest < ActiveSupport::TestCase
  test "vitrine partial omits hidden fields for both html and pdf_mode" do
    resume = resumes(:guest_resume)

    [ false, true ].each do |pdf_mode|
      html = ApplicationController.render(
        partial: "shared/resumes/vitrine",
        locals: { resume: resume, pdf_mode: pdf_mode }
      )
      assert_includes html, "Public Label"
      assert_includes html, "hello"
      assert_not_includes html, "Secret Label"
      assert_not_includes html, "confidential"
    end
  end
end
