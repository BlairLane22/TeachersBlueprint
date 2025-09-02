class CurriculumStandardsService
  attr_reader :region

  def initialize(region)
    @region = region || 'common_core'
  end

  def get_standards_for(subject_id:, grade_level_id:, topic:)
    subject = Subject.find(subject_id)
    grade_level = GradeLevel.find(grade_level_id)
    
    case region.downcase
    when 'ontario', 'canada'
      get_ontario_standards(subject, grade_level, topic)
    when 'common_core', 'usa', 'united_states'
      get_common_core_standards(subject, grade_level, topic)
    when 'ib', 'international_baccalaureate'
      get_ib_standards(subject, grade_level, topic)
    when 'uk', 'united_kingdom', 'england'
      get_uk_standards(subject, grade_level, topic)
    else
      get_common_core_standards(subject, grade_level, topic)
    end
  end

  private

  def get_ontario_standards(subject, grade_level, topic)
    standards = []
    grade_num = grade_level.level
    subject_name = subject.name.downcase
    topic_lower = topic.downcase

    case subject_name
    when 'mathematics'
      if topic_lower.include?('fraction')
        if grade_num >= 3 && grade_num <= 6
          standards << "Ontario Math #{grade_level.name}: Number Sense - Compare and order fractions"
          standards << "Ontario Math #{grade_level.name}: Number Sense - Add and subtract fractions with like denominators"
        end
      elsif topic_lower.include?('geometry') || topic_lower.include?('shape')
        standards << "Ontario Math #{grade_level.name}: Geometry and Spatial Sense - Identify and classify geometric shapes"
        standards << "Ontario Math #{grade_level.name}: Geometry and Spatial Sense - Describe properties of geometric shapes"
      elsif topic_lower.include?('measurement')
        standards << "Ontario Math #{grade_level.name}: Measurement - Estimate and measure using appropriate units"
        standards << "Ontario Math #{grade_level.name}: Measurement - Solve problems involving measurement"
      end

    when 'science'
      if topic_lower.include?('ecosystem') || topic_lower.include?('environment')
        if grade_num >= 4 && grade_num <= 6
          standards << "Ontario Science #{grade_level.name}: Life Systems - Demonstrate understanding of interactions within ecosystems"
          standards << "Ontario Science #{grade_level.name}: Life Systems - Identify factors that affect plant and animal survival"
        end
      elsif topic_lower.include?('matter') || topic_lower.include?('material')
        standards << "Ontario Science #{grade_level.name}: Matter and Materials - Investigate properties of materials"
        standards << "Ontario Science #{grade_level.name}: Matter and Materials - Describe changes in matter"
      end

    when 'english language arts'
      standards << "Ontario Language #{grade_level.name}: Reading - Read and demonstrate comprehension of texts"
      standards << "Ontario Language #{grade_level.name}: Writing - Generate, gather, and organize ideas for writing"
      standards << "Ontario Language #{grade_level.name}: Oral Communication - Listen and respond appropriately"

    when 'social studies'
      if grade_num >= 1 && grade_num <= 3
        standards << "Ontario Social Studies #{grade_level.name}: Heritage and Identity - Describe significant people, places, and events"
      elsif grade_num >= 4 && grade_num <= 6
        standards << "Ontario Social Studies #{grade_level.name}: Heritage and Identity - Analyze aspects of life in early Canadian communities"
        standards << "Ontario Social Studies #{grade_level.name}: People and Environments - Describe relationships between physical environment and human activities"
      end
    end

    standards
  end

  def get_common_core_standards(subject, grade_level, topic)
    standards = []
    grade_num = grade_level.level
    subject_name = subject.name.downcase
    topic_lower = topic.downcase

    case subject_name
    when 'mathematics'
      if topic_lower.include?('fraction')
        if grade_num == 3
          standards << "CCSS.MATH.3.NF.A.1 - Understand fractions as parts of a whole"
          standards << "CCSS.MATH.3.NF.A.2 - Understand fractions on a number line"
        elsif grade_num == 4
          standards << "CCSS.MATH.4.NF.A.1 - Explain equivalence of fractions"
          standards << "CCSS.MATH.4.NF.B.3 - Understand decimal notation for fractions"
        elsif grade_num == 5
          standards << "CCSS.MATH.5.NF.A.1 - Add and subtract fractions with unlike denominators"
          standards << "CCSS.MATH.5.NF.B.4 - Apply understanding of multiplication to multiply fractions"
        end
      elsif topic_lower.include?('geometry') || topic_lower.include?('shape')
        standards << "CCSS.MATH.#{grade_num}.G.A.1 - Reason with shapes and their attributes"
        standards << "CCSS.MATH.#{grade_num}.G.A.2 - Compose and decompose shapes"
      elsif topic_lower.include?('algebra') && grade_num >= 6
        standards << "CCSS.MATH.#{grade_num}.EE.A.1 - Write and evaluate numerical expressions"
        standards << "CCSS.MATH.#{grade_num}.EE.B.5 - Understand solving equations as reasoning"
      end

    when 'english language arts'
      standards << "CCSS.ELA-LITERACY.RL.#{grade_num}.1 - Ask and answer questions about key details in text"
      standards << "CCSS.ELA-LITERACY.W.#{grade_num}.1 - Write opinion pieces on topics or texts"
      standards << "CCSS.ELA-LITERACY.SL.#{grade_num}.1 - Engage effectively in collaborative discussions"

    when 'science'
      if grade_num >= 3 && grade_num <= 5
        if topic_lower.include?('ecosystem') || topic_lower.include?('environment')
          standards << "NGSS.#{grade_num}-LS4-3 - Construct an argument with evidence that organisms can survive in different environments"
          standards << "NGSS.#{grade_num}-LS4-4 - Make a claim about environmental changes and their effects on organisms"
        elsif topic_lower.include?('force') || topic_lower.include?('motion')
          standards << "NGSS.#{grade_num}-PS2-1 - Plan and conduct investigations on the effects of forces on motion"
          standards << "NGSS.#{grade_num}-PS2-2 - Make observations about patterns of motion"
        end
      end

    when 'social studies'
      if grade_num >= 1 && grade_num <= 5
        standards << "NCSS.1 - Culture: Compare similarities and differences in cultures"
        standards << "NCSS.2 - Time, Continuity, and Change: Identify and use key concepts of chronology"
        standards << "NCSS.3 - People, Places, and Environments: Describe relationships between people and environments"
      end
    end

    standards
  end

  def get_ib_standards(subject, grade_level, topic)
    standards = []
    grade_num = grade_level.level
    subject_name = subject.name.downcase

    case subject_name
    when 'mathematics'
      standards << "IB Math: Number and Algebra - Develop number sense and algebraic thinking"
      standards << "IB Math: Measurement - Apply measurement concepts in practical contexts"
      standards << "IB Math: Shape and Space - Explore geometric relationships and spatial reasoning"

    when 'science'
      standards << "IB Science: Living Things - Understand characteristics and needs of living things"
      standards << "IB Science: Earth and Space - Explore Earth's systems and place in the universe"
      standards << "IB Science: Materials and Matter - Investigate properties and behavior of materials"

    when 'english language arts'
      standards << "IB Language Arts: Oral Language - Develop speaking and listening skills"
      standards << "IB Language Arts: Written Language - Develop reading and writing skills"
      standards << "IB Language Arts: Visual Language - Interpret and create visual texts"

    when 'social studies'
      standards << "IB Social Studies: Who We Are - Explore identity, beliefs, and values"
      standards << "IB Social Studies: Where We Are in Place and Time - Investigate orientation in place and time"
      standards << "IB Social Studies: How We Organize Ourselves - Examine human systems and communities"
    end

    standards
  end

  def get_uk_standards(subject, grade_level, topic)
    standards = []
    grade_num = grade_level.level
    subject_name = subject.name.downcase
    
    # Convert grade to UK year system (approximately)
    uk_year = case grade_num
              when 0..1 then "Reception/Year 1"
              when 2..6 then "Key Stage 1-2 (Years 2-6)"
              when 7..9 then "Key Stage 3 (Years 7-9)"
              when 10..11 then "Key Stage 4 (Years 10-11)"
              else "Post-16"
              end

    case subject_name
    when 'mathematics'
      standards << "UK National Curriculum Math #{uk_year}: Number and Place Value"
      standards << "UK National Curriculum Math #{uk_year}: Addition, Subtraction, Multiplication and Division"
      standards << "UK National Curriculum Math #{uk_year}: Measurement and Geometry"

    when 'science'
      standards << "UK National Curriculum Science #{uk_year}: Working Scientifically"
      standards << "UK National Curriculum Science #{uk_year}: Biology - Living Things and Their Habitats"
      standards << "UK National Curriculum Science #{uk_year}: Chemistry - Everyday Materials"

    when 'english language arts', 'english'
      standards << "UK National Curriculum English #{uk_year}: Spoken Language"
      standards << "UK National Curriculum English #{uk_year}: Reading - Word Recognition and Comprehension"
      standards << "UK National Curriculum English #{uk_year}: Writing - Transcription and Composition"

    when 'social studies', 'history', 'geography'
      standards << "UK National Curriculum History #{uk_year}: Chronological Understanding"
      standards << "UK National Curriculum Geography #{uk_year}: Locational Knowledge"
      standards << "UK National Curriculum Geography #{uk_year}: Human and Physical Geography"
    end

    standards
  end

  def self.available_regions
    [
      ['Common Core (USA)', 'common_core'],
      ['Ontario Curriculum (Canada)', 'ontario'],
      ['International Baccalaureate (IB)', 'ib'],
      ['UK National Curriculum', 'uk'],
      ['Australian Curriculum', 'australia'],
      ['Other/Custom', 'other']
    ]
  end
end
