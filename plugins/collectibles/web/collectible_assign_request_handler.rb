module AresMUSH
  module Collectibles
    class CollectibleAssignRequestHandler
      def handle(request)
        return { error: t('collectibles.login_required') } if !request.enactor
        return { error: t('collectibles.not_allowed') } if !Collectibles.is_admin?(request.enactor)

        item = Collectibles.find_from_request(request)
        return { error: t('collectibles.not_found_by_id') } if !item

        char_name = Collectibles.arg(request, :character).to_s.strip
        if char_name.blank?
          Collectibles.assign(item, nil)
          return { success: true }
        end

        char = Character.find_one_by_name(char_name)
        if !char
          return { error: t('collectibles.character_not_found', :name => char_name) }
        end

        Collectibles.assign(item, char)
        { success: true }
      end
    end
  end
end
