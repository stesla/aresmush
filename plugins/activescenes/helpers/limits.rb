module AresMUSH
  module ActiveScenes
    def self.config
      Global.read_config("activescenes") || {}
    end

    def self.enabled?
      config['enabled'] != false
    end

    def self.max_scenes
      (config['max_active_scenes'] || 1).to_i
    end

    def self.count_alts?
      config['count_alts'] != false
    end

    def self.check_creation?
      config['check_scene_creation'] != false
    end

    def self.check_joining?
      config['check_scene_joining'] != false
    end

    def self.count_room_presence?
      config['count_room_presence'] != false
    end

    def self.log_blocked_attempts?
      config['log_blocked_attempts'] != false
    end

    def self.exempt_scene_types
      (config['exempt_scene_types'] || []).map { |s| s.to_s.downcase }
    end

    def self.exempt_characters
      (config['exempt_characters'] || []).map { |s| s.to_s.downcase }
    end

    def self.bypass_permission
      config['bypass_permission'].to_s.strip
    end

    def self.counted_chars(char)
      return [] if !char
      return [char] if !count_alts?
      alts = AresCentral.play_screen_alts(char)
      alts.is_a?(Array) ? alts.compact : [char]
    end

    def self.exempt_scene_type?(scene_type)
      return false if scene_type.blank?
      exempt_scene_types.include?(scene_type.to_s.downcase)
    end

    def self.bypassed?(chars)
      return true if chars.any? { |c| exempt_characters.include?(c.name.to_s.downcase) }
      permission = bypass_permission
      return false if permission.blank?
      chars.any? { |c| c.has_permission?(permission) }
    end

    def self.counts_for?(scene, chars)
      return false if exempt_scene_type?(scene.scene_type)
      return true if scene.owner && chars.include?(scene.owner)
      return true if (scene.participants.to_a & chars).any?
      return false if !count_room_presence?
      room = scene.room
      return false if !room
      chars.any? { |c| c.room == room }
    end

    def self.active_scenes(char)
      chars = counted_chars(char)
      return [] if chars.empty?
      Scene.all.select { |scene| !scene.completed && counts_for?(scene, chars) }
    end

    def self.check_limit(char, scene_type, action)
      return nil if !enabled?
      chars = counted_chars(char)
      return nil if chars.empty?
      return nil if bypassed?(chars)
      return nil if exempt_scene_type?(scene_type)

      max = max_scenes
      count = active_scenes(char).count
      return nil if count < max

      if (log_blocked_attempts?)
        Global.logger.info "Scene limit: #{char.name} blocked from #{action} (#{count}/#{max} active scenes)."
      end

      message = t('activescenes.at_limit', :count => count, :max => max)
      message = "#{message} #{t('activescenes.alts_counted')}" if count_alts?
      message
    end

    def self.check_new_scene(char, scene_type, action = "starting a scene")
      return nil if !enabled? || !check_creation?
      check_limit(char, scene_type, action)
    end

    def self.check_join_scene(char, scene)
      return nil if !enabled? || !check_joining?
      return nil if !scene || scene.completed

      chars = counted_chars(char)
      return nil if chars.empty?
      return nil if counts_for?(scene, chars)

      check_limit(char, scene.scene_type, "joining scene #{scene.id}")
    end
  end
end
