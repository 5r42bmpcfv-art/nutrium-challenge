class AddTimezoneToAppointments < ActiveRecord::Migration[8.1]
  def change
    add_column :appointments, :timezone, :string, null: false, default: "UTC"
  end
end