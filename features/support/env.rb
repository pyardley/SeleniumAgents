require 'capybara'
require 'capybara/cucumber'
require 'selenium-webdriver'
require 'rspec/expectations'

Capybara.app_host   = 'https://www.saucedemo.com'
Capybara.run_server = false
Capybara.default_max_wait_time = 10

BROWSER  = ENV.fetch('BROWSER', 'chrome').to_sym
HEADLESS = ENV.fetch('HEADLESS', 'true') == 'true'

Capybara.register_driver :selenium_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument('--headless=new') if HEADLESS
  options.add_argument('--no-sandbox')
  options.add_argument('--disable-dev-shm-usage')
  options.add_argument('--window-size=1440,900')
  options.add_argument('--disable-notifications')
  options.add_argument('--disable-infobars')
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

Capybara.register_driver :selenium_firefox do |app|
  options = Selenium::WebDriver::Firefox::Options.new
  options.add_argument('-headless') if HEADLESS
  Capybara::Selenium::Driver.new(app, browser: :firefox, options: options)
end

Capybara.register_driver :selenium_edge do |app|
  options = Selenium::WebDriver::Edge::Options.new
  options.add_argument('--headless=new') if HEADLESS
  options.add_argument('--window-size=1440,900')
  Capybara::Selenium::Driver.new(app, browser: :edge, options: options)
end

driver_name =
  case BROWSER
  when :firefox then :selenium_firefox
  when :edge    then :selenium_edge
  else               :selenium_chrome
  end

Capybara.default_driver    = driver_name
Capybara.javascript_driver = driver_name

World(RSpec::Matchers)
