require 'fileutils'

After do |scenario|
  if scenario.failed?
    begin
      FileUtils.mkdir_p('reports/screenshots')
      safe_name = scenario.name.gsub(/[^0-9A-Za-z.\-]/, '_')[0, 100]
      path = "reports/screenshots/#{Time.now.strftime('%Y%m%d_%H%M%S')}_#{safe_name}.png"
      page.save_screenshot(path)
      attach(path, 'image/png') if respond_to?(:attach)
    rescue StandardError => e
      warn "Failed to capture screenshot: #{e.message}"
    end
  end

  Capybara.reset_sessions!
end
