class Appointment < ApplicationRecord
  belongs_to :nutritionist
  belongs_to :nutritionist_service

  enum :status, { pending: "pending", accepted: "accepted", rejected: "rejected", invalidated: "invalidated" }

  validates :patient_email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :patient_name, presence: true
  validates :start_time, presence: true
  validates :end_time, presence: true
  validates :status, presence: true

  validate :no_duplicate_pending_appointment, on: :create
  validate :end_time_after_start_time, on: :create
  validate :no_overlapping_accepted_appointments, on: :create
  validate :within_nutritionist_schedule, on: :create

  before_create :invalidate_previous_pending_appointment
  after_update :reject_overlapping_pending_appointments, if: :status_changed_to_accepted?
  after_update :send_status_notification, if: :saved_change_to_status?

  def as_json(options = {})
    super(options).tap do |json|
      if timezone.present?
        json["start_time"] = start_time.in_time_zone(timezone).iso8601
        json["end_time"] = end_time.in_time_zone(timezone).iso8601
      end
    end
  end

  private

  def status_changed_to_accepted?
    saved_change_to_status? && accepted?
  end

  def reject_overlapping_pending_appointments
    overlapping = Appointment
      .where(nutritionist_id: nutritionist_id, status: :pending)
      .where("start_time < ? AND end_time > ?", end_time, start_time)
      .where.not(id: id)

    overlapping.find_each do |appointment|
      appointment.update!(status: :rejected)
    end
  end

  def send_status_notification
    case status
    when "accepted"
      AppointmentMailer.accepted(self).deliver_later
    when "rejected"
      AppointmentMailer.rejected(self).deliver_later
    end
  end

  def end_time_after_start_time
    return unless start_time.present? && end_time.present?

    if end_time <= start_time
      errors.add(:end_time, "must be after start time")
    end
  end

  def no_overlapping_accepted_appointments
    return unless nutritionist_id.present? && start_time.present? && end_time.present?

    overlapping = Appointment
      .where(nutritionist_id: nutritionist_id, status: :accepted)
      .where("start_time < ? AND end_time > ?", end_time, start_time)

    overlapping = overlapping.where.not(id: id) if persisted?

    if overlapping.exists?
      errors.add(:base, "Time slot is already booked for this nutritionist")
    end
  end

  def within_nutritionist_schedule
    return unless nutritionist_id.present? && start_time.present? && end_time.present?

    week_day = start_time.to_date.cwday  # ISO 8601: Monday=1, Sunday=7
    schedule = NutritionistSchedule.find_by(nutritionist_id: nutritionist_id, week_day: week_day)

    unless schedule
      errors.add(:base, "Nutritionist is not available on this day")
      return
    end

    appointment_start = start_time.strftime("%H:%M:%S")
    appointment_end = end_time.strftime("%H:%M:%S")

    within_slot_1 = time_within_slot?(appointment_start, appointment_end, schedule.start_time_1, schedule.end_time_1)
    within_slot_2 = schedule.start_time_2.present? &&
                    time_within_slot?(appointment_start, appointment_end, schedule.start_time_2, schedule.end_time_2)

    unless within_slot_1 || within_slot_2
      errors.add(:base, "Appointment time is outside nutritionist's available schedule")
    end
  end

  def time_within_slot?(appt_start, appt_end, slot_start, slot_end)
    slot_start_str = slot_start.strftime("%H:%M:%S")
    slot_end_str = slot_end.strftime("%H:%M:%S")

    appt_start >= slot_start_str && appt_end <= slot_end_str
  end

  def no_duplicate_pending_appointment
    return unless patient_email.present? && nutritionist_id.present? && nutritionist_service_id.present? && start_time.present?

    duplicate = Appointment.where(
      patient_email: patient_email,
      nutritionist_id: nutritionist_id,
      nutritionist_service_id: nutritionist_service_id,
      start_time: start_time,
      status: :pending
    ).exists?

    if duplicate
      errors.add(:base, "You already have an appointment request for this date")
    end
  end

  def invalidate_previous_pending_appointment
    return unless patient_email.present?

    Appointment
      .where(patient_email: patient_email, status: :pending)
      .update_all(status: :invalidated)
  end
end
