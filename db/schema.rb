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

ActiveRecord::Schema[7.2].define(version: 2024_01_01_000009) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"
  enable_extension "vector"

  create_table "cards", force: :cascade do |t|
    t.string "scryfall_id", limit: 36, null: false
    t.string "name", null: false
    t.string "mana_cost"
    t.decimal "cmc", precision: 6, scale: 2
    t.string "type_line"
    t.text "oracle_text"
    t.string "colors", default: [], array: true
    t.string "color_identity", default: [], array: true
    t.string "keywords", default: [], array: true
    t.jsonb "legalities", default: {}
    t.string "rarity"
    t.jsonb "prices", default: {}
    t.jsonb "image_uris", default: {}
    t.string "layout"
    t.text "embedding_text"
    t.datetime "indexed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.vector "embedding", limit: 384
    t.index "to_tsvector('english'::regconfig, (name)::text)", name: "cards_name_tsvector_idx", using: :gin
    t.index ["color_identity"], name: "index_cards_on_color_identity", using: :gin
    t.index ["embedding"], name: "cards_embedding_ivfflat_idx", opclass: :vector_cosine_ops, using: :ivfflat
    t.index ["indexed_at"], name: "index_cards_on_indexed_at"
    t.index ["keywords"], name: "index_cards_on_keywords", using: :gin
    t.index ["legalities"], name: "index_cards_on_legalities", using: :gin
    t.index ["name"], name: "index_cards_on_name"
    t.index ["scryfall_id"], name: "index_cards_on_scryfall_id", unique: true
  end

  create_table "chat_messages", force: :cascade do |t|
    t.uuid "chat_session_id", null: false
    t.string "role", null: false
    t.text "content", null: false
    t.jsonb "metadata", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chat_session_id", "created_at"], name: "index_chat_messages_on_chat_session_id_and_created_at"
    t.index ["chat_session_id"], name: "index_chat_messages_on_chat_session_id"
    t.index ["role"], name: "index_chat_messages_on_role"
  end

  create_table "chat_sessions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "status", default: "active", null: false
    t.jsonb "context", default: {}
    t.datetime "last_activity_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["last_activity_at"], name: "index_chat_sessions_on_last_activity_at"
    t.index ["status"], name: "index_chat_sessions_on_status"
  end

  create_table "deck_cards", force: :cascade do |t|
    t.bigint "deck_id", null: false
    t.bigint "card_id", null: false
    t.boolean "is_commander", default: false
    t.integer "quantity", default: 1
    t.string "category"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["card_id"], name: "index_deck_cards_on_card_id"
    t.index ["deck_id", "card_id"], name: "index_deck_cards_on_deck_id_and_card_id", unique: true
    t.index ["deck_id"], name: "index_deck_cards_on_deck_id"
    t.index ["is_commander"], name: "index_deck_cards_on_is_commander"
  end

  create_table "decks", force: :cascade do |t|
    t.string "name", null: false
    t.string "commander_name"
    t.string "commander_scryfall_id", limit: 36
    t.integer "bracket", default: 2, null: false
    t.string "color_identity", default: [], array: true
    t.string "play_styles", default: [], array: true
    t.text "strategy_notes"
    t.text "mulligan_guide"
    t.string "status", default: "draft", null: false
    t.jsonb "metadata", default: {}
    t.uuid "session_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["commander_name"], name: "index_decks_on_commander_name"
    t.index ["session_id"], name: "index_decks_on_session_id"
    t.index ["status"], name: "index_decks_on_status"
  end

  create_table "generation_requests", force: :cascade do |t|
    t.string "idempotency_key", limit: 64, null: false
    t.bigint "deck_id"
    t.string "status", default: "pending", null: false
    t.jsonb "request_params", default: {}
    t.jsonb "result", default: {}
    t.text "error_message"
    t.string "job_id", limit: 100
    t.datetime "started_at"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_generation_requests_on_created_at"
    t.index ["deck_id"], name: "index_generation_requests_on_deck_id"
    t.index ["idempotency_key"], name: "index_generation_requests_on_idempotency_key", unique: true
    t.index ["status"], name: "index_generation_requests_on_status"
  end

  create_table "metric_events", force: :cascade do |t|
    t.string "event_type", null: false
    t.string "request_id"
    t.uuid "session_id"
    t.integer "duration_ms"
    t.integer "tokens_input"
    t.integer "tokens_output"
    t.decimal "cost_usd", precision: 10, scale: 6
    t.boolean "cache_hit", default: false
    t.decimal "rag_score", precision: 5, scale: 4
    t.jsonb "metadata", default: {}
    t.datetime "created_at", null: false
    t.index ["event_type", "created_at"], name: "index_metric_events_on_event_type_and_created_at"
    t.index ["request_id"], name: "index_metric_events_on_request_id"
    t.index ["session_id"], name: "index_metric_events_on_session_id"
  end

  add_foreign_key "chat_messages", "chat_sessions"
  add_foreign_key "deck_cards", "cards"
  add_foreign_key "deck_cards", "decks"
  add_foreign_key "generation_requests", "decks"
end
