module AresMUSH
  module Henshin
    class HenshinSaveFormRequestHandler
      def handle(request)
        error = Website.check_login(request)
        return error if error
        return { error: t('henshin.not_approved') } if !Henshin.can_use?(request.enactor)

        char = request.enactor
        form_data = request.args['form'] || {}
        original_name = request.args['original_name']

        errors = Henshin.save_form(char, form_data, original_name)
        if errors.any?
          return { error: errors.join(" ") }
        end

        Henshin.build_web_data(char)
      end
    end
  end
end
