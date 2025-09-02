class BillingController < ApplicationController
  before_action :authenticate_user!
  before_action :initialize_billing_service

  def index
    plan_info = @billing_service.current_plan_info
    @current_plan = plan_info[:plan_type]
    @active_subscription = plan_info[:subscription]
    @intended_plan = session[:intended_plan] # Plan user signed up for but hasn't paid
    @plans = @billing_service.available_plans
    @usage_stats = @billing_service.usage_statistics
    @billing_history = @billing_service.billing_history

    # Show payment required message if user intended to sign up for Pro
    if @intended_plan && @intended_plan != @current_plan
      flash.now[:info] = "Complete your #{@intended_plan.humanize} subscription to access premium features."
    end
  end

  def create_checkout_session
    plan_type = params[:plan_type]

    unless @billing_service.can_upgrade_to?(plan_type)
      redirect_to billing_path, alert: 'Invalid plan selected.'
      return
    end

    # Check if user has a payment method
    if @billing_service.requires_payment_method?(plan_type)
      flash[:warning] = "Please add a payment method before upgrading to #{plan_type.humanize}."
      redirect_to billing_path(show_payment_form: true)
      return
    end

    # Process the upgrade
    result = @billing_service.process_upgrade(plan_type)

    if result[:success]
      # Clear the intended plan from session
      session.delete(:intended_plan)
      flash[:success] = result[:message]
      redirect_to dashboard_path
    else
      flash[:alert] = result[:error]
      redirect_to billing_path
    end
  end

  def add_payment_method
    result = @billing_service.add_payment_method

    if result[:success]
      flash[:success] = result[:message]

      # If they were trying to upgrade, redirect to complete the upgrade
      if session[:intended_plan]
        redirect_to billing_create_checkout_session_path, params: { plan_type: session[:intended_plan] }
      else
        redirect_to billing_path
      end
    else
      flash[:alert] = result[:error]
      redirect_to billing_path
    end
  end

  def success
    # TODO: Handle successful Stripe payment
    flash[:success] = "Payment successful! Your subscription has been activated."
    redirect_to billing_path
  end

  def cancel
    # TODO: Handle cancelled Stripe payment
    flash[:notice] = "Payment was cancelled. You can try again anytime."
    redirect_to billing_path
  end

  private

  def initialize_billing_service
    @billing_service = BillingService.new(current_user)
  end
end
