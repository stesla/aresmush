module AresMUSH
  module Henshin
    class HenshinAdminSaveTrueFormRequestHandler
      def handle(request)
        error = Website.check_login(request)
        return error if error
        return { error: t('henshin.not_approved') } if !Henshin.can_use?(request.enactor)

        char = Character[request.args['id']]
        return { error: t('webportal.not_found') } if !char

        if !Henshin.can_manage?(request.enactor, char)
          return { error: t('dispatcher.not_allowed') }
        end

        errors = Henshin.save_true_form(char, request.args)
        return { error: errors.join(" ") } if errors.any?

        Henshin.build_web_data(char)
      end
    end
  end
end
