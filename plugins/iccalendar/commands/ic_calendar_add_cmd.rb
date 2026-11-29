module AresMUSH
  module ICCalendar
    class ICCalendarAddCmd
      include CommandHandler

      attr_accessor :title, :start_str, :end_str, :description, :dates, :recurring

      def parse_args
        title_part, rest = cmd.args.to_s.split("=", 2)
        date_part, desc_part = (rest || "").split("=", 2)

        self.title = title_part.to_s.strip.squeeze(" ")
        self.start_str, self.end_str = ICCalendar.split_date_range(date_part)
        self.description = desc_part.to_s.strip
        self.dates = ICCalendar.parse_entry_dates(self.start_str, self.end_str)

        self.recurring = %w[annual yearly rule vague floating].include?(cmd.switch.to_s.downcase)
        if !self.recurring && !(self.dates && self.dates[:rule])
          self.recurring = ICCalendar.truthy?(Global.read_config("ic_calendar", "default_recurring"))
        end
      end

      def required_args
        [ self.title, self.start_str ]
      end

      def check_can_manage
        return t('ic_calendar.no_permission') if !ICCalendar.can_manage?(enactor)
        nil
      end

      def check_dates
        return t('ic_calendar.invalid_date', :format => ICCalendar.date_format_help) if !self.dates
        return self.dates[:error] if self.dates[:error]
        nil
      end

      def handle
        attributes = ICCalendar.entry_attributes(self.title, self.dates,
          ICCalendar.default_category, self.description)
        attributes[:repeats_annually] = true if self.recurring

        entry = ICCalendar.create_entry(enactor, attributes)
        client.emit_success t('ic_calendar.entry_created', :num => ICCalendar.number_for(entry), :title => entry.title)
      end
    end
  end
end
