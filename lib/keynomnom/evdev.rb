# frozen_string_literal: true

module Keynomnom
  module Evdev
    EVIOCGRAB = 0x40044590
    UI_SET_EVBIT = 0x40045564
    UI_SET_KEYBIT = 0x40045565
    UI_DEV_CREATE = 0x5501
    UI_DEV_DESTROY = 0x5502
    EV_KEY = 1

    EVENT_FORMAT = "qqSSl" # timeval sec, usec, type, code, value
    EVENT_SIZE = 24

    Event = Struct.new(:raw, :type, :code, :value)

    def self.parse(chunk)
      _sec, _usec, type, code, value = chunk.unpack(EVENT_FORMAT)
      Event.new(chunk, type, code, value)
    end

    class VirtualKeyboard
      def initialize(path = "/dev/uinput")
        @io = File.open(path, "wb")
        @io.sync = true
        @io.ioctl(UI_SET_EVBIT, EV_KEY)
        (1..255).each { |k| @io.ioctl(UI_SET_KEYBIT, k) }
        @io.write(["keynomnom".ljust(80, "\0"), 0x03, 1, 1, 1, 0].pack("a80S4L") + [0].pack("l") * 256)
        @io.ioctl(UI_DEV_CREATE)
      end

      def write(raw) = @io.write(raw)

      def close
        @io.ioctl(UI_DEV_DESTROY)
        @io.close
      end
    end
  end
end
