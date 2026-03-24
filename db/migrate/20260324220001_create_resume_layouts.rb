# frozen_string_literal: true

class CreateResumeLayouts < ActiveRecord::Migration[8.1]
  def change
    create_table :resume_layouts do |t|
      t.string :name, null: false
      t.text :description
      t.jsonb :schema, null: false, default: {}
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :resume_layouts, :active
  end
end
