class LessonPlansController < ApplicationController
  before_action :set_lesson_plan, only: [:show, :edit, :update, :destroy, :export_pdf, :export_docx, :duplicate]
  before_action :check_ownership, only: [:edit, :update, :destroy]
  before_action :check_can_duplicate, only: [:duplicate]
  before_action :check_can_create, only: [:new, :create, :duplicate]

  def index
    @lesson_plans = current_user.lesson_plans.includes(:subject, :grade_level, :ratings)

    # Apply filters
    @lesson_plans = @lesson_plans.where(subject_id: params[:subject_filter]) if params[:subject_filter].present?
    @lesson_plans = @lesson_plans.where(grade_level_id: params[:grade_filter]) if params[:grade_filter].present?
    @lesson_plans = @lesson_plans.where(template_type: params[:template_filter]) if params[:template_filter].present?

    # Apply sorting
    case params[:sort]
    when 'oldest'
      @lesson_plans = @lesson_plans.order(created_at: :asc)
    when 'title_asc'
      @lesson_plans = @lesson_plans.order(title: :asc)
    when 'title_desc'
      @lesson_plans = @lesson_plans.order(title: :desc)
    when 'subject_asc'
      @lesson_plans = @lesson_plans.joins(:subject).order('subjects.name ASC, lesson_plans.title ASC')
    when 'grade_asc'
      @lesson_plans = @lesson_plans.joins(:grade_level).order('grade_levels.name ASC, lesson_plans.title ASC')
    else
      @lesson_plans = @lesson_plans.order(created_at: :desc)
    end

    # Handle view types
    @view_type = params[:view] || 'list'

    case @view_type
    when 'subject_folders'
      # Group by subject for folder view
      @grouped_lessons = @lesson_plans.group_by(&:subject)
    when 'grade_folders'
      # Group by grade level for folder view
      @grouped_lessons = @lesson_plans.group_by(&:grade_level)
    else
      # Regular list view with pagination
      @lesson_plans = @lesson_plans.page(params[:page])
    end
  end

  def show
    # Allow viewing public lesson plans or owned lesson plans
    unless @lesson_plan.public? || @lesson_plan.user == current_user
      redirect_to lesson_plans_path, alert: 'Lesson plan not found.'
    end
  end

  def new
    @lesson_plan = current_user.lesson_plans.build
    @subjects = Subject.ordered
    @grade_levels = GradeLevel.ordered
    @curriculum_regions = CurriculumStandardsService.available_regions
    @lesson_templates = LessonTemplateService.available_templates
  end

  def create
    # Handle privacy settings based on subscription plan
    processed_params = lesson_plan_params
    unless current_user.can_create_private_lessons?
      # Free users can't create private lessons - force public
      processed_params = processed_params.merge(public: true)
    end

    if params[:generate_ai_lesson] == 'AI Generate'
      # Generate AI-powered lesson plan
      generator = LessonPlanGeneratorService.new(current_user, processed_params)
      @lesson_plan = generator.generate

      if @lesson_plan.save
        redirect_to edit_lesson_plan_path(@lesson_plan), notice: '🤖 AI lesson plan generated! Review and customize as needed.'
      else
        @subjects = Subject.ordered
        @grade_levels = GradeLevel.ordered
        @curriculum_regions = CurriculumStandardsService.available_regions
        @lesson_templates = LessonTemplateService.available_templates
        render :new
      end
    else
      # Create blank lesson plan
      @lesson_plan = current_user.lesson_plans.build(processed_params)

      if @lesson_plan.save
        redirect_to edit_lesson_plan_path(@lesson_plan), notice: '📝 Lesson plan created! Start adding your content.'
      else
        @subjects = Subject.ordered
        @grade_levels = GradeLevel.ordered
        @curriculum_regions = CurriculumStandardsService.available_regions
        @lesson_templates = LessonTemplateService.available_templates
        render :new
      end
    end
  end

  def edit
    @subjects = Subject.ordered
    @grade_levels = GradeLevel.ordered
  end

  def update
    if @lesson_plan.update(lesson_plan_params)
      redirect_to @lesson_plan, notice: 'Lesson plan was successfully updated.'
    else
      @subjects = Subject.ordered
      @grade_levels = GradeLevel.ordered
      render :edit
    end
  end

  def destroy
    @lesson_plan.destroy
    redirect_to lesson_plans_path, notice: 'Lesson plan was successfully deleted.'
  end

  def library
    @lesson_plans = LessonPlan.published.includes(:subject, :grade_level, :user, :ratings)

    # Filter by subject and grade level if provided
    @lesson_plans = @lesson_plans.by_subject(params[:subject_id]) if params[:subject_id].present?
    @lesson_plans = @lesson_plans.by_grade_level(params[:grade_level_id]) if params[:grade_level_id].present?

    # Apply sorting
    case params[:sort]
    when 'rating'
      @lesson_plans = @lesson_plans.left_joins(:ratings)
                                   .group('lesson_plans.id')
                                   .order(Arel.sql('AVG(ratings.score) DESC NULLS LAST, lesson_plans.created_at DESC'))
    when 'popular'
      @lesson_plans = @lesson_plans.left_joins(:ratings)
                                   .group('lesson_plans.id')
                                   .order(Arel.sql('COUNT(ratings.id) DESC, lesson_plans.created_at DESC'))
    when 'title'
      @lesson_plans = @lesson_plans.order(title: :asc)
    else
      @lesson_plans = @lesson_plans.order(created_at: :desc)
    end

    @lesson_plans = @lesson_plans.page(params[:page])
    @subjects = Subject.ordered
    @grade_levels = GradeLevel.ordered
  end

  def search
    @query = params[:q]
    @lesson_plans = LessonPlan.published.includes(:subject, :grade_level, :user)

    if @query.present?
      @lesson_plans = @lesson_plans.where(
        "title ILIKE ? OR topic ILIKE ? OR objectives ILIKE ?",
        "%#{@query}%", "%#{@query}%", "%#{@query}%"
      )
    end

    @lesson_plans = @lesson_plans.order(created_at: :desc).page(params[:page])
    render :library
  end

  def export_pdf
    begin
      pdf_service = PdfExportService.new(@lesson_plan)
      pdf_content = pdf_service.generate.render

      filename = "#{@lesson_plan.title.parameterize}-#{Date.current.strftime('%Y%m%d')}.pdf"

      send_data pdf_content,
                filename: filename,
                type: 'application/pdf',
                disposition: 'attachment'
    rescue => e
      Rails.logger.error "PDF Export Error: #{e.message}"
      redirect_to @lesson_plan, alert: 'Error generating PDF. Please try again.'
    end
  end

  def export_docx
    begin
      docx_service = DocxExportService.new(@lesson_plan)
      doc = docx_service.generate

      filename = "#{@lesson_plan.title.parameterize}-#{Date.current.strftime('%Y%m%d')}.docx"

      # Create temporary file
      temp_file = Tempfile.new([filename, '.docx'])
      doc.save(temp_file.path)

      send_file temp_file.path,
                filename: filename,
                type: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
                disposition: 'attachment'

      temp_file.close
      temp_file.unlink
    rescue => e
      Rails.logger.error "DOCX Export Error: #{e.message}"
      redirect_to @lesson_plan, alert: 'Error generating DOCX. Please try again.'
    end
  end

  def export_google_docs
    google_service = GoogleClassroomService.new(current_user, @lesson_plan)
    redirect_to google_service.send(:generate_google_docs_url), allow_other_host: true
  end

  def duplicate
    # Handle both GET and POST requests for duplication
    new_lesson_plan = @lesson_plan.dup
    new_lesson_plan.title = "Copy of #{@lesson_plan.title}"
    new_lesson_plan.public = false
    new_lesson_plan.user = current_user

    if new_lesson_plan.save
      redirect_to new_lesson_plan, notice: 'Lesson plan was successfully duplicated.'
    else
      redirect_to @lesson_plan, alert: 'Failed to duplicate lesson plan.'
    end
  end

  def generate_ai_lesson
    # AJAX endpoint for generating AI lesson content
    generator = LessonPlanGeneratorService.new(current_user, params)
    @generated_content = {
      objectives: generator.send(:generate_objectives),
      materials: generator.send(:generate_materials),
      activities: generator.send(:generate_activities),
      assessment: generator.send(:generate_assessment),
      differentiation: generator.send(:generate_differentiation),
      notes: generator.send(:generate_teacher_notes)
    }

    respond_to do |format|
      format.json { render json: @generated_content }
    end
  end

  private

  def set_lesson_plan
    @lesson_plan = LessonPlan.find(params[:id])
  end

  def check_ownership
    unless @lesson_plan.user == current_user
      redirect_to lesson_plans_path, alert: 'You can only edit your own lesson plans.'
    end
  end

  def check_can_create
    unless current_user.can_create_lesson_plans?
      redirect_to lesson_plans_path, alert: 'You have reached your monthly limit. Please upgrade to create more lesson plans.'
    end
  end

  def check_can_duplicate
    # Allow duplicating public lessons or owned lessons
    unless @lesson_plan.public? || @lesson_plan.user == current_user
      redirect_to lesson_plans_path, alert: 'You can only duplicate public lessons or your own lessons.'
    end
  end

  def lesson_plan_params
    params.require(:lesson_plan).permit(:title, :topic, :duration, :objectives, :materials,
                                       :activities, :assessment, :differentiation, :notes,
                                       :subject_id, :grade_level_id, :public, :template_type,
                                       :curriculum_region, :learning_objectives, :class_size,
                                       :available_resources, :advanced_objectives)
  end
end
