module AresMUSH
  module Henshin
    class HenshinAdminSaveFormRequestHandler
      def handle(request)
        error = Website.check_login(request)
        return error if error
        return { error: t('henshin.not_approved') } if !Henshin.can_use?(request.enactor)

        char = Character[request.args['id']]
        return { error: t('webportal.not_found') } if !char

        if !Henshin.can_manage?(request.enactor, char)
          return { error: t('dispatcher.not_allowed') }
        end

        form_data = request.args['form'] || {}
        original_name = request.args['original_name']

        errors = Henshin.save_form(char, form_data, original_name)
        return { error: errors.join(" ") } if errors.any?

        Henshin.build_web_data(char)
      end
    end
  end
end
