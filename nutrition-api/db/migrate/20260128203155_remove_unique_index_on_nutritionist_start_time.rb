class RemoveUniqueIndexOnNutritionistStartTime < ActiveRecord::Migration[8.1]
  def change
    remove_index :appointments, name: 'idx_appointments_nutritionist_start_time', if_exists: true
  end
end