# frozen_string_literal: true

# Public resume page + PDF. ResumeView rows are created only for HTML responses when the viewer is
# not the owner or an admin (see #track_public_resume_view?). PDF downloads do not create ResumeView
# records — see README "ResumeView counting".
module Public
  class ResumesController < ApplicationController
    layout "application"

    def show
      @resume = Resume.find_by(slug: params[:slug])
      raise ActiveRecord::RecordNotFound unless @resume

      authorize @resume, policy_class: Public::ResumePolicy

      respond_to do |format|
        format.html do
          register_resume_view_if_public_visitor
          render :show
        end
        format.pdf { render_pdf }
      end
    end

    private

    def register_resume_view_if_public_visitor
      return unless track_public_resume_view?

      ResumeView.create!(resume: @resume)
    end

    def track_public_resume_view?
      return false unless @resume.published?
      return false if current_user&.admin?
      return false if current_user&.id == @resume.user_id

      true
    end

    def render_pdf
      result = Public::Resumes::RenderPdf.call(resume: @resume)
      if result.success?
        send_data(
          result.payload,
          filename: "#{@resume.slug}.pdf",
          type: "application/pdf",
          disposition: "inline"
        )
      else
        head :internal_server_error
      end
    end
  end
end
