class AddCityAndCountryToNutritionists < ActiveRecord::Migration[8.1]
  def change
    add_column :nutritionists, :city, :string
    add_column :nutritionists, :country, :string
  end
end