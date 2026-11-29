module AresMUSH
  module ExitOrder
    class ExitOrderCmd
      include CommandHandler

      attr_accessor :action, :exit_name, :position

      def parse_args
        self.action = cmd.switch ? cmd.switch.downcase : "order"
        case self.action
        when "move"
          args = cmd.parse_args(ArgParser.arg1_equals_arg2)
          self.exit_name = trim_arg(args.arg1)
          self.position = trim_arg(args.arg2)
        when "up", "down", "top", "bottom"
          self.exit_name = trim_arg(cmd.args)
        end
      end

      def required_args
        case self.action
        when "up", "down", "top", "bottom"
          [ self.exit_name ]
        when "move"
          [ self.exit_name, self.position ]
        end
      end

      def check_can_order
        return nil if self.action == "order"
        return t('exitorder.no_room') if !enactor_room
        return t('dispatcher.not_allowed') if !ExitOrder.can_order?(enactor, enactor_room)
        return nil
      end

      def handle
        if !enactor_room
          client.emit_failure t('exitorder.no_room')
          return
        end

        case self.action
        when "order"
          show_order
        when "reset"
          reset_order
        when "move"
          move_to_position
        when "up", "down", "top", "bottom"
          shift_exit
        else
          client.emit_failure t('dispatcher.invalid_syntax', :cmd => cmd.root_plus_switch)
        end
      end

      def show_order
        exits = ExitOrder.ordered_exits(enactor_room)
        if exits.empty?
          client.emit_ooc t('exitorder.no_exits')
          return
        end

        list = exits.each_with_index.map do |e, i|
          "%xh#{(i + 1).to_s.rjust(2)}.%xn #{Describe.format_exit_name(e).ljust(6)} #{e.destination_name}"
        end
        title = t('exitorder.title', :room => enactor_room.name)
        template = BorderedListTemplate.new list, title, t('exitorder.footer')
        client.emit template.render
      end

      def reset_order
        enactor_room.update(exit_order: [])
        client.emit_success t('exitorder.reset')
      end

      def shift_exit
        exit = find_exit
        return if !exit

        exits = ExitOrder.ordered_exits(enactor_room)
        index = exit_index(exits, exit)
        return if !index

        target = case self.action
          when "up" then index - 1
          when "down" then index + 1
          when "top" then 0
          when "bottom" then exits.count - 1
        end
        target = 0 if target < 0
        target = exits.count - 1 if target >= exits.count

        if target == index
          key = [ "down", "bottom" ].include?(self.action) ? 'exitorder.already_bottom' : 'exitorder.already_top'
          client.emit_ooc t(key, :name => exit.name)
          return
        end

        reorder(exits, index, target)
      end

      def move_to_position
        exit = find_exit
        return if !exit

        exits = ExitOrder.ordered_exits(enactor_room)
        if self.position !~ /^\d+$/ || self.position.to_i < 1 || self.position.to_i > exits.count
          client.emit_failure t('exitorder.invalid_position', :count => exits.count)
          return
        end

        index = exit_index(exits, exit)
        return if !index

        reorder(exits, index, self.position.to_i - 1)
      end

      def find_exit
        exit = enactor_room.get_exit(self.exit_name)
        if !exit
          client.emit_failure t('exitorder.not_an_exit', :name => self.exit_name)
        end
        exit
      end

      def exit_index(exits, exit)
        exits.index { |e| e.id.to_s == exit.id.to_s }
      end

      def reorder(exits, index, target)
        moved = exits.delete_at(index)
        exits.insert(target, moved)
        ExitOrder.save_order(enactor_room, exits)
        client.emit_success t('exitorder.moved', :name => moved.name, :position => target + 1)
      end
    end
  end
end
