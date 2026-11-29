module AresMUSH
  module Chargenmk2

    module CustomCharFieldsViewHooks
      def get_fields_for_viewing(char, viewer)
        fields = super || {}
        return fields if !defined?(Chargenmk2)

        extra = {}
        Chargenmk2.field_keys.each do |key|
          extra[key] = Website.format_markdown_for_html(char.send(key))
        end

        fields.merge(extra)
      end
    end

    module ProfileEditDataHooks
      def build_web_profile_edit_data(char, viewer, profile_manager)
        data = super || {}
        return data if !defined?(Chargenmk2)

        data.merge(Chargenmk2.edit_fields(char, viewer))
      end
    end

    module ProfileEditHooks
      def get_fields_for_editing(char, viewer)
        fields = super || {}
        return fields if !defined?(Chargenmk2)

        fields.merge(Chargenmk2.edit_fields(char, viewer))
      end

      def save_fields_from_profile_edit2(char, enactor, char_data)
        return super if !defined?(Chargenmk2)

        if (Chargenmk2.locked_after_approval?(enactor, char))
          before = Chargenmk2.sheet_values(char)
          begin
            super
          ensure
            Chargenmk2.restore_sheet(char, before)
          end
        else
          errors = super || []
          errors = [] if !errors.is_a?(Array)
          errors + Chargenmk2.save_from_profile_edit(char, char_data)
        end
      end
    end

    module ChargenProfileHooks
      def build_web_profile_data(char, viewer)
        data = super || {}
        return data if !defined?(Chargenmk2)

        key = data.key?(:background) ? :background : 'background'
        data[key] = Website.format_markdown_for_html(char.background)
        data
      end
    end

  end
end
