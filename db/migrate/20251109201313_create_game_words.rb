class CreateGameWords < ActiveRecord::Migration[8.0]
  def change
    create_table :game_words do |t|
      t.references :game, null: false, foreign_key: true
      t.references :word, null: false, foreign_key: true
      t.string :status, default: 'active', null: false
      t.integer :guessed_by_player_id
      t.datetime :guessed_at

      t.timestamps
    end

    add_index :game_words, [ :game_id, :status ]
  end
end
