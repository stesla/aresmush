module AresMUSH
  module Collectibles
    class CollectibleDeleteRequestHandler
      def handle(request)
        return { error: t('collectibles.login_required') } if !request.enactor
        return { error: t('collectibles.not_allowed') } if !Collectibles.is_admin?(request.enactor)

        item = Collectibles.find_from_request(request)
        return { error: t('collectibles.not_found_by_id') } if !item

        item.delete
        { success: true }
      end
    end
  end
end
