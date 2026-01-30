class AvailableSlotsService
  def initialize(nutritionist:, nutritionist_service:, days: 365)
    @nutritionist = nutritionist
    @service = nutritionist_service
    @days = days
    @duration_minutes = @service.duration_minutes
  end

  def call
    slots_by_date = {}
    schedules_by_day = load_schedules
    accepted_appointments = load_accepted_appointments

    start_date = Date.tomorrow
    end_date = start_date + @days.days

    (start_date...end_date).each do |date|
      week_day = date.cwday  # ISO 8601: Monday=1, Sunday=7
      schedule = schedules_by_day[week_day]

      next unless schedule

      day_slots = generate_slots_for_day(date, schedule, accepted_appointments)
      slots_by_date[date.to_s] = day_slots if day_slots.any?
    end

    slots_by_date
  end

  private

  def load_schedules
    @nutritionist.nutritionist_schedules.index_by(&:week_day)
  end

  def load_accepted_appointments
    start_date = Date.tomorrow
    end_date = start_date + @days.days

    @nutritionist.appointments
      .where(status: :accepted)
      .where("start_time >= ? AND start_time < ?", start_date.beginning_of_day, end_date.end_of_day)
      .to_a
  end

  def generate_slots_for_day(date, schedule, accepted_appointments)
    slots = []

    slots += generate_slots_from_schedule_slot(
      date,
      schedule.start_time_1,
      schedule.end_time_1
    )

    if schedule.start_time_2.present? && schedule.end_time_2.present?
      slots += generate_slots_from_schedule_slot(
        date,
        schedule.start_time_2,
        schedule.end_time_2
      )
    end

    day_appointments = accepted_appointments.select { |a| a.start_time.to_date == date }

    slots.reject do |slot_time|
      slot_start_minutes = time_to_minutes(slot_time)
      slot_end_minutes = slot_start_minutes + @duration_minutes

      day_appointments.any? do |appointment|
        appt_start_minutes = time_to_minutes(appointment.start_time.strftime("%H:%M"))
        appt_end_minutes = time_to_minutes(appointment.end_time.strftime("%H:%M"))

        slot_start_minutes < appt_end_minutes && slot_end_minutes > appt_start_minutes
      end
    end
  end

  def generate_slots_from_schedule_slot(date, slot_start_time, slot_end_time)
    slots = []

    start_minutes = time_to_minutes(slot_start_time.strftime("%H:%M"))
    end_minutes = time_to_minutes(slot_end_time.strftime("%H:%M"))

    current_minutes = start_minutes

    while current_minutes + @duration_minutes <= end_minutes
      slots << minutes_to_time(current_minutes)
      current_minutes += @duration_minutes
    end

    slots
  end

  def time_to_minutes(time_str)
    hours, minutes = time_str.split(":").map(&:to_i)
    hours * 60 + minutes
  end

  def minutes_to_time(total_minutes)
    hours = total_minutes / 60
    minutes = total_minutes % 60
    format("%02d:%02d", hours, minutes)
  end
end
