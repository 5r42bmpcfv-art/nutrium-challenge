class CreateNutritionistSchedules < ActiveRecord::Migration[8.1]
  def change
    create_table :nutritionist_schedules, id: :uuid do |t|
      t.references :nutritionist, null: false, foreign_key: true, type: :uuid
      t.integer :week_day, null: false  # ISO 8601: 1=Monday, 7=Sunday

      # First time slot (required)
      t.time :start_time_1, null: false
      t.time :end_time_1, null: false

      # Second time slot (optional)
      t.time :start_time_2
      t.time :end_time_2

      t.timestamps
    end

    add_index :nutritionist_schedules, [:nutritionist_id, :week_day], unique: true
  end
end