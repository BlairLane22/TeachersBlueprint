class CollaborationsController < ApplicationController
  before_action :set_lesson_plan
  before_action :check_ownership, except: [:accept, :decline]
  before_action :set_collaboration, only: [:show, :update, :destroy, :accept, :decline]

  def index
    @collaborations = @lesson_plan.collaborations.includes(:user, :invited_by)
    @pending_collaborations = @collaborations.pending
    @accepted_collaborations = @collaborations.accepted
    @collaboration_suggestions = LessonSharingService.new(@lesson_plan, current_user).get_collaboration_suggestions
  end

  def show
  end

  def new
    @collaboration = @lesson_plan.collaborations.build
  end

  def create
    sharing_service = LessonSharingService.new(@lesson_plan, current_user)
    
    if params[:collaboration][:email_addresses].present?
      # Bulk invite via email
      result = sharing_service.create_collaboration_request(
        params[:collaboration][:email_addresses],
        params[:collaboration][:permissions] || 'view'
      )
      
      if result[:success]
        redirect_to lesson_plan_collaborations_path(@lesson_plan), notice: result[:message]
      else
        redirect_to lesson_plan_collaborations_path(@lesson_plan), alert: result[:message]
      end
    else
      redirect_to lesson_plan_collaborations_path(@lesson_plan), alert: 'Please enter email addresses to invite.'
    end
  end

  def update
    if @collaboration.update(collaboration_params)
      redirect_to lesson_plan_collaborations_path(@lesson_plan), notice: 'Collaboration updated successfully.'
    else
      redirect_to lesson_plan_collaborations_path(@lesson_plan), alert: 'Failed to update collaboration.'
    end
  end

  def destroy
    @collaboration.destroy
    redirect_to lesson_plan_collaborations_path(@lesson_plan), notice: 'Collaboration removed successfully.'
  end

  def accept
    if @collaboration.user == current_user
      @collaboration.update(status: 'accepted')
      redirect_to @lesson_plan, notice: 'Collaboration invitation accepted!'
    else
      redirect_to root_path, alert: 'Invalid collaboration invitation.'
    end
  end

  def decline
    if @collaboration.user == current_user
      @collaboration.update(status: 'declined')
      redirect_to dashboard_path, notice: 'Collaboration invitation declined.'
    else
      redirect_to root_path, alert: 'Invalid collaboration invitation.'
    end
  end

  def share_via_email
    sharing_service = LessonSharingService.new(@lesson_plan, current_user)
    
    result = sharing_service.share_via_email(
      params[:email_addresses],
      params[:message]
    )
    
    respond_to do |format|
      format.json { render json: result }
    end
  end

  def generate_share_link
    sharing_service = LessonSharingService.new(@lesson_plan, current_user)
    result = sharing_service.generate_share_link
    
    respond_to do |format|
      format.json { render json: result }
    end
  end

  private

  def set_lesson_plan
    @lesson_plan = LessonPlan.find(params[:lesson_plan_id])
  end

  def set_collaboration
    @collaboration = @lesson_plan.collaborations.find(params[:id])
  end

  def check_ownership
    unless @lesson_plan.user == current_user
      redirect_to lesson_plans_path, alert: 'You can only manage collaborations for your own lesson plans.'
    end
  end

  def collaboration_params
    params.require(:collaboration).permit(:permissions, :status)
  end
end
