# frozen_string_literal: true

class CreateAnimals < ActiveRecord::Migration[8.0]
  def change
    create_table :animals, id: :uuid do |t|
      t.string :name, null: false
      t.integer :age, null: false, default: 0
      t.references :species, null: false, foreign_key: true, type: :uuid

      t.datetime :discarded_at
      t.timestamps
    end

    add_index :animals, :discarded_at
    add_index :animals, [:species_id, :name]
  end
end
