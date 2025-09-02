class RatingsController < ApplicationController
  before_action :set_lesson_plan
  before_action :set_rating, only: [:update, :destroy]

  def create
    @rating = @lesson_plan.ratings.build(rating_params)
    @rating.user = current_user

    if @rating.save
      redirect_to @lesson_plan, notice: 'Thank you for your rating!'
    else
      redirect_to @lesson_plan, alert: 'Unable to save rating.'
    end
  end

  def update
    if @rating.update(rating_params)
      redirect_to @lesson_plan, notice: 'Rating updated successfully!'
    else
      redirect_to @lesson_plan, alert: 'Unable to update rating.'
    end
  end

  def destroy
    @rating.destroy
    redirect_to @lesson_plan, notice: 'Rating removed successfully!'
  end

  private

  def set_lesson_plan
    @lesson_plan = LessonPlan.find(params[:lesson_plan_id])
  end

  def set_rating
    @rating = @lesson_plan.ratings.find_by(user: current_user)
    redirect_to @lesson_plan, alert: 'Rating not found.' unless @rating
  end

  def rating_params
    params.require(:rating).permit(:score, :comment)
  end
end
