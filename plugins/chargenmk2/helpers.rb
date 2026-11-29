module AresMUSH
  module Chargenmk2

    def self.config
      Global.read_config("chargenmk2") || {}
    end

    def self.field_keys
      [ :daily_footprint, :civilian_life, :magical_kit, :ooc_notes ]
    end

    def self.field_title(key)
      t("chargenmk2.#{key}_title")
    end

    def self.blurb(key)
      Website.format_markdown_for_html(config["#{key}_blurb"])
    end

    def self.max_length
      length = config['max_length']
      length.is_a?(Integer) ? length : 0
    end

    def self.require_fields?
      config['require_fields'] == true
    end

    def self.hide_misc_tab?
      config['hide_chargen_misc_tab'] != false
    end

    def self.can_manage?(enactor)
      enactor && Chargen.can_approve?(enactor)
    end

    def self.can_edit?(enactor, model)
      return false if !enactor
      enactor.name == model.name || can_manage?(enactor)
    end

    def self.lock_after_approval?
      config['lock_after_approval'] != false
    end

    def self.locked_after_approval?(enactor, model)
      return false if !model
      return false if !lock_after_approval?
      return false if !model.is_approved?
      return false if model.is_admin?
      !can_manage?(enactor)
    end

    def self.check_chargen_locked(enactor, model)
      return t('dispatcher.not_allowed') if !can_edit?(enactor, model)
      return nil if can_manage?(enactor)
      return t('chargenmk2.locked_after_approval') if locked_after_approval?(enactor, model)
      return t('chargen.app_in_progress') if model.chargen_locked
      nil
    end

    def self.edit_fields(char, viewer)
      fields = {}
      field_keys.each do |key|
        fields[key] = Website.format_input_for_html(char.send(key))
      end
      fields[:personapowers_locked] = locked_after_approval?(viewer, char)
      fields
    end

    def self.chargen_fields(char)
      fields = {}
      field_keys.each do |key|
        fields[key] = Website.format_input_for_html(char.send(key))
      end
      fields
    end

    def self.save_from_profile_edit(char, char_data)
      data = (char_data || {})['custom'] || (char_data || {})[:custom] || {}
      save_fields(char, data)
    end

    def self.save_from_chargen(char, chargen_data)
      data = (chargen_data || {})['custom'] || {}
      alerts = save_fields(char, data)

      if (require_fields?)
        field_keys.each do |key|
          if (char.send(key).blank?)
            alerts << t('chargenmk2.field_required', :field => field_title(key))
          end
        end
      end

      alerts
    end

    def self.save_fields(char, data)
      alerts = []

      field_keys.each do |key|
        next if !data.has_key?(key.to_s) && !data.has_key?(key)
        value = data.has_key?(key.to_s) ? data[key.to_s] : data[key]

        text = Website.format_input_for_mush(value)
        text = nil if text.blank?

        error = check_length(text)
        if (error)
          alerts << t('chargenmk2.field_too_long', :field => field_title(key), :max => max_length)
          next
        end

        char.update(key => text)
      end

      alerts
    end

    def self.sheet_values(char)
      values = {}
      field_keys.each do |key|
        values[key] = char.send(key)
      end
      values
    end

    def self.restore_sheet(char, values)
      changes = {}
      values.each do |key, value|
        changes[key] = value if char.send(key) != value
      end
      char.update(changes) if changes.any?
    end

    def self.check_length(value)
      return nil if max_length <= 0
      return nil if (value || "").length <= max_length
      t('chargenmk2.too_long', :max => max_length)
    end

    def self.sheet_sections(char)
      [
        [ field_title(:daily_footprint), char.daily_footprint ],
        [ field_title(:civilian_life), char.civilian_life ],
        [ t('chargenmk2.background_title'), char.background ],
        [ field_title(:magical_kit), char.magical_kit ],
        [ field_title(:ooc_notes), char.ooc_notes ]
      ]
    end

    def self.app_review(char)
      field_keys.map do |key|
        review_line(field_title(key), char.send(key))
      end.join("%R")
    end

    def self.review_line(title, value)
      status = value.blank? ? t('chargen.not_set') : t('chargen.ok')
      Chargen.format_review_status title, status
    end

    def self.sheet_text(char)
      formatter = MarkdownFormatter.new
      sections = []

      sheet_sections(char).each do |title, value|
        sections << "%xh#{title}%xn"
        sections << (value.blank? ? t('chargenmk2.not_set') : formatter.to_mush(value))
      end

      sections.join("%R%R")
    end
  end
end
