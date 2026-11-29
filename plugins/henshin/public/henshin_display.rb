module AresMUSH

  if defined?(AresMUSH::PoseFormatter)
    module PoseFormatter
      class << self
        unless method_defined?(:henshin_original_format)
          alias_method :henshin_original_format, :format
        end

        def format(name, msg)
          char = Character.find_one_by_name(name)
          if char && (Henshin.has_active_form?(char) || Henshin.true_color(char))
            name = Henshin.display_name(char)
          end
          henshin_original_format(name, msg)
        end
      end
    end
  end

  if defined?(AresMUSH::Demographics)
    module Demographics
      class << self
        unless method_defined?(:henshin_original_name_and_nickname)
          alias_method :henshin_original_name_and_nickname, :name_and_nickname
        end

        def name_and_nickname(char)
          if char && Henshin.has_active_form?(char)
            return Henshin.plain_name(char)
          end
          henshin_original_name_and_nickname(char)
        end
      end
    end
  end

  if defined?(AresMUSH::Describe::CharacterTemplate)
    module Describe
      class CharacterTemplate
        unless method_defined?(:henshin_original_char_name)
          alias_method :henshin_original_char_name, :char_name
        end

        def char_name
          if Henshin.has_active_form?(@char) || Henshin.true_color(@char)
            return Henshin.display_name(@char)
          end
          henshin_original_char_name
        end
      end
    end
  end

  if defined?(AresMUSH::Describe::RoomTemplate)
    module Describe
      class RoomTemplate
        unless method_defined?(:henshin_original_char_name)
          alias_method :henshin_original_char_name, :char_name
        end

        def char_name(char)
          if Henshin.has_active_form?(char) || Henshin.true_color(char)
            return Henshin.display_name(char)
          end
          henshin_original_char_name(char)
        end
      end
    end
  end

  if defined?(AresMUSH::Character)
    class Character
      class << self
        unless method_defined?(:henshin_original_find_one_by_name)
          alias_method :henshin_original_find_one_by_name, :find_one_by_name
        end

        unless method_defined?(:henshin_original_find_any_by_name)
          alias_method :henshin_original_find_any_by_name, :find_any_by_name
        end

        def find_one_by_name(name_or_id)
          henshin_original_find_one_by_name(name_or_id) || Henshin.find_by_form_name(name_or_id)
        end

        def find_any_by_name(name_or_id)
          found = henshin_original_find_any_by_name(name_or_id)
          return found if found && found.any?
          owner = Henshin.find_by_form_name(name_or_id)
          owner ? [owner] : found
        end
      end
    end
  end

  if defined?(AresMUSH::VisibleTargetFinder)
    class VisibleTargetFinder
      class << self
        unless method_defined?(:henshin_original_find)
          alias_method :henshin_original_find, :find
        end

        def find(name, viewer)
          result = henshin_original_find(name, viewer)
          return result if result.found?

          char = Henshin.find_in_room_by_form_name(name, viewer ? viewer.room : nil)
          char ? FindResult.new(char, nil) : result
        end
      end
    end
  end

  if defined?(AresMUSH::OnlineCharFinder)
    class OnlineCharFinder
      class << self
        unless method_defined?(:henshin_original_exact_match?)
          alias_method :henshin_original_exact_match?, :exact_match?
          alias_method :henshin_original_partial_match?, :partial_match?
        end

        def exact_match?(char, name)
          return true if henshin_original_exact_match?(char, name)
          form = Henshin.active_form(char)
          form && form['name'].to_s.upcase == name.to_s.upcase
        end

        def partial_match?(char, name)
          return true if henshin_original_partial_match?(char, name)
          form = Henshin.active_form(char)
          form && form['name'].to_s.upcase.start_with?(name.to_s.upcase)
        end
      end
    end
  end

  if defined?(AresMUSH::Who) && AresMUSH::Who.respond_to?(:custom_who_field)
    module Who
      class << self
        unless method_defined?(:henshin_original_custom_who_field)
          alias_method :henshin_original_custom_who_field, :custom_who_field
        end

        def custom_who_field(char, field_type, value, width)
          if field_type.to_s.downcase == 'henshin'
            name = Henshin.active_form_name(char).to_s
            return name[0, width.to_i].to_s.ljust(width.to_i)
          end

          if field_type.to_s.downcase == 'true_name'
            name = char.name.to_s
            return name[0, width.to_i].to_s.ljust(width.to_i)
          end

          henshin_original_custom_who_field(char, field_type, value, width)
        end
      end
    end
  end

  module Henshin
    def self.install_core_patches
      return if !defined?(AresMUSH::Profile)
      return if @core_patches_installed
      @core_patches_installed = true

      AresMUSH::Profile.singleton_class.class_eval do
        unless method_defined?(:henshin_original_profile_title)
          alias_method :henshin_original_profile_title, :profile_title
        end

        def profile_title(char)
          if char && Henshin.has_active_form?(char)
            return Henshin.plain_name(char)
          end
          henshin_original_profile_title(char)
        end
      end
    end

    install_core_patches
  end
end
