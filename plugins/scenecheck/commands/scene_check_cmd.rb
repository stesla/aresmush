module AresMUSH
  module SceneCheck
    class SceneCheckCmd
      include CommandHandler

      attr_accessor :days

      def parse_args
        self.days = cmd.args ? integer_arg(cmd.args) : nil
      end

      def check_can_view
        return nil if SceneCheck.can_view?(enactor)
        t('dispatcher.not_allowed')
      end

      def check_days
        return nil if !cmd.args
        return nil if self.days && self.days > 0
        t('dispatcher.invalid_syntax', :cmd => cmd.root_plus_switch)
      end

      def handle
        days = SceneCheck.sanitize_days(self.days)

        if cmd.switch && !cmd.switch_is?("warn")
          client.emit_failure t('dispatcher.invalid_syntax', :cmd => cmd.root_plus_switch)
          return
        end

        if cmd.switch_is?("warn")
          count = SceneCheck.send_warnings(days, enactor, client)
          if count.nil?
            return
          elsif count == 0
            client.emit_ooc t('scenecheck.warn_none', :days => days)
          else
            client.emit_success t('scenecheck.warn_sent', :count => count)
          end
          return
        end

        entries = SceneCheck.report(days)
        template = SceneCheckTemplate.new(entries, days, enactor)
        client.emit template.render
      end
    end
  end
end
