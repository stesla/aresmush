module AresMUSH
  module Agefreeze
    class FreezeAllCronHandler
      def on_event(event)
        return if !Agefreeze.freezeall_cron_enabled?
        return if !Cron.is_cron_match?(Agefreeze.freezeall_cron_spec, event.time)

        count = Agefreeze.freeze_all
        Global.logger.info "Agefreeze cron froze the age of #{count} character(s)."
      end
    end
  end
end
