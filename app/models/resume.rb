# frozen_string_literal: true

class Resume < ApplicationRecord
  SLUG_PATTERN = /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/

  belongs_to :user
  belongs_to :resume_layout

  has_many :resume_views, dependent: :delete_all

  validates :slug, uniqueness: { allow_blank: true }
  validates :slug, format: { with: SLUG_PATTERN }, allow_blank: true
  validate :slug_present_when_published

  before_validation :normalize_slug

  def visible_field?(key)
    k = key.to_s
    return true unless field_visibility.is_a?(Hash)

    v = field_visibility[k]
    return true if v.nil?

    Resume.truthy_visibility?(v)
  end

  def self.truthy_visibility?(value)
    return true if value == true || value == 1
    return false if value == false || value == 0 || value.nil?

    value.to_s == "1"
  end

  private

  def normalize_slug
    self.slug = slug.to_s.strip.presence
  end

  def slug_present_when_published
    errors.add(:slug, :blank) if published? && slug.blank?
  end
end
