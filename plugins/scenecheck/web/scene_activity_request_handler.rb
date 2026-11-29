module AresMUSH
  module SceneCheck
    class SceneActivityRequestHandler
      def handle(request)
        enactor = request.enactor

        error = Website.check_login(request)
        return error if error

        if !SceneCheck.can_view?(enactor)
          return { error: t('dispatcher.not_allowed') }
        end

        days = SceneCheck.sanitize_days(request.args['days'])
        entries = SceneCheck.report(days)

        {
          days: days,
          default_days: SceneCheck.default_days,
          chars: entries.map { |entry| SceneCheck.web_data(entry, enactor) }
        }
      end
    end
  end
end
