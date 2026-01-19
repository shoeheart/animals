# frozen_string_literal: true

class CreateToyTypes < ActiveRecord::Migration[8.0]
  def change
    create_table :toy_types, id: :uuid do |t|
      t.string :name, null: false

      t.datetime :discarded_at
      t.timestamps
    end

    add_index :toy_types, :name, unique: true
    add_index :toy_types, :discarded_at
  end
end
