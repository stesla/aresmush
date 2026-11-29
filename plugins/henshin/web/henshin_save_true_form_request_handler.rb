module AresMUSH
  module Henshin
    class HenshinSaveTrueFormRequestHandler
      def handle(request)
        error = Website.check_login(request)
        return error if error
        return { error: t('henshin.not_approved') } if !Henshin.can_use?(request.enactor)

        errors = Henshin.save_true_form(request.enactor, request.args)
        return { error: errors.join(" ") } if errors.any?

        Henshin.build_web_data(request.enactor)
      end
    end
  end
end
