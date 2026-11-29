module AresMUSH
  module Henshin
    class HenshinAdminDeleteFormRequestHandler
      def handle(request)
        error = Website.check_login(request)
        return error if error
        return { error: t('henshin.not_approved') } if !Henshin.can_use?(request.enactor)

        char = Character[request.args['id']]
        return { error: t('webportal.not_found') } if !char

        if !Henshin.can_manage?(request.enactor, char)
          return { error: t('dispatcher.not_allowed') }
        end

        error = Henshin.delete_form(char, request.args['name'])
        return { error: error } if error

        Henshin.build_web_data(char)
      end
    end
  end
end
