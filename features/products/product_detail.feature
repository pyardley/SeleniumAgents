@smoke @products
Feature: Product detail page
  As a shopper
  I want to view full product details and manage my cart from the detail page
  So that I can make informed purchase decisions before checking out

  Background:
    Given I navigate to the Swag Labs login page
    When I log in as "standard_user" with password "secret_sauce"
    Then I am on the inventory page

  # ---------------------------------------------------------------------------
  # 3.1 – Clicking product name opens detail page
  # ---------------------------------------------------------------------------
  Scenario: 3.1 - Clicking product name navigates to the correct detail page
    When I click the product name link "Sauce Labs Backpack"
    Then the URL includes "/inventory-item.html?id=4"
    And the product detail page shows the image for "Sauce Labs Backpack"
    And the product detail name is "Sauce Labs Backpack"
    And the product detail description is present
    And the product detail price is "$29.99"
    And the detail page has an "Add to cart" button

  # ---------------------------------------------------------------------------
  # 3.2 – Clicking product image opens detail page
  # ---------------------------------------------------------------------------
  @regression
  Scenario: 3.2 - Clicking product image navigates to the correct detail page
    When I click the product image for "Sauce Labs Bike Light"
    Then the URL includes "/inventory-item.html?id=0"
    And the product detail name is "Sauce Labs Bike Light"
    And the product detail price is "$9.99"

  # ---------------------------------------------------------------------------
  # 3.3 – Add to cart from detail page updates cart badge
  # ---------------------------------------------------------------------------
  @regression
  Scenario: 3.3 - Adding a product to cart from the detail page updates the cart badge
    Given I am on the Sauce Labs Backpack detail page
    When I click the "Add to cart" button on the detail page
    Then the cart badge shows "1"
    And the detail page button reads "Remove"

  # ---------------------------------------------------------------------------
  # 3.4 – Back to products returns to inventory
  # ---------------------------------------------------------------------------
  @regression
  Scenario: 3.4 - Clicking Back to products returns the user to the inventory page
    Given I am on the Sauce Labs Backpack detail page
    When I click the "Back to products" button
    Then the URL includes "/inventory.html"
    And the product grid is displayed
