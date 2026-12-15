# frozen_string_literal: true

# Run (no SketchUp needed): ruby tests/tc_counter.rb
require 'minitest/autorun'
require_relative '../skp_cm_boq_counter/counter'

class TestCounter < Minitest::Test
  C = SkpCm::BoQCounter::Counter

  def test_strips_running_number
    assert_equal 'VB-3019', C.item_name('VB-3019', 'VB3019')
    assert_equal 'VB-3019', C.item_name('VB-3019#1', 'VB3019')
  end

  def test_restores_digits_dropped_by_dc_multi_edit
    assert_equal 'VB-3019', C.item_name('VB-#19', 'VB3019')
    assert_equal 'VB-3422', C.item_name('VB-#2', 'VB3422')
  end

  def test_plain_components_unchanged
    assert_equal 'Chair', C.item_name('Chair#3', nil)
    assert_equal 'เก้าอี้', C.item_name('เก้าอี้', 'something')
  end
end
