class Nutritionist < ApplicationRecord
  has_many :nutritionist_schedules, dependent: :destroy
  has_many :nutritionist_services, dependent: :destroy
  has_many :services, through: :nutritionist_services
  has_many :appointments, dependent: :destroy

  validates :name, presence: true
  validates :city, presence: true
  validates :country, presence: true

  scope :nearest_to, ->(lat, lng, max_meters: nil) {
    query = select("nutritionists.*, earth_distance(ll_to_earth(latitude, longitude), ll_to_earth(#{lat.to_f}, #{lng.to_f})) AS distance_meters")
      .where.not(latitude: nil, longitude: nil)
      .order("distance_meters ASC")

    if max_meters
      query.where(
        "earth_box(ll_to_earth(?, ?), ?) @> ll_to_earth(latitude, longitude)",
        lat.to_f, lng.to_f, max_meters
      )
    else
      query
    end
  }

  scope :search, ->(query, locale: nil) {
    pattern = "%#{query}%"
    base = left_joins(services: :service_translations)

    if locale.present?
      base.where(
        "unaccent(nutritionists.name) ILIKE unaccent(:pattern) OR " \
        "(service_translations.locale = :locale AND (" \
        "unaccent(service_translations.name) % unaccent(:query) OR " \
        "service_translations.description_search @@ plainto_tsquery('simple', unaccent(:query))))",
        pattern: pattern, query: query, locale: locale
      ).distinct
    else
      base.where(
        "unaccent(nutritionists.name) ILIKE unaccent(:pattern) OR " \
        "unaccent(services.name) % unaccent(:query) OR " \
        "services.description_search @@ plainto_tsquery('english', unaccent(:query)) OR " \
        "unaccent(service_translations.name) % unaccent(:query) OR " \
        "service_translations.description_search @@ plainto_tsquery('simple', unaccent(:query))",
        pattern: pattern, query: query
      ).distinct
    end
  }

  def timezone
    return nil unless latitude.present? && longitude.present?

    finder = TZF.tz_name(latitude.to_f, longitude.to_f)
    finder.presence || "UTC"
  end
end
