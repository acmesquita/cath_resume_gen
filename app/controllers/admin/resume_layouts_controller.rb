# frozen_string_literal: true

module Admin
  class ResumeLayoutsController < ApplicationController
    before_action :authenticate_user!
    before_action :set_resume_layout, only: %i[show edit update destroy]
    layout "dashboard"

    def index
      authorize ResumeLayout
      @resume_layouts = policy_scope(ResumeLayout).order(created_at: :desc)
    end

    def show
      authorize @resume_layout
    end

    def new
      authorize ResumeLayout
      @resume_layout = ResumeLayout.new
      @resume_layout.schema_raw = default_schema_example_json
    end

    def create
      authorize ResumeLayout
      @resume_layout = ResumeLayout.new(resume_layout_params)
      if @resume_layout.save
        redirect_to admin_resume_layout_path(@resume_layout), notice: t("admin.resume_layouts.flash.created")
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      authorize @resume_layout
    end

    def update
      authorize @resume_layout
      if @resume_layout.update(resume_layout_params)
        redirect_to admin_resume_layout_path(@resume_layout), notice: t("admin.resume_layouts.flash.updated")
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      authorize @resume_layout
      @resume_layout.destroy!
      redirect_to admin_resume_layouts_path, notice: t("admin.resume_layouts.flash.destroyed")
    end

    private

    def set_resume_layout
      @resume_layout = ResumeLayout.find(params[:id])
    end

    def resume_layout_params
      params.require(:resume_layout).permit(:name, :description, :active, :schema_raw)
    end

    def default_schema_example_json
      JSON.pretty_generate(
        {
          "fields" => [
            {
              "key" => "full_name",
              "label" => "Full name",
              "type" => "text",
              "required" => true
            }
          ]
        }
      )
    end
  end
end
