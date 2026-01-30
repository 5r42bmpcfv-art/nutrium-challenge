class NutritionistSchedule < ApplicationRecord
  belongs_to :nutritionist

  WEEK_DAYS = (1..7).freeze  # ISO 8601: 1=Monday, 7=Sunday

  validates :week_day, presence: true, inclusion: { in: WEEK_DAYS }
  validates :start_time_1, :end_time_1, presence: true
  validates :nutritionist_id, uniqueness: { scope: :week_day, message: "already has a schedule for this day" }

  validate :end_time_after_start_time
  validate :slot_2_complete_if_present
  validate :slots_do_not_overlap

  private

  def end_time_after_start_time
    if start_time_1.present? && end_time_1.present? && end_time_1 <= start_time_1
      errors.add(:end_time_1, "must be after start time")
    end

    if start_time_2.present? && end_time_2.present? && end_time_2 <= start_time_2
      errors.add(:end_time_2, "must be after start time")
    end
  end

  def slot_2_complete_if_present
    if start_time_2.present? != end_time_2.present?
      errors.add(:base, "Second time slot must have both start and end time")
    end
  end

  def slots_do_not_overlap
    return unless start_time_1.present? && end_time_1.present? && start_time_2.present? && end_time_2.present?

    if start_time_2 < end_time_1
      errors.add(:start_time_2, "must not overlap with first time slot")
    end
  end
end