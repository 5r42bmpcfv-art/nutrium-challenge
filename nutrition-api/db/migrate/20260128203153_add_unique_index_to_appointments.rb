class AddUniqueIndexToAppointments < ActiveRecord::Migration[8.1]
  def change
    add_index :appointments,
              [:patient_email, :nutritionist_id, :nutritionist_service_id, :start_time],
              unique: true,
              name: 'idx_appointments_unique_booking'
  end
end