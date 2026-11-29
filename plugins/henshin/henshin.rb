$:.unshift File.dirname(__FILE__)

module AresMUSH
  module Henshin
    def self.plugin_dir
      File.dirname(__FILE__)
    end

    def self.shortcuts
      Global.read_config("henshin", "shortcuts") || {}
    end

    def self.get_cmd_handler(client, cmd, enactor)
      case cmd.root
      when "henshin"
        cleanup = %w[off reset revert].include?(cmd.switch) ||
          (cmd.switch.nil? && cmd.args.to_s.strip == '0')
        if enactor && !Henshin.can_use?(enactor) && !cleanup
          return HenshinNotApprovedCmd
        end

        case cmd.switch
        when nil
          return cmd.args ? HenshinSwitchCmd : FormsCmd
        when "off", "reset", "revert"
          return HenshinResetCmd
        when "list", "all"
          return FormsCmd
        when "add", "create", "new"
          return HenshinAddCmd
        when "set", "edit"
          return HenshinSetCmd
        when "delete", "remove", "del"
          return HenshinDeleteCmd
        when "truecolor", "truecolour", "defaultcolor"
          return HenshinTrueColorCmd
        end
      end

      nil
    end

    def self.get_event_handler(event_name)
      case event_name
      when "GameStartedEvent"
        return GameStartedEventHandler
      end
      nil
    end

    def self.get_web_request_handler(request)
      case request.cmd
      when "henshinForms"
        return HenshinFormsRequestHandler
      when "henshinSaveForm"
        return HenshinSaveFormRequestHandler
      when "henshinDeleteForm"
        return HenshinDeleteFormRequestHandler
      when "henshinActivateForm"
        return HenshinActivateFormRequestHandler
      when "henshinSaveTrueForm", "henshinSaveTrueColor"
        return HenshinSaveTrueFormRequestHandler
      when "henshinProfile"
        return HenshinProfileRequestHandler
      when "henshinAdminForms"
        return HenshinAdminFormsRequestHandler
      when "henshinAdminSaveForm"
        return HenshinAdminSaveFormRequestHandler
      when "henshinAdminSaveTrueForm", "henshinAdminSaveTrueColor"
        return HenshinAdminSaveTrueFormRequestHandler
      when "henshinAdminDeleteForm"
        return HenshinAdminDeleteFormRequestHandler
      end
      nil
    end
  end
end
