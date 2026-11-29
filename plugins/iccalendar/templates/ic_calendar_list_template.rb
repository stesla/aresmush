module AresMUSH
  module ICCalendar
    class ICCalendarListTemplate < ErbTemplateRenderer

      attr_accessor :entries, :title

      LINE_WIDTH = 78
      MAX_TITLE_WIDTH = 26
      MIN_TITLE_WIDTH = 8

      def initialize(entries, title, enactor, all_entries = nil)
        @entries = entries
        @title = title
        @enactor = enactor
        @all_entries = all_entries || entries
        super File.dirname(__FILE__) + "/ic_calendar_list.erb"
      end

      def number_for(entry)
        index = @all_entries.index { |e| e.id == entry.id }
        index ? index + 1 : ""
      end

      def status_indicator(entry)
        entry.ongoing?(ICCalendar.today) ? "[*] " : "    "
      end

      def recurrence_note(entry)
        return " (#{entry.rule_label})" if entry.rule?
        entry.recurring? ? " (#{t('ic_calendar.recurring_label')})" : ""
      end

      def number_width
        @all_entries.length > 99 ? 4 : 3
      end

      def entry_line(entry)
        prefix = "#{left("#{number_for(entry)}.", number_width)}#{status_indicator(entry)}"
        suffix = "#{entry.date_range_str}#{recurrence_note(entry)}"
        suffix += " (#{entry.category_name})" if !entry.category_name.blank?

        title_width = LINE_WIDTH - prefix.length - suffix.length - 1
        title_width = MAX_TITLE_WIDTH if title_width > MAX_TITLE_WIDTH
        title_width = MIN_TITLE_WIDTH if title_width < MIN_TITLE_WIDTH

        "#{prefix}#{left(entry.title.to_s[0, title_width], title_width)} #{suffix}".rstrip
      end
    end
  end
end
