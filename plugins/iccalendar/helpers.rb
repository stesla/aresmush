module AresMUSH
  module ICCalendar

    YEAR = 2020

    WEEKDAY_NAMES = %w[Sunday Monday Tuesday Wednesday Thursday Friday Saturday].freeze
    ORDINAL_WORDS = { "first" => 1, "second" => 2, "third" => 3, "fourth" => 4, "fifth" => 5, "last" => -1 }.freeze
    ORDINAL_LABELS = { 1 => "First", 2 => "Second", 3 => "Third", 4 => "Fourth", 5 => "Fifth", -1 => "Last" }.freeze

    def self.can_manage?(actor)
      actor && actor.has_permission?("manage_ic_calendar")
    end

    def self.categories
      Global.read_config("ic_calendar", "categories") || {}
    end

    def self.category_keys
      categories.keys.map { |k| k.to_s }
    end

    def self.default_category
      value = Global.read_config("ic_calendar", "default_category").to_s.strip
      return value if category_keys.empty?
      return value if category_keys.include?(value)
      category_keys.first
    end

    def self.validate_category(value)
      key = value.to_s.strip.downcase
      return nil if key.blank?
      category_keys.include?(key) ? key : nil
    end

    def self.category_name(key)
      return "" if key.blank?
      name = categories[key.to_s] || categories[key.to_s.to_sym]
      return name.to_s if name
      key.to_s.split(/[_\s]+/).map { |w| w.capitalize }.join(" ")
    end

    def self.category_list
      categories.map { |key, name| { key: key.to_s, name: name.to_s } }
    end

    def self.truthy?(value)
      normalized = value.is_a?(String) ? value.strip.downcase : value
      [ true, 1, "1", "true", "yes", "on" ].include?(normalized)
    end

    def self.date_format
      configured = Global.read_config("ic_calendar", "date_format").to_s.strip
      if configured.blank?
        configured = Global.read_config("datetime", "short_date_format").to_s.strip
      end
      configured.blank? ? "%m/%d/%Y" : configured
    end

    def self.short_date_format
      format = date_format.gsub(/%[-_0^#]?[Yy]/, "")
      format = format.gsub(/\A[\/\-.,\s]+/, "").gsub(/[\/\-.,\s]+\z/, "")
      format.blank? ? "%m/%d" : format
    end

    def self.display_date_format
      configured = Global.read_config("ic_calendar", "display_date_format").to_s.strip
      configured.blank? ? "%b %d" : configured
    end

    def self.date_format_help
      example = Date.new(YEAR, 1, 31).strftime(short_date_format)
      "#{short_date_format} (for example #{example}), or a month and day like 'mar 21'"
    rescue StandardError
      "#{short_date_format} (month and day), or a month and day like 'mar 21'"
    end

    def self.date_in_year(date, year)
      day = date.day
      day = 28 if date.month == 2 && day == 29 && !Date.leap?(year)
      Date.new(year, date.month, day)
    rescue ArgumentError
      Date.new(year, date.month, 1)
    end

    def self.parse_date(value)
      return nil if value.blank?
      text = value.to_s.strip
      return nil if text.blank?

      year_formats = [ date_format, "%Y-%m-%d", Global.read_config("datetime", "short_date_format") ]
      day_formats = [ short_date_format, "%m/%d", "%m-%d", "%b %d", "%B %d", "%d %b", "%d %B" ]
      formats = (year_formats + day_formats).compact.map { |f| f.to_s.strip }.reject(&:blank?).uniq

      formats.each do |format|
        begin
          date = if format =~ /%[-_0^#]?[Yy]/
            Date.strptime(text, format)
          else
            Date.strptime("#{text} #{YEAR}", "#{format} %Y")
          end
          return date_in_year(date, YEAR)
        rescue ArgumentError, TypeError
          next
        end
      end

      begin
        date_in_year(Date.parse(text), YEAR)
      rescue ArgumentError, TypeError
        nil
      end
    end

    def self.split_date_range(value)
      text = value.to_s.strip
      return [ nil, nil ] if text.blank?

      parts = text.split(/\s+(?:to|through|thru|until)\s+/i)
      parts = text.split(/\s+[-\u2013\u2014]\s+/) if parts.length < 2
      [ parts[0].to_s.strip, parts[1].to_s.strip ]
    end

    def self.parse_rule(text)
      return nil if text.blank?

      normalized = text.to_s.strip.downcase.gsub(/\s+/, " ")
      match = normalized.match(/\A(?:the\s+)?(?<ordinal>[a-z0-9]+)\s+(?<weekday>[a-z]+)\s+(?:of|in)\s+(?<month>[a-z0-9]+)\z/)
      return nil if !match

      nth = ordinal_number(match[:ordinal])
      weekday = weekday_number(match[:weekday])
      month = month_number(match[:month])
      return nil if nth.nil? || weekday.nil? || month.nil?
      return nil if nth != -1 && !nth.between?(1, 5)

      { month: month, weekday: weekday, nth: nth }
    end

    def self.ordinal_number(text)
      key = text.to_s.strip.downcase
      return ORDINAL_WORDS[key] if ORDINAL_WORDS.key?(key)
      return nil if key !~ /\A\d+(?:st|nd|rd|th)?\z/
      value = key.to_i
      value == 0 ? nil : value
    end

    def self.weekday_number(text)
      key = text.to_s.strip.downcase
      return nil if key.blank?

      names = WEEKDAY_NAMES.map { |name| name.downcase }
      index = names.index(key)
      return index if index

      matches = names.each_with_index.select { |name, _i| name.start_with?(key) }
      matches.length == 1 ? matches.first[1] : nil
    end

    def self.month_number(text)
      key = text.to_s.strip.downcase
      return nil if key.blank?
      return key.to_i if key =~ /\A\d+\z/ && key.to_i.between?(1, 12)

      names = month_name_list.map { |name| name.to_s.downcase }
      index = names.index(key)
      return index + 1 if index

      matches = names.each_with_index.select { |name, _i| name.start_with?(key) }
      matches.length == 1 ? matches.first[1] + 1 : nil
    end

    def self.nth_weekday_of_month(year, month, weekday, nth)
      year = year.to_i
      month = month.to_i
      weekday = weekday.to_i % 7
      nth = nth.to_i
      return nil if !month.between?(1, 12)

      if nth == -1
        last_day = Date.new(year, month, -1)
        last_day - ((last_day.wday - weekday) % 7)
      else
        first_day = Date.new(year, month, 1)
        date = first_day + ((weekday - first_day.wday) % 7) + (7 * (nth - 1))
        date.month == month ? date : nil
      end
    rescue ArgumentError
      nil
    end

    def self.rule_date(rule, year)
      return nil if !rule
      nth_weekday_of_month(year, rule[:month], rule[:weekday], rule[:nth])
    end

    def self.rule_label(month, weekday, nth)
      "#{ordinal_label(nth)} #{weekday_name(weekday)} of #{month_name(month)}"
    end

    def self.rule_spec(month, weekday, nth)
      "#{ordinal_name(nth)} #{weekday_name(weekday).to_s.downcase} of #{month_name(month).to_s.downcase}"
    end

    def self.ordinal_label(nth)
      ORDINAL_LABELS[nth.to_i] || "#{nth.to_i}th"
    end

    def self.ordinal_name(nth)
      ORDINAL_WORDS.key(nth.to_i) || "#{nth.to_i}th"
    end

    def self.rule_help
      "a floating date like 'third saturday of march' or 'last friday of october'"
    end

    def self.parse_entry_dates(start_text, end_text)
      start_rule = parse_rule(start_text)
      end_rule = parse_rule(end_text)

      start_date = start_rule ? rule_date(start_rule, YEAR) : parse_date(start_text)
      if !start_date
        return { error: t('ic_calendar.invalid_date', :format => date_format_help) }
      end

      end_date = nil
      if !end_text.to_s.strip.blank?
        if end_rule
          end_date = rule_date(end_rule, start_date.year)
          end_date = rule_date(end_rule, start_date.year + 1) if end_date && end_date < start_date
          if !end_date
            return { error: t('ic_calendar.invalid_rule') }
          end
        else
          end_date = parse_date(end_text)
          if !end_date
            return { error: t('ic_calendar.invalid_date', :format => date_format_help) }
          end
          end_date = date_in_year(end_date, start_date.year + 1) if end_date < start_date
        end
      end

      {
        start_date: start_date,
        end_date: end_date,
        rule: start_rule,
        end_rule: end_rule,
        recurring: !start_rule.nil?
      }
    end

    def self.entry_attributes(title, dates, category, description)
      attributes = rule_attributes(dates[:rule], dates[:end_rule])
      attributes[:title] = title
      attributes[:start_date] = dates[:start_date]
      attributes[:end_date] = dates[:end_date]
      attributes[:category] = category
      attributes[:description] = description
      attributes[:repeats_annually] = !!(dates[:recurring] || dates[:rule])
      attributes
    end

    def self.rule_attributes(rule, end_rule)
      {
        rule_month: rule ? rule[:month].to_i : 0,
        rule_weekday: rule ? rule[:weekday].to_i : 0,
        rule_nth: rule ? rule[:nth].to_i : 0,
        end_rule_month: end_rule ? end_rule[:month].to_i : 0,
        end_rule_weekday: end_rule ? end_rule[:weekday].to_i : 0,
        end_rule_nth: end_rule ? end_rule[:nth].to_i : 0
      }
    end

    def self.month_names
      names = Global.read_config("ictime", "month_names")
      (names && !names.empty?) ? names : nil
    end

    def self.month_name_list
      month_names || Date::MONTHNAMES.compact
    end

    def self.month_name(month)
      number = month.to_i
      return "" if number < 1 || number > 12
      month_name_list[number - 1] || Date::MONTHNAMES[number]
    end

    def self.weekday_name(value)
      WEEKDAY_NAMES[value.to_i % 7]
    end

    def self.format_date(date)
      return "" if !date
      names = month_names
      if names
        month = names[date.month - 1] || date.strftime("%b")
        "#{month} #{date.day}"
      else
        date.strftime(display_date_format)
      end
    rescue StandardError
      date.to_s
    end

    def self.format_range(start_date, end_date)
      return "" if !start_date
      return format_date(start_date) if !end_date || end_date == start_date
      "#{format_date(start_date)} - #{format_date(end_date)}"
    end

    def self.format_input_date(date)
      return "" if !date
      date.strftime(short_date_format)
    rescue StandardError
      ""
    end

    def self.today
      ic_date = ICTIME.convert_to_ictime(Time.now).to_date
      date_in_year(ic_date, YEAR)
    rescue StandardError
      date_in_year(Date.today, YEAR)
    end

    def self.sorted_entries
      today = self.today
      ICCalendarEntry.all.to_a.sort_by do |e|
        [ e.sort_date(today), e.title.to_s.downcase ]
      end
    end

    def self.upcoming_entries
      today = self.today
      limit = (Global.read_config("ic_calendar", "upcoming_limit") || 10).to_i
      limit = 10 if limit < 1
      sorted_entries.reject { |e| e.past?(today) }.first(limit)
    end

    def self.number_for(entry)
      index = sorted_entries.index { |e| e.id == entry.id }
      index ? index + 1 : nil
    end

    def self.with_an_entry(num, client)
      entries = sorted_entries
      if num.nil? || num < 1 || num > entries.count
        client.emit_failure t('ic_calendar.invalid_entry')
        return
      end
      yield entries[num - 1]
    end

    def self.create_entry(enactor, attributes)
      entry = ICCalendarEntry.create(attributes.merge(character: enactor))
      announce(t('ic_calendar.created_notification', :title => entry.title))
      entry
    end

    def self.update_entry(entry, enactor, updates)
      entry.update(updates)
      announce(t('ic_calendar.updated_notification', :title => entry.title))
      entry
    end

    def self.delete_entry(entry, enactor)
      title = entry.title
      entry.delete
      announce(t('ic_calendar.deleted_notification', :title => title))
      true
    end

    def self.announce(message)
      return if !Global.read_config("ic_calendar", "announce_changes")
      Channels.announce_notification(message)
    rescue StandardError => e
      Global.logger.warn "Could not announce calendar change: #{e}"
    end

    def self.text_for_web(text)
      return nil if text.nil?
      normalize_linebreaks(text).gsub(/%r/i, "\n")
    end

    def self.text_for_mush(text)
      return nil if text.nil?
      normalize_linebreaks(text).gsub("\n", "%r")
    end

    def self.normalize_linebreaks(text)
      text.to_s.gsub("\r\n", "\n").gsub("\r", "\n")
    end

    def self.web_data(entry)
      today = self.today
      occurrence = entry.display_occurrence(today)

      start_date = occurrence[:start_date]
      end_date = occurrence[:end_date]
      has_end = entry.end_date.present?

      {
        id: entry.id,
        title: entry.title,
        description: ICCalendar.text_for_web(entry.description),
        category: entry.category,
        category_name: entry.category_name,
        repeats_annually: entry.recurring?,
        rule_month: entry.rule? ? entry.rule_month.to_i : nil,
        rule_weekday: entry.rule? ? entry.rule_weekday.to_i : nil,
        rule_nth: entry.rule? ? entry.rule_nth.to_i : nil,
        end_rule_month: entry.end_rule? ? entry.end_rule_month.to_i : nil,
        end_rule_weekday: entry.end_rule? ? entry.end_rule_weekday.to_i : nil,
        end_rule_nth: entry.end_rule? ? entry.end_rule_nth.to_i : nil,
        rule_label: entry.rule_label,
        end_rule_label: entry.end_rule_label,
        start_input: entry.start_input,
        end_input: entry.end_input,
        start_month: entry.start_date ? entry.start_date.month : nil,
        start_day: entry.start_date ? entry.start_date.day : nil,
        end_month: entry.end_date ? entry.end_date.month : nil,
        end_day: entry.end_date ? entry.end_date.day : nil,
        start_date_display: ICCalendar.format_date(start_date),
        end_date_display: (has_end && end_date) ? ICCalendar.format_date(end_date) : "",
        date_range: ICCalendar.format_range(start_date, has_end ? end_date : nil),
        duration_days: entry.duration_days,
        is_ongoing: entry.ongoing?(today),
        is_upcoming: entry.upcoming?(today),
        is_past: entry.past?(today),
        created_by: entry.creator_name
      }
    end
  end
end
