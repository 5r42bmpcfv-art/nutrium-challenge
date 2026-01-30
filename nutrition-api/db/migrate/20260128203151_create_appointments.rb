class CreateAppointments < ActiveRecord::Migration[8.1]
  def change
    create_table :appointments, id: :uuid do |t|
      t.string :patient_email, null: false
      t.string :patient_name, null: false
      t.references :nutritionist, null: false, foreign_key: true, type: :uuid
      t.references :nutritionist_service, null: false, foreign_key: true, type: :uuid
      t.string :status, null: false, default: "pending"
      t.timestamptz :start_time, null: false
      t.timestamptz :end_time, null: false

      t.timestamps
    end

    add_index :appointments, :patient_email
    add_index :appointments, :status
    add_index :appointments, [:nutritionist_id, :start_time]
  end
end