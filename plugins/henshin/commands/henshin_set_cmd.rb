module AresMUSH
  module Henshin
    class HenshinSetCmd
      include CommandHandler

      attr_accessor :form_name, :field, :value

      def parse_args
        return if !cmd.args
        form_arg, assignment = cmd.args.split("=", 2)
        self.form_name = trim_arg(form_arg)
        return if !assignment

        field_arg, value_arg = assignment.split("/", 2)
        self.field = field_arg.to_s.strip.downcase
        self.value = value_arg
      end

      def handle
        if self.form_name.blank? || self.field.blank?
          client.emit_failure t('henshin.set_usage')
          return
        end

        form = Henshin.form_for_reference(enactor, self.form_name)
        if !form
          client.emit_failure t('henshin.no_such_form', :name => self.form_name)
          return
        end

        errors = Henshin.set_form_field(enactor, form['name'], self.field, self.value)
        if errors.any?
          client.emit_failure errors.join(" ")
          return
        end

        updated = Henshin.form(enactor, self.field == 'name' ? self.value.to_s.strip : form['name'])
        client.emit_success t('henshin.form_updated', :name => updated ? updated['name'] : form['name'])
      end
    end
  end
end
