module AresMUSH
  module Collectibles
    class CollectibleReleaseRequestHandler
      def handle(request)
        return { error: t('collectibles.login_required') } if !request.enactor
        return { error: t('collectibles.not_allowed') } if !Collectibles.can_use?(request.enactor)

        item = Collectibles.find_from_request(request)
        return { error: t('collectibles.not_found_by_id') } if !item

        error = Collectibles.release(item, request.enactor)
        return { error: error } if error

        { success: true }
      end
    end
  end
end
