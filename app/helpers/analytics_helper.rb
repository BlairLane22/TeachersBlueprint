module AnalyticsHelper
  def coverage_badge_color(status)
    case status
    when 'fully_covered' then 'success'
    when 'partially_covered' then 'warning'
    when 'not_covered' then 'danger'
    else 'secondary'
    end
  end

  def coverage_status_text(status)
    case status
    when 'fully_covered' then 'Fully Covered'
    when 'partially_covered' then 'Partially Covered'
    when 'not_covered' then 'Not Covered'
    else 'Unknown'
    end
  end

  def engagement_level_color(score)
    case score
    when 4..5 then 'success'
    when 3 then 'warning'
    when 1..2 then 'danger'
    else 'secondary'
    end
  end

  def engagement_level_text(score)
    case score
    when 4..5 then 'High'
    when 3 then 'Medium'
    when 1..2 then 'Low'
    else 'Unknown'
    end
  end

  def participation_level_color(level)
    case level&.downcase
    when 'high' then 'success'
    when 'medium' then 'warning'
    when 'low' then 'danger'
    else 'secondary'
    end
  end

  def subject_color_class(subject)
    case subject.downcase
    when 'mathematics' then 'primary'
    when 'science' then 'success'
    when 'english language arts' then 'warning'
    when 'social studies' then 'danger'
    when 'art' then 'info'
    when 'physical education' then 'orange'
    when 'technology' then 'purple'
    else 'secondary'
    end
  end

  def time_balance_status_color(status)
    case status
    when 'on_target' then 'success'
    when 'slightly_off' then 'warning'
    when 'significantly_off' then 'danger'
    else 'secondary'
    end
  end

  def format_engagement_score(score)
    return 'N/A' unless score
    "#{score}/5"
  end

  def format_percentage(value)
    return '0%' unless value
    "#{value.round(1)}%"
  end

  def format_hours(minutes)
    return '0h' unless minutes && minutes > 0
    hours = minutes / 60.0
    if hours < 1
      "#{minutes}m"
    else
      "#{hours.round(1)}h"
    end
  end

  def engagement_trend_direction(trends)
    return 'stable' if trends.size < 2

    recent_scores = trends.values.last(2)
    return 'stable' if recent_scores.size < 2

    difference = recent_scores.last - recent_scores.first

    if difference > 0.3
      'improving'
    elsif difference < -0.3
      'declining'
    else
      'stable'
    end
  end

  def trend_direction_icon(direction)
    case direction
    when 'improving' then 'fas fa-arrow-up text-success'
    when 'declining' then 'fas fa-arrow-down text-danger'
    else 'fas fa-minus text-muted'
    end
  end

  def standards_coverage_summary(standards_by_status)
    total = standards_by_status.values.sum(&:count)
    return 'No standards tracked' if total == 0

    covered = standards_by_status[:fully_covered].count
    percentage = (covered.to_f / total * 100).round(1)

    "#{covered}/#{total} standards (#{percentage}%)"
  end
end
