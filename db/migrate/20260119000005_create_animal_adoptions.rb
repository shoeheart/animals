# frozen_string_literal: true

class CreateAnimalAdoptions < ActiveRecord::Migration[8.0]
  def change
    create_table :animal_adoptions, id: :uuid do |t|
      t.references :animal, null: false, foreign_key: true, type: :uuid, index: { unique: true }
      t.references :person, null: false, foreign_key: true, type: :uuid
      t.datetime :adopted_at, null: false

      t.datetime :discarded_at
      t.timestamps
    end
    add_index :animal_adoptions, :discarded_at
    add_index :animal_adoptions, :adopted_at
  end
end
