class Api::NutritionistsController < Api::BaseController
  def show
    nutritionist = Nutritionist
      .includes(nutritionist_services: { service: :service_translations })
      .find(params[:id])

    locale = params[:locale]

    render json: {
      id: nutritionist.id,
      name: nutritionist.name,
      city: nutritionist.city,
      country: nutritionist.country,
      latitude: nutritionist.latitude,
      longitude: nutritionist.longitude,
      services: nutritionist.nutritionist_services.map { |ns|
        translation = locale.present? ? ns.service.service_translations.find { |t| t.locale == locale } : nil
        {
          id: ns.id,
          service_id: ns.service_id,
          name: translation&.name || ns.service.name,
          description: translation&.description || ns.service.description,
          price: ns.price,
          duration_minutes: ns.duration_minutes
        }
      }
    }
  end

  def index
    nutritionists = Nutritionist.all

    if params[:country].present?
      nutritionists = nutritionists.where(country: params[:country])
    end

    if params[:query].present?
      if params[:query].length >= 3
        nutritionists = nutritionists.search(params[:query], locale: params[:locale])
      else
        nutritionists = nutritionists.none
      end
    end

    if params[:lat].present? && params[:lng].present?
      lat = params[:lat].to_f
      lng = params[:lng].to_f
      max_meters = params[:max_distance]&.to_i

      nutritionists = nutritionists.nearest_to(lat, lng, max_meters: max_meters)
    end

    page = [params.fetch(:page, 1).to_i, 1].max
    per_page = params.fetch(:per_page, 20).to_i.clamp(1, 100)

    total_count = nutritionists.count(:all)
    nutritionists = nutritionists
      .includes(nutritionist_services: { service: :service_translations })
      .limit(per_page).offset((page - 1) * per_page)

    locale = params[:locale]

    render json: {
      data: nutritionists.map { |n|
        {
          id: n.id,
          name: n.name,
          city: n.city,
          country: n.country,
          latitude: n.latitude,
          longitude: n.longitude,
          services: n.nutritionist_services.map { |ns|
            translation = locale.present? ? ns.service.service_translations.find { |t| t.locale == locale } : nil
            {
              id: ns.id,
              service_id: ns.service_id,
              name: translation&.name || ns.service.name,
              description: translation&.description || ns.service.description,
              price: ns.price,
              duration_minutes: ns.duration_minutes
            }
          }
        }
      },
      meta: {
        page: page,
        per_page: per_page,
        total_count: total_count,
        total_pages: (total_count.to_f / per_page).ceil
      }
    }
  end
end
