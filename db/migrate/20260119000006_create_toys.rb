# frozen_string_literal: true

class CreateToys < ActiveRecord::Migration[8.0]
  def change
    create_table :toys, id: :uuid do |t|
      t.string :name, null: false
      t.references :toy_type, null: false, foreign_key: true, type: :uuid
      t.references :animal, null: false, foreign_key: true, type: :uuid

      t.datetime :discarded_at
      t.timestamps
    end

    add_index :toys, :discarded_at
  end
end
