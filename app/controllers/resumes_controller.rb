# frozen_string_literal: true

class ResumesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_resume_for_show, only: :show
  before_action :set_resume_for_edit, only: %i[edit update]
  layout "dashboard"

  def show
    authorize @resume
  end

  def edit
    authorize @resume
    load_form_extras
  end

  def update
    authorize @resume
    result = Resumes::Persist.call(
      resume: @resume,
      attributes: resume_attributes,
      field_values: params.dig(:resume, :field_values),
      field_visibility: params.dig(:resume, :field_visibility)
    )
    if result.success?
      redirect_to resume_path, notice: t("resumes.flash.updated")
    else
      load_form_extras
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_resume_for_show
    @resume = current_user.resume
    return if @resume

    skip_authorization
    redirect_to edit_resume_path, notice: t("resumes.flash.create_first")
  end

  def set_resume_for_edit
    @resume = current_user.resume || current_user.build_resume
    prepare_draft_resume if @resume.new_record?
  end

  def prepare_draft_resume
    layout = ResumeLayout.active.order(:id).first
    @resume.resume_layout = layout if layout
  end

  def resume_attributes
    params.require(:resume).permit(:resume_layout_id, :slug, :published)
  end

  def load_form_extras
    @active_layouts = ResumeLayout.active.order(:name, :id).to_a
    @schema_fields = @resume.resume_layout&.schema&.fetch("fields", []) || []
  end
end
