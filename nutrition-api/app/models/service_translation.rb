class ServiceTranslation < ApplicationRecord
  belongs_to :service

  validates :locale, presence: true
  validates :name, presence: true
  validates :locale, uniqueness: { scope: :service_id, message: "already has a translation for this service" }
end