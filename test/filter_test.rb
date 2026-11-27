# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/keynomnom"

class FilterTest < Minitest::Test
  A = 30
  S = 31
  Q = 16
  CTRL = 29
  ALT = 56

  def always_drop = Keynomnom::Filter.new(probability: 1.0)

  def test_drops_press_repeat_and_release_together
    f = always_drop
    refute f.forward?(A, 1)
    refute f.forward?(A, 2)
    refute f.forward?(A, 0)
  end

  def test_never_drops_modifiers
    f = always_drop
    assert f.forward?(CTRL, 1)
    assert f.forward?(CTRL, 0)
  end

  def test_forwards_everything_at_zero_probability
    f = Keynomnom::Filter.new(probability: 0.0)
    assert f.forward?(A, 1)
    assert f.forward?(A, 0)
  end

  def test_safe_combo_toggles_safe_mode
    f = always_drop
    f.forward?(CTRL, 1)
    f.forward?(ALT, 1)
    f.forward?(S, 1)
    assert f.safe
    f.forward?(S, 0)
    f.forward?(ALT, 0)
    f.forward?(CTRL, 0)
    assert f.forward?(A, 1)
  end

  def test_safe_word_toggles_safe_mode
    f = Keynomnom::Filter.new(probability: 1.0, safe_word: "ab")
    f.forward?(A, 1)
    f.forward?(A, 0)
    f.forward?(48, 1)
    assert f.safe
  end

  def test_quit_combo
    f = always_drop
    f.forward?(CTRL, 1)
    f.forward?(ALT, 1)
    f.forward?(Q, 1)
    assert f.quit?
  end

  def test_custom_combos
    f = Keynomnom::Filter.new(probability: 1.0, toggle_combo: "shift+f1", quit_combo: "ctrl+f2")
    f.forward?(42, 1)
    f.forward?(59, 1)
    assert f.safe
    f.forward?(42, 0)
    f.forward?(59, 0)
    f.forward?(CTRL, 1)
    f.forward?(60, 1)
    assert f.quit?
  end

  def test_invalid_combo
    assert_raises(ArgumentError) { Keynomnom::Filter.new(toggle_combo: "ctrl+bogus") }
  end
end

class KeysTest < Minitest::Test
  def test_name_for
    assert_equal "a", Keynomnom::Keys.name_for(30)
    assert_equal "ctrl", Keynomnom::Keys.name_for(97)
    assert_equal "f1", Keynomnom::Keys.name_for(59)
    assert_equal "key999", Keynomnom::Keys.name_for(999)
  end
end
