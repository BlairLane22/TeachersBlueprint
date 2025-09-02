class ApplicationMailer < ActionMailer::Base
  default from: "noreply@lessonblueprint.com"
  layout "mailer"

  private

  def default_url_options
    { host: Rails.application.config.action_mailer.default_url_options[:host] }
  end
end
