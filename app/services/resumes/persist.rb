# frozen_string_literal: true

require "uri"

module Resumes
  class Persist < ApplicationService
    def initialize(resume:, attributes:, field_values:, field_visibility:)
      @resume = resume
      @attributes = attributes.to_h.stringify_keys.slice("resume_layout_id", "slug", "published")
      @field_values = normalize_param_hash(field_values)
      @field_visibility = normalize_param_hash(field_visibility)
    end

    def call
      @resume.assign_attributes(@attributes)
      if @resume.resume_layout_id.present?
        @resume.resume_layout = ResumeLayout.find_by(id: @resume.resume_layout_id)
      end

      unless @resume.resume_layout
        @resume.errors.add(:resume_layout_id, :blank)
        return failure(@resume)
      end

      unless @resume.resume_layout.active?
        @resume.errors.add(:resume_layout_id, :inactive)
        return failure(@resume)
      end

      schema_fields = @resume.resume_layout.schema.fetch("fields", [])
      allowed_keys = schema_fields.map { |f| f["key"].to_s }

      if (extra = @field_values.keys - allowed_keys).any?
        @resume.errors.add(:field_values, :unknown_keys, keys: extra.join(", "))
        return failure(@resume)
      end

      if (extra_vis = @field_visibility.keys - allowed_keys).any?
        @resume.errors.add(:field_visibility, :unknown_keys, keys: extra_vis.join(", "))
        return failure(@resume)
      end

      coerced_values = {}
      schema_fields.each do |field|
        raw = @field_values[field["key"].to_s]
        coerced = coerce_and_validate_field!(field, raw)
        return failure(@resume) if coerced == :invalid

        coerced_values[field["key"].to_s] = coerced
      end

      visibility = allowed_keys.index_with do |key|
        next true unless @field_visibility.key?(key)

        Resume.truthy_visibility?(@field_visibility[key])
      end

      @resume.field_values = coerced_values
      @resume.field_visibility = visibility

      if @resume.save
        success(@resume)
      else
        failure(@resume)
      end
    end

    private

    def normalize_param_hash(raw)
      case raw
      when ActionController::Parameters
        raw.to_unsafe_h.stringify_keys
      when Hash
        raw.stringify_keys
      else
        {}
      end
    end

    def coerce_and_validate_field!(field, raw)
      type = field["type"].to_s
      required = ActiveModel::Type::Boolean.new.cast(field["required"])
      str = raw.nil? ? "" : raw.to_s

      if required && str.strip.empty?
        @resume.errors.add(:field_values, :required_blank, field: field["label"].presence || field["key"].to_s)
        return :invalid
      end

      return nil if str.strip.empty? && !required

      case type
      when "text", "textarea"
        str
      when "email"
        if URI::MailTo::EMAIL_REGEXP.match?(str.strip)
          str.strip
        else
          @resume.errors.add(:field_values, :invalid_email, field: field["label"].presence || field["key"].to_s)
          :invalid
        end
      when "url"
        begin
          uri = URI.parse(str.strip)
          if uri.is_a?(URI::HTTP) && uri.host.present?
            str.strip
          else
            @resume.errors.add(:field_values, :invalid_url, field: field["label"].presence || field["key"].to_s)
            :invalid
          end
        rescue URI::InvalidURIError
          @resume.errors.add(:field_values, :invalid_url, field: field["label"].presence || field["key"].to_s)
          :invalid
        end
      when "date"
        begin
          Date.iso8601(str.strip)
          str.strip
        rescue ArgumentError
          @resume.errors.add(:field_values, :invalid_date, field: field["label"].presence || field["key"].to_s)
          :invalid
        end
      when "number"
        stripped = str.strip
        if stripped.match?(/\A-?\d+(\.\d+)?\z/)
          stripped.include?(".") ? stripped.to_f : stripped.to_i
        else
          @resume.errors.add(:field_values, :invalid_number, field: field["label"].presence || field["key"].to_s)
          :invalid
        end
      else
        str
      end
    end
  end
end
