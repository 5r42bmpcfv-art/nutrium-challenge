class AddLocationToNutritionists < ActiveRecord::Migration[8.1]
  def change
    add_column :nutritionists, :latitude, :decimal, precision: 10, scale: 6
    add_column :nutritionists, :longitude, :decimal, precision: 10, scale: 6

    add_index :nutritionists, [:latitude, :longitude]
  end
end
