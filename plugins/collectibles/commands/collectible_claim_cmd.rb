module AresMUSH
  module Collectibles
    class CollectibleClaimCmd
      include CommandHandler

      attr_accessor :item_name

      def parse_args
        self.item_name = cmd.args ? cmd.args.strip : nil
      end

      def required_args
        [ self.item_name ]
      end

      def check_permissions
        return t('dispatcher.not_allowed') if !Collectibles.can_use?(enactor)
      end

      def handle
        item = Collectibles.find_item(self.item_name)
        if !item
          client.emit_failure t('collectibles.not_found', :name => self.item_name)
          return
        end

        error = Collectibles.claim(item, enactor)
        if (error)
          client.emit_failure error
        else
          client.emit_success t('collectibles.claimed', :name => item.name)
        end
      end
    end
  end
end
