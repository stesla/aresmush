module AresMUSH
  module Henshin
    class HenshinSwitchCmd
      include CommandHandler

      attr_accessor :form_name

      def parse_args
        self.form_name = cmd.args ? trim_arg(cmd.args) : nil
      end

      def handle
        if Henshin.base_form_reference?(enactor, self.form_name)
          if !Henshin.has_active_form?(enactor)
            client.emit_ooc t('henshin.not_transformed')
            return
          end

          Henshin.deactivate(enactor)
          client.emit_success t('henshin.reverted')
          return
        end

        error = Henshin.activate(enactor, self.form_name)
        if error
          client.emit_failure error
          return
        end

        form = Henshin.active_form(enactor)
        client.emit_success t('henshin.switched', :name => Henshin.form_display_name(form))
        client.emit_ooc t('henshin.switched_ooc', :true_name => enactor.name)
      end
    end
  end
end
