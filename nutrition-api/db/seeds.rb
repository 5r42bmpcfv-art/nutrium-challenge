# frozen_string_literal: true

puts "Clearing existing data..."
Appointment.delete_all
NutritionistService.delete_all
NutritionistSchedule.delete_all
ServiceTranslation.delete_all
Service.delete_all
Nutritionist.delete_all

# --- Services ---

puts "Creating services..."

diet_plan = Service.create!(
  name: "Diet Plan",
  description: "Personalized diet planning tailored to your nutritional needs, health goals, and lifestyle. Includes meal plans, grocery lists, and ongoing adjustments."
)

bodybuilding = Service.create!(
  name: "Bodybuilding",
  description: "Specialized nutrition coaching for muscle growth and body composition. Macro-optimized meal plans designed to support strength training and recovery."
)

weight_loss = Service.create!(
  name: "Weight Loss",
  description: "Evidence-based weight management program combining balanced nutrition with sustainable eating habits. Focused on long-term results without extreme restrictions."
)

services = [diet_plan, bodybuilding, weight_loss]

# --- Service Translations ---

puts "Creating service translations..."

translations = {
  diet_plan => {
    pt: { name: "Plano Alimentar", description: "Planeamento alimentar personalizado adaptado às suas necessidades nutricionais, objetivos de saúde e estilo de vida. Inclui planos de refeições, listas de compras e ajustes contínuos." },
    es: { name: "Plan Dietético", description: "Planificación dietética personalizada adaptada a sus necesidades nutricionales, objetivos de salud y estilo de vida. Incluye planes de comidas, listas de compras y ajustes continuos." }
  },
  bodybuilding => {
    pt: { name: "Musculação", description: "Acompanhamento nutricional especializado para ganho muscular e composição corporal. Planos alimentares otimizados em macronutrientes para apoiar o treino de força e a recuperação." },
    es: { name: "Musculación", description: "Asesoramiento nutricional especializado para el crecimiento muscular y la composición corporal. Planes de comidas optimizados en macronutrientes para apoyar el entrenamiento de fuerza y la recuperación." }
  },
  weight_loss => {
    pt: { name: "Perda de Peso", description: "Programa de gestão de peso baseado em evidências que combina nutrição equilibrada com hábitos alimentares sustentáveis. Focado em resultados a longo prazo sem restrições extremas." },
    es: { name: "Pérdida de Peso", description: "Programa de control de peso basado en evidencia que combina una nutrición equilibrada con hábitos alimentarios sostenibles. Enfocado en resultados a largo plazo sin restricciones extremas." }
  }
}

translations.each do |service, locales|
  locales.each do |locale, attrs|
    ServiceTranslation.create!(service: service, locale: locale.to_s, name: attrs[:name], description: attrs[:description])
  end
end

# --- Nutritionists ---

puts "Creating nutritionists..."

portuguese_nutritionists = [
  { name: "Ana Silva", city: "Lisbon", country: "pt", latitude: 38.7223, longitude: -9.1393 },
  { name: "João Santos", city: "Porto", country: "pt", latitude: 41.1579, longitude: -8.6291 },
  { name: "Maria Oliveira", city: "Braga", country: "pt", latitude: 41.5518, longitude: -8.4229 },
  { name: "Pedro Costa", city: "Coimbra", country: "pt", latitude: 40.2033, longitude: -8.4103 },
  { name: "Sofia Ferreira", city: "Faro", country: "pt", latitude: 37.0194, longitude: -7.9322 },
  { name: "Ricardo Pereira", city: "Aveiro", country: "pt", latitude: 40.6405, longitude: -8.6538 },
  { name: "Inês Rodrigues", city: "Funchal", country: "pt", latitude: 32.6669, longitude: -16.9241 },
  { name: "Tiago Almeida", city: "Setúbal", country: "pt", latitude: 38.5244, longitude: -8.8882 },
  { name: "Beatriz Martins", city: "Évora", country: "pt", latitude: 38.5667, longitude: -7.9 },
  { name: "Miguel Sousa", city: "Viseu", country: "pt", latitude: 40.6566, longitude: -7.9125 }
]

spanish_nutritionists = [
  { name: "Carlos García", city: "Madrid", country: "es", latitude: 40.4168, longitude: -3.7038 },
  { name: "Laura Martínez", city: "Barcelona", country: "es", latitude: 41.3874, longitude: 2.1686 },
  { name: "Pablo Hernández", city: "Valencia", country: "es", latitude: 39.4699, longitude: -0.3763 },
  { name: "Elena López", city: "Seville", country: "es", latitude: 37.3891, longitude: -5.9845 },
  { name: "Javier Rodríguez", city: "Bilbao", country: "es", latitude: 43.2630, longitude: -2.9350 }
]

us_nutritionists = [
  { name: "Emily Johnson", city: "New York", country: "us", latitude: 40.7128, longitude: -74.0060 },
  { name: "Michael Davis", city: "Los Angeles", country: "us", latitude: 34.0522, longitude: -118.2437 },
  { name: "Sarah Williams", city: "Chicago", country: "us", latitude: 41.8781, longitude: -87.6298 },
  { name: "David Brown", city: "Houston", country: "us", latitude: 29.7604, longitude: -95.3698 },
  { name: "Jessica Miller", city: "Miami", country: "us", latitude: 25.7617, longitude: -80.1918 }
]

all_nutritionists = (portuguese_nutritionists + spanish_nutritionists + us_nutritionists).map do |attrs|
  Nutritionist.create!(attrs)
end

# --- Nutritionist Schedules (Monday-Friday 9:00-17:00) ---

puts "Creating nutritionist schedules..."

all_nutritionists.each do |nutritionist|
  (1..5).each do |week_day| # Monday to Friday
    NutritionistSchedule.create!(
      nutritionist: nutritionist,
      week_day: week_day,
      start_time_1: "09:00",
      end_time_1: "17:00"
    )
  end
end

# --- Assign Services Randomly (each nutritionist gets 1-3 services) ---

puts "Assigning services to nutritionists..."

all_nutritionists.each do |nutritionist|
  selected_services = services.sample(rand(1..3))

  selected_services.each do |service|
    NutritionistService.create!(
      nutritionist: nutritionist,
      service: service,
      duration_minutes: [30, 45, 60].sample,
      price: rand(30..120).round(-1)
    )
  end
end

puts "Seed complete!"
puts "  Services: #{Service.count}"
puts "  Service Translations: #{ServiceTranslation.count}"
puts "  Nutritionists: #{Nutritionist.count}"
puts "  Schedules: #{NutritionistSchedule.count}"
puts "  Nutritionist Services: #{NutritionistService.count}"
