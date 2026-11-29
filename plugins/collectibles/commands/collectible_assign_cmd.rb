module AresMUSH
  module Collectibles
    class CollectibleAssignCmd
      include CommandHandler

      attr_accessor :item_name, :char_name

      def parse_args
        args = cmd.parse_args(ArgParser.arg1_equals_arg2)
        self.item_name = args.arg1 ? args.arg1.strip : nil
        self.char_name = args.arg2 ? titlecase_arg(args.arg2) : nil
      end

      def required_args
        [ self.item_name, self.char_name ]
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

        ClassTargetFinder.with_a_character(self.char_name, client, enactor) do |model|
          Collectibles.assign(item, model)
          client.emit_success t('collectibles.assigned', :name => item.name, :holder => model.name)
        end
      end
    end
  end
end
