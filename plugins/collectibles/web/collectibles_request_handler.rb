module AresMUSH
  module Collectibles
    class CollectiblesRequestHandler
      def handle(request)
        return { error: t('collectibles.login_required') } if !request.enactor
        return { error: t('collectibles.not_allowed') } if !Collectibles.can_use?(request.enactor)

        {
          items: Collectibles.items.map { |item| Collectibles.item_data(item, request.enactor) },
          can_manage: Collectibles.is_admin?(request.enactor)
        }
      end
    end
  end
end
