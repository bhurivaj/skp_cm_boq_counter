# frozen_string_literal: true

# Run (no SketchUp needed): ruby tests/tc_counter.rb
require 'minitest/autorun'

module Sketchup
  class ComponentInstance; end
  class Group; end
  class Edge; end
end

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

  def test_picked_keeps_components_and_groups_only
    i = Sketchup::ComponentInstance.new
    g = Sketchup::Group.new
    assert_equal [i, g], C.picked([i, Sketchup::Edge.new, g])
    assert_empty C.picked([Sketchup::Edge.new])
  end

  Def = Struct.new(:name) do
    def get_attribute(*)
      nil
    end
  end

  # A placed part; valid? false = deleted since the report opened
  class Part < Sketchup::ComponentInstance
    attr_reader :definition

    def initialize(name, alive = true)
      super()
      @definition = Def.new(name)
      @alive = alive
    end

    def valid?
      @alive
    end
  end

  def test_recount_counts_the_report_own_picked_parts_skipping_deleted
    parts = [Part.new('VC-4203'), Part.new('VC-4203#1'), Part.new('BM-4206', false)]
    assert_equal({ 'VC-4203' => 2 }, C.recount(parts: parts, selection_only: true))
  end

  Model = Struct.new(:entities)

  def test_recount_whole_model_counts_the_report_own_model
    report = { model: Model.new([Part.new('A')]), parts: [], selection_only: false }
    assert_equal({ 'A' => 1 }, C.recount(report))
  end

  def test_update_data_counts_live_parts_and_sets_today
    report = { parts: [Part.new('A'), Part.new('B', false)], selection_only: true, counts: { 'A' => 1 } }
    data = C.update_data(report, {}, '2026-12-21')
    assert_equal 1, data['picked']
    assert_equal 'selection', data['mode']
    assert_equal '2026-12-21', data['dateUpdated']
    assert_equal true, data['ratesMissing']
    assert_equal 'A', data['rows'][0]['name']
  end

  def test_csv_rows_keep_old_columns_and_append_weight_and_rent
    rows = [{ 'name' => 'VC-4203', 'count' => 3, 'weight' => 1.2, 'rent_day' => 2.4 }]
    csv = C.csv_rows(rows, 'a.skp', 'OPP-1', 'R01', '2026-12-20')
    assert_equal ['Filename', 'Project Number', 'Revise No', 'Date Modified', 'Component Name', 'Quantity',
                  'Weight (kg)', 'Total Weight (kg)', 'Rent/Day', 'Total Rent/Day'], csv.first
    assert_equal ['a.skp', 'OPP-1', 'R01', '2026-12-20', 'VC-4203', 3, 1.2, 3.6, 2.4, 7.2], csv[1]
  end

  def test_plain_components_unchanged
    assert_equal 'Chair', C.item_name('Chair#3', nil)
    assert_equal 'เก้าอี้', C.item_name('เก้าอี้', 'something')
  end
end
