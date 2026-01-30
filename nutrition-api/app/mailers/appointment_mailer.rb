class AppointmentMailer < ApplicationMailer
  def accepted(appointment)
    @appointment = appointment
    @nutritionist = appointment.nutritionist

    mail(
      to: appointment.patient_email,
      subject: "Your appointment has been accepted"
    )
  end

  def rejected(appointment)
    @appointment = appointment
    @nutritionist = appointment.nutritionist

    mail(
      to: appointment.patient_email,
      subject: "Your appointment has been declined"
    )
  end
end