module AresMUSH
  module Collectibles
    class CollectibleCreateCmd
      include CommandHandler

      attr_accessor :item_name, :description

      def parse_args
        args = cmd.parse_args(ArgParser.arg1_equals_arg2)
        self.item_name = args.arg1 ? Collectibles.clean_name(args.arg1) : nil
        self.description = args.arg2 ? args.arg2.strip : nil
      end

      def required_args
        [ self.item_name ]
      end

      def check_permissions
        return t('dispatcher.not_allowed') if !Collectibles.is_admin?(enactor)
      end

      def handle
        error = Collectibles.validate_name(self.item_name)
        if (error)
          client.emit_failure error
          return
        end

        error = Collectibles.validate_description(self.description)
        if (error)
          client.emit_failure error
          return
        end

        item = Collectible.create(name: self.item_name, description: self.description)
        client.emit_success t('collectibles.created', :name => item.name)
      end
    end
  end
end
