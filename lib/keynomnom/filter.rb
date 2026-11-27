# frozen_string_literal: true

module Keynomnom
  # Pure decision logic: no IO, so it can be tested without a keyboard.
  class Filter
    DEFAULT_TOGGLE = "ctrl+alt+s"
    DEFAULT_QUIT = "ctrl+alt+q"
    RELEASE = 0
    PRESS   = 1

    attr_reader :safe

    def initialize(probability: 0.3, safe_word: "unlock", rng: Random.new,
                   toggle_combo: DEFAULT_TOGGLE, quit_combo: DEFAULT_QUIT)
      @probability = probability
      @rng = rng
      @safe_word = Keys.codes_for(safe_word)
      @toggle_combo = Keys.parse_combo(toggle_combo)
      @quit_combo = Keys.parse_combo(quit_combo)
      @held = {}
      @dropped = {}
      @recent = []
      @safe = false
      @quit = false
    end

    def quit?
      @quit
    end

    # Returns true when the key event should be forwarded.
    def forward?(code, value)
      @held[code] = value != RELEASE

      if value == PRESS
        @quit = true if combo_pressed?(@quit_combo, code)
        toggle_safe if combo_pressed?(@toggle_combo, code)
        track_word(code)
        @dropped[code] = !@safe && !Keys::MODIFIERS.include?(code) && @rng.rand < @probability
      end

      # Press, autorepeat and release of one keystroke share a single decision.
      return !@dropped[code] if value != RELEASE
      !@dropped.delete(code)
    end

    private

    # Fires only when the press that completes the combo is one of its keys.
    def combo_pressed?(groups, code)
      groups.any? { |codes| codes.include?(code) } &&
        groups.all? { |codes| codes.any? { |c| @held[c] } }
    end

    def toggle_safe
      @safe = !@safe
    end

    def track_word(code)
      return if Keys::MODIFIERS.include?(code)
      @recent << code
      @recent.shift while @recent.size > @safe_word.size
      if @recent == @safe_word
        toggle_safe
        @recent.clear
      end
    end
  end
end
