class InvalidatePastPendingAppointmentsJob < ApplicationJob
  queue_as :default

  def perform
    Appointment.where(status: :pending).where("end_time < ?", Time.current).update_all(status: :invalidated)
  end
end
