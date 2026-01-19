# frozen_string_literal: true

# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "Seeding database..."

# Clear existing data in development (be careful with this in production!)
if Rails.env.development?
  puts "Clearing existing data..."
  AnimalAdoption.unscoped.delete_all
  Toy.unscoped.delete_all
  Animal.unscoped.delete_all
  Person.unscoped.delete_all
  ToyType.unscoped.delete_all
  Species.unscoped.delete_all
end

# Create Species
puts "Creating species..."
species_names = ["Dog", "Cat", "Rabbit", "Bird", "Hamster"]
species = species_names.map do |name|
  Species.find_or_create_by!(name: name)
end
puts "  Created #{species.count} species"

# Create Toy Types
puts "Creating toy types..."
toy_type_names = [
  "Ball", "Rope", "Squeaky Toy", "Chew Toy", "Feather Wand",
  "Tunnel", "Wheel", "Scratching Post", "Puzzle Toy", "Frisbee"
]
toy_types = toy_type_names.map do |name|
  ToyType.find_or_create_by!(name: name)
end
puts "  Created #{toy_types.count} toy types"

# Create People
puts "Creating people..."
people_data = [
  { name: "Alice Johnson", email: "alice@example.com" },
  { name: "Bob Smith", email: "bob@example.com" },
  { name: "Carol Davis", email: "carol@example.com" },
  { name: "David Wilson", email: "david@example.com" },
  { name: "Eva Martinez", email: "eva@example.com" },
  { name: "Frank Brown", email: "frank@example.com" },
  { name: "Grace Lee", email: "grace@example.com" },
  { name: "Henry Taylor", email: "henry@example.com" },
  { name: "Ivy Anderson", email: "ivy@example.com" },
  { name: "Jack Thomas", email: "jack@example.com" },
  { name: "Karen White", email: "karen@example.com" },
  { name: "Leo Harris", email: "leo@example.com" },
  { name: "Mia Clark", email: "mia@example.com" },
  { name: "Noah Lewis", email: "noah@example.com" },
  { name: "Olivia Walker", email: "olivia@example.com" },
  { name: "Peter Hall", email: "peter@example.com" },
  { name: "Quinn Young", email: "quinn@example.com" },
  { name: "Rachel King", email: "rachel@example.com" },
  { name: "Sam Wright", email: "sam@example.com" },
  { name: "Tina Scott", email: "tina@example.com" }
]
people = people_data.map do |data|
  Person.find_or_create_by!(email: data[:email]) do |p|
    p.name = data[:name]
  end
end
puts "  Created #{people.count} people"

# Create Animals
puts "Creating animals..."
animal_names = {
  "Dog" => ["Buddy", "Max", "Charlie", "Cooper", "Rocky", "Bear", "Duke", "Tucker", "Jack", "Oliver"],
  "Cat" => ["Luna", "Milo", "Simba", "Oliver", "Leo", "Loki", "Cleo", "Felix", "Nala", "Whiskers"],
  "Rabbit" => ["Thumper", "Bun-Bun", "Oreo", "Cinnamon", "Snowball", "Pepper"],
  "Bird" => ["Tweety", "Sunny", "Blue", "Mango", "Kiwi", "Rio"],
  "Hamster" => ["Peanut", "Nibbles", "Cheddar", "Squeaky", "Ginger", "Cookie"]
}

animals = []
species.each do |s|
  names = animal_names[s.name] || []
  names.each do |name|
    animal = Animal.find_or_create_by!(name: name, species: s) do |a|
      a.age = rand(0..12)
    end
    animals << animal
  end
end
puts "  Created #{animals.count} animals"

# Create some adoptions (about 40% of animals)
puts "Creating adoptions..."
available_animals = animals.shuffle
adopters = people.shuffle

adoption_count = 0
adopters.each do |person|
  break if available_animals.empty?

  # Each person can adopt up to 2 animals
  num_adoptions = rand(0..2)
  num_adoptions.times do
    break if available_animals.empty?
    break unless person.can_adopt?

    animal = available_animals.pop
    AnimalAdoption.find_or_create_by!(animal: animal) do |adoption|
      adoption.person = person
      adoption.adopted_at = rand(1..365).days.ago
    end
    adoption_count += 1
  end
end
puts "  Created #{adoption_count} adoptions"

# Create toys for animals
puts "Creating toys..."
toy_names = {
  "Ball" => ["Red Ball", "Tennis Ball", "Bouncy Ball", "Soccer Ball"],
  "Rope" => ["Tug Rope", "Knotted Rope", "Rainbow Rope"],
  "Squeaky Toy" => ["Squeaky Duck", "Squeaky Bone", "Squeaky Pig"],
  "Chew Toy" => ["Bone", "Antler", "Rubber Ring"],
  "Feather Wand" => ["Rainbow Feathers", "Peacock Wand", "Sparkle Feather"],
  "Tunnel" => ["Crinkle Tunnel", "Fabric Tunnel"],
  "Wheel" => ["Exercise Wheel", "Silent Wheel"],
  "Scratching Post" => ["Sisal Post", "Cardboard Scratcher"],
  "Puzzle Toy" => ["Treat Ball", "Snuffle Mat", "Kong"],
  "Frisbee" => ["Soft Frisbee", "Flying Disc"]
}

toy_count = 0
animals.each do |animal|
  # Each animal gets 0-3 toys
  num_toys = rand(0..3)
  selected_types = toy_types.sample(num_toys)

  selected_types.each do |toy_type|
    names = toy_names[toy_type.name] || ["Generic #{toy_type.name}"]
    Toy.create!(
      name: names.sample,
      toy_type: toy_type,
      animal: animal
    )
    toy_count += 1
  end
end
puts "  Created #{toy_count} toys"

# Summary
puts ""
puts "=" * 50
puts "Seeding complete!"
puts "=" * 50
puts "  Species:    #{Species.count}"
puts "  Toy Types:  #{ToyType.count}"
puts "  People:     #{Person.count}"
puts "  Animals:    #{Animal.count}"
puts "  - At shelter: #{Animal.at_shelter.count}"
puts "  - Adopted:    #{Animal.adopted.count}"
puts "  Adoptions:  #{AnimalAdoption.count}"
puts "  Toys:       #{Toy.count}"
puts "=" * 50
