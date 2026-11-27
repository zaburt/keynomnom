# frozen_string_literal: true

module Keynomnom
  module Keys
    CTRL  = [29, 97].freeze
    SHIFT = [42, 54].freeze
    ALT   = [56, 100].freeze
    META  = [125, 126].freeze
    MODIFIERS = (CTRL + SHIFT + ALT + META).freeze

    LETTERS = {
      "q" => 16, "w" => 17, "e" => 18, "r" => 19, "t" => 20, "y" => 21, "u" => 22, "i" => 23,
      "o" => 24, "p" => 25, "a" => 30, "s" => 31, "d" => 32, "f" => 33, "g" => 34, "h" => 35,
      "j" => 36, "k" => 37, "l" => 38, "z" => 44, "x" => 45, "c" => 46, "v" => 47, "b" => 48,
      "n" => 49, "m" => 50
    }.freeze

    NAMED = {
      "ctrl" => CTRL, "shift" => SHIFT, "alt" => ALT, "meta" => META, "super" => META,
      "esc" => [1], "space" => [57], "enter" => [28], "tab" => [15], "backspace" => [14],
      "1" => [2], "2" => [3], "3" => [4], "4" => [5], "5" => [6],
      "6" => [7], "7" => [8], "8" => [9], "9" => [10], "0" => [11],
      "f1" => [59], "f2" => [60], "f3" => [61], "f4" => [62], "f5" => [63], "f6" => [64],
      "f7" => [65], "f8" => [66], "f9" => [67], "f10" => [68], "f11" => [87], "f12" => [88]
    }.freeze

    # "ctrl+alt+s" => [[29, 97], [56, 100], [31]]; each group is satisfied by any one of its codes.
    def self.parse_combo(spec)
      parts = spec.downcase.split("+").map(&:strip)
      raise ArgumentError, "empty combo" if parts.empty? || parts.any?(&:empty?)
      parts.map do |name|
        NAMED[name] || (LETTERS[name] && [LETTERS[name]]) or raise ArgumentError, "unknown key #{name.inspect}"
      end
    end

    def self.name_for(code)
      @names ||= LETTERS.invert.merge(NAMED.reject { |_, v| v.size > 1 }.to_h { |k, v| [v.first, k] })
      MODIFIERS.include?(code) ? NAMED.find { |_, v| v.include?(code) }.first : @names.fetch(code, "key#{code}")
    end

    def self.codes_for(word)
      word.downcase.each_char.map { |c| LETTERS.fetch(c) { raise ArgumentError, "unsupported character #{c.inspect}" } }
    end
  end
end
