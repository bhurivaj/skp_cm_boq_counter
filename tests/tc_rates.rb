# frozen_string_literal: true

# Run (no SketchUp needed): ruby tests/tc_rates.rb
require 'minitest/autorun'
require_relative '../skp_cm_boq_counter/rates'

class TestRates < Minitest::Test
  R = SkpCm::BoQCounter::Rates

  def test_rows_add_per_piece_weight_and_rent
    rows = R.rows({ 'VC-4203' => 3, 'Chair' => 1 }, { 'VC-4203' => { 'weight' => 1.2, 'rent_day' => 2.4 } })
    assert_equal [{ 'name' => 'VC-4203', 'count' => 3, 'weight' => 1.2, 'rent_day' => 2.4 },
                  { 'name' => 'Chair', 'count' => 1, 'weight' => 0.0, 'rent_day' => 0.0 }], rows
  end

  def test_table_is_empty_without_component_library
    refute defined?(SkpCm::ComponentLibrary)
    assert_equal({}, R.table)
  end
end
