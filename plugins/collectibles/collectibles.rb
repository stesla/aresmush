$:.unshift File.dirname(__FILE__)

module AresMUSH
  module Collectibles

    def self.plugin_dir
      File.dirname(__FILE__)
    end

    def self.shortcuts
      Global.read_config("collectibles", "shortcuts")
    end

    def self.get_cmd_handler(client, cmd, enactor)
      return nil if !cmd.root_is?("collectible")

      case cmd.switch
      when "claim"
        return CollectibleClaimCmd
      when "release"
        return CollectibleReleaseCmd
      when "create"
        return CollectibleCreateCmd
      when "edit"
        return CollectibleEditCmd
      when "delete"
        return CollectibleDeleteCmd
      when "assign"
        return CollectibleAssignCmd
      when "mine"
        return CollectiblesCmd
      when "view"
        return CollectibleViewCmd
      end

      return CollectiblesCmd if cmd.args.blank?
      CollectibleViewCmd
    end

    def self.get_event_handler(event_name)
      nil
    end

    def self.get_web_request_handler(request)
      case request.cmd
      when "collectibles"
        return CollectiblesRequestHandler
      when "collectibleClaim"
        return CollectibleClaimRequestHandler
      when "collectibleRelease"
        return CollectibleReleaseRequestHandler
      when "collectibleCreate"
        return CollectibleCreateRequestHandler
      when "collectibleUpdate"
        return CollectibleUpdateRequestHandler
      when "collectibleDelete"
        return CollectibleDeleteRequestHandler
      when "collectibleAssign"
        return CollectibleAssignRequestHandler
      end

      nil
    end
  end
end
