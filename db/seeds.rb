# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Create Subjects
subjects = [
  { name: "Mathematics", description: "Mathematical concepts, problem-solving, and numerical literacy" },
  { name: "Science", description: "Scientific inquiry, experiments, and understanding of natural phenomena" },
  { name: "English Language Arts", description: "Reading, writing, speaking, and listening skills" },
  { name: "Social Studies", description: "History, geography, civics, and cultural understanding" },
  { name: "Art", description: "Creative expression through visual arts, music, and performance" },
  { name: "Physical Education", description: "Physical fitness, sports, and healthy lifestyle habits" },
  { name: "Technology", description: "Digital literacy, computer skills, and technology integration" }
]

subjects.each do |subject_attrs|
  Subject.find_or_create_by!(name: subject_attrs[:name]) do |subject|
    subject.description = subject_attrs[:description]
  end
end

# Create Grade Levels
grade_levels = [
  { name: "Kindergarten", level: 0, description: "Early childhood education and foundational skills" },
  { name: "Grade 1", level: 1, description: "Beginning elementary education" },
  { name: "Grade 2", level: 2, description: "Developing basic academic skills" },
  { name: "Grade 3", level: 3, description: "Building foundational knowledge" },
  { name: "Grade 4", level: 4, description: "Intermediate elementary skills" },
  { name: "Grade 5", level: 5, description: "Advanced elementary education" },
  { name: "Grade 6", level: 6, description: "Middle school preparation" },
  { name: "Grade 7", level: 7, description: "Early middle school" },
  { name: "Grade 8", level: 8, description: "Advanced middle school" },
  { name: "Grade 9", level: 9, description: "High school freshman year" },
  { name: "Grade 10", level: 10, description: "High school sophomore year" },
  { name: "Grade 11", level: 11, description: "High school junior year" },
  { name: "Grade 12", level: 12, description: "High school senior year" }
]

grade_levels.each do |grade_attrs|
  GradeLevel.find_or_create_by!(level: grade_attrs[:level]) do |grade|
    grade.name = grade_attrs[:name]
    grade.description = grade_attrs[:description]
  end
end

puts "Created #{Subject.count} subjects and #{GradeLevel.count} grade levels"

# Create Curriculum Standards
puts "Creating curriculum standards..."

math_subject = Subject.find_by(name: "Mathematics")
science_subject = Subject.find_by(name: "Science")
ela_subject = Subject.find_by(name: "English Language Arts")
social_studies_subject = Subject.find_by(name: "Social Studies")

# Sample Math Standards for different grades
math_standards = [
  # Grade 3 Math
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 3),
    code: "3.OA.1", name: "Multiplication and Division",
    description: "Interpret products of whole numbers" },
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 3),
    code: "3.NBT.1", name: "Place Value",
    description: "Use place value understanding to round whole numbers" },
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 3),
    code: "3.MD.1", name: "Time and Measurement",
    description: "Tell and write time to the nearest minute" },

  # Grade 5 Math
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 5),
    code: "5.NBT.1", name: "Decimal Place Value",
    description: "Recognize that in a multi-digit number, a digit in one place represents 10 times as much" },
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 5),
    code: "5.NF.1", name: "Fractions",
    description: "Add and subtract fractions with unlike denominators" },

  # Grade 9 Math
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 9),
    code: "A-REI.1", name: "Linear Equations",
    description: "Explain each step in solving a simple equation" },
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 9),
    code: "G-CO.1", name: "Geometric Constructions",
    description: "Know precise definitions of angle, circle, perpendicular lines" }
]

# Sample Science Standards
science_standards = [
  # Grade 3 Science
  { subject: science_subject, grade_level: GradeLevel.find_by(level: 3),
    code: "3-LS1-1", name: "Life Cycles",
    description: "Develop models to describe that organisms have unique and diverse life cycles" },
  { subject: science_subject, grade_level: GradeLevel.find_by(level: 3),
    code: "3-PS2-1", name: "Forces and Motion",
    description: "Plan and conduct an investigation to provide evidence of the effects of balanced and unbalanced forces" },

  # Grade 5 Science
  { subject: science_subject, grade_level: GradeLevel.find_by(level: 5),
    code: "5-ESS1-1", name: "Solar System",
    description: "Develop a model of Earth's place in the solar system" },
  { subject: science_subject, grade_level: GradeLevel.find_by(level: 5),
    code: "5-PS1-1", name: "Matter Properties",
    description: "Develop a model to describe that matter is made of particles too small to be seen" },

  # Grade 9 Science
  { subject: science_subject, grade_level: GradeLevel.find_by(level: 9),
    code: "HS-PS1-1", name: "Atomic Structure",
    description: "Use the periodic table as a model to predict properties of elements" },
  { subject: science_subject, grade_level: GradeLevel.find_by(level: 9),
    code: "HS-LS1-1", name: "Cell Biology",
    description: "Construct an explanation based on evidence for how the structure of DNA determines the structure of proteins" }
]

# Sample ELA Standards
ela_standards = [
  # Grade 3 ELA
  { subject: ela_subject, grade_level: GradeLevel.find_by(level: 3),
    code: "3.RL.1", name: "Reading Literature",
    description: "Ask and answer questions to demonstrate understanding of a text" },
  { subject: ela_subject, grade_level: GradeLevel.find_by(level: 3),
    code: "3.W.1", name: "Writing Opinion",
    description: "Write opinion pieces on topics or texts, supporting a point of view with reasons" },

  # Grade 5 ELA
  { subject: ela_subject, grade_level: GradeLevel.find_by(level: 5),
    code: "5.RL.2", name: "Theme Analysis",
    description: "Determine a theme of a story, drama, or poem from details in the text" },
  { subject: ela_subject, grade_level: GradeLevel.find_by(level: 5),
    code: "5.W.2", name: "Informative Writing",
    description: "Write informative/explanatory texts to examine a topic and convey ideas clearly" },

  # Grade 9 ELA
  { subject: ela_subject, grade_level: GradeLevel.find_by(level: 9),
    code: "9-10.RL.1", name: "Literary Analysis",
    description: "Cite strong and thorough textual evidence to support analysis of what the text says explicitly" },
  { subject: ela_subject, grade_level: GradeLevel.find_by(level: 9),
    code: "9-10.W.1", name: "Argumentative Writing",
    description: "Write arguments to support claims in an analysis of substantive topics or texts" }
]

all_standards = math_standards + science_standards + ela_standards

all_standards.each do |standard_attrs|
  CurriculumStandard.find_or_create_by!(
    code: standard_attrs[:code],
    subject: standard_attrs[:subject],
    grade_level: standard_attrs[:grade_level]
  ) do |standard|
    standard.name = standard_attrs[:name]
    standard.description = standard_attrs[:description]
  end
end

puts "Created #{CurriculumStandard.count} curriculum standards"

# Create Demo Users
demo_users = [
  {
    email: "sarah.johnson@demo.com",
    password: "password123",
    first_name: "Sarah",
    last_name: "Johnson",
    role: "teacher",
    bio: "Passionate elementary teacher with 8 years of experience. I love creating engaging, hands-on learning experiences that make complex concepts accessible to young learners.",
    teaching_subjects: "Mathematics, Science",
    years_experience: 8,
    school: "Riverside Elementary",
    region: "California"
  },
  {
    email: "michael.chen@demo.com",
    password: "password123",
    first_name: "Michael",
    last_name: "Chen",
    role: "teacher",
    bio: "High school science teacher focused on making STEM subjects exciting and relevant. I integrate technology and real-world applications into every lesson.",
    teaching_subjects: "Science, Technology",
    years_experience: 12,
    school: "Lincoln High School",
    region: "New York"
  },
  {
    email: "pro.teacher@demo.com",
    password: "password123",
    first_name: "Alex",
    last_name: "Thompson",
    role: "teacher",
    bio: "Pro subscriber with unlimited access to all features. I create comprehensive lesson plans and share them with the community.",
    teaching_subjects: "Mathematics, Science, Technology",
    years_experience: 15,
    school: "Innovation Academy",
    region: "Texas",
    pro_user: true
  }
]

demo_users.each do |user_attrs|
  user = User.find_or_create_by!(email: user_attrs[:email]) do |u|
    u.password = user_attrs[:password]
    u.first_name = user_attrs[:first_name]
    u.last_name = user_attrs[:last_name]
    u.role = user_attrs[:role]
    u.bio = user_attrs[:bio]
    u.teaching_subjects = user_attrs[:teaching_subjects]
    u.years_experience = user_attrs[:years_experience]
    u.school = user_attrs[:school]
    u.region = user_attrs[:region]
    u.last_active_at = rand(1..24).hours.ago
  end

  # Create pro subscription if specified
  if user_attrs[:pro_user] && user.subscriptions.empty?
    user.subscriptions.create!(
      plan_type: 'pro',
      status: 'active',
      starts_at: 1.month.ago,
      ends_at: 11.months.from_now
    )
  end

  # Create sample lesson plans for each user
  math_subject = Subject.find_by(name: "Mathematics")
  science_subject = Subject.find_by(name: "Science")
  grade_3 = GradeLevel.find_by(level: 3)
  grade_5 = GradeLevel.find_by(level: 5)
  grade_9 = GradeLevel.find_by(level: 9)

  if user.first_name == "Sarah"
    # Elementary teacher lessons
    lessons = [
      {
        title: "Introduction to Fractions",
        topic: "Understanding Parts of a Whole",
        duration: 45,
        objectives: "Students will understand what fractions represent and identify fractions in everyday objects.",
        materials: "Fraction circles, pizza cutouts, worksheets, whiteboard",
        activities: "1. Pizza party introduction (10 min)\n2. Hands-on fraction exploration (20 min)\n3. Fraction identification game (15 min)",
        assessment: "Exit ticket with fraction identification, observation during activities",
        subject: math_subject,
        grade_level: grade_3,
        public: true,
        template_type: "standard"
      },
      {
        title: "Plant Life Cycles",
        topic: "How Plants Grow and Change",
        duration: 60,
        objectives: "Students will identify the stages of a plant life cycle and explain the process of growth.",
        materials: "Seeds, soil, pots, magnifying glasses, life cycle diagrams",
        activities: "1. Seed observation (15 min)\n2. Planting activity (25 min)\n3. Life cycle sequencing (20 min)",
        assessment: "Life cycle diagram completion, plant growth journal",
        subject: science_subject,
        grade_level: grade_3,
        public: true,
        template_type: "project_based"
      }
    ]
  else
    # High school teacher lessons
    lessons = [
      {
        title: "Chemical Reactions and Energy",
        topic: "Exothermic and Endothermic Reactions",
        duration: 90,
        objectives: "Students will distinguish between exothermic and endothermic reactions and measure energy changes.",
        materials: "Thermometers, various chemicals, calorimeters, safety equipment",
        activities: "1. Demo: Hand warmers and cold packs (20 min)\n2. Lab: Measuring temperature changes (50 min)\n3. Data analysis and conclusions (20 min)",
        assessment: "Lab report, temperature data analysis, quiz on energy changes",
        subject: science_subject,
        grade_level: grade_9,
        public: true,
        template_type: "extended"
      }
    ]
  end

  lessons.each do |lesson_attrs|
    lesson = user.lesson_plans.find_or_create_by!(title: lesson_attrs[:title]) do |l|
      lesson_attrs.each { |key, value| l.send("#{key}=", value) }
      l.created_at = rand(1..30).days.ago
    end

    # Add some ratings to lessons
    if rand < 0.7 # 70% chance of having ratings
      (1..rand(1..5)).each do
        Rating.find_or_create_by!(
          lesson_plan: lesson,
          user: demo_users.map { |u| User.find_by(email: u[:email]) }.compact.sample
        ) do |rating|
          rating.score = rand(3..5)
          rating.comment = ["Great lesson!", "Very helpful", "Clear instructions", "Engaging activities"].sample
        end
      end
    end
  end

  # Create welcome notifications for demo users
  Notification.find_or_create_by!(
    user: user,
    title: "Welcome to Lesson Blueprint!",
    notification_type: "welcome"
  ) do |notification|
    notification.message = "Get started by creating your first AI-powered lesson plan. Click 'Create Lesson Plan' to begin."
    notification.icon = "fas fa-star"
    notification.color = "success"
    notification.created_at = user.created_at + 5.minutes
  end

  # Add some activity notifications
  if user.lesson_plans.any?
    Notification.find_or_create_by!(
      user: user,
      title: "Lesson Plan Rated",
      notification_type: "lesson_rated"
    ) do |notification|
      notification.message = "Your lesson plan '#{user.lesson_plans.first.title}' received a 5-star rating!"
      notification.icon = "fas fa-star"
      notification.color = "warning"
      notification.notifiable = user.lesson_plans.first
      notification.created_at = rand(1..7).days.ago
    end
  end
end

# Create a comprehensive example lesson plan
sarah = User.find_by(email: "sarah.johnson@demo.com")
math_subject = Subject.find_by(name: "Mathematics")
grade_4 = GradeLevel.find_by(name: "Grade 4")

if sarah && math_subject && grade_4
  comprehensive_lesson = LessonPlan.find_or_create_by!(
    user: sarah,
    title: "Introduction to Fractions - Understanding Parts of a Whole",
    topic: "Fractions",
    subject: math_subject,
    grade_level: grade_4
  ) do |lesson|
    lesson.duration = 60
    lesson.public = true

    lesson.objectives = <<~OBJECTIVES
      **Curriculum Standards:**
      • CCSS.MATH.CONTENT.4.NF.A.1: Explain why a fraction a/b is equivalent to a fraction (n×a)/(n×b)
      • CCSS.MATH.CONTENT.4.NF.A.2: Compare two fractions with different numerators and denominators

      **Learning Objectives:**
      Students will be able to:
      • Identify and name fractions using proper mathematical vocabulary
      • Understand that fractions represent equal parts of a whole
      • Recognize fractions in real-world contexts (pizza slices, chocolate bars, etc.)
      • Compare simple fractions using visual models
      • Create their own fraction representations using manipulatives
    OBJECTIVES

    lesson.materials = <<~MATERIALS
      **Required Materials:**
      • Fraction circles (physical or digital)
      • Pizza fraction manipulatives
      • Chocolate bar fraction strips
      • Chart paper and markers
      • Student fraction worksheets
      • Colored pencils or crayons

      **Technology Integration:**
      • Interactive whiteboard or projector
      • Fraction apps or online manipulatives
      • Document camera for sharing student work

      **Differentiation Materials:**
      • Simplified fraction cards for struggling learners
      • Advanced fraction challenge cards
      • Visual fraction reference charts
    MATERIALS

    lesson.activities = <<~ACTIVITIES
      **Lesson Structure (60 minutes total):**

      **1. Engagement Hook (10 minutes)**
      Start with the "Pizza Party Problem":
      • Show students a picture of 4 friends who want to share 2 pizzas equally
      • Ask: "How can we make sure everyone gets the same amount?"
      • Let students discuss and share ideas
      • Introduce the concept that we need to divide things into equal parts

      **2. Direct Instruction (15 minutes)**
      Introduce fraction vocabulary and concepts:
      • Define "fraction" as equal parts of a whole
      • Explain numerator (top number) = parts we have
      • Explain denominator (bottom number) = total equal parts
      • Use pizza slices to demonstrate 1/4, 2/4, 3/4, 4/4
      • Show that 4/4 = 1 whole
      • Practice reading fractions aloud together

      **3. Guided Practice (20 minutes)**
      Hands-on exploration with manipulatives:
      • Students work in pairs with fraction circles
      • Challenge: "Show me 1/2 using your circles"
      • Progress through 1/3, 1/4, 2/3, 3/4
      • Have students explain their thinking to partners
      • Use chocolate bar strips to reinforce concepts
      • Teacher circulates, asking probing questions

      **4. Independent Practice (10 minutes)**
      Individual fraction identification activity:
      • Students complete "Fraction Detective" worksheet
      • Identify fractions shown in various visual models
      • Draw their own fraction representations
      • Color in specified fractions on shape templates

      **5. Wrap-up and Assessment (5 minutes)**
      Exit ticket and reflection:
      • "Draw a picture showing 3/4 and explain what it means"
      • Quick thumbs up/down: "I understand what fractions represent"
      • Preview tomorrow's lesson on equivalent fractions
    ACTIVITIES

    lesson.assessment = <<~ASSESSMENT
      **Formative Assessment (During Lesson):**
      • Observation checklist during guided practice
      • Listen for correct use of fraction vocabulary
      • Check student explanations during pair work
      • Quick "show me" gestures with fraction circles
      • Exit ticket drawing and explanation

      **Summative Assessment Options:**
      • Fraction identification quiz (next class)
      • Create a "Fraction Book" with real-world examples
      • Fraction art project showing understanding
      • Peer teaching activity where students explain fractions

      **Assessment Criteria:**
      • Correctly identifies numerator and denominator
      • Understands fractions represent equal parts
      • Can create visual fraction models
      • Uses fraction vocabulary appropriately
      • Makes connections to real-world examples

      **Success Indicators:**
      • 80% of students can identify simple fractions
      • Students can explain what 1/2 means in their own words
      • Visual models show equal parts consistently
    ASSESSMENT

    lesson.differentiation = <<~DIFFERENTIATION
      **For Struggling Learners:**
      • Start with halves only, then progress to fourths
      • Use larger, more concrete manipulatives
      • Provide fraction reference chart at desk
      • Pair with supportive peer partner
      • Focus on 1/2, 1/4, 3/4 only
      • Use real food examples (actual pizza, cookies)

      **For Advanced Learners:**
      • Introduce improper fractions (5/4, 7/3)
      • Challenge to find equivalent fractions
      • Create word problems involving fractions
      • Explore fractions greater than 1
      • Research how fractions are used in cooking
      • Become "fraction helpers" for struggling peers

      **For English Language Learners:**
      • Provide fraction vocabulary cards with pictures
      • Use visual models extensively
      • Allow native language discussion with peers
      • Focus on mathematical symbols over words initially
      • Provide translated fraction terms if available

      **Multiple Learning Styles:**
      • Visual: Fraction circles, charts, drawings
      • Kinesthetic: Hands-on manipulatives, movement
      • Auditory: Fraction songs, verbal explanations
      • Social: Pair work, group discussions
    DIFFERENTIATION

    lesson.notes = <<~NOTES
      **Teacher Preparation Notes:**
      • Pre-cut fraction circles if not using commercial set
      • Test technology before lesson
      • Prepare extra manipulatives for potential breakage
      • Review fraction vocabulary pronunciation

      **Common Student Misconceptions:**
      • Thinking larger denominator = larger fraction
      • Confusing numerator and denominator positions
      • Not understanding "equal parts" requirement
      • Believing fractions are always less than 1

      **Extension Activities:**
      • Fraction scavenger hunt around school
      • Cooking activity using measuring cups
      • Fraction art using geometric shapes
      • Create fraction story problems

      **Cross-Curricular Connections:**
      • Art: Fraction collages and geometric art
      • Science: Measuring ingredients for experiments
      • Social Studies: Dividing historical timelines
      • Language Arts: Fraction vocabulary development

      **Homework Suggestions:**
      • Find 5 examples of fractions at home
      • Practice fraction identification with family
      • Complete fraction coloring worksheet
      • Teach a family member about fractions

      **Next Lesson Preview:**
      Tomorrow we'll explore equivalent fractions and discover that 1/2 = 2/4 = 4/8 using our manipulatives and visual models.
    NOTES

    lesson.created_at = 2.weeks.ago
    lesson.updated_at = 1.week.ago
  end

  # Add some ratings to the comprehensive lesson
  [
    { user: User.find_by(email: "michael.chen@demo.com"), score: 5, comment: "Excellent lesson structure! My students loved the pizza problem hook." },
    { user: User.find_by(email: "emily.rodriguez@demo.com"), score: 5, comment: "Perfect balance of hands-on activities and direct instruction. The differentiation strategies are very helpful." },
    { user: User.find_by(email: "david.kim@demo.com"), score: 4, comment: "Great use of manipulatives. I modified the timing slightly for my class but the content is spot-on." }
  ].each do |rating_data|
    if rating_data[:user]
      Rating.find_or_create_by!(
        lesson_plan: comprehensive_lesson,
        user: rating_data[:user]
      ) do |rating|
        rating.score = rating_data[:score]
        rating.comment = rating_data[:comment]
        rating.created_at = rand(1..10).days.ago
      end
    end
  end

  puts "✅ Created comprehensive example lesson: '#{comprehensive_lesson.title}'"
end

# Create more comprehensive curriculum standards for analytics
puts "Creating comprehensive curriculum standards for analytics..."

# Add more Math standards across different grades
additional_math_standards = [
  # Grade 1 Math
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 1),
    code: "1.OA.1", name: "Addition and Subtraction",
    description: "Use addition and subtraction within 20 to solve word problems" },
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 1),
    code: "1.NBT.1", name: "Counting to 120",
    description: "Count to 120, starting at any number less than 120" },
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 1),
    code: "1.MD.1", name: "Length Measurement",
    description: "Order three objects by length; compare the lengths of two objects indirectly" },

  # Grade 2 Math
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 2),
    code: "2.OA.1", name: "Word Problems",
    description: "Use addition and subtraction within 100 to solve one- and two-step word problems" },
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 2),
    code: "2.NBT.1", name: "Place Value to 1000",
    description: "Understand that the three digits of a three-digit number represent amounts of hundreds, tens, and ones" },
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 2),
    code: "2.G.1", name: "Shapes and Attributes",
    description: "Recognize and draw shapes having specified attributes" },

  # Grade 4 Math
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 4),
    code: "4.OA.1", name: "Multi-step Problems",
    description: "Interpret a multiplication equation as a comparison" },
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 4),
    code: "4.NF.1", name: "Equivalent Fractions",
    description: "Explain why a fraction a/b is equivalent to a fraction (n×a)/(n×b)" },
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 4),
    code: "4.MD.1", name: "Measurement Conversions",
    description: "Know relative sizes of measurement units within one system of units" },

  # Grade 6 Math
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 6),
    code: "6.RP.1", name: "Ratios and Rates",
    description: "Understand the concept of a ratio and use ratio language to describe relationships" },
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 6),
    code: "6.NS.1", name: "Dividing Fractions",
    description: "Interpret and compute quotients of fractions" },
  { subject: math_subject, grade_level: GradeLevel.find_by(level: 6),
    code: "6.EE.1", name: "Numerical Expressions",
    description: "Write and evaluate numerical expressions involving whole-number exponents" }
]

# Add more Science standards
additional_science_standards = [
  # Grade 1 Science
  { subject: science_subject, grade_level: GradeLevel.find_by(level: 1),
    code: "1-LS1-1", name: "Plant and Animal Needs",
    description: "Use materials to design a solution to a human problem by mimicking how plants and/or animals use their external parts" },
  { subject: science_subject, grade_level: GradeLevel.find_by(level: 1),
    code: "1-PS4-1", name: "Light and Sound",
    description: "Plan and conduct investigations to provide evidence that vibrating materials can make sound" },

  # Grade 2 Science
  { subject: science_subject, grade_level: GradeLevel.find_by(level: 2),
    code: "2-LS4-1", name: "Plant Diversity",
    description: "Make observations of plants and animals to compare the diversity of life in different habitats" },
  { subject: science_subject, grade_level: GradeLevel.find_by(level: 2),
    code: "2-PS1-1", name: "Material Properties",
    description: "Plan and conduct an investigation to describe and classify different kinds of materials" },

  # Grade 4 Science
  { subject: science_subject, grade_level: GradeLevel.find_by(level: 4),
    code: "4-LS1-1", name: "Animal Structures",
    description: "Construct an argument that plants and animals have internal and external structures" },
  { subject: science_subject, grade_level: GradeLevel.find_by(level: 4),
    code: "4-ESS1-1", name: "Rock Formations",
    description: "Identify evidence from patterns in rock formations and fossils in rock layers" },

  # Grade 6 Science
  { subject: science_subject, grade_level: GradeLevel.find_by(level: 6),
    code: "MS-LS1-1", name: "Cell Organization",
    description: "Conduct an investigation to provide evidence that living things are made of cells" },
  { subject: science_subject, grade_level: GradeLevel.find_by(level: 6),
    code: "MS-ESS1-1", name: "Earth's Place in Universe",
    description: "Develop and use a model of the Earth-sun-moon system to describe cyclic patterns" }
]

# Add ELA standards
additional_ela_standards = [
  # Grade 1 ELA
  { subject: ela_subject, grade_level: GradeLevel.find_by(level: 1),
    code: "1.RF.1", name: "Print Concepts",
    description: "Demonstrate understanding of the organization and basic features of print" },
  { subject: ela_subject, grade_level: GradeLevel.find_by(level: 1),
    code: "1.SL.1", name: "Collaborative Conversations",
    description: "Participate in collaborative conversations with diverse partners" },

  # Grade 2 ELA
  { subject: ela_subject, grade_level: GradeLevel.find_by(level: 2),
    code: "2.RL.1", name: "Reading Comprehension",
    description: "Ask and answer such questions as who, what, where, when, why, and how" },
  { subject: ela_subject, grade_level: GradeLevel.find_by(level: 2),
    code: "2.W.1", name: "Opinion Writing",
    description: "Write opinion pieces in which they introduce the topic or book they are writing about" },

  # Grade 4 ELA
  { subject: ela_subject, grade_level: GradeLevel.find_by(level: 4),
    code: "4.RL.1", name: "Text Evidence",
    description: "Refer to details and examples in a text when explaining what the text says explicitly" },
  { subject: ela_subject, grade_level: GradeLevel.find_by(level: 4),
    code: "4.W.1", name: "Argumentative Writing",
    description: "Write opinion pieces on topics or texts, supporting a point of view with reasons and information" },

  # Grade 6 ELA
  { subject: ela_subject, grade_level: GradeLevel.find_by(level: 6),
    code: "6.RL.1", name: "Literary Analysis",
    description: "Cite textual evidence to support analysis of what the text says explicitly" },
  { subject: ela_subject, grade_level: GradeLevel.find_by(level: 6),
    code: "6.W.1", name: "Argument Writing",
    description: "Write arguments to support claims with clear reasons and relevant evidence" }
]

# Add Social Studies standards
social_studies_standards = [
  # Grade 3 Social Studies
  { subject: social_studies_subject, grade_level: GradeLevel.find_by(level: 3),
    code: "3.C.1", name: "Community Rules",
    description: "Explain the purpose of rules and laws in the school and community" },
  { subject: social_studies_subject, grade_level: GradeLevel.find_by(level: 3),
    code: "3.G.1", name: "Geographic Features",
    description: "Use maps and other geographic representations to acquire information" },

  # Grade 5 Social Studies
  { subject: social_studies_subject, grade_level: GradeLevel.find_by(level: 5),
    code: "5.H.1", name: "American History",
    description: "Create timelines of key events in early American history" },
  { subject: social_studies_subject, grade_level: GradeLevel.find_by(level: 5),
    code: "5.C.1", name: "Government Structure",
    description: "Explain the structure and function of government at local, state, and national levels" },

  # Grade 9 Social Studies
  { subject: social_studies_subject, grade_level: GradeLevel.find_by(level: 9),
    code: "9.H.1", name: "World History",
    description: "Analyze the causes and effects of major historical events" },
  { subject: social_studies_subject, grade_level: GradeLevel.find_by(level: 9),
    code: "9.G.1", name: "Geographic Analysis",
    description: "Use geographic tools to analyze patterns and relationships" }
]

all_additional_standards = additional_math_standards + additional_science_standards + additional_ela_standards + social_studies_standards

all_additional_standards.each do |standard_attrs|
  CurriculumStandard.find_or_create_by!(
    code: standard_attrs[:code],
    subject: standard_attrs[:subject],
    grade_level: standard_attrs[:grade_level]
  ) do |standard|
    standard.name = standard_attrs[:name]
    standard.description = standard_attrs[:description]
  end
end

puts "Created #{CurriculumStandard.count} total curriculum standards"

# Create lesson-standard connections for realistic coverage data
puts "Creating lesson-standard connections for curriculum coverage analytics..."

# Connect existing lessons to standards
sarah = User.find_by(email: "sarah.johnson@demo.com")
michael = User.find_by(email: "michael.chen@demo.com")
alex = User.find_by(email: "pro.teacher@demo.com")

if sarah
  # Connect Sarah's fraction lesson to math standards
  fraction_lesson = sarah.lesson_plans.find_by(title: "Introduction to Fractions")
  if fraction_lesson
    # Connect to Grade 3 and 4 fraction standards
    [
      CurriculumStandard.find_by(code: "3.NF.1"),
      CurriculumStandard.find_by(code: "4.NF.1")
    ].compact.each do |standard|
      LessonStandard.find_or_create_by!(
        lesson_plan: fraction_lesson,
        curriculum_standard: standard
      )
    end
  end

  # Connect plant life cycle lesson to science standards
  plant_lesson = sarah.lesson_plans.find_by(title: "Plant Life Cycles")
  if plant_lesson
    life_cycle_standard = CurriculumStandard.find_by(code: "3-LS1-1")
    if life_cycle_standard
      LessonStandard.find_or_create_by!(
        lesson_plan: plant_lesson,
        curriculum_standard: life_cycle_standard
      )
    end
  end

  # Create additional lesson plans for Sarah with standards
  additional_lessons = [
    {
      title: "Addition and Subtraction Strategies",
      topic: "Mental Math Strategies",
      duration: 45,
      subject: math_subject,
      grade_level: GradeLevel.find_by(level: 2),
      standards: ["2.OA.1", "2.NBT.1"]
    },
    {
      title: "Exploring Shapes and Their Properties",
      topic: "Geometry Basics",
      duration: 50,
      subject: math_subject,
      grade_level: GradeLevel.find_by(level: 2),
      standards: ["2.G.1"]
    },
    {
      title: "Animal Habitats and Adaptations",
      topic: "Living Things and Their Environment",
      duration: 60,
      subject: science_subject,
      grade_level: GradeLevel.find_by(level: 2),
      standards: ["2-LS4-1"]
    }
  ]

  additional_lessons.each do |lesson_data|
    lesson = sarah.lesson_plans.find_or_create_by!(title: lesson_data[:title]) do |l|
      l.topic = lesson_data[:topic]
      l.duration = lesson_data[:duration]
      l.subject = lesson_data[:subject]
      l.grade_level = lesson_data[:grade_level]
      l.objectives = "Students will understand key concepts related to #{lesson_data[:topic].downcase}."
      l.materials = "Manipulatives, worksheets, visual aids"
      l.activities = "Engaging hands-on activities and group work"
      l.assessment = "Formative and summative assessment strategies"
      l.public = true
      l.created_at = rand(2..30).days.ago
    end

    # Connect to standards
    lesson_data[:standards].each do |standard_code|
      standard = CurriculumStandard.find_by(code: standard_code)
      if standard
        LessonStandard.find_or_create_by!(
          lesson_plan: lesson,
          curriculum_standard: standard
        )
      end
    end
  end
end

if michael
  # Connect Michael's chemistry lesson
  chemistry_lesson = michael.lesson_plans.find_by(title: "Chemical Reactions and Energy")
  if chemistry_lesson
    chemistry_standards = [
      CurriculumStandard.find_by(code: "HS-PS1-1"),
      CurriculumStandard.find_by(code: "HS-PS1-2")
    ].compact

    chemistry_standards.each do |standard|
      LessonStandard.find_or_create_by!(
        lesson_plan: chemistry_lesson,
        curriculum_standard: standard
      )
    end
  end

  # Create additional high school lessons for Michael
  high_school_lessons = [
    {
      title: "Cell Structure and Function",
      topic: "Biology Fundamentals",
      duration: 90,
      subject: science_subject,
      grade_level: GradeLevel.find_by(level: 9),
      standards: ["HS-LS1-1"]
    },
    {
      title: "Introduction to Algebra",
      topic: "Linear Equations and Inequalities",
      duration: 90,
      subject: math_subject,
      grade_level: GradeLevel.find_by(level: 9),
      standards: ["A-REI.1"]
    }
  ]

  high_school_lessons.each do |lesson_data|
    lesson = michael.lesson_plans.find_or_create_by!(title: lesson_data[:title]) do |l|
      l.topic = lesson_data[:topic]
      l.duration = lesson_data[:duration]
      l.subject = lesson_data[:subject]
      l.grade_level = lesson_data[:grade_level]
      l.objectives = "Students will master #{lesson_data[:topic].downcase} concepts."
      l.materials = "Laboratory equipment, textbooks, digital resources"
      l.activities = "Laboratory investigations and problem-solving activities"
      l.assessment = "Lab reports, quizzes, and practical assessments"
      l.public = true
      l.created_at = rand(2..30).days.ago
    end

    # Connect to standards
    lesson_data[:standards].each do |standard_code|
      standard = CurriculumStandard.find_by(code: standard_code)
      if standard
        LessonStandard.find_or_create_by!(
          lesson_plan: lesson,
          curriculum_standard: standard
        )
      end
    end
  end
end

puts "Created lesson-standard connections for curriculum coverage analytics"

# Create some scheduled lessons and reflections to show realistic coverage
puts "Creating scheduled lessons and reflections for realistic analytics..."

[sarah, michael, alex].compact.each do |user|
  # Schedule some lessons in the past (taught lessons)
  user.lesson_plans.limit(3).each_with_index do |lesson_plan, index|
    # Create past scheduled lessons
    past_date = (index + 1).weeks.ago + rand(0..6).days
    schedule = LessonSchedule.find_or_create_by!(
      user: user,
      lesson_plan: lesson_plan,
      scheduled_date: past_date.to_date,
      start_time: "#{9 + index}:00",
      end_time: "#{9 + index + 1}:00"
    )

    # Create lesson reflection for taught lessons
    LessonReflection.find_or_create_by!(lesson_schedule: schedule) do |reflection|
      reflection.engagement_score = rand(3..5)
      reflection.participation_level = ['high', 'medium', 'high'].sample
      reflection.notes = "Overall successful lesson. Students met the learning objectives and were engaged with the activities."
      reflection.created_at = past_date + 2.hours
    end
  end

  # Schedule some upcoming lessons
  user.lesson_plans.limit(2).each_with_index do |lesson_plan, index|
    future_date = (index + 1).weeks.from_now + rand(0..4).days
    LessonSchedule.find_or_create_by!(
      user: user,
      lesson_plan: lesson_plan,
      scheduled_date: future_date.to_date,
      start_time: "#{10 + index}:00",
      end_time: "#{10 + index + 1}:00"
    )
  end
end

puts "Created scheduled lessons and reflections for realistic analytics"

puts "✅ Created #{User.count} demo users with sample lesson plans and notifications"
puts "\n🔑 Demo Login Credentials:"
puts "Email: sarah.johnson@demo.com | Password: password123 (Free Plan)"
puts "Email: michael.chen@demo.com | Password: password123 (Free Plan)"
puts "Email: pro.teacher@demo.com | Password: password123 (Pro Plan) ⭐"
