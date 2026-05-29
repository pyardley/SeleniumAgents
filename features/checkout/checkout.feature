@smoke @checkout
Feature: Checkout flow
  As a logged-in shopper
  I want to complete the checkout process
  So that I can purchase items in my cart

  Background:
    Given I navigate to the Swag Labs login page
    When I log in as "standard_user" with password "secret_sauce"
    Then I am on the inventory page
    When I click Add to cart for "Sauce Labs Backpack"

  # ---------------------------------------------------------------------------
  # 5.1 – Complete checkout happy path
  # ---------------------------------------------------------------------------

  Scenario: 5.1 - Complete checkout happy path
    When I navigate to the cart page
    And I click the "Checkout" button
    Then the URL includes "checkout-step-one.html"
    And the checkout step one page heading reads "Checkout: Your Information"
    And the checkout information form fields are displayed

    When I fill in the checkout information with first name "John", last name "Smith", zip "SW1A 1AA"
    And I click the "Continue" button
    Then the URL includes "checkout-step-two.html"
    And the checkout step two page heading reads "Checkout: Overview"

    And the order summary shows "Sauce Labs Backpack" qty 1 at "$29.99"
    And the payment information shows "SauceCard #31337"
    And the shipping information shows "Free Pony Express Delivery!"
    And the item total shows "Item total: $29.99"
    And the tax shows "Tax: $2.40"
    And the order total shows "Total: $32.39"

    When I click the "Finish" button
    Then the URL includes "checkout-complete.html"
    And the checkout complete page heading reads "Checkout: Complete!"
    And the thank you message is displayed
    And the cart badge is not visible

    When I click the "Back Home" button
    Then the URL includes "inventory.html"
    And the product grid is displayed

  # ---------------------------------------------------------------------------
  # 5.2 – 5.4 — Checkout step one field validation errors
  # ---------------------------------------------------------------------------

  @regression
  Scenario Outline: 5.2-5.4 - Checkout step one shows validation error for missing field
    When I navigate to the checkout step one page
    And I fill in first name "<first_name>", last name "<last_name>", zip "<zip>"
    And I click the "Continue" button
    Then the checkout error message reads "<error_message>"
    And the checkout input fields show error indicators

    Examples:
      | first_name | last_name | zip      | error_message                    |
      |            |           |          | Error: First Name is required    |
      | John       |           | SW1A 1AA | Error: Last Name is required     |
      | John       | Smith     |          | Error: Postal Code is required   |

  # ---------------------------------------------------------------------------
  # 5.5 – Cancel on step one returns to cart
  # ---------------------------------------------------------------------------

  @regression
  Scenario: 5.5 - Cancel on checkout step one returns to cart
    When I navigate to the checkout step one page
    And I click the "Cancel" button
    Then the URL includes "cart.html"
    And the cart contains 1 item row

  # ---------------------------------------------------------------------------
  # 5.6 – Cancel on step two returns to inventory
  # ---------------------------------------------------------------------------

  @regression
  Scenario: 5.6 - Cancel on checkout step two returns to inventory
    When I navigate to the checkout step one page
    And I fill in the checkout information with first name "John", last name "Smith", zip "SW1A 1AA"
    And I click the "Continue" button
    Then the URL includes "checkout-step-two.html"

    When I click the "Cancel" button
    Then the URL includes "inventory.html"
    And the product grid is displayed
