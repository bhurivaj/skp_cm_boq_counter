# frozen_string_literal: true

module SkpCm
  module BoQCounter
    # Weight (kg) and rent/day (baht) per piece. The only place that reads them: switch it to Odoo here later
    module Rates
      module_function

      # counts: { name => quantity } → [{ 'name', 'count', 'weight', 'rent_day' }] (0.0 when the code is unknown)
      def rows(counts, rates = table)
        counts.map do |name, count|
          rate = rates[name].is_a?(Hash) ? rates[name] : {} # a hand-edited index.json must not stop the report
          { 'name' => name, 'count' => count, 'weight' => number(rate['weight']), 'rent_day' => number(rate['rent_day']) }
        end
      end

      def number(value)
        value.is_a?(Numeric) ? value.to_f : 0.0
      end

      # From SKP CM Component Library ≥ 0.5.0 (index.json `rates`); {} without it
      def table
        lib = defined?(SkpCm::ComponentLibrary::Library) ? SkpCm::ComponentLibrary::Library : nil
        lib.respond_to?(:rates) ? lib.rates : {}
      rescue StandardError => e
        puts "[BoQ Counter] rates: #{e.message}"
        {}
      end
    end
  end
end
