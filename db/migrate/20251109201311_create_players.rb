class CreatePlayers < ActiveRecord::Migration[8.0]
  def change
    create_table :players do |t|
      t.string :name, null: false
      t.string :team
      t.boolean :is_clue_giver, default: false
      t.integer :score, default: 0
      t.references :game, null: false, foreign_key: true
      t.string :session_id, null: false

      t.timestamps
    end

    add_index :players, :session_id
    add_index :players, [ :game_id, :team ]
  end
end
