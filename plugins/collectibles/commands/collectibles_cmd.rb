module AresMUSH
  module Collectibles
    class CollectiblesCmd
      include CommandHandler

      def check_permissions
        return t('dispatcher.not_allowed') if !Collectibles.can_use?(enactor)
      end

      def handle
        if cmd.switch_is?("mine")
          items = Collectibles.items.select { |item| item.held_by?(enactor) }
          title = t('collectibles.mine_title')
          subtitle = t('collectibles.mine_subtitle')
          empty_message = t('collectibles.none_mine')
        else
          items = Collectibles.items
          title = t('collectibles.all_title')
          subtitle = t('collectibles.all_subtitle')
          empty_message = t('collectibles.none_defined')
        end

        text = items.empty? ? empty_message : items.map { |item| Collectibles.list_line(item) }.join("%r")

        template = BorderedDisplayTemplate.new text, title, nil, subtitle
        client.emit template.render
      end
    end
  end
end
