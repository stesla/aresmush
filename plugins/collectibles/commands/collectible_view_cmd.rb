module AresMUSH
  module Collectibles
    class CollectibleViewCmd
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

        lines = []
        description = item.description.to_s.strip
        if description.empty?
          lines << t('collectibles.no_description')
        else
          description.split("\n").each { |line| lines << line }
        end
        lines << ""
        lines << t('collectibles.held_by', :holder => Collectibles.holder_display(item))

        template = BorderedDisplayTemplate.new lines.join("%r"), t('collectibles.item_title', :name => item.name)
        client.emit template.render
      end
    end
  end
end
