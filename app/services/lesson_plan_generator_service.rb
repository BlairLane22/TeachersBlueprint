class LessonPlanGeneratorService
  attr_reader :user, :params, :curriculum_standards

  def initialize(user, params)
    @user = user
    @params = params
    @curriculum_standards = CurriculumStandardsService.new(user.region)
  end

  def generate
    # Build the lesson plan structure
    lesson_plan = build_base_lesson_plan
    
    # Generate AI-powered content
    lesson_plan.objectives = generate_objectives
    lesson_plan.materials = generate_materials
    lesson_plan.activities = generate_activities
    lesson_plan.assessment = generate_assessment
    lesson_plan.differentiation = generate_differentiation
    lesson_plan.notes = generate_teacher_notes
    
    lesson_plan
  end

  private

  def build_base_lesson_plan
    user.lesson_plans.build(
      title: generate_title,
      topic: params[:topic],
      duration: (params[:duration] || 60).to_i,
      subject: Subject.find(params[:subject_id]),
      grade_level: GradeLevel.find(params[:grade_level_id]),
      public: params[:public] == 'true' || params[:public] == true
    )
  end

  def generate_title
    subject_name = Subject.find(params[:subject_id]).name
    grade_name = GradeLevel.find(params[:grade_level_id]).name
    "#{subject_name} - #{params[:topic]} (#{grade_name})"
  end

  def generate_objectives
    # Get curriculum-aligned objectives
    standards = curriculum_standards.get_standards_for(
      subject_id: params[:subject_id],
      grade_level_id: params[:grade_level_id],
      topic: params[:topic]
    )
    
    objectives = []
    
    # Add curriculum standards
    if standards.any?
      objectives << "**Curriculum Standards:**"
      standards.each { |standard| objectives << "• #{standard}" }
      objectives << ""
    end
    
    # Generate learning objectives using Bloom's taxonomy
    bloom_verbs = get_bloom_verbs_for_level
    topic = params[:topic]
    
    objectives << "**Learning Objectives:**"
    objectives << "Students will be able to:"
    objectives << "• #{bloom_verbs[:remember]} key concepts about #{topic.downcase}"
    objectives << "• #{bloom_verbs[:understand]} the relationship between #{topic.downcase} and real-world applications"
    objectives << "• #{bloom_verbs[:apply]} their knowledge of #{topic.downcase} to solve problems"
    
    if params[:advanced_objectives]
      objectives << "• #{bloom_verbs[:analyze]} different aspects of #{topic.downcase}"
      objectives << "• #{bloom_verbs[:evaluate]} the effectiveness of different approaches to #{topic.downcase}"
    end
    
    objectives.join("\n")
  end

  def generate_materials
    materials = []
    subject_name = Subject.find(params[:subject_id]).name.downcase
    
    # Basic materials
    materials << "**Required Materials:**"
    materials << "• Whiteboard/Smartboard"
    materials << "• Student notebooks/worksheets"
    materials << "• Writing materials (pens, pencils, markers)"
    
    # Subject-specific materials
    case subject_name
    when "mathematics"
      materials << "• Calculator (if appropriate for grade level)"
      materials << "• Manipulatives or visual aids"
      materials << "• Graph paper (if needed)"
    when "science"
      materials << "• Lab materials (see experiment details)"
      materials << "• Safety equipment"
      materials << "• Observation charts"
    when "english language arts"
      materials << "• Reading materials/texts"
      materials << "• Vocabulary cards"
      materials << "• Graphic organizers"
    when "social studies"
      materials << "• Maps, charts, or historical documents"
      materials << "• Timeline templates"
      materials << "• Research materials"
    end
    
    # Technology integration
    materials << ""
    materials << "**Optional Technology:**"
    materials << "• Tablets/laptops for research"
    materials << "• Educational apps or websites"
    materials << "• Interactive presentation tools"
    
    materials.join("\n")
  end

  def generate_activities
    activities = []
    duration = (params[:duration] || 60).to_i
    topic = params[:topic]

    # Calculate time allocations
    intro_time = (duration * 0.15).round
    guided_time = (duration * 0.35).round
    independent_time = (duration * 0.35).round
    wrap_time = (duration * 0.15).round
    
    activities << "**Lesson Structure (#{duration} minutes total):**"
    activities << ""
    
    # 1. Engagement Hook / Introduction
    activities << "**1. Engagement Hook (#{intro_time} minutes)**"
    activities << generate_engagement_hook(topic)
    activities << ""
    
    # 2. Guided Practice
    activities << "**2. Guided Practice (#{guided_time} minutes)**"
    activities << generate_guided_practice(topic)
    activities << ""
    
    # 3. Independent/Group Work
    activities << "**3. Independent/Group Work (#{independent_time} minutes)**"
    activities << generate_independent_work(topic)
    activities << ""
    
    # 4. Wrap-up & Reflection
    activities << "**4. Wrap-up & Reflection (#{wrap_time} minutes)**"
    activities << generate_wrap_up(topic)
    
    activities.join("\n")
  end

  def generate_engagement_hook(topic)
    hooks = [
      "Start with a thought-provoking question: 'What would happen if #{topic.downcase} didn't exist?'",
      "Show a short video or image related to #{topic} and ask students to make predictions",
      "Begin with a real-world scenario where #{topic} plays a crucial role",
      "Use a 'Think-Pair-Share' activity about students' prior knowledge of #{topic}",
      "Present a surprising fact or statistic about #{topic}"
    ]
    
    selected_hook = hooks.sample
    
    hook_content = []
    hook_content << selected_hook
    hook_content << "• Allow students to share their thoughts and build curiosity"
    hook_content << "• Connect to previous learning or real-world experiences"
    hook_content << "• Introduce the lesson objectives clearly"
    
    hook_content.join("\n")
  end

  def generate_guided_practice(topic)
    practice = []
    practice << "Teacher-led instruction with active student participation:"
    practice << "• Introduce key concepts of #{topic} using visual aids"
    practice << "• Demonstrate examples step-by-step"
    practice << "• Ask frequent check-for-understanding questions"
    practice << "• Use the 'I do, We do' approach before independent work"
    practice << "• Encourage student questions and clarifications"
    practice << "• Provide multiple examples to reinforce learning"
    
    practice.join("\n")
  end

  def generate_independent_work(topic)
    work = []
    work << "Students apply their learning independently or in small groups:"
    work << "• Provide differentiated activities based on student needs"
    work << "• Include both individual and collaborative options"
    work << "• Offer choice in how students demonstrate their understanding"
    work << "• Circulate to provide individual support and feedback"
    work << "• Use this time for formative assessment"
    
    # Add specific activity suggestions
    work << ""
    work << "**Activity Options:**"
    work << "• Problem-solving tasks related to #{topic}"
    work << "• Creative projects or presentations"
    work << "• Peer teaching or discussion groups"
    work << "• Digital tools or interactive exercises"
    
    work.join("\n")
  end

  def generate_wrap_up(topic)
    wrap = []
    wrap << "Consolidate learning and prepare for next steps:"
    wrap << "• Review key concepts learned about #{topic}"
    wrap << "• Have students share one thing they learned and one question they still have"
    wrap << "• Connect to upcoming lessons or real-world applications"
    wrap << "• Assign any homework or extension activities"
    wrap << "• Preview what's coming next in the unit"
    
    wrap.join("\n")
  end

  def generate_assessment
    assessment = []
    topic = params[:topic]
    
    assessment << "**Formative Assessment (During Lesson):**"
    assessment << "• Exit ticket: 'Explain one key concept about #{topic} in your own words'"
    assessment << "• Thumbs up/down check for understanding"
    assessment << "• Quick pair-share discussions"
    assessment << "• Observation of student work and participation"
    assessment << ""
    
    assessment << "**Summative Assessment Options:**"
    assessment << "• Quiz on #{topic} concepts (next class)"
    assessment << "• Project demonstrating understanding of #{topic}"
    assessment << "• Presentation to the class"
    assessment << "• Written reflection on learning"
    assessment << ""
    
    assessment << "**Assessment Criteria:**"
    assessment << "• Understanding of key concepts"
    assessment << "• Ability to apply knowledge"
    assessment << "• Quality of explanations and reasoning"
    assessment << "• Participation and engagement"
    
    assessment.join("\n")
  end

  def generate_differentiation
    diff = []
    
    diff << "**For Struggling Learners:**"
    diff << "• Provide visual aids and graphic organizers"
    diff << "• Offer additional scaffolding and support"
    diff << "• Use peer partnerships for support"
    diff << "• Break tasks into smaller, manageable steps"
    diff << "• Provide extra time as needed"
    diff << ""
    
    diff << "**For English Language Learners (ESL):**"
    diff << "• Pre-teach key vocabulary with visual supports"
    diff << "• Provide sentence starters and templates"
    diff << "• Use gestures, images, and real objects"
    diff << "• Allow use of native language for initial understanding"
    diff << "• Pair with bilingual peers when possible"
    diff << ""
    
    diff << "**For Advanced Learners:**"
    diff << "• Provide extension activities and challenges"
    diff << "• Encourage deeper research and exploration"
    diff << "• Offer leadership roles in group work"
    diff << "• Connect to higher-order thinking skills"
    diff << "• Provide opportunities for creative expression"
    diff << ""
    
    diff << "**For Special Needs:**"
    diff << "• Follow individual accommodation plans (IEPs)"
    diff << "• Provide alternative formats for materials"
    diff << "• Adjust expectations based on individual goals"
    diff << "• Use assistive technology as appropriate"
    diff << "• Collaborate with support staff"
    
    diff.join("\n")
  end

  def generate_teacher_notes
    notes = []
    topic = params[:topic]
    
    notes << "**Preparation Notes:**"
    notes << "• Review key concepts before teaching"
    notes << "• Prepare all materials in advance"
    notes << "• Set up technology and test equipment"
    notes << "• Review student IEPs and accommodation needs"
    notes << ""
    
    notes << "**Teaching Tips:**"
    notes << "• Use wait time after asking questions"
    notes << "• Encourage all students to participate"
    notes << "• Be flexible with timing based on student needs"
    notes << "• Have backup activities ready"
    notes << ""
    
    notes << "**Cross-Curricular Connections:**"
    notes << generate_cross_curricular_connections(topic)
    notes << ""
    
    notes << "**For Substitute Teachers:**"
    notes << "• All materials are prepared and labeled"
    notes << "• Key concepts are highlighted in the objectives"
    notes << "• Student helpers are identified for technology/materials"
    notes << "• Emergency contact information is available"
    
    notes.join("\n")
  end

  def generate_cross_curricular_connections(topic)
    connections = []
    subject_name = Subject.find(params[:subject_id]).name.downcase
    
    case subject_name
    when "mathematics"
      connections << "• Science: Use #{topic} in data analysis or measurement"
      connections << "• Art: Create geometric patterns or visual representations"
      connections << "• Social Studies: Apply #{topic} to historical data or geography"
    when "science"
      connections << "• Mathematics: Use calculations and data analysis"
      connections << "• English: Write scientific reports or explanations"
      connections << "• Art: Create scientific illustrations or models"
    when "english language arts"
      connections << "• Social Studies: Read historical texts or current events"
      connections << "• Science: Read scientific articles or write lab reports"
      connections << "• Art: Create visual representations of stories or poems"
    when "social studies"
      connections << "• English: Read primary sources or write historical narratives"
      connections << "• Mathematics: Analyze historical data or create timelines"
      connections << "• Art: Study art from different time periods or cultures"
    end
    
    connections.join("\n")
  end

  def get_bloom_verbs_for_level
    grade_level = GradeLevel.find(params[:grade_level_id]).level
    
    if grade_level <= 2
      {
        remember: "Identify and recall",
        understand: "Describe and explain",
        apply: "Use and demonstrate"
      }
    elsif grade_level <= 5
      {
        remember: "List and define",
        understand: "Summarize and interpret",
        apply: "Solve and implement",
        analyze: "Compare and examine"
      }
    else
      {
        remember: "Recognize and recall",
        understand: "Explain and interpret",
        apply: "Execute and implement",
        analyze: "Differentiate and organize",
        evaluate: "Critique and judge"
      }
    end
  end
end
