# frozen_string_literal: true

module Public
  class ResumePolicy < ApplicationPolicy
    def show?
      return false unless record.is_a?(Resume)

      return true if user&.admin?
      return true if user&.id == record.user_id

      record.published? && record.slug.present?
    end
  end
end
