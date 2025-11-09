class AddRoundToGuesses < ActiveRecord::Migration[8.0]
  def change
    add_column :guesses, :round, :integer, null: false, default: 1
    add_index :guesses, [ :game_id, :round ]
  end
end
