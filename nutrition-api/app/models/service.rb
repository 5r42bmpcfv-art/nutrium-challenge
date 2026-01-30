class Service < ApplicationRecord
  has_many :nutritionist_services, dependent: :destroy
  has_many :nutritionists, through: :nutritionist_services
  has_many :service_translations, dependent: :destroy

  validates :name, presence: true
end