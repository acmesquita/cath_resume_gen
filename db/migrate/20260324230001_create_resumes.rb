# frozen_string_literal: true

class CreateResumes < ActiveRecord::Migration[8.1]
  def change
    create_table :resumes do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.references :resume_layout, null: false, foreign_key: true
      t.string :slug
      t.boolean :published, null: false, default: false
      t.jsonb :field_values, null: false, default: {}
      t.jsonb :field_visibility, null: false, default: {}

      t.timestamps
    end

    add_index :resumes, :slug, unique: true
  end
end
