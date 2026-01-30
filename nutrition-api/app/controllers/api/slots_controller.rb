class Api::SlotsController < Api::BaseController
  def show
    nutritionist = Nutritionist.find(params[:nutritionist_id])
    nutritionist_service = NutritionistService.find_by!(
      id: params[:id],
      nutritionist_id: nutritionist.id
    )

    slots = AvailableSlotsService.new(
      nutritionist: nutritionist,
      nutritionist_service: nutritionist_service
    ).call

    render json: { slots: slots }
  end
end