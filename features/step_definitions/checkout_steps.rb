# frozen_string_literal: true

# Step definitions for features/checkout/checkout.feature
#
# Reuses from login_steps.rb:
#   Given('I navigate to the Swag Labs login page')
#   When('I log in as {string} with password {string}')
#   Then('I am on the inventory page')
#
# Reuses from products_steps.rb:
#   When('I click Add to cart for {string}')
#   Then('the cart badge is not visible')
#
# Reuses from product_detail_steps.rb:
#   Then('the URL includes {string}')
#   Then('the product grid is displayed')
#   When('I click the {string} button')   ← handles Checkout, Continue, Cancel, Finish, Back Home
#
# Reuses from cart_steps.rb:
#   When('I navigate to the cart page')
#   Then('the cart contains {int} item row(s)')

# ---------------------------------------------------------------------------
# Navigation
# ---------------------------------------------------------------------------

When('I navigate to the checkout step one page') do
  visit '/checkout-step-one.html'
end

# ---------------------------------------------------------------------------
# 5.1 – Page headings and form presence
# ---------------------------------------------------------------------------

Then('the checkout step one page heading reads {string}') do |heading|
  expect(page).to have_css('[data-test="title"]', text: heading)
end

Then('the checkout information form fields are displayed') do
  expect(page).to have_field('First Name')
  expect(page).to have_field('Last Name')
  expect(page).to have_field('Zip/Postal Code')
end

Then('the checkout step two page heading reads {string}') do |heading|
  expect(page).to have_css('[data-test="title"]', text: heading)
end

# ---------------------------------------------------------------------------
# 5.1 – Fill in checkout information (full, named step)
# ---------------------------------------------------------------------------

When('I fill in the checkout information with first name {string}, last name {string}, zip {string}') do |first, last, zip|
  fill_in 'First Name', with: first
  fill_in 'Last Name',  with: last
  fill_in 'Zip/Postal Code', with: zip
end

# ---------------------------------------------------------------------------
# 5.2–5.4 – Fill individual fields (supports blank values for Scenario Outline)
# ---------------------------------------------------------------------------

When('I fill in first name {string}, last name {string}, zip {string}') do |first, last, zip|
  fill_in 'First Name',     with: first
  fill_in 'Last Name',      with: last
  fill_in 'Zip/Postal Code', with: zip
end

# ---------------------------------------------------------------------------
# 5.1 – Checkout overview assertions
# ---------------------------------------------------------------------------

Then('the order summary shows {string} qty {int} at {string}') do |product_name, qty, price|
  expect(page).to have_css('[data-test="inventory-item-name"]', text: product_name)
  expect(page).to have_css('[data-test="item-quantity"]', text: qty.to_s)
  expect(page).to have_css('[data-test="inventory-item-price"]', text: price)
end

Then('the payment information shows {string}') do |payment|
  expect(page).to have_css('[data-test="payment-info-value"]', text: payment)
end

Then('the shipping information shows {string}') do |shipping|
  expect(page).to have_css('[data-test="shipping-info-value"]', text: shipping)
end

Then('the item total shows {string}') do |total|
  expect(page).to have_css('[data-test="subtotal-label"]', text: total)
end

Then('the tax shows {string}') do |tax|
  expect(page).to have_css('[data-test="tax-label"]', text: tax)
end

Then('the order total shows {string}') do |total|
  expect(page).to have_css('[data-test="total-label"]', text: total)
end

# ---------------------------------------------------------------------------
# 5.1 – Confirmation page assertions
# ---------------------------------------------------------------------------

Then('the checkout complete page heading reads {string}') do |heading|
  expect(page).to have_css('[data-test="title"]', text: heading)
end

Then('the thank you message is displayed') do
  expect(page).to have_css('[data-test="complete-header"]', text: 'Thank you for your order!')
end

# ---------------------------------------------------------------------------
# 5.2–5.4 – Validation error assertions
# ---------------------------------------------------------------------------

Then('the checkout error message reads {string}') do |message|
  expect(page).to have_css('[data-test="error"]', text: message)
end

Then('the checkout input fields show error indicators') do
  # All three text inputs receive the .error class when validation fails
  expect(page).to have_css('input.error', minimum: 1)
end
