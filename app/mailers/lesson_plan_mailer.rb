class LessonPlanMailer < ApplicationMailer
  default from: 'noreply@lessonblueprint.com'

  def share_lesson(lesson_plan, shared_by, recipient_email, message = nil)
    @lesson_plan = lesson_plan
    @shared_by = shared_by
    @message = message
    @lesson_url = lesson_plan_url(@lesson_plan)

    mail(
      to: recipient_email,
      subject: "#{@shared_by.full_name} shared a lesson plan with you: #{@lesson_plan.title}"
    )
  end

  def collaboration_invitation(collaboration)
    @collaboration = collaboration
    @lesson_plan = collaboration.lesson_plan
    @invited_by = collaboration.invited_by
    @collaborator = collaboration.user
    @accept_url = accept_lesson_plan_collaboration_url(@lesson_plan, @collaboration)
    @decline_url = decline_lesson_plan_collaboration_url(@lesson_plan, @collaboration)

    mail(
      to: @collaborator.email,
      subject: "#{@invited_by.full_name} invited you to collaborate on: #{@lesson_plan.title}"
    )
  end

  def platform_invitation(invited_by, recipient_email, lesson_plan)
    @invited_by = invited_by
    @lesson_plan = lesson_plan
    @signup_url = new_user_registration_url
    @lesson_url = lesson_plan_url(@lesson_plan)

    mail(
      to: recipient_email,
      subject: "#{@invited_by.full_name} invited you to join Lesson Blueprint"
    )
  end
end
