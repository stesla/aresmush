module AresMUSH
  module Collectibles

    def self.player_roles
      Global.read_config("collectibles", "player_roles") || []
    end

    def self.admin_roles
      Global.read_config("collectibles", "admin_roles") || [ "admin" ]
    end

    MAX_NAME_LENGTH = 40
    MAX_DESCRIPTION_LENGTH = 2000

    def self.is_admin?(char)
      return false if !char
      return false if !char.is_approved?
      char.has_any_role?(self.admin_roles)
    end

    def self.can_use?(char)
      return false if !char
      return false if !char.is_approved?
      return true if self.is_admin?(char)

      roles = self.player_roles
      return true if roles.empty?
      char.has_any_role?(roles)
    end

    def self.clean_name(name)
      return nil if name.nil?

      cleaned = name.to_s.gsub(/\e\[[0-9;]*[a-zA-Z]/, "")
      cleaned = cleaned.gsub(/%%/, "\u0000")
      cleaned = cleaned.gsub(/%x./, "")
      cleaned = cleaned.gsub(/%[a-zA-Z]/, "")
      cleaned = cleaned.tr("\u0000", "%")
      cleaned.gsub(/\s+/, " ").strip
    end

    def self.validate_description(description)
      return nil if description.to_s.length <= MAX_DESCRIPTION_LENGTH
      t('collectibles.description_too_long', :max => MAX_DESCRIPTION_LENGTH)
    end

    def self.items
      Collectible.sorted
    end

    def self.find_item(name)
      Collectible.find_by_name(self.clean_name(name))
    end

    def self.find_item_by_id(id)
      return nil if id.blank?
      Collectible[id.to_s]
    end

    def self.find_from_request(request)
      item = self.find_item_by_id(self.arg(request, :id))
      return item if item
      self.find_item(self.arg(request, :name).to_s)
    end

    def self.validate_name(name, existing = nil)
      name = self.clean_name(name)
      return t('collectibles.name_required') if name.blank?
      return t('collectibles.name_too_long') if name.length > MAX_NAME_LENGTH

      found = self.find_item(name)
      return nil if !found
      return nil if existing && found.id == existing.id
      t('collectibles.name_in_use')
    end

    def self.set_holder(item, char)
      item.update(holder_id: char ? char.id : nil)
    end

    def self.holder_char(item)
      return nil if item.holder_id.blank?
      char = item.holder
      return nil if !char || char.name.blank?
      char
    end

    def self.holder_name(item)
      char = self.holder_char(item)
      char ? char.name : nil
    end

    def self.holder_display(item)
      self.holder_name(item) || t('collectibles.unclaimed')
    end

    def self.list_line(item, width = 30)
      "#{item.name[0, width].ljust(width)} #{self.holder_display(item)}"
    end

    def self.claim(item, char)
      return t('collectibles.already_yours', :name => item.name) if item.held_by?(char)
      if self.holder_name(item)
        return t('collectibles.already_held', :name => item.name, :holder => self.holder_display(item))
      end

      self.set_holder(item, char)
      nil
    end

    def self.release(item, char)
      return t('collectibles.not_held', :name => item.name) if !self.holder_name(item)
      if !self.is_admin?(char) && !item.held_by?(char)
        return t('collectibles.not_yours', :name => item.name)
      end

      self.set_holder(item, nil)
      nil
    end

    def self.assign(item, char)
      self.set_holder(item, char)
      nil
    end

    def self.item_data(item, viewer)
      holder = self.holder_name(item)
      {
        id: item.id,
        name: item.name,
        description: item.description.to_s,
        holder: holder,
        available: holder.nil?,
        held_by_me: item.held_by?(viewer)
      }
    end

    def self.arg(request, name)
      args = request.args || {}
      args[name] || args[name.to_s]
    end
  end
end
