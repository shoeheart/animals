# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2026_01_19_000006) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "animal_adoptions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "animal_id", null: false
    t.uuid "person_id", null: false
    t.datetime "adopted_at", null: false
    t.datetime "discarded_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["adopted_at"], name: "index_animal_adoptions_on_adopted_at"
    t.index ["animal_id"], name: "index_animal_adoptions_on_animal_id", unique: true
    t.index ["discarded_at"], name: "index_animal_adoptions_on_discarded_at"
    t.index ["person_id"], name: "index_animal_adoptions_on_person_id"
  end

  create_table "animals", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.integer "age", default: 0, null: false
    t.uuid "species_id", null: false
    t.datetime "discarded_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["discarded_at"], name: "index_animals_on_discarded_at"
    t.index ["species_id", "name"], name: "index_animals_on_species_id_and_name"
    t.index ["species_id"], name: "index_animals_on_species_id"
  end

  create_table "people", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.datetime "discarded_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["discarded_at"], name: "index_people_on_discarded_at"
    t.index ["email"], name: "index_people_on_email", unique: true
  end

  create_table "species", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.datetime "discarded_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["discarded_at"], name: "index_species_on_discarded_at"
    t.index ["name"], name: "index_species_on_name", unique: true
  end

  create_table "toy_types", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.datetime "discarded_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["discarded_at"], name: "index_toy_types_on_discarded_at"
    t.index ["name"], name: "index_toy_types_on_name", unique: true
  end

  create_table "toys", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.uuid "toy_type_id", null: false
    t.uuid "animal_id", null: false
    t.datetime "discarded_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["animal_id"], name: "index_toys_on_animal_id"
    t.index ["discarded_at"], name: "index_toys_on_discarded_at"
    t.index ["toy_type_id"], name: "index_toys_on_toy_type_id"
  end

  add_foreign_key "animal_adoptions", "animals"
  add_foreign_key "animal_adoptions", "people"
  add_foreign_key "animals", "species"
  add_foreign_key "toys", "animals"
  add_foreign_key "toys", "toy_types"
end
