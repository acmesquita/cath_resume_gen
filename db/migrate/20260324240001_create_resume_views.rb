# frozen_string_literal: true

class CreateResumeViews < ActiveRecord::Migration[8.1]
  def change
    create_table :resume_views do |t|
      t.references :resume, null: false, foreign_key: true

      t.timestamps
    end

    add_index :resume_views, %i[resume_id created_at]
  end
end
