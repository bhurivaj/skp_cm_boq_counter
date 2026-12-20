# frozen_string_literal: true

module SkpCm
  module BoQCounter
    # Weight (kg) and rent/day (baht) per piece. The only place that reads them: switch it to Odoo here later
    module Rates
      module_function

      # counts: { name => quantity } → [{ 'name', 'count', 'weight', 'rent_day' }] (0.0 when the code is unknown)
      def rows(counts, rates = table)
        counts.map do |name, count|
          rate = rates[name] || {}
          { 'name' => name, 'count' => count,
            'weight' => rate.fetch('weight', 0.0).to_f, 'rent_day' => rate.fetch('rent_day', 0.0).to_f }
        end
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
