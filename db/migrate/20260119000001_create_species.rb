# frozen_string_literal: true

class CreateSpecies < ActiveRecord::Migration[8.0]
  def change
    create_table :species, id: :uuid do |t|
      t.string :name, null: false

      t.datetime :discarded_at
      t.timestamps
    end

    add_index :species, :name, unique: true
    add_index :species, :discarded_at
  end
end
