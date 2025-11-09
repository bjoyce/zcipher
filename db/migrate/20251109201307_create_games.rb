class CreateGames < ActiveRecord::Migration[8.0]
  def change
    create_table :games do |t|
      t.string :status, default: 'waiting', null: false
      t.string :current_team
      t.integer :current_round, default: 0
      t.integer :red_score, default: 0
      t.integer :blue_score, default: 0
      t.datetime :turn_started_at
      t.integer :turn_duration, default: 60
      t.string :room_code, null: false

      t.timestamps
    end

    add_index :games, :room_code, unique: true
    add_index :games, :status
  end
end
