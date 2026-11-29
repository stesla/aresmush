module AresMUSH
  module Henshin
    class HenshinDeleteFormRequestHandler
      def handle(request)
        error = Website.check_login(request)
        return error if error
        return { error: t('henshin.not_approved') } if !Henshin.can_use?(request.enactor)

        char = request.enactor
        name = request.args['name']

        error = Henshin.delete_form(char, name)
        return { error: error } if error

        Henshin.build_web_data(char)
      end
    end
  end
end
