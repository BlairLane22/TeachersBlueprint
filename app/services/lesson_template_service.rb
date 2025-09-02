class LessonTemplateService
  TEMPLATE_TYPES = {
    'standard' => 'Standard Lesson (60 minutes)',
    'quick' => 'Quick Lesson (30 minutes)',
    'extended' => 'Extended Lesson (90 minutes)',
    'project_based' => 'Project-Based Learning',
    'inquiry' => 'Inquiry-Based Learning',
    'flipped' => 'Flipped Classroom',
    'stem' => 'STEM Integration',
    'differentiated' => 'Differentiated Instruction Focus'
  }.freeze

  def self.available_templates
    TEMPLATE_TYPES
  end

  def initialize(template_type = 'standard')
    @template_type = template_type
  end

  def get_structure
    case @template_type
    when 'standard'
      standard_lesson_structure
    when 'quick'
      quick_lesson_structure
    when 'extended'
      extended_lesson_structure
    when 'project_based'
      project_based_structure
    when 'inquiry'
      inquiry_based_structure
    when 'flipped'
      flipped_classroom_structure
    when 'stem'
      stem_integration_structure
    when 'differentiated'
      differentiated_instruction_structure
    else
      standard_lesson_structure
    end
  end

  def get_time_allocations(duration)
    case @template_type
    when 'quick'
      {
        intro: (duration * 0.20).round,
        main: (duration * 0.60).round,
        wrap: (duration * 0.20).round
      }
    when 'extended'
      {
        intro: (duration * 0.10).round,
        guided: (duration * 0.25).round,
        independent: (duration * 0.40).round,
        collaboration: (duration * 0.15).round,
        wrap: (duration * 0.10).round
      }
    when 'project_based'
      {
        intro: (duration * 0.15).round,
        planning: (duration * 0.20).round,
        work_time: (duration * 0.50).round,
        sharing: (duration * 0.15).round
      }
    else
      {
        intro: (duration * 0.15).round,
        guided: (duration * 0.35).round,
        independent: (duration * 0.35).round,
        wrap: (duration * 0.15).round
      }
    end
  end

  private

  def standard_lesson_structure
    {
      phases: [
        {
          name: "Engagement Hook",
          description: "Capture student attention and activate prior knowledge",
          activities: [
            "Opening question or problem",
            "Brief review of previous learning",
            "Introduction of learning objectives"
          ]
        },
        {
          name: "Guided Practice",
          description: "Teacher-led instruction with student participation",
          activities: [
            "Direct instruction with examples",
            "Modeling and demonstration",
            "Guided practice with immediate feedback",
            "Check for understanding"
          ]
        },
        {
          name: "Independent Practice",
          description: "Students apply learning independently or in groups",
          activities: [
            "Individual or group work",
            "Problem-solving activities",
            "Creative applications",
            "Peer collaboration"
          ]
        },
        {
          name: "Wrap-up & Assessment",
          description: "Consolidate learning and assess understanding",
          activities: [
            "Summary of key concepts",
            "Exit ticket or quick assessment",
            "Preview of next lesson",
            "Assignment of homework"
          ]
        }
      ]
    }
  end

  def quick_lesson_structure
    {
      phases: [
        {
          name: "Quick Start",
          description: "Immediate engagement and objective setting",
          activities: [
            "Attention-grabbing opener",
            "Clear objective statement",
            "Connection to prior knowledge"
          ]
        },
        {
          name: "Focused Learning",
          description: "Concentrated instruction and practice",
          activities: [
            "Concise direct instruction",
            "One key activity or demonstration",
            "Immediate application",
            "Quick check for understanding"
          ]
        },
        {
          name: "Quick Wrap",
          description: "Rapid consolidation and next steps",
          activities: [
            "One-minute summary",
            "Exit ticket",
            "Preview or connection to next lesson"
          ]
        }
      ]
    }
  end

  def extended_lesson_structure
    {
      phases: [
        {
          name: "Extended Introduction",
          description: "Comprehensive setup and motivation",
          activities: [
            "Detailed context setting",
            "Multiple connection points",
            "Student goal setting"
          ]
        },
        {
          name: "Guided Exploration",
          description: "Teacher-supported discovery",
          activities: [
            "Scaffolded instruction",
            "Multiple examples and non-examples",
            "Student questioning and discussion"
          ]
        },
        {
          name: "Independent Application",
          description: "Extended practice and application",
          activities: [
            "Complex problem solving",
            "Multiple activity options",
            "Differentiated tasks"
          ]
        },
        {
          name: "Collaborative Synthesis",
          description: "Peer sharing and discussion",
          activities: [
            "Group presentations",
            "Peer feedback",
            "Collaborative problem solving"
          ]
        },
        {
          name: "Comprehensive Wrap-up",
          description: "Thorough consolidation and planning",
          activities: [
            "Detailed reflection",
            "Connection to broader learning",
            "Planning for application"
          ]
        }
      ]
    }
  end

  def project_based_structure
    {
      phases: [
        {
          name: "Project Introduction",
          description: "Present the driving question and project overview",
          activities: [
            "Introduce driving question",
            "Present project criteria and timeline",
            "Connect to real-world applications"
          ]
        },
        {
          name: "Planning Phase",
          description: "Students plan their approach and form groups",
          activities: [
            "Research and planning time",
            "Group formation and role assignment",
            "Resource identification"
          ]
        },
        {
          name: "Work Time",
          description: "Active project work with teacher facilitation",
          activities: [
            "Hands-on project work",
            "Teacher conferencing",
            "Peer collaboration and feedback"
          ]
        },
        {
          name: "Sharing & Reflection",
          description: "Present work and reflect on learning",
          activities: [
            "Project presentations",
            "Peer feedback and questions",
            "Reflection on process and learning"
          ]
        }
      ]
    }
  end

  def inquiry_based_structure
    {
      phases: [
        {
          name: "Question Formation",
          description: "Generate questions and hypotheses",
          activities: [
            "Present phenomenon or problem",
            "Student question generation",
            "Hypothesis formation"
          ]
        },
        {
          name: "Investigation",
          description: "Gather evidence and explore",
          activities: [
            "Research and experimentation",
            "Data collection",
            "Evidence gathering"
          ]
        },
        {
          name: "Analysis",
          description: "Analyze findings and draw conclusions",
          activities: [
            "Data analysis",
            "Pattern identification",
            "Conclusion drawing"
          ]
        },
        {
          name: "Communication",
          description: "Share findings and reflect",
          activities: [
            "Present findings",
            "Peer review and discussion",
            "Reflection on inquiry process"
          ]
        }
      ]
    }
  end

  def flipped_classroom_structure
    {
      phases: [
        {
          name: "Pre-Class Review",
          description: "Review pre-assigned content",
          activities: [
            "Quick review of video/reading content",
            "Address questions from homework",
            "Clarify misconceptions"
          ]
        },
        {
          name: "Active Application",
          description: "Apply concepts through activities",
          activities: [
            "Problem-solving activities",
            "Collaborative projects",
            "Hands-on experiments"
          ]
        },
        {
          name: "Peer Teaching",
          description: "Students teach and learn from each other",
          activities: [
            "Peer explanations",
            "Group problem solving",
            "Student-led discussions"
          ]
        },
        {
          name: "Synthesis & Next Steps",
          description: "Consolidate and prepare for next class",
          activities: [
            "Summary of applications",
            "Preview next content",
            "Assign pre-class materials"
          ]
        }
      ]
    }
  end

  def stem_integration_structure
    {
      phases: [
        {
          name: "STEM Challenge Introduction",
          description: "Present real-world STEM problem",
          activities: [
            "Present authentic problem",
            "Identify STEM connections",
            "Set design constraints"
          ]
        },
        {
          name: "Research & Design",
          description: "Research solutions and plan design",
          activities: [
            "Background research",
            "Design planning",
            "Material selection"
          ]
        },
        {
          name: "Build & Test",
          description: "Create and test solutions",
          activities: [
            "Prototype construction",
            "Testing and data collection",
            "Iteration and improvement"
          ]
        },
        {
          name: "Present & Reflect",
          description: "Share solutions and reflect on process",
          activities: [
            "Solution presentations",
            "Peer evaluation",
            "Process reflection"
          ]
        }
      ]
    }
  end

  def differentiated_instruction_structure
    {
      phases: [
        {
          name: "Universal Introduction",
          description: "Accessible introduction for all learners",
          activities: [
            "Multi-modal introduction",
            "Clear objective communication",
            "Multiple entry points"
          ]
        },
        {
          name: "Tiered Instruction",
          description: "Differentiated content delivery",
          activities: [
            "Multiple complexity levels",
            "Various learning modalities",
            "Choice in learning paths"
          ]
        },
        {
          name: "Flexible Grouping",
          description: "Strategic grouping for support and challenge",
          activities: [
            "Ability-based groups",
            "Interest-based groups",
            "Mixed-ability collaboration"
          ]
        },
        {
          name: "Multiple Assessments",
          description: "Various ways to demonstrate learning",
          activities: [
            "Choice in assessment format",
            "Multiple intelligence options",
            "Self-assessment opportunities"
          ]
        }
      ]
    }
  end
end
