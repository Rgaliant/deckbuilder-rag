class CreateDeckCards < ActiveRecord::Migration[7.2]
  def change
    create_table :deck_cards do |t|
      t.references :deck, null: false, foreign_key: true
      t.references :card, null: false, foreign_key: true
      t.boolean :is_commander, default: false
      t.integer :quantity, default: 1
      t.string :category
      t.text :notes
      t.timestamps
    end

    add_index :deck_cards, [:deck_id, :card_id], unique: true
    add_index :deck_cards, :is_commander
  end
end
