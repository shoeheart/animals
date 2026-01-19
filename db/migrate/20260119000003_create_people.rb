# frozen_string_literal: true

class CreatePeople < ActiveRecord::Migration[8.0]
  def change
    create_table :people, id: :uuid do |t|
      t.string :name, null: false
      t.string :email, null: false

      t.datetime :discarded_at
      t.timestamps
    end

    add_index :people, :email, unique: true
    add_index :people, :discarded_at
  end
end
