module AresMUSH
  module Henshin
    class HenshinNotApprovedCmd
      include CommandHandler

      def handle
        client.emit_failure t('henshin.not_approved')
      end
    end
  end
end
