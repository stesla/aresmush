module AresMUSH
  module Henshin
    class HenshinResetCmd
      include CommandHandler

      def handle
        if !Henshin.has_active_form?(enactor)
          client.emit_ooc t('henshin.not_transformed')
          return
        end

        Henshin.deactivate(enactor)
        client.emit_success t('henshin.reverted')
      end
    end
  end
end
