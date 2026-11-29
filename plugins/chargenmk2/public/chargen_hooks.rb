module AresMUSH
  module Chargenmk2

    module CustomCharFieldsHooks
      def get_fields_for_chargen(char)
        fields = super || {}
        return fields if !defined?(Chargenmk2)
        fields.merge(Chargenmk2.chargen_fields(char))
      end

      def save_fields_from_chargen(char, chargen_data)
        errors = super
        errors = [] if !errors.is_a?(Array)
        return errors if !defined?(Chargenmk2)
        errors + Chargenmk2.save_from_chargen(char, chargen_data)
      end
    end

    module ChargenReviewHooks
      def custom_app_review(char)
        review = super
        return review if !defined?(Chargenmk2)

        ours = Chargenmk2.app_review(char)
        [ review, ours ].compact.reject { |r| r.blank? }.join("%R")
      end
    end

    module ChargenInfoHooks
      def handle(request)
        info = super
        return info if !info.is_a?(Hash) || !defined?(Chargenmk2)

        info.merge(
          daily_footprint_blurb: Chargenmk2.blurb(:daily_footprint),
          civilian_life_blurb: Chargenmk2.blurb(:civilian_life),
          magical_kit_blurb: Chargenmk2.blurb(:magical_kit),
          ooc_notes_blurb: Chargenmk2.blurb(:ooc_notes),
          hide_misc_tab: Chargenmk2.hide_misc_tab?
        )
      end
    end

    def self.hook_once(target, hook_module, singleton)
      return if !hook_module.name

      owner = singleton ? target.singleton_class : target
      marker = "@chargenmk2_hooked_#{hook_module.name.gsub('::', '_').downcase}"

      return if owner.instance_variable_defined?(marker)

      owner.prepend(hook_module)
      owner.instance_variable_set(marker, true)
    end

    def self.install_hooks
      return if !defined?(AresMUSH::Profile::CustomCharFields)

      custom_fields = AresMUSH::Profile::CustomCharFields
      hook_once(custom_fields, CustomCharFieldsHooks, true)

      if (defined?(CustomCharFieldsViewHooks))
        hook_once(custom_fields, CustomCharFieldsViewHooks, true)
      end

      if (defined?(ProfileEditHooks))
        hook_once(custom_fields, ProfileEditHooks, true)
      end

      return if !defined?(AresMUSH::Chargen)

      chargen = AresMUSH::Chargen
      hook_once(chargen, ChargenReviewHooks, true)

      if (defined?(ChargenProfileHooks))
        hook_once(chargen, ChargenProfileHooks, true)
      end

      if (defined?(ProfileEditDataHooks))
        hook_once(chargen, ProfileEditDataHooks, true)
      end

      return if !defined?(AresMUSH::Chargen::ChargenInfoRequestHandler)

      hook_once(AresMUSH::Chargen::ChargenInfoRequestHandler, ChargenInfoHooks, false)
    end
  end
end
