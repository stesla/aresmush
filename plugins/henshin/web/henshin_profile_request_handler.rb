module AresMUSH
  module Henshin
    class HenshinProfileRequestHandler
      def handle(request)
        error = Website.check_login(request, true)
        return error if error

        char = Character.find_one_by_name(request.args['id'])
        return { error: t('webportal.not_found') } if !char

        Henshin.build_profile_data(char)
      end
    end
  end
end
