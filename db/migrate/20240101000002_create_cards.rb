class CreateCards < ActiveRecord::Migration[7.2]
  def change
    create_table :cards do |t|
      t.string :scryfall_id, null: false, limit: 36
      t.string :name, null: false
      t.string :mana_cost
      t.decimal :cmc, precision: 6, scale: 2
      t.string :type_line
      t.text :oracle_text
      t.string :colors, array: true, default: []
      t.string :color_identity, array: true, default: []
      t.string :keywords, array: true, default: []
      t.jsonb :legalities, default: {}
      t.string :rarity
      t.jsonb :prices, default: {}
      t.jsonb :image_uris, default: {}
      t.string :layout
      t.text :embedding_text
      t.datetime :indexed_at
      t.timestamps
    end

    add_index :cards, :scryfall_id, unique: true
    add_index :cards, :name
    add_index :cards, :color_identity, using: :gin
    add_index :cards, :keywords, using: :gin
    add_index :cards, :legalities, using: :gin
    add_index :cards, :indexed_at

    # Full-text search on name
    execute <<~SQL
      CREATE INDEX cards_name_tsvector_idx ON cards
      USING gin(to_tsvector('english', name));
    SQL
  end
end
