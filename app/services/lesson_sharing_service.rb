class LessonSharingService
  def initialize(lesson_plan, user)
    @lesson_plan = lesson_plan
    @user = user
  end

  def share_via_email(email_addresses, message = nil)
    email_list = parse_email_addresses(email_addresses)
    
    email_list.each do |email|
      LessonPlanMailer.share_lesson(@lesson_plan, @user, email, message).deliver_later
    end
    
    {
      success: true,
      message: "Lesson plan shared with #{email_list.count} recipient(s)",
      recipients: email_list
    }
  rescue => e
    {
      success: false,
      message: "Error sharing lesson plan: #{e.message}"
    }
  end

  def generate_share_link(expires_in = 30.days)
    # Generate a secure sharing token
    token = SecureRandom.urlsafe_base64(32)
    
    # Store the token with expiration (this would typically use Redis or database)
    Rails.cache.write("share_token:#{token}", {
      lesson_plan_id: @lesson_plan.id,
      shared_by: @user.id,
      expires_at: expires_in.from_now
    }, expires_in: expires_in)
    
    {
      token: token,
      url: Rails.application.routes.url_helpers.shared_lesson_url(token),
      expires_at: expires_in.from_now
    }
  end

  def self.get_lesson_by_token(token)
    share_data = Rails.cache.read("share_token:#{token}")
    return nil unless share_data
    return nil if share_data[:expires_at] < Time.current
    
    LessonPlan.find_by(id: share_data[:lesson_plan_id])
  end

  def create_collaboration_request(collaborator_email, permissions = 'view')
    # Find or invite collaborator
    collaborator = User.find_by(email: collaborator_email)
    
    if collaborator
      # Create collaboration record
      collaboration = @lesson_plan.collaborations.build(
        user: collaborator,
        permissions: permissions,
        invited_by: @user
      )
      
      if collaboration.save
        # Send notification
        CollaborationMailer.invitation_notification(collaboration).deliver_later
        { success: true, message: "Collaboration invitation sent to #{collaborator.full_name}" }
      else
        { success: false, message: collaboration.errors.full_messages.join(', ') }
      end
    else
      # Send invitation to join platform
      InvitationMailer.platform_invitation(@user, collaborator_email, @lesson_plan).deliver_later
      { success: true, message: "Invitation sent to #{collaborator_email} to join Lesson Blueprint" }
    end
  end

  def get_collaboration_suggestions
    # Suggest teachers from same school or region
    suggestions = User.teachers
                     .where.not(id: @user.id)
                     .where(school: @user.school)
                     .limit(5)
    
    if suggestions.count < 5 && @user.region.present?
      additional = User.teachers
                      .where.not(id: [@user.id] + suggestions.pluck(:id))
                      .where(region: @user.region)
                      .limit(5 - suggestions.count)
      suggestions = suggestions + additional
    end
    
    suggestions
  end

  def generate_qr_code
    # Generate QR code for easy sharing (would require rqrcode gem)
    # For now, return placeholder
    {
      success: false,
      message: "QR code generation coming soon!"
    }
  end

  private

  def parse_email_addresses(email_string)
    # Parse comma or semicolon separated email addresses
    emails = email_string.split(/[,;]/).map(&:strip).reject(&:blank?)
    
    # Validate email format
    valid_emails = emails.select { |email| email.match?(URI::MailTo::EMAIL_REGEXP) }
    
    if valid_emails.count != emails.count
      invalid_emails = emails - valid_emails
      raise "Invalid email addresses: #{invalid_emails.join(', ')}"
    end
    
    valid_emails
  end
end
