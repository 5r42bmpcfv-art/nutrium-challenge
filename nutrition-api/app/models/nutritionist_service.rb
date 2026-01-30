class NutritionistService < ApplicationRecord
  belongs_to :nutritionist
  belongs_to :service
  has_many :appointments, dependent: :destroy

  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :duration_minutes, presence: true, numericality: { greater_than: 0, only_integer: true }
  validates :nutritionist_id, uniqueness: { scope: :service_id, message: "already offers this service" }
end