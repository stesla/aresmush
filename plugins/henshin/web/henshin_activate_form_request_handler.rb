module AresMUSH
  module Henshin
    class HenshinActivateFormRequestHandler
      def handle(request)
        error = Website.check_login(request)
        return error if error

        char_id = request.args['char_id'].to_s
        char = char_id.blank? ? request.enactor : Character[char_id]
        return { error: t('webportal.not_found') } if !char
        return { error: t('dispatcher.not_allowed') } if !Henshin.can_operate?(request.enactor, char)
        return { error: t('henshin.not_approved') } if !Henshin.can_use?(char)

        name = request.args['name']

        if name.to_s.strip.blank?
          Henshin.deactivate(char)
        else
          error = Henshin.activate(char, name)
          return { error: error } if error
        end

        Henshin.build_web_data(char)
      end
    end
  end
end
