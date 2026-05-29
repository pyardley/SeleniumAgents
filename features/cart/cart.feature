@smoke @cart
Feature: Shopping cart management
  As a logged-in shopper
  I want to manage items in my cart
  So that I can review and proceed to purchase the right products

  Background:
    Given I navigate to the Swag Labs login page
    When I log in as "standard_user" with password "secret_sauce"
    Then I am on the inventory page

  # ---------------------------------------------------------------------------
  # 4.1 – Cart displays added items with correct details
  # ---------------------------------------------------------------------------

  Scenario: 4.1 - Cart displays added items with correct details
    When I click Add to cart for "Sauce Labs Backpack"
    And I navigate to the cart page
    Then the cart page heading reads "Your Cart"
    And the cart contains 1 item row
    And the cart item quantity is "1"
    And the cart item name is "Sauce Labs Backpack"
    And the cart item description is present
    And the cart item price is "$29.99"
    And a Remove button is present for "Sauce Labs Backpack"
    And the "Continue Shopping" button is present on the cart page
    And the "Checkout" button is present on the cart page

  # ---------------------------------------------------------------------------
  # 4.2 – Remove item from cart
  # ---------------------------------------------------------------------------

  @regression
  Scenario: 4.2 - Remove item from cart
    When I click Add to cart for "Sauce Labs Backpack"
    And I navigate to the cart page
    Then the cart contains 1 item row
    When I click the Remove button for "Sauce Labs Backpack"
    Then the cart item list is empty
    And the cart badge is not visible

  # ---------------------------------------------------------------------------
  # 4.3 – Empty cart shows no items
  # ---------------------------------------------------------------------------

  @regression
  Scenario: 4.3 - Empty cart shows no items
    When I navigate to the cart page
    Then the cart item list is empty
    And the "Continue Shopping" button is present on the cart page
    And the "Checkout" button is present on the cart page

  # ---------------------------------------------------------------------------
  # 4.4 – Continue Shopping returns to inventory
  # ---------------------------------------------------------------------------

  @regression
  Scenario: 4.4 - Continue Shopping returns to inventory
    When I navigate to the cart page
    And I click the "Continue Shopping" button
    Then the URL includes "inventory.html"
    And the product grid is displayed
