# frozen_string_literal: true

# Step definitions for features/products/products.feature
# Reuses from login_steps.rb:
#   Given('I navigate to the Swag Labs login page')
#   When('I log in as {string} with password {string}')
#   Then('I am on the inventory page')

# ---------------------------------------------------------------------------
# 2.1 – Product listing presence
# ---------------------------------------------------------------------------

Then('exactly 6 product cards are displayed') do
  expect(page).to have_css('.inventory_item', count: 6)
end

Then('each card shows an image, name, description, price and Add to cart button') do
  all('.inventory_item').each do |card|
    expect(card).to have_css('.inventory_item_img')
    expect(card).to have_css('.inventory_item_name')
    expect(card).to have_css('.inventory_item_desc')
    expect(card).to have_css('.inventory_item_price')
    expect(card).to have_button('Add to cart')
  end
end

Then('the following products are visible with their prices:') do |table|
  table.hashes.each do |row|
    expect(page).to have_css('.inventory_item_name', text: row['name'])
    expect(page).to have_css('.inventory_item_price', text: row['price'])
  end
end

# ---------------------------------------------------------------------------
# 2.2 – 2.4 – Sorting
# ---------------------------------------------------------------------------

When('I select {string} from the sort dropdown') do |sort_label|
  # The sort <select> has no name/id — match by data-test attribute instead.
  find('[data-test="product-sort-container"]').find(:option, sort_label).select_option
end

Then('the first product listed is {string}') do |product_name|
  expect(first('.inventory_item_name').text).to eq(product_name)
end

Then('the last product listed is {string}') do |product_name|
  expect(all('.inventory_item_name').last.text).to eq(product_name)
end

# ---------------------------------------------------------------------------
# 2.5 – Add to cart: badge and button toggle
# ---------------------------------------------------------------------------

Then('the cart badge is not visible') do
  expect(page).not_to have_css('.shopping_cart_badge')
end

When('I click Add to cart for {string}') do |product_name|
  slug = product_name.downcase.gsub(/[^a-z0-9]+/, '-').gsub(/(^-|-$)/, '')
  expect(page).to have_css('.inventory_item', count: 6)
  btn = find("[data-test='add-to-cart-#{slug}']")
  # Use JS click: headless Chrome does not propagate simulated mouse events
  # reliably for SPA buttons, but the JS .click() method always works.
  page.execute_script('arguments[0].click();', btn)
  expect(page).to have_css("[data-test='remove-#{slug}']")
end

Then('the cart badge shows {string}') do |count|
  expect(page).to have_css('.shopping_cart_badge', text: count)
end

Then('the product button for {string} reads {string}') do |product_name, label|
  slug = product_name.downcase.gsub(/[^a-z0-9]+/, '-').gsub(/(^-|-$)/, '')
  # The button data-test is either "add-to-cart-<slug>" or "remove-<slug>"
  if label == 'Remove'
    expect(page).to have_css("[data-test='remove-#{slug}']", text: label)
  else
    expect(page).to have_css("[data-test='add-to-cart-#{slug}']", text: label)
  end
end

# ---------------------------------------------------------------------------
# 2.6 – Remove from listing
# ---------------------------------------------------------------------------

When('I click Remove for {string}') do |product_name|
  slug = product_name.downcase.gsub(/[^a-z0-9]+/, '-').gsub(/(^-|-$)/, '')
  btn = find("[data-test='remove-#{slug}']")
  # Use JS click for the same reason as Add to cart above.
  page.execute_script('arguments[0].click();', btn)
end
