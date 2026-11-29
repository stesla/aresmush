module AresMUSH
  module ICCalendar
    class ICCalendarEditCmd
      include CommandHandler

      VALID_FIELDS = %w(name title start end description desc category repeat rule endrule).freeze

      attr_accessor :num, :field, :value

      def parse_args
        args = cmd.parse_args(ArgParser.arg1_slash_arg2_equals_arg3)
        self.num = integer_arg(args.arg1)
        self.field = args.arg2.to_s.strip.downcase
        self.value = args.arg3.to_s.strip
      end

      def required_args
        [ self.num, self.field, self.value ]
      end

      def check_can_manage
        return t('ic_calendar.no_permission') if !ICCalendar.can_manage?(enactor)
        nil
      end

      def check_field
        return nil if VALID_FIELDS.include?(self.field)
        t('ic_calendar.unknown_field', :field => self.field)
      end

      def handle
        ICCalendar.with_an_entry(self.num, client) do |entry|
          updates = self.updates_for(entry)
          return if !updates

          ICCalendar.update_entry(entry, enactor, updates)
          client.emit_success t('ic_calendar.entry_updated', :num => ICCalendar.number_for(entry))
        end
      end

      private

      def clear_requested?
        [ "-", "none", "clear" ].include?(self.value.downcase)
      end

      def no_start_rule
        { rule_month: 0, rule_weekday: 0, rule_nth: 0 }
      end

      def no_end_rule
        { end_rule_month: 0, end_rule_weekday: 0, end_rule_nth: 0 }
      end

      def updates_for(entry)
        case self.field
        when "name", "title"
          if self.value.blank? || clear_requested?
            client.emit_failure t('ic_calendar.missing_title')
            return nil
          end
          { title: self.value.squeeze(" ") }

        when "start"
          date = ICCalendar.parse_date(self.value)
          if !date
            client.emit_failure t('ic_calendar.invalid_date', :format => ICCalendar.date_format_help)
            return nil
          end
          { start_date: date }.merge(no_start_rule)

        when "end"
          return { end_date: nil }.merge(no_end_rule) if clear_requested?

          date = ICCalendar.parse_date(self.value)
          if !date
            client.emit_failure t('ic_calendar.invalid_date', :format => ICCalendar.date_format_help)
            return nil
          end
          { end_date: date }.merge(no_end_rule)

        when "description", "desc"
          { description: clear_requested? ? nil : self.value }

        when "category"
          return { category: nil } if clear_requested?

          category = ICCalendar.validate_category(self.value)
          if !category
            client.emit_failure t('ic_calendar.invalid_category',
              :category => self.value, :categories => ICCalendar.category_keys.join(", "))
            return nil
          end
          { category: category }

        when "repeat"
          value = self.value.downcase
          if %w[no false off one-time once].include?(value)
            return no_start_rule.merge(no_end_rule).merge(repeats_annually: false)
          end
          return { repeats_annually: true } if %w[yes true on annual yearly].include?(value)
          client.emit_failure t('ic_calendar.invalid_repeat')
          nil

        when "rule", "startrule"
          return no_start_rule if clear_requested?

          rule = ICCalendar.parse_rule(self.value)
          if !rule
            client.emit_failure t('ic_calendar.invalid_rule')
            return nil
          end

          updates = {
            rule_month: rule[:month],
            rule_weekday: rule[:weekday],
            rule_nth: rule[:nth],
            repeats_annually: true
          }
          start_date = ICCalendar.rule_date(rule, ICCalendar::YEAR)
          updates[:start_date] = start_date if start_date
          updates

        when "endrule"
          return no_end_rule if clear_requested?

          rule = ICCalendar.parse_rule(self.value)
          if !rule
            client.emit_failure t('ic_calendar.invalid_rule')
            return nil
          end

          end_date = ICCalendar.rule_date(rule, ICCalendar::YEAR)
          if end_date && entry.start_date && end_date < entry.start_date
            end_date = ICCalendar.rule_date(rule, ICCalendar::YEAR + 1)
          end

          updates = {
            end_rule_month: rule[:month],
            end_rule_weekday: rule[:weekday],
            end_rule_nth: rule[:nth],
            repeats_annually: true
          }
          updates[:end_date] = end_date if end_date
          updates

        else
          client.emit_failure t('ic_calendar.unknown_field', :field => self.field)
          nil
        end
      end
    end
  end
end
