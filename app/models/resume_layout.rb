# frozen_string_literal: true

class ResumeLayout < ApplicationRecord
  ALLOWED_FIELD_TYPES = %w[text textarea email url date number].freeze
  FIELD_KEY_PATTERN = /\A[a-z][a-z0-9_]*\z/

  has_many :resumes, dependent: :restrict_with_exception

  scope :active, -> { where(active: true) }

  validate :validate_schema_structure, unless: :schema_json_invalid?

  before_validation :ensure_schema_hash, unless: :schema_json_invalid?

  def schema_raw
    return @schema_raw if instance_variable_defined?(:@schema_raw) && !@schema_raw.nil?

    JSON.pretty_generate(schema.presence || { "fields" => [] })
  end

  def schema_raw=(raw)
    @schema_json_invalid = false
    raw = raw.to_s
    @schema_raw = raw
    self.schema = JSON.parse(raw.strip.presence || "{}")
  rescue JSON::ParserError
    @schema_json_invalid = true
    errors.add(:schema, :invalid_json)
  end

  private

  def schema_json_invalid?
    @schema_json_invalid == true
  end

  def ensure_schema_hash
    self.schema = {} if schema.nil?
  end

  def validate_schema_structure
    data = schema
    unless data.is_a?(Hash)
      errors.add(:schema, :invalid_structure)
      return
    end

    fields = data["fields"]
    unless fields.is_a?(Array)
      errors.add(:schema, :fields_must_be_array)
      return
    end

    if fields.empty?
      errors.add(:schema, :fields_empty)
      return
    end

    seen = Set.new
    fields.each_with_index do |field, index|
      unless field.is_a?(Hash)
        errors.add(:schema, :field_must_be_object, index: index + 1)
        next
      end

      key = field["key"].to_s
      label = field["label"].to_s
      type = field["type"].to_s

      if key.blank?
        errors.add(:schema, :field_key_blank, index: index + 1)
      elsif !FIELD_KEY_PATTERN.match?(key)
        errors.add(:schema, :field_key_invalid, index: index + 1)
      elsif seen.include?(key)
        errors.add(:schema, :field_key_duplicate, key: key)
      else
        seen.add(key)
      end

      errors.add(:schema, :field_label_blank, index: index + 1) if label.blank?

      if type.blank? || ALLOWED_FIELD_TYPES.exclude?(type)
        errors.add(
          :schema,
          :field_type_invalid,
          index: index + 1,
          types: ALLOWED_FIELD_TYPES.join(", ")
        )
      end
    end
  end
end
