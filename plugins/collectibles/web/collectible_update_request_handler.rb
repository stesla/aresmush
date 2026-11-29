module AresMUSH
  module Collectibles
    class CollectibleUpdateRequestHandler
      def handle(request)
        return { error: t('collectibles.login_required') } if !request.enactor
        return { error: t('collectibles.not_allowed') } if !Collectibles.is_admin?(request.enactor)

        item = Collectibles.find_from_request(request)
        return { error: t('collectibles.not_found_by_id') } if !item

        description = Collectibles.arg(request, :description).to_s.strip
        error = Collectibles.validate_description(description)
        return { error: error } if error

        item.update(description: description)
        { success: true }
      end
    end
  end
end
