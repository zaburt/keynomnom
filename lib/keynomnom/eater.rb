# frozen_string_literal: true

module Keynomnom
  class Eater
    VALUES = { 0 => "release", 1 => "press", 2 => "repeat" }.freeze

    # dry_run: read the keyboard without grabbing it or emitting anything;
    # decisions are only reported (implies debug output).
    def initialize(device:, filter:, timeout: nil, dry_run: false, debug: false, log: $stderr)
      @device = device
      @filter = filter
      @timeout = timeout
      @dry_run = dry_run
      @debug = debug || dry_run
      @log = log
    end

    def run
      src = File.open(@device, "rb")
      ui = nil
      @key_events = 0
      @started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      @log.puts("[keynomnom] #{@dry_run ? "watching" : "eating keys on"} #{Devices.name_of(@device) || "unknown device"} (#{@device})")
      unless @dry_run
        src.ioctl(Evdev::EVIOCGRAB, 1)
        debug "grabbed #{@device}"
        ui = Evdev::VirtualKeyboard.new
        debug "virtual keyboard created"
      end
      debug "dry run: nothing is grabbed, dropped or emitted" if @dry_run
      deadline = @timeout && Process.clock_gettime(Process::CLOCK_MONOTONIC) + @timeout

      begin
        until @filter.quit?
          break if deadline && Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
          unless IO.select([src], nil, nil, 0.5)
            warn_silent
            next
          end

          src.readpartial(Evdev::EVENT_SIZE * 64).scan(/.{#{Evdev::EVENT_SIZE}}/m).each do |chunk|
            handle(Evdev.parse(chunk), chunk, ui)
          end
        end
        debug(@filter.quit? ? "quit combo pressed" : "timeout reached")
      ensure
        if ui
          src.ioctl(Evdev::EVIOCGRAB, 0) rescue nil
          ui.close
          debug "released grab, virtual keyboard destroyed"
        end
        src.close
      end
    end

    private

    def handle(ev, chunk, ui)
      unless ev.type == Evdev::EV_KEY
        ui&.write(chunk)
        return
      end

      @key_events += 1
      was_safe = @filter.safe
      forward = @filter.forward?(ev.code, ev.value)
      debug format("%-7s %-10s (%d) -> %s", VALUES.fetch(ev.value, ev.value), Keys.name_for(ev.code), ev.code,
                   forward ? "forward" : "DROP")
      debug "safe mode #{@filter.safe ? "ON" : "OFF"}" if was_safe != @filter.safe
      ui.write(chunk) if forward && ui
    end

    def warn_silent
      return if @warned || @key_events > 0 || Process.clock_gettime(Process::CLOCK_MONOTONIC) - @started < 5

      @warned = true
      @log.puts("[keynomnom] no key events from #{@device} after 5s; wrong device? run with --list to see keyboards")
    end

    def debug(msg)
      @log.puts("[keynomnom] #{msg}") if @debug
    end
  end
end
