module AresMUSH
  module Henshin
    class HenshinDeleteCmd
      include CommandHandler

      def handle
        form_name = trim_arg(cmd.args)
        if form_name.blank?
          client.emit_failure t('henshin.delete_usage')
          return
        end

        error = Henshin.delete_form(enactor, form_name)
        if error
          client.emit_failure error
          return
        end

        client.emit_success t('henshin.form_deleted', :name => form_name)
      end
    end
  end
end
