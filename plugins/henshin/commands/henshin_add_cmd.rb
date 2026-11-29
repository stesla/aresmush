module AresMUSH
  module Henshin
    class HenshinAddCmd
      include CommandHandler

      attr_accessor :form_name, :color

      def parse_args
        return if !cmd.args
        parts = cmd.args.split("=", 2)
        self.form_name = trim_arg(parts[0])
        self.color = parts[1] ? trim_arg(parts[1]) : nil
      end

      def handle
        if self.form_name.blank?
          client.emit_failure t('henshin.add_usage')
          return
        end

        errors = Henshin.save_form(enactor,
          'name' => self.form_name,
          'color' => self.color,
          'shortdesc' => '',
          'description' => '')
        if errors.any?
          client.emit_failure errors.join(" ")
          return
        end

        form = Henshin.form(enactor, self.form_name)
        client.emit_success t('henshin.form_added', :name => Henshin.form_display_name(form))
        client.emit_ooc t('henshin.add_hint', :name => form['name'])
      end
    end
  end
end
