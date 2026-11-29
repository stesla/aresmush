module AresMUSH
  module SceneCheck
    SECONDS_PER_DAY = 86400

    def self.permission_name
      "manage_scene_activity"
    end

    def self.can_view?(actor)
      return false if !actor
      actor.has_permission?(permission_name)
    end

    def self.default_days
      days = Global.read_config("scenecheck", "days").to_i
      days > 0 ? days : 30
    end

    def self.sanitize_days(days)
      days = days.to_i
      days > 0 ? days : default_days
    end

    def self.include_npcs?
      Global.read_config("scenecheck", "include_npcs") == true
    end

    def self.include_unapproved?
      Global.read_config("scenecheck", "include_unapproved") == true
    end

    def self.exempt_roles
      (Global.read_config("scenecheck", "exempt_roles") || [])
        .map { |r| r.to_s.downcase }
    end

    def self.exempt_characters
      (Global.read_config("scenecheck", "exempt_characters") || [])
        .map { |n| n.to_s.strip.downcase }
    end

    def self.grace_days
      days = Global.read_config("scenecheck", "new_char_grace_days").to_i
      days > 0 ? days : 0
    end

    def self.within_grace?(char)
      return false if grace_days == 0
      return false if !char.respond_to?(:approved_at)
      approved_at = char.approved_at
      return false if !approved_at
      (Time.now - approved_at) < (grace_days * SECONDS_PER_DAY)
    end

    def self.reportable_characters
      Character.all.select { |c| reportable?(c) }
    end

    def self.reportable?(char)
      return false if !char
      return false if char.is_npc? && !include_npcs?
      return false if !char.is_approved? && !include_unapproved?
      return false if exempt_characters.include?(char.name.to_s.downcase)
      return false if exempt_roles.any? { |role| char.has_role?(role) }
      true
    end

    def self.completed_scenes
      Scene.find(completed: true).to_a.reject { |s| s.in_trash }
    end

    def self.scene_characters(scene)
      chars = scene.participants.to_a
      chars << scene.owner if scene.owner
      chars.uniq
    end

    def self.last_completed_scene_dates
      dates = {}
      completed_scenes.each do |scene|
        date = scene.date_completed || scene.updated_at
        next if !date

        scene_characters(scene).each do |char|
          if dates[char.id].nil? || date > dates[char.id]
            dates[char.id] = date
          end
        end
      end
      dates
    end

    def self.report(days = nil)
      days = sanitize_days(days)
      cutoff = Time.now - (days * SECONDS_PER_DAY)
      last_scene_dates = last_completed_scene_dates

      entries = reportable_characters.map do |char|
        last_completed = last_scene_dates[char.id]
        {
          char: char,
          last_completed: last_completed,
          days_since: last_completed ? ((Time.now - last_completed) / SECONDS_PER_DAY).floor : nil
        }
      end

      entries = entries.reject { |e| e[:last_completed].nil? && within_grace?(e[:char]) }
      entries = entries.select { |e| e[:last_completed].nil? || e[:last_completed] < cutoff }
      entries.sort_by { |e| e[:last_completed] || Time.at(0) }
    end

    def self.web_data(entry, viewer)
      char = entry[:char]
      {
        id: char.id,
        name: char.name,
        npc: char.is_npc? ? true : false,
        approved: char.is_approved? ? true : false,
        last_scene: entry[:last_completed] ? OOCTime.local_short_timestr(viewer, entry[:last_completed]) : nil,
        last_scene_date: entry[:last_completed] ? entry[:last_completed].strftime("%Y-%m-%d") : nil,
        days_since: entry[:days_since],
        never: entry[:last_completed].nil?
      }
    end

    def self.warning_subject
      Global.read_config("scenecheck", "warning_subject") || "Scene Activity Reminder"
    end

    def self.warning_message(days, count)
      message = Global.read_config("scenecheck", "warning_message") || ""
      message.gsub("%{days}", days.to_s).gsub("%{count}", count.to_s)
    end

    def self.send_warnings(days, enactor, client = nil)
      entries = report(days)
      return 0 if entries.empty?

      names = entries.map { |e| e[:char].name }
      sent = Mail.send_mail(names, warning_subject, warning_message(days, names.size), client, enactor)
      sent ? names.size : nil
    end
  end
end
