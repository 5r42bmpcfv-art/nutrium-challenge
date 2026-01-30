class AddUniqueIndexOnNutritionistStartTime < ActiveRecord::Migration[8.1]
  def change
    add_index :appointments,
              [:nutritionist_id, :start_time],
              unique: true,
              name: 'idx_appointments_nutritionist_start_time'
  end
end