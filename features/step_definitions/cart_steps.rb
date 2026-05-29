# frozen_string_literal: true

# Step definitions for features/cart/cart.feature
#
# Reuses from login_steps.rb:
#   Given('I navigate to the Swag Labs login page')
#   When('I log in as {string} with password {string}')
#   Then('I am on the inventory page')
#
# Reuses from products_steps.rb:
#   When('I click Add to cart for {string}')
#   Then('the cart badge shows {string}')
#   Then('the cart badge is not visible')
#
# Reuses from product_detail_steps.rb:
#   Then('the URL includes {string}')
#   Then('the product grid is displayed')
#   When('I click the {string} button')

# ---------------------------------------------------------------------------
# Navigation
# ---------------------------------------------------------------------------

When('I navigate to the cart page') do
  visit '/cart.html'
end

# ---------------------------------------------------------------------------
# 4.1 – Cart page heading and item details
# ---------------------------------------------------------------------------

Then('the cart page heading reads {string}') do |heading|
  expect(page).to have_css('[data-test="title"]', text: heading)
end

Then('the cart contains {int} item row(s)') do |count|
  # Wait for the cart list container before asserting item count,
  # giving the SPA time to render items after navigation.
  expect(page).to have_css('[data-test="cart-list"]')
  expect(page).to have_css('[data-test="inventory-item"]', count: count)
end

Then('the cart item quantity is {string}') do |qty|
  expect(page).to have_css('[data-test="item-quantity"]', text: qty)
end

Then('the cart item name is {string}') do |name|
  expect(page).to have_css('[data-test="inventory-item-name"]', text: name)
end

Then('the cart item description is present') do
  expect(page).to have_css('[data-test="inventory-item-desc"]', text: /.+/)
end

Then('the cart item price is {string}') do |price|
  expect(page).to have_css('[data-test="inventory-item-price"]', text: price)
end

Then('a Remove button is present for {string}') do |product_name|
  slug = product_name.downcase.gsub(/[^a-z0-9]+/, '-').gsub(/(^-|-$)/, '')
  expect(page).to have_css("[data-test='remove-#{slug}']")
end

Then('the {string} button is present on the cart page') do |label|
  expect(page).to have_button(label)
end

# ---------------------------------------------------------------------------
# 4.2 – Remove item
# ---------------------------------------------------------------------------

When('I click the Remove button for {string}') do |product_name|
  slug = product_name.downcase.gsub(/[^a-z0-9]+/, '-').gsub(/(^-|-$)/, '')
  btn = find("[data-test='remove-#{slug}']")
  # Use JS click: headless Chrome does not reliably propagate simulated mouse
  # events for SPA buttons; the JS .click() method is consistently effective.
  page.execute_script('arguments[0].click();', btn)
end

Then('the cart item list is empty') do
  expect(page).not_to have_css('[data-test="inventory-item"]')
end
