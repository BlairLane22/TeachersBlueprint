class CalendarController < ApplicationController
  before_action :authenticate_user!

  def index
    @view_type = params[:view] || 'week'
    @current_date = params[:date] ? Date.parse(params[:date]) : Date.current
    
    # Get user's lesson plans for drag and drop
    @lesson_plans = current_user.lesson_plans.includes(:subject, :grade_level)
                                .order(:title)
    
    # Get scheduled lessons for the calendar
    case @view_type
    when 'day'
      @start_date = @current_date
      @end_date = @current_date
    when 'week'
      @start_date = @current_date.beginning_of_week
      @end_date = @current_date.end_of_week
    else
      @start_date = @current_date.beginning_of_week
      @end_date = @current_date.end_of_week
    end
    
    @scheduled_lessons = current_user.lesson_schedules
                                   .includes(:lesson_plan)
                                   .where(scheduled_date: @start_date..@end_date)
                                   .order(:scheduled_date, :start_time)
  end

  def schedule_lesson
    @lesson_plan = current_user.lesson_plans.find(params[:lesson_plan_id])
    
    schedule = current_user.lesson_schedules.build(
      lesson_plan: @lesson_plan,
      scheduled_date: Date.parse(params[:date]),
      start_time: params[:time] || '09:00',
      end_time: calculate_end_time(params[:time] || '09:00', @lesson_plan.duration)
    )
    
    if schedule.save
      render json: {
        success: true,
        message: 'Lesson scheduled successfully!',
        schedule: {
          id: schedule.id,
          lesson_id: @lesson_plan.id,
          title: @lesson_plan.title,
          subject: @lesson_plan.subject.name,
          duration: @lesson_plan.duration,
          grade_level: @lesson_plan.grade_level.level,
          start_time: schedule.start_time.strftime('%H:%M'),
          end_time: schedule.end_time.strftime('%H:%M'),
          date: schedule.scheduled_date.strftime('%Y-%m-%d')
        }
      }
    else
      render json: { 
        success: false, 
        message: 'Failed to schedule lesson',
        errors: schedule.errors.full_messages 
      }
    end
  end

  def unschedule_lesson
    @schedule = current_user.lesson_schedules.find(params[:id])

    if @schedule.destroy
      render json: { success: true, message: 'Lesson unscheduled successfully!' }
    else
      render json: { success: false, message: 'Failed to unschedule lesson' }
    end
  end

  def move_lesson
    @schedule = current_user.lesson_schedules.find(params[:id])

    new_date = Date.parse(params[:date])
    new_start_time = params[:time]
    new_end_time = calculate_end_time(new_start_time, @schedule.lesson_plan.duration)

    if @schedule.update(
      scheduled_date: new_date,
      start_time: new_start_time,
      end_time: new_end_time
    )
      render json: {
        success: true,
        message: 'Lesson moved successfully!',
        schedule: {
          id: @schedule.id,
          lesson_id: @schedule.lesson_plan.id,
          title: @schedule.lesson_plan.title,
          subject: @schedule.lesson_plan.subject.name,
          duration: @schedule.lesson_plan.duration,
          grade_level: @schedule.lesson_plan.grade_level.level,
          date: @schedule.scheduled_date.strftime('%Y-%m-%d'),
          start_time: @schedule.start_time.strftime('%H:%M'),
          end_time: @schedule.end_time.strftime('%H:%M')
        }
      }
    else
      render json: {
        success: false,
        message: 'Failed to move lesson',
        errors: @schedule.errors.full_messages
      }
    end
  end

  def edit_schedule
    @schedule = current_user.lesson_schedules.find(params[:id])
    @lesson_plan = @schedule.lesson_plan

    respond_to do |format|
      format.html { redirect_to lesson_plan_path(@lesson_plan) }
      format.json do
        render json: {
          success: true,
          schedule: {
            id: @schedule.id,
            lesson_plan_id: @lesson_plan.id,
            title: @lesson_plan.title,
            subject: @lesson_plan.subject.name,
            grade_level: @lesson_plan.grade_level.name,
            duration: @lesson_plan.duration,
            scheduled_date: @schedule.scheduled_date.strftime('%Y-%m-%d'),
            start_time: @schedule.start_time.strftime('%H:%M'),
            end_time: @schedule.end_time.strftime('%H:%M'),
            edit_url: lesson_plan_path(@lesson_plan)
          }
        }
      end
    end
  end

  def update_schedule
    @schedule = current_user.lesson_schedules.find(params[:id])
    
    if @schedule.update(
      scheduled_date: Date.parse(params[:date]),
      start_time: params[:time],
      end_time: calculate_end_time(params[:time], @schedule.lesson_plan.duration)
    )
      render json: { 
        success: true, 
        message: 'Schedule updated successfully!',
        schedule: {
          id: @schedule.id,
          start_time: @schedule.start_time.strftime('%H:%M'),
          end_time: @schedule.end_time.strftime('%H:%M')
        }
      }
    else
      render json: { 
        success: false, 
        message: 'Failed to update schedule',
        errors: @schedule.errors.full_messages 
      }
    end
  end

  private

  def calculate_end_time(start_time, duration_minutes)
    start = Time.parse(start_time)
    (start + duration_minutes.minutes).strftime('%H:%M')
  end
end
