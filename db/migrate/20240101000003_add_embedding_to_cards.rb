class AddEmbeddingToCards < ActiveRecord::Migration[7.2]
  def change
    add_column :cards, :embedding, :vector, limit: 384

    # IVFFlat index — lists = sqrt(~30k expected rows) ≈ 173
    execute <<~SQL
      CREATE INDEX cards_embedding_ivfflat_idx ON cards
      USING ivfflat (embedding vector_cosine_ops)
      WITH (lists = 173);
    SQL
  end
end
