Given('I navigate to the Swag Labs login page') do
  visit 'https://www.saucedemo.com/'
end

Then('the login form is displayed with username, password and login button') do
  expect(page).to have_field('Username')
  expect(page).to have_field('Password')
  expect(page).to have_button('Login')
end

When('I log in as {string} with password {string}') do |username, password|
  fill_in 'Username', with: username
  fill_in 'Password', with: password
  click_button 'Login'
end

Then('I am on the inventory page') do
  expect(page).to have_current_path('/inventory.html')
end

Then('the page heading reads {string}') do |heading|
  expect(page).to have_css('.title', text: heading)
end

Then('six product cards are visible') do
  expect(page).to have_css('.inventory_item', count: 6)
end

# Scenario: Empty form shows username required error

When('I click the Login button without entering credentials') do
  click_button 'Login'
end

Then('I see the error message {string}') do |message|
  expect(page).to have_css('[data-test="error"]', text: message)
end

Then('both input fields display an error indicator icon') do
  expect(page).to have_css('.input_error', minimum: 2)
end

Then('the URL remains on the login page') do
  expect(page).to have_current_path('/')
end

# Scenario Outline: Invalid credentials are rejected with an error
# (reuses: I navigate to the Swag Labs login page, I log in as/with password,
#           I see the error message, the URL remains on the login page)

# Scenario: Logged-in user can log out

When('I open the navigation menu') do
  click_button 'Open Menu'
end

Then('the navigation menu contains links {string}, {string}, {string} and {string}') do |link1, link2, link3, link4|
  within('.bm-item-list') do
    expect(page).to have_link(link1)
    expect(page).to have_link(link2)
    expect(page).to have_link(link3)
    expect(page).to have_link(link4)
  end
end

When('I click the Logout link') do
  click_link 'Logout'
end

Then('the URL returns to the login page') do
  expect(page).to have_current_path('/')
end
