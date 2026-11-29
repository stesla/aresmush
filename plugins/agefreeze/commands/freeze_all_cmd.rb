module AresMUSH
  module Agefreeze
    class FreezeAllCmd
      include CommandHandler

      def check_can_manage
        return t('dispatcher.not_allowed') if !Demographics.can_set_demographics?(enactor)
        return nil
      end

      def handle
        count = Agefreeze.freeze_all
        client.emit_success t('agefreeze.freeze_all_done', :count => count)
      end
    end
  end
end
