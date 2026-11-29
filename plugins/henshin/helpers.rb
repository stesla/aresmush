module AresMUSH
  module Henshin

    def self.config(key)
      Global.read_config("henshin", key)
    end

    def self.max_forms
      (config("max_forms") || 10).to_i
    end

    def self.max_name_length
      (config("max_name_length") || 40).to_i
    end

    def self.max_shortdesc_length
      (config("max_shortdesc_length") || 300).to_i
    end

    def self.max_description_length
      (config("max_description_length") || 4000).to_i
    end

    def self.default_color
      config("default_color") || "%xh%xc"
    end

    def self.apply_form_descriptions?
      config("apply_form_descriptions") != false
    end

    def self.colors
      config("colors") || []
    end

    def self.allow_custom_colors?
      config("allow_custom_colors") != false
    end

    def self.safe_markdown(text)
      return nil if text.nil?

      source = Website.format_output_for_html(text.to_s)
      renderer = Redcarpet::Render::HTML.new(
        hard_wrap: true,
        escape_html: true,
        safe_links_only: true
      )
      Redcarpet::Markdown.new(
        renderer,
        tables: true,
        no_intra_emphasis: true,
        autolink: true,
        fenced_code_blocks: true,
        strikethrough: true
      ).render(source)
    end


    def self.forms(char)
      return {} if !char
      all = char.henshin_forms || {}
      all.select { |_, form| form.is_a?(Hash) && !form['name'].to_s.blank? }
    end

    def self.form(char, name)
      return nil if name.to_s.strip.blank?
      wanted = name.to_s.strip.downcase
      forms(char).values.find { |f| f['name'].to_s.downcase == wanted }
    end

    def self.sorted_forms(char)
      forms(char).values.sort_by { |f| f['name'].to_s.downcase }
    end

    def self.form_by_number(char, number)
      index = number.to_i
      return nil if index < 1
      sorted_forms(char)[index - 1]
    end

    def self.form_for_reference(char, reference)
      ref = reference.to_s.strip
      return nil if ref.blank?
      return form_by_number(char, ref) if ref =~ /\A\d+\z/
      form(char, ref)
    end

    def self.active_form(char)
      return nil if !char || char.henshin_active.to_s.blank?
      form(char, char.henshin_active)
    end

    def self.has_active_form?(char)
      !active_form(char).nil?
    end

    def self.form_display_name(form)
      return "" if !form
      "#{form['color']}#{form['name']}%xn"
    end

    def self.base_form_display_name(char)
      return "" if !char

      color = true_color(char)
      color ? "#{color}#{char.name}%xn" : char.name
    end

    def self.base_form_name?(char, name)
      return false if !char || name.to_s.strip.blank?
      name.to_s.strip.downcase == char.name.to_s.downcase
    end

    def self.base_form_reference?(char, reference)
      ref = reference.to_s.strip
      ref == '0' || base_form_name?(char, ref)
    end

    def self.color_hex(code)
      return '#c3c8cf' if code.to_s.strip.blank?

      palette = colors.find { |c| c['code'].to_s.downcase == code.to_s.downcase }
      return palette['preview'] if palette && !palette['preview'].to_s.blank?

      downcased = code.to_s.downcase
      bright = downcased.include?('%xh')
      letters = downcased.scan(/%x([a-z])/).flatten.reject { |l| l == 'h' || l == 'n' }
      letter = letters.last || 'w'
      map = bright ? BRIGHT_COLOR_HEX : COLOR_HEX
      map[letter] || '#c3c8cf'
    end

    COLOR_HEX = {
      'r' => '#d9534f', 'g' => '#5cb85c', 'y' => '#e0b33c', 'b' => '#6c8fe0',
      'm' => '#d06cd0', 'c' => '#56b8c4', 'w' => '#f0f0f0', 'x' => '#9aa0a6'
    }

    BRIGHT_COLOR_HEX = {
      'r' => '#ff7a76', 'g' => '#86e08a', 'y' => '#ffe07a', 'b' => '#9fb8ff',
      'm' => '#ff9be8', 'c' => '#8ef0ff', 'w' => '#ffffff', 'x' => '#c3c8cf'
    }

    def self.display_name(char)
      return "" if !char
      form = active_form(char)
      return form_display_name(form) if form

      color = true_color(char)
      return char.name if !color

      base = char.name
      if defined?(AresMUSH::Demographics) && Demographics.respond_to?(:name_and_nickname)
        demographic_name = Demographics.name_and_nickname(char)
        base = demographic_name if !demographic_name.to_s.blank?
      end
      "#{color}#{base}%xn"
    end

    def self.true_color(char)
      return nil if !char
      color = char.henshin_true_color.to_s.strip
      color.blank? ? nil : color
    end

    def self.true_form_shortdesc(char)
      return "" if !char
      if char.henshin_active.to_s.blank? || !apply_form_descriptions?
        char.shortdesc.to_s
      else
        char.henshin_base_shortdesc.to_s
      end
    end

    def self.true_form_description(char)
      return "" if !char
      if char.henshin_active.to_s.blank? || !apply_form_descriptions?
        char.description.to_s
      else
        char.henshin_base_desc.to_s
      end
    end

    def self.plain_name(char)
      return "" if !char
      form = active_form(char)
      form ? form['name'] : char.name
    end

    def self.find_by_form_name(name)
      return nil if name.to_s.strip.blank?
      wanted = name.to_s.strip.downcase
      Character.all.to_a.find do |c|
        forms(c).values.any? { |f| f['name'].to_s.downcase == wanted }
      end
    end

    def self.find_in_room_by_form_name(name, room)
      return nil if !room || name.to_s.strip.blank?
      wanted = name.to_s.strip.downcase
      room.characters.to_a.find do |c|
        form = active_form(c)
        form && form['name'].to_s.downcase == wanted
      end
    end


    def self.can_manage?(enactor, char)
      return false if !enactor || !char
      return true if enactor == char
      return true if enactor.has_permission?("manage_henshin")
      enactor.is_admin?
    end

    def self.can_use?(char)
      char && char.is_approved?
    end

    def self.can_operate?(enactor, char)
      return false if !enactor || !char
      return true if can_manage?(enactor, char)
      return AresCentral.is_alt?(enactor, char) if defined?(AresMUSH::AresCentral)

      false
    end


    def self.save_form(char, data, original_name = nil, format_description = true)
      errors = validate_form(char, data, original_name)
      return errors if errors.any?

      name = data['name'].to_s.strip
      color = data['color'].to_s.strip
      color = default_color if color.blank?
      shortdesc = data['shortdesc'].to_s.strip
      desc = format_description ? Website.format_input_for_mush(data['description'].to_s.strip) : data['description'].to_s

      stored = forms(char)
      old_key = original_name.to_s.blank? ? nil :
        stored.keys.find { |k| stored[k]['name'].to_s.downcase == original_name.to_s.strip.downcase }
      stored.delete(old_key) if old_key

      stored[name.downcase] = {
        'name' => name,
        'color' => color,
        'shortdesc' => shortdesc,
        'desc' => desc
      }
      char.update(henshin_forms: stored)

      if !char.henshin_active.to_s.blank?
        if old_key && char.henshin_active.to_s.downcase == old_key.to_s.downcase
          char.update(henshin_active: name)
          apply_active_form(char)
        elsif char.henshin_active.to_s.downcase == name.downcase
          apply_active_form(char)
        end
      end

      []
    end

    def self.delete_form(char, name)
      stored = forms(char)
      form = form_for_reference(char, name)
      return t('henshin.no_such_form', :name => name) if !form

      key = stored.keys.find { |k| stored[k]['name'].to_s.downcase == form['name'].to_s.downcase }
      was_active = !char.henshin_active.to_s.blank? &&
        char.henshin_active.to_s.downcase == stored[key]['name'].to_s.downcase
      deactivate(char) if was_active

      stored.delete(key)
      char.update(henshin_forms: stored)
      nil
    end

    def self.set_true_color(char, color)
      color = color.to_s.strip
      errors = validate_color(color)
      return errors if errors.any?

      char.update(henshin_true_color: color.blank? ? nil : color)
      []
    end

    def self.save_true_form(char, data)
      color = data.key?('color') ? data['color'].to_s.strip : true_color(char).to_s
      shortdesc = data.key?('shortdesc') ? data['shortdesc'].to_s.strip : true_form_shortdesc(char)
      desc = if data.key?('description')
        Website.format_input_for_mush(data['description'].to_s.strip)
      else
        true_form_description(char)
      end

      errors = validate_color(color)
      if shortdesc.length > max_shortdesc_length
        errors << t('henshin.shortdesc_too_long', :count => max_shortdesc_length)
      end
      if desc.length > max_description_length
        errors << t('henshin.desc_too_long', :count => max_description_length)
      end
      return errors if errors.any?

      char.update(henshin_true_color: color.blank? ? nil : color)
      if char.henshin_active.to_s.blank? || !apply_form_descriptions?
        char.update(shortdesc: shortdesc, description: desc)
      else
        char.update(henshin_base_shortdesc: shortdesc,
                    henshin_base_desc: desc)
        form = active_form(char)
        if form
          char.update(shortdesc: shortdesc) if form['shortdesc'].to_s.blank?
          char.update(description: desc) if form['desc'].to_s.blank?
        end
      end
      []
    end

    def self.set_form_field(char, form_name, field, value)
      form = form_for_reference(char, form_name)
      return [t('henshin.no_such_form', :name => form_name)] if !form

      data = {
        'name' => form['name'],
        'color' => form['color'],
        'shortdesc' => form['shortdesc'],
        'description' => form['desc']
      }
      format_description = false

      case field.to_s.downcase
      when 'name'
        data['name'] = value.to_s.strip
      when 'color'
        data['color'] = value.to_s.strip
      when 'shortdesc', 'short'
        data['shortdesc'] = value.to_s.strip
      when 'desc', 'description'
        data['description'] = value.to_s
        format_description = true
      else
        return [t('henshin.invalid_field', :fields => 'name, color, shortdesc, desc')]
      end

      save_form(char, data, form['name'], format_description)
    end


    def self.activate(char, name)
      if base_form_reference?(char, name)
        deactivate(char)
        return nil
      end

      form = form_for_reference(char, name)
      return t('henshin.no_such_form', :name => name) if !form

      if char.henshin_active.to_s.blank?
        char.update(henshin_base_shortdesc: char.shortdesc,
                    henshin_base_desc: char.description)
      end

      char.update(henshin_active: form['name'])
      apply_active_form(char)
      nil
    end

    def self.deactivate(char)
      if !char.henshin_active.to_s.blank? && apply_form_descriptions?
        char.update(shortdesc: char.henshin_base_shortdesc,
                    description: char.henshin_base_desc)
      end

      char.update(henshin_active: nil,
                  henshin_base_shortdesc: nil,
                  henshin_base_desc: nil)
      nil
    end

    def self.apply_active_form(char)
      return if !apply_form_descriptions?

      form = active_form(char)
      return if !form

      shortdesc = form['shortdesc'].to_s.blank? ? char.henshin_base_shortdesc : form['shortdesc']
      desc = form['desc'].to_s.blank? ? char.henshin_base_desc : form['desc']
      char.update(shortdesc: shortdesc, description: desc)
    end


    def self.validate_color(color)
      color = color.to_s.strip
      return [] if color.blank?

      if color !~ /\A(%x[a-zA-Z])+\z/
        return [t('henshin.invalid_color')]
      elsif !allow_custom_colors? && !colors.map { |c| c['code'] }.include?(color)
        return [t('henshin.invalid_color')]
      end

      []
    end

    def self.validate_form(char, data, original_name = nil)
      errors = []

      name = data['name'].to_s.strip
      color = data['color'].to_s.strip
      shortdesc = data['shortdesc'].to_s.strip
      desc = data['description'].to_s

      if name.blank?
        errors << t('henshin.name_required')
      else
        if name.length > max_name_length
          errors << t('henshin.name_too_long', :count => max_name_length)
        end

        if name !~ /\A[\p{Alpha}\p{Digit} '._-]+\z/
          errors << t('henshin.name_invalid_chars')
        end

        if name.downcase == char.name.to_s.downcase
          errors << t('henshin.name_is_true_name')
        end

        other_char = Character.find_one_by_name(name)
        conflict = other_char && other_char != char
        if !conflict
          conflict = Character.all.any? do |c|
            c != char && forms(c).values.any? { |f| f['name'].to_s.downcase == name.downcase }
          end
        end
        errors << t('henshin.name_taken', :name => name) if conflict

        duplicate = forms(char).values.find { |f| f['name'].to_s.downcase == name.downcase }
        renamed = !original_name.to_s.strip.blank? &&
          original_name.to_s.strip.downcase == name.downcase
        if duplicate && !renamed
          errors << t('henshin.form_exists', :name => name)
        end

        if original_name.to_s.strip.blank? && forms(char).count >= max_forms
          errors << t('henshin.max_forms', :count => max_forms)
        end
      end

      errors.concat(validate_color(color))

      if shortdesc.length > max_shortdesc_length
        errors << t('henshin.shortdesc_too_long', :count => max_shortdesc_length)
      end

      if desc.length > max_description_length
        errors << t('henshin.desc_too_long', :count => max_description_length)
      end

      errors
    end


    def self.build_web_data(char)
      active = active_form(char)
      all_forms = forms(char).values.sort_by { |f| f['name'].to_s.downcase }

      {
        character: { id: char.id.to_s, name: char.name },
        forms: all_forms.map { |f| build_web_form(char, f) },
        active_form: char.henshin_active,
        active_display_name: display_name(char),
        active_color_hex: active ? color_hex(active['color']) : nil,
        true_form_color: true_color(char),
        true_form_color_hex: color_hex(true_color(char)),
        true_form_shortdesc: true_form_shortdesc(char),
        true_form_shortdesc_html: safe_markdown(true_form_shortdesc(char)),
        true_form_description: Website.format_input_for_html(true_form_description(char)),
        transformed: !active.nil?,
        can_add: all_forms.count < max_forms,
        max_forms: max_forms,
        max_name_length: max_name_length,
        max_shortdesc_length: max_shortdesc_length,
        max_description_length: max_description_length,
        colors: colors,
        default_color: default_color,
        allow_custom_colors: allow_custom_colors?
      }
    end

    def self.build_web_form(char, form)
      {
        name: form['name'],
        color: form['color'],
        color_hex: color_hex(form['color']),
        display_name: form_display_name(form),
        shortdesc: form['shortdesc'].to_s,
        shortdesc_html: safe_markdown(form['shortdesc']),
        description: Website.format_input_for_html(form['desc']),
        description_html: safe_markdown(form['desc']),
        active: char.henshin_active.to_s.downcase == form['name'].to_s.downcase
      }
    end

    def self.build_profile_data(char)
      active = active_form(char)
      base_shortdesc = true_form_shortdesc(char)
      base_desc = true_form_description(char)
      {
        character: { id: char.id.to_s, name: char.name },
        base_form: {
          name: char.name,
          color_hex: color_hex(true_color(char)),
          shortdesc: base_shortdesc,
          shortdesc_html: safe_markdown(base_shortdesc),
          description: base_desc,
          description_html: safe_markdown(base_desc),
          active: active.nil?
        },
        forms: forms(char).values
          .sort_by { |f| f['name'].to_s.downcase }
          .map { |f| build_profile_form(char, f) },
        active_form: active ? active['name'] : nil,
        transformed: !active.nil?
      }
    end

    def self.build_profile_form(char, form)
      {
        name: form['name'],
        color_hex: color_hex(form['color']),
        shortdesc: form['shortdesc'].to_s,
        shortdesc_html: safe_markdown(form['shortdesc']),
        description: form['desc'].to_s,
        description_html: safe_markdown(form['desc']),
        active: char.henshin_active.to_s.downcase == form['name'].to_s.downcase
      }
    end
  end
end
