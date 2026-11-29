module AresMUSH
  module ICCalendar
    class ICCalendarRequestHandler
      def handle(request)
        error = Website.check_login(request, true)
        return error if error

        entries = ICCalendar.sorted_entries

        category = request.args['category'].to_s.strip
        if !category.blank?
          entries = entries.select { |e| e.category.to_s == category }
        end

        {
          today: ICCalendar.today.strftime("%m-%d"),
          month: ICCalendar.today.month,
          month_names: ICCalendar.month_name_list,
          can_manage: ICCalendar.can_manage?(request.enactor),
          categories: ICCalendar.category_list,
          entries: entries.map { |e| ICCalendar.web_data(e) }
        }
      end
    end
  end
end
