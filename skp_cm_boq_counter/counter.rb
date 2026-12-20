# frozen_string_literal: true

require 'csv'
require 'date'
require 'json'
require 'uri'
require_relative 'rates'

module SkpCm
  module BoQCounter
    module Counter
      CSV_HEADER = ['Filename', 'Project Number', 'Revise No', 'Date Modified', 'Component Name', 'Quantity',
                    'Weight (kg)', 'Total Weight (kg)', 'Rent/Day', 'Total Rent/Day'].freeze

      # Something selected → count it; nothing → ask to count the whole model
      def self.generate_boq
        model = Sketchup.active_model
        parts = picked(model.selection.to_a)
        if parts.empty? && UI.messagebox('ไม่ได้เลือกอะไร — นับ BOQ ทั้งโมเดล?', MB_YESNO, 'BoQ Counter') != IDYES
          return
        end

        # Each report keeps its own mode and counts, so two open reports never mix them
        report = { model: model, parts: parts, selection_only: !parts.empty? }
        report[:counts] = recount(report)
        rates = Rates.table

        filename = get_sketchup_filename(model)
        project_number = extract_project_number(model.path)
        date_modified = Date.today.strftime("%Y-%m-%d")
        revise_no = "R01"
        
        html_content = SkpCm::BoQCounter::HtmlGenerator.generate_html(
          Rates.rows(report[:counts], rates), filename, project_number, revise_no, date_modified,
          mode(report[:selection_only]), parts.size, rates.empty?
        )
        show_web_dialog(html_content, report)
      end

      # Components and groups only (edges / faces selected alone mean "nothing selected")
      def self.picked(entities)
        entities.select { |e| e.is_a?(Sketchup::ComponentInstance) || e.is_a?(Sketchup::Group) }
      end

      def self.mode(selection_only)
        selection_only ? 'selection' : 'all'
      end

      # Counts the way a report was opened: its own model (not whichever window is active now), or its picked
      # entities still in that model
      def self.recount(report)
        entities = report[:selection_only] ? report[:parts].select(&:valid?) : report[:model].entities
        counts = Hash.new(0)
        count_first_layer_components(entities, counts)
        counts
      end

      # What the report's Update shows: fresh rows, the live picked count, today's date
      def self.update_data(report, rates, today)
        { 'rows' => Rates.rows(report[:counts], rates), 'mode' => mode(report[:selection_only]),
          'picked' => report[:parts].count(&:valid?), 'ratesMissing' => rates.empty?, 'dateUpdated' => today }
      end

      # The first six columns stay as before (other tools read "Component Name"); weight / rent are appended
      def self.csv_rows(rows, filename, project_number, revise_no, date_modified)
        [CSV_HEADER] + rows.map do |r|
          [filename, project_number, revise_no, date_modified, r['name'], r['count'],
           r['weight'], (r['weight'] * r['count']).round(2), r['rent_day'], (r['rent_day'] * r['count']).round(2)]
        end
      end

      def self.count_first_layer_components(entities, definitions)
        entities.each do |entity|
          if entity.is_a?(Sketchup::ComponentInstance)
            definition = entity.definition
            name = item_name(definition.name, definition.get_attribute('dynamic_attributes', '_name'))
            definitions[name] += 1
          elsif entity.is_a?(Sketchup::Group)
            group_entities = entity.definition.entities
            count_first_layer_components(group_entities, definitions)
          end
        end
      end

      # "VB-3019#2" => "VB-3019". Editing several DC instances at once renames "VB-3019" to "VB-#19" (DC drops
      # the trailing digits); its _name "VB3019" still has them, so put the dropped digits back.
      def self.item_name(definition_name, dc_name)
        base = definition_name.split('#').first.to_s.strip
        dropped = dc_name.to_s[/\A#{Regexp.escape(base.gsub(/[^0-9A-Za-z]/, ''))}(\d+)\z/, 1]
        dropped ? base + dropped : base
      end

      # model: the report's own model (the CSV goes next to that file, not the active window's)
      def self.save_to_csv(filename, project_number, revise_no, date_modified, counts, model)
        project_folder = File.dirname(model.path)
        
        if project_folder.empty?
          UI.messagebox("Error: Project file must be saved before exporting CSV.")
          return
        end
        
        
        base_filename = filename.gsub('.skp', '')
        csv_filename = "#{revise_no}_#{date_modified}_#{base_filename}.csv"
        csv_file = File.join(project_folder, csv_filename)
        
        begin
          CSV.open(csv_file, "w") do |csv|
            csv_rows(Rates.rows(counts), filename, project_number, revise_no, date_modified).each { |r| csv << r }
          end
          UI.messagebox("CSV file saved successfully:\n#{csv_file}")
        rescue Errno::EACCES => e
          UI.messagebox("Error: Permission denied. Cannot write to:\n#{csv_file}")
        rescue IOError, SystemCallError => e
          UI.messagebox("Error saving CSV file:\n#{e.message}")
        end
      end

      # report: { parts:, selection_only:, counts: } of this window (Update replaces counts)
      def self.show_web_dialog(content, report)
        dlg = UI::HtmlDialog.new(
          dialog_title: "BoQ Report",
          scrollable: true,
          resizable: true,
          width: 900,
          height: 700
        )
        dlg.set_html(content)
        
        # Callback for saving CSV
        dlg.add_action_callback("save_to_csv") do |_dlg, params|
          begin
            parsed_params = URI.decode_www_form(params).to_h
            filename = parsed_params["filename"] || "Untitled"
            project_number = parsed_params["projectNumber"] || "OPP-00000000000"
            revise_no = parsed_params["reviseNo"] || "R01"
            date_modified = parsed_params["dateUpdated"] || Date.today.strftime("%Y-%m-%d")
            
            save_to_csv(filename, project_number, revise_no, date_modified, report[:counts], report[:model])
          rescue => e
            UI.messagebox("Error processing save request: #{e.message}")
          end
        end
        
        # Recount the same way (whole model / picked entities) and refresh the table
        dlg.add_action_callback("update_boq") do |_dlg, _params|
          begin
            next UI.messagebox('ไฟล์ของ BOQ นี้ถูกปิดไปแล้ว') unless report[:model].valid?

            report[:counts] = recount(report)
            data = update_data(report, Rates.table, Date.today.strftime('%Y-%m-%d'))
            dlg.execute_script("window.updateBoq && window.updateBoq(#{SkpCm::BoQCounter::HtmlGenerator.json_for_script(data)})")
          rescue => e
            UI.messagebox("อัปเดต BOQ ไม่ได้: #{e.message}")
          end
        end

        # Callback for saving settings
        dlg.add_action_callback("save_settings") do |_dlg, params|
          begin
            parsed_params = URI.decode_www_form(params).to_h
            config = SkpCm::BoQCounter::ConfigManager.settings_from_params(parsed_params)
            
            if !config.empty? && SkpCm::BoQCounter::ConfigManager.save_config(config)
              dlg.execute_script("window.settingsSaved && window.settingsSaved(true)")
            else
              dlg.execute_script("window.settingsSaved && window.settingsSaved(false)")
            end
          rescue => e
            UI.messagebox("Error saving settings: #{e.message}")
            dlg.execute_script("window.settingsSaved && window.settingsSaved(false)")
          end
        end
        
        # Callback for loading settings
        dlg.add_action_callback("load_settings") do |_dlg, _params|
          begin
            config = SkpCm::BoQCounter::ConfigManager.load_config
            config_json = config.to_json.gsub("'", "\\'")
            dlg.execute_script("window.loadedSettings && window.loadedSettings(#{config_json})")
          rescue => e
            puts "Error loading settings: #{e.message}"
          end
        end
        
        # Report opened: send the status (reconnect first when the Hub is logged in but offline)
        dlg.add_action_callback("auth_status") do |_dlg, _params|
          begin
            SkpCm::BoQCounter::HubLink.refresh { |_ok| push_auth_status(dlg) }
          rescue => e
            puts "Error reading login status: #{e.message}"
            push_auth_status(dlg)
          end
        end

        dlg.add_action_callback("open_hub_login") do |_dlg, _params|
          begin
            UI.messagebox(SkpCm::BoQCounter::HubLink::MISSING_MESSAGE) unless SkpCm::BoQCounter::HubLink.show_login
          rescue => e
            puts "Error opening Extensions Hub: #{e.message}"
          end
        end

        # Hub login/logout while this report is open → update it; stop listening once it is closed
        begin
          listener = SkpCm::BoQCounter::HubLink.watch { |_logged_in| push_auth_status(dlg) }
          dlg.set_on_closed { SkpCm::BoQCounter::HubLink.unwatch(listener) }
          SkpCm::BoQCounter::HubLink.migrate_credentials { |_result| push_auth_status(dlg) }
        rescue => e
          puts "Error connecting to Extensions Hub: #{e.message}" # the report still opens
        end

        dlg.show
      end

      # Sends HubLink.status to window.authStatus in the report page
      def self.push_auth_status(dlg)
        dlg.execute_script("window.authStatus && window.authStatus(#{JSON.generate(SkpCm::BoQCounter::HubLink.status)})")
      rescue => e
        puts "Error sending login status: #{e.message}"
      end

      private
      
      def self.get_sketchup_filename(model)
        path = model.path
        path.empty? ? "Untitled.skp" : File.basename(path)
      end

      def self.extract_project_number(path)
        return "OPP-00000000000" if path.empty?
        directories = File.dirname(path).split(File::SEPARATOR)
        project_number = directories.find { |dir| dir.match?(SkpCm::BoQCounter::ConfigManager.project_number_pattern) }
        project_number || "OPP-00000000000"
      end
    end
  end
end
