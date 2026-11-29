module AresMUSH
  module ICCalendar
    class ICCalendarEntryTemplate < ErbTemplateRenderer

      attr_accessor :entry, :num

      def initialize(entry, num)
        @entry = entry
        @num = num
        super File.dirname(__FILE__) + "/ic_calendar_entry.erb"
      end

      def status_text
        if entry.ongoing?
          t('ic_calendar.status_ongoing')
        elsif entry.past?
          t('ic_calendar.status_past')
        else
          t('ic_calendar.status_upcoming')
        end
      end

      def recurrence_text(entry)
        return t('ic_calendar.recurring_never') if !entry.recurring?

        if entry.rule?
          label = entry.end_rule? ? "#{entry.rule_label} to #{entry.end_rule_label}" : entry.rule_label
          return t('ic_calendar.recurring_rule', :rule => label)
        end

        t('ic_calendar.recurring_value')
      end
    end
  end
end
