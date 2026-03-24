# frozen_string_literal: true

class ResumePolicy < ApplicationPolicy
  def show?
    owner?
  end

  def edit?
    owner?
  end

  def update?
    owner?
  end

  private

  def owner?
    user.present? && record.user_id == user.id
  end
end
