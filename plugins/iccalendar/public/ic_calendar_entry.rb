module AresMUSH
  class ICCalendarEntry < Ohm::Model
    include ObjectModel

    attribute :title
    attribute :description
    attribute :category
    attribute :start_date, :type => DataType::Date
    attribute :end_date, :type => DataType::Date
    attribute :repeats_annually, :type => DataType::Boolean
    attribute :rule_month, :type => DataType::Integer, :default => 0
    attribute :rule_weekday, :type => DataType::Integer, :default => 0
    attribute :rule_nth, :type => DataType::Integer, :default => 0
    attribute :end_rule_month, :type => DataType::Integer, :default => 0
    attribute :end_rule_weekday, :type => DataType::Integer, :default => 0
    attribute :end_rule_nth, :type => DataType::Integer, :default => 0

    reference :character, "AresMUSH::Character"

    index :category

    def self.sorted_entries
      ICCalendar.sorted_entries
    end

    def self.upcoming_entries
      ICCalendar.upcoming_entries
    end

    def recurring?
      !!self.repeats_annually || rule?
    end

    def rule?
      self.rule_month.to_i.between?(1, 12) && self.rule_nth.to_i != 0
    end

    def end_rule?
      self.end_rule_month.to_i.between?(1, 12) && self.end_rule_nth.to_i != 0
    end

    def rule
      rule? ? { month: self.rule_month.to_i, weekday: self.rule_weekday.to_i, nth: self.rule_nth.to_i } : nil
    end

    def end_rule
      end_rule? ? { month: self.end_rule_month.to_i, weekday: self.end_rule_weekday.to_i, nth: self.end_rule_nth.to_i } : nil
    end

    def rule_label
      rule? ? ICCalendar.rule_label(self.rule_month, self.rule_weekday, self.rule_nth) : ""
    end

    def end_rule_label
      end_rule? ? ICCalendar.rule_label(self.end_rule_month, self.end_rule_weekday, self.end_rule_nth) : ""
    end

    def rule_spec
      rule? ? ICCalendar.rule_spec(self.rule_month, self.rule_weekday, self.rule_nth) : ""
    end

    def end_rule_spec
      end_rule? ? ICCalendar.rule_spec(self.end_rule_month, self.end_rule_weekday, self.end_rule_nth) : ""
    end

    def start_input
      return rule_spec if rule?
      ICCalendar.format_input_date(self.start_date)
    end

    def end_input
      return end_rule_spec if end_rule?
      ICCalendar.format_input_date(self.end_date)
    end

    def effective_end_date
      self.end_date || self.start_date
    end

    def occurrence_for(year)
      start = rule ? ICCalendar.rule_date(rule, year) : nil
      start ||= self.start_date ? ICCalendar.date_in_year(self.start_date, year) : nil
      return nil if !start

      finish = if end_rule
        finish_date = ICCalendar.rule_date(end_rule, year)
        finish_date = ICCalendar.rule_date(end_rule, year + 1) if finish_date && finish_date < start
        finish_date
      elsif self.end_date
        finish_date = ICCalendar.date_in_year(self.end_date, year)
        finish_date = ICCalendar.date_in_year(self.end_date, year + 1) if finish_date < start
        finish_date
      end

      { start_date: start, end_date: finish || start }
    end

    def display_occurrence(today = ICCalendar.today)
      last_year = self.occurrence_for(today.year - 1)
      if last_year && last_year[:start_date] <= today && last_year[:end_date] >= today
        last_year
      else
        self.occurrence_for(today.year)
      end
    end

    def next_start(today = ICCalendar.today)
      return self.start_date if !self.recurring?

      [ today.year, today.year + 1 ].each do |year|
        occurrence = self.occurrence_for(year)
        return occurrence[:start_date] if occurrence && occurrence[:start_date] >= today
      end
      self.start_date
    end

    def sort_date(today = ICCalendar.today)
      if self.ongoing?(today)
        today
      elsif self.past?(today)
        self.effective_end_date
      else
        self.next_start(today)
      end
    end

    def spans_multiple_days?
      occurrence = self.display_occurrence
      occurrence && occurrence[:start_date] && occurrence[:end_date] && occurrence[:end_date] > occurrence[:start_date]
    end

    def duration_days
      occurrence = self.display_occurrence
      return 0 if !occurrence || !occurrence[:start_date]
      (occurrence[:end_date] - occurrence[:start_date]).to_i + 1
    end

    def ongoing?(today = ICCalendar.today)
      return false if !self.start_date && !rule?

      [ today.year - 1, today.year ].any? do |year|
        occurrence = self.occurrence_for(year)
        occurrence && occurrence[:start_date] <= today && occurrence[:end_date] >= today
      end
    end

    def upcoming?(today = ICCalendar.today)
      return false if !self.start_date && !rule?
      return false if self.ongoing?(today)
      self.next_start(today) > today
    end

    def past?(today = ICCalendar.today)
      return false if self.recurring?
      self.effective_end_date && self.effective_end_date < today
    end

    def start_date_str(today = ICCalendar.today)
      occurrence = self.display_occurrence(today)
      ICCalendar.format_date(occurrence ? occurrence[:start_date] : nil)
    end

    def end_date_str(today = ICCalendar.today)
      occurrence = self.display_occurrence(today)
      ICCalendar.format_date(occurrence ? occurrence[:end_date] : nil)
    end

    def date_range_str(today = ICCalendar.today)
      occurrence = self.display_occurrence(today)
      return "" if !occurrence
      ICCalendar.format_range(occurrence[:start_date], occurrence[:end_date])
    end

    def category_name
      ICCalendar.category_name(self.category)
    end

    def creator_name
      self.character ? self.character.name : ""
    end
  end
end
