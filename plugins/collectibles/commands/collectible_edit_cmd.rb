module AresMUSH
  module Collectibles
    class CollectibleEditCmd
      include CommandHandler

      attr_accessor :item_name, :description

      def parse_args
        args = cmd.parse_args(ArgParser.arg1_equals_arg2)
        self.item_name = args.arg1 ? args.arg1.strip : nil
        self.description = args.arg2 ? args.arg2.strip : nil
      end

      def required_args
        [ self.item_name ]
      end

      def check_permissions
        return t('dispatcher.not_allowed') if !Collectibles.is_admin?(enactor)
      end

      def handle
        item = Collectibles.find_item(self.item_name)
        if !item
          client.emit_failure t('collectibles.not_found', :name => self.item_name)
          return
        end

        error = Collectibles.validate_description(self.description)
        if (error)
          client.emit_failure error
          return
        end

        item.update(description: self.description)
        client.emit_success t('collectibles.updated', :name => item.name)
      end
    end
  end
end
