class Api::AppointmentsController < Api::BaseController
  def index
    appointments = Appointment.where(nutritionist_id: params[:nutritionist_id])

    if params[:status].present?
      appointments = appointments.where(status: params[:status])
    end

    if params[:patient_email].present?
      appointments = appointments.where(patient_email: params[:patient_email])
    end

    if params[:start_date].present?
      start_date = Date.parse(params[:start_date])
      appointments = appointments.where("start_time >= ?", start_date.beginning_of_day)
    end

    if params[:end_date].present?
      end_date = Date.parse(params[:end_date])
      appointments = appointments.where("start_time <= ?", end_date.end_of_day)
    end

    appointments = appointments.order(start_time: :asc)

    page = [params.fetch(:page, 1).to_i, 1].max
    per_page = params.fetch(:per_page, 20).to_i.clamp(1, 100)
    total_count = appointments.count
    appointments = appointments.includes(nutritionist_service: :service).limit(per_page).offset((page - 1) * per_page)

    render json: {
      data: appointments.map { |a|
        a.as_json.merge("service_name" => a.nutritionist_service.service.name)
      },
      meta: {
        page: page,
        per_page: per_page,
        total_count: total_count,
        total_pages: (total_count.to_f / per_page).ceil
      }
    }
  end

  def create
    nutritionist = Nutritionist.find(params.dig(:appointment, :nutritionist_id))
    timezone = nutritionist.timezone || "UTC"

    appointment = Appointment.new(appointment_params_with_timezone(timezone))

    if appointment.save
      render json: appointment, status: :created
    else
      render json: { errors: appointment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    appointment = Appointment.find(params[:id])
    new_status = params.dig(:appointment, :status)

    if new_status.nil?
      return render json: { errors: ["Only status can be updated"] }, status: :unprocessable_entity
    end

    unless %w[accepted rejected].include?(new_status)
      return render json: { errors: ["Status must be 'accepted' or 'rejected'"] }, status: :unprocessable_entity
    end

    unless appointment.pending?
      return render json: { errors: ["Status can only be changed from pending"] }, status: :unprocessable_entity
    end

    if appointment.update(status: new_status)
      render json: appointment
    else
      render json: { errors: appointment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def appointment_params
    params.require(:appointment).permit(
      :patient_email,
      :patient_name,
      :nutritionist_id,
      :nutritionist_service_id,
      :start_time,
      :end_time
    )
  end

  def appointment_params_with_timezone(timezone)
    permitted = appointment_params.to_h
    permitted[:timezone] = timezone

    Time.use_zone(timezone) do
      permitted[:start_time] = Time.zone.parse(strip_timezone(permitted[:start_time])) if permitted[:start_time].present?
      permitted[:end_time] = Time.zone.parse(strip_timezone(permitted[:end_time])) if permitted[:end_time].present?
    end

    permitted
  end

  def strip_timezone(time_string)
    time_string.to_s.sub(/Z$/, "").sub(/[+-]\d{2}:\d{2}$/, "")
  end
end