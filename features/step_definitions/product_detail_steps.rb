# frozen_string_literal: true

# Step definitions for features/products/product_detail.feature
#
# Reuses from login_steps.rb:
#   Given('I navigate to the Swag Labs login page')
#   When('I log in as {string} with password {string}')
#   Then('I am on the inventory page')
#
# Reuses from products_steps.rb:
#   Then('the cart badge shows {string}')
#   Then('the cart badge is not visible')

# ---------------------------------------------------------------------------
# Shared navigation helper
# ---------------------------------------------------------------------------

Given('I am on the Sauce Labs Backpack detail page') do
  visit '/inventory-item.html?id=4'
end

# ---------------------------------------------------------------------------
# 3.1 – Clicking product name opens detail page
# ---------------------------------------------------------------------------

When('I click the product name link {string}') do |product_name|
  # Capybara's click_link also matches image alt text, causing an ambiguous
  # match between the title anchor and the image anchor.  Use JavaScript
  # to fire a real click on the title anchor so the React onClick handler
  # fires regardless of headless Chrome event propagation quirks.
  anchor = find('[data-test="inventory-item-name"]', text: product_name).ancestor('a')
  execute_script('arguments[0].click()', anchor)
end

Then('the URL includes {string}') do |path_fragment|
  expect(page.current_url).to include(path_fragment)
end

Then('the product detail page shows the image for {string}') do |_product_name|
  # All detail-page product images carry the class inventory_details_img
  expect(page).to have_css('.inventory_details_img')
end

Then('the product detail name is {string}') do |name|
  expect(page).to have_css('[data-test="inventory-item-name"]', text: name)
end

Then('the product detail description is present') do
  expect(page).to have_css('[data-test="inventory-item-desc"]', text: /.+/)
end

Then('the product detail price is {string}') do |price|
  expect(page).to have_css('[data-test="inventory-item-price"]', text: price)
end

Then('the detail page has an {string} button') do |label|
  expect(page).to have_button(label)
end

# ---------------------------------------------------------------------------
# 3.2 – Clicking product image opens detail page
# ---------------------------------------------------------------------------

When('I click the product image for {string}') do |product_name|
  # Capybara's find does not support an :alt filter option; use a CSS
  # attribute selector to match the image by its alt attribute, then
  # walk up to the enclosing anchor and click it.
  find("img.inventory_item_img[alt='#{product_name}']").ancestor('a').click
end

# ---------------------------------------------------------------------------
# 3.3 – Add to cart from detail page updates cart badge
# ---------------------------------------------------------------------------

When('I click the {string} button on the detail page') do |label|
  click_button label
end

Then('the detail page button reads {string}') do |label|
  expect(page).to have_button(label)
end

# ---------------------------------------------------------------------------
# 3.4 – Back to products returns to inventory
# ---------------------------------------------------------------------------

When('I click the {string} button') do |label|
  click_button label
end

Then('the product grid is displayed') do
  expect(page).to have_css('[data-test="inventory-container"]')
end
