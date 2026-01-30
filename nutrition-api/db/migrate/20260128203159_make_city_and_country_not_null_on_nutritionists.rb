class MakeCityAndCountryNotNullOnNutritionists < ActiveRecord::Migration[8.1]
  def change
    change_column_null :nutritionists, :city, false
    change_column_null :nutritionists, :country, false
  end
end