class CreateWords < ActiveRecord::Migration[8.0]
  def change
    create_table :words do |t|
      t.string :text
      t.integer :difficulty
      t.string :category

      t.timestamps
    end
  end
end
