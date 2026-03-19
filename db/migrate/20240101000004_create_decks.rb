class CreateDecks < ActiveRecord::Migration[7.2]
  def change
    create_table :decks do |t|
      t.string :name, null: false
      t.string :commander_name
      t.string :commander_scryfall_id, limit: 36
      t.integer :bracket, null: false, default: 2
      t.string :color_identity, array: true, default: []
      t.string :play_styles, array: true, default: []
      t.text :strategy_notes
      t.text :mulligan_guide
      t.string :status, null: false, default: "draft"
      t.jsonb :metadata, default: {}
      t.uuid :session_id
      t.timestamps
    end

    add_index :decks, :status
    add_index :decks, :session_id
    add_index :decks, :commander_name
  end
end
