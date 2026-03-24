# frozen_string_literal: true

class DashboardController < ApplicationController
  before_action :authenticate_user!
  layout "dashboard"

  def show
    authorize :dashboard, :show?
    @welcome_name = current_user.email&.split("@")&.first
    @status_items = [
      { label: t("dashboard.status.active"), title: t("dashboard.status.active_title"), subtitle: t("dashboard.status.active_sub") },
      { label: t("dashboard.status.profile"), title: t("dashboard.status.profile_title"), subtitle: t("dashboard.status.profile_sub_ready") },
      { label: t("dashboard.status.visibility"), title: t("dashboard.status.visibility_title"), subtitle: t("dashboard.status.visibility_sub") },
      { label: t("dashboard.status.pdf"), title: t("dashboard.status.pdf_title"), subtitle: t("dashboard.status.pdf_sub") }
    ]
    @metrics = [
      { label: t("dashboard.metrics.profile_views"), value: "—", bg_class: "bg-emerald-50" },
      { label: t("dashboard.metrics.edits"), value: "—", bg_class: "bg-blue-50" },
      { label: t("dashboard.metrics.published"), value: t("dashboard.metrics.soon"), bg_class: "bg-amber-50" },
      { label: t("dashboard.metrics.exports"), value: "—", bg_class: "bg-violet-50" }
    ]
    @actions = [
      { label: t("dashboard.actions.edit_resume"), path: edit_resume_path },
      { label: t("dashboard.actions.view_resume"), path: resume_path },
      { label: t("dashboard.actions.account"), path: root_path },
      { label: t("dashboard.actions.help"), path: root_path }
    ]
  end
end
