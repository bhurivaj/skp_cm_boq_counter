# frozen_string_literal: true

require 'json'

module SkpCm
  module BoQCounter
    # Builds the report page: report.html with report.css + report_parts.css, the BoQ data and report.js inlined.
    # Everything is inlined because the dialog uses set_html (relative src paths do not resolve there).
    module HtmlGenerator
      # rows: Rates.rows; mode: 'all' | 'selection'; picked: how many entities were selected;
      # rates_missing: no weight / rent data on this machine yet (the report says so instead of silent 0s)
      def self.generate_html(rows, filename, project_number, revise_no, date_modified, mode = 'all', picked = 0,
                             rates_missing = false)
        boq = {
          'rows' => rows, 'filename' => filename, 'projectNumber' => project_number,
          'reviseNo' => revise_no, 'dateUpdated' => date_modified, 'mode' => mode, 'picked' => picked,
          'ratesMissing' => rates_missing
        }
        # block form of sub: the inserted text is used as-is (no \1 or \\ handling)
        read('report.html')
          .sub('__REPORT_CSS__') { read('report.css') + read('report_parts.css') }
          .sub('__REPORT_JS__') { read('report.js') }
          .sub('__BOQ_DATA__') { "window.BOQ_DATA = #{json_for_script(boq)};" }
      end

      # "</script>" inside a component name must not close the script tag
      def self.json_for_script(value)
        JSON.generate(value).gsub('</', '<\/')
      end

      def self.read(name)
        File.read(File.join(PLUGIN_DIR, name), encoding: 'UTF-8')
      end
    end
  end
end
