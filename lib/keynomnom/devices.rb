# frozen_string_literal: true

module Keynomnom
  module Devices
    Device = Struct.new(:name, :path, :keyboard)

    KEY_A = 30
    KEY_SPACE = 57

    def self.list(source = "/proc/bus/input/devices")
      File.read(source).split("\n\n").filter_map do |block|
        handlers = block[/^H: Handlers=(.*)$/, 1].to_s.split
        event = handlers.find { |h| h.start_with?("event") }
        next unless event && handlers.include?("kbd")

        Device.new(block[/^N: Name="(.*)"$/, 1], "/dev/input/#{event}", keyboard?(block[/^B: KEY=(.*)$/, 1]))
      end
    end

    # The KEY bitmap is space-separated 64-bit hex words, most significant first.
    def self.keyboard?(key_bitmap)
      words = key_bitmap.to_s.split.reverse.map { |w| w.to_i(16) }
      [KEY_A, KEY_SPACE].all? { |code| words[code / 64].to_i[code % 64] == 1 }
    end

    def self.name_of(path, source = "/proc/bus/input/devices")
      list(source).find { |d| d.path == File.realpath(path) }&.name
    rescue SystemCallError
      nil
    end
  end
end
