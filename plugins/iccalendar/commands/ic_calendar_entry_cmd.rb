module AresMUSH
  module ICCalendar
    class ICCalendarEntryCmd
      include CommandHandler

      attr_accessor :num

      def parse_args
        value = cmd.args.to_s.strip
        value = cmd.switch.to_s.strip if value.blank?
        self.num = integer_arg(value)
      end

      def required_args
        [ self.num ]
      end

      def handle
        ICCalendar.with_an_entry(self.num, client) do |entry|
          template = ICCalendarEntryTemplate.new(entry, ICCalendar.number_for(entry))
          client.emit template.render
        end
      end
    end
  end
end
