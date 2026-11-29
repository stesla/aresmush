module AresMUSH
  module Collectibles
    class CollectibleCreateRequestHandler
      def handle(request)
        return { error: t('collectibles.login_required') } if !request.enactor
        return { error: t('collectibles.not_allowed') } if !Collectibles.is_admin?(request.enactor)

        name = Collectibles.clean_name(Collectibles.arg(request, :name))
        description = Collectibles.arg(request, :description).to_s.strip

        error = Collectibles.validate_name(name)
        return { error: error } if error

        error = Collectibles.validate_description(description)
        return { error: error } if error

        Collectible.create(name: name, description: description)
        { success: true }
      end
    end
  end
end
