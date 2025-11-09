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

ActiveRecord::Schema[8.0].define(version: 2025_11_09_210119) do
  create_table "game_words", force: :cascade do |t|
    t.integer "game_id", null: false
    t.integer "word_id", null: false
    t.string "status", default: "active", null: false
    t.integer "guessed_by_player_id"
    t.datetime "guessed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_id", "status"], name: "index_game_words_on_game_id_and_status"
    t.index ["game_id"], name: "index_game_words_on_game_id"
    t.index ["word_id"], name: "index_game_words_on_word_id"
  end

  create_table "games", force: :cascade do |t|
    t.string "status", default: "waiting", null: false
    t.string "current_team"
    t.integer "current_round", default: 0
    t.integer "red_score", default: 0
    t.integer "blue_score", default: 0
    t.datetime "turn_started_at"
    t.integer "turn_duration", default: 60
    t.string "room_code", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["room_code"], name: "index_games_on_room_code", unique: true
    t.index ["status"], name: "index_games_on_status"
  end

  create_table "guesses", force: :cascade do |t|
    t.string "text"
    t.boolean "correct"
    t.integer "game_id", null: false
    t.integer "player_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "round", default: 1, null: false
    t.index ["game_id", "round"], name: "index_guesses_on_game_id_and_round"
    t.index ["game_id"], name: "index_guesses_on_game_id"
    t.index ["player_id"], name: "index_guesses_on_player_id"
  end

  create_table "players", force: :cascade do |t|
    t.string "name", null: false
    t.string "team"
    t.boolean "is_clue_giver", default: false
    t.integer "score", default: 0
    t.integer "game_id", null: false
    t.string "session_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_id", "team"], name: "index_players_on_game_id_and_team"
    t.index ["game_id"], name: "index_players_on_game_id"
    t.index ["session_id"], name: "index_players_on_session_id"
  end

  create_table "words", force: :cascade do |t|
    t.string "text"
    t.integer "difficulty"
    t.string "category"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "game_words", "games"
  add_foreign_key "game_words", "words"
  add_foreign_key "guesses", "games"
  add_foreign_key "guesses", "players"
  add_foreign_key "players", "games"
end
