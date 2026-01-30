class CreateNutritionistServices < ActiveRecord::Migration[8.1]
  def change
    create_table :nutritionist_services, id: :uuid do |t|
      t.references :nutritionist, null: false, foreign_key: true, type: :uuid
      t.references :service, null: false, foreign_key: true, type: :uuid
      t.decimal :price, precision: 10, scale: 2, null: false
      t.integer :duration_minutes, null: false

      t.timestamps
    end

    add_index :nutritionist_services, [:nutritionist_id, :service_id], unique: true
  end
end