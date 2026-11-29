module AresMUSH
  module Henshin
    class HenshinTrueColorCmd
      include CommandHandler

      def handle
        color = trim_arg(cmd.args)
        if color.blank?
          client.emit_failure t('henshin.truecolor_usage')
          return
        end

        errors = Henshin.set_true_color(enactor, color)
        if errors.any?
          client.emit_failure errors.join(" ")
          return
        end

        client.emit_success t('henshin.truecolor_updated', :color => color, :name => enactor.name)
      end
    end
  end
end
