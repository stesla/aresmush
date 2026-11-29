module AresMUSH
  module Henshin
    class FormsCmd
      include CommandHandler

      def handle
        forms = Henshin.sorted_forms(enactor)
        active = Henshin.active_form(enactor)

        base_marker = active ? " " : "%xg*%xn"
        lines = ["#{base_marker} %xh%xw0.%xn #{Henshin.base_form_display_name(enactor)} %xh%xw(#{t('henshin.base_form')})%xn"]

        lines.concat(forms.each_with_index.map do |form, index|
          marker = active && active['name'].to_s.downcase == form['name'].to_s.downcase ?
            "%xg*%xn" : " "
          shortdesc = form['shortdesc'].to_s.blank? ? "" : " - #{form['shortdesc']}"
          "#{marker} %xh%xw#{index + 1}.%xn #{Henshin.form_display_name(form)}#{shortdesc}"
        end)

        template = BorderedDisplayTemplate.new(lines.join("%r"), t('henshin.forms_title'))
        client.emit template.render
        client.emit_ooc t('henshin.no_forms') if forms.empty?
      end
    end
  end
end
